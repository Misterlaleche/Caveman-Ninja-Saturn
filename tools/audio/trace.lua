-- Observe original CNinja sound commands and chip writes.  The optional
-- diagnostic isolation parks ONLY the 68000 on an existing ROM BRA-to-self;
-- it never substitutes a guessed no-op and never halts the audio CPU/timers.
local root=assert(os.getenv("CN_AUDIO_OUTPUT"))
local limit=tonumber(os.getenv("CN_AUDIO_FRAMES") or "1800")
local scenario=os.getenv("CN_AUDIO_SCENARIO") or "natural"
local target=os.getenv("CN_AUDIO_PARK_COMMAND")
target=target and tonumber(target,16) or nil
local occurrence=tonumber(os.getenv("CN_AUDIO_PARK_OCCURRENCE") or "1")
local inject=os.getenv("CN_AUDIO_INJECT_COMMAND")
inject=inject and tonumber(inject,16) or nil
local machine=manager.machine
local main=machine.devices[":maincpu"]
local audio=machine.devices[":audiocpu"]
local space=audio.spaces["program"]
local screen=machine.screens[":screen"]
local frame,seen,parked=0,0,false
local taps={}
local commands=assert(io.open(root.."/commands.tsv","w"))
local chips=assert(io.open(root.."/chips.bin","wb"))
local status=assert(io.open(root.."/status.tsv","w"))
commands:write("frame\ttime\toriginal\tdelivered\tmain_pc\n")
status:write("event\tframe\ttime\tmain_pc\taudio_pc\n")
local function note(kind)
 status:write(string.format("%s\t%d\t%.9f\t%06X\t%06X\n",kind,frame,
  machine.time:as_double(),main.state["PC"].value,audio.state["PC"].value))
 status:flush()
end
note("begin")
taps[#taps+1]=space:install_read_tap(0x140000,0x140000,"cn_audio_latch",function(_,value)
 local delivered=value
 local selected=false
 if target and value==target and not parked then
  seen=seen+1
  selected=seen==occurrence
 end
 if selected and inject then delivered=inject end
 commands:write(string.format("%d\t%.9f\t%02X\t%02X\t%06X\n",frame,
  machine.time:as_double(),value,delivered,main.state["PC"].value))
 commands:flush()
 if selected then
  -- Verified original bytes at 0x36dd8 are 60 FE.  Mask 68000 interrupts
  -- so the video IRQ cannot escape the loop.  The HuC6280 is untouched.
  assert(main.spaces["program"]:read_u16(0x36dd8)==0x60fe)
  main.state["SR"].value=0x2700
  main.state["PC"].value=0x36dd8
  parked=true
  note("main_parked")
 end
 if delivered~=value then return delivered end
end)
for chip,base in ipairs({0x100000,0x110000,0x120000,0x130000}) do
 local reg=0
 taps[#taps+1]=space:install_write_tap(base,base+1,"cn_audio_chip_"..chip,function(address,value)
  if chip<=2 and address==base then reg=value&255
  else chips:write(string.pack(">dBBB",machine.time:as_double(),chip,reg,value&255)) end
 end)
end
local function input(port,key,value)
 assert(machine.ioport.ports[port].fields[key],port.."/"..key):set_value(value and 1 or 0)
end
emu.register_frame_done(function()
 assert(#taps==5)
 frame=frame+1
 if frame==90 or frame==96 then input(":SYSTEM","Coin 1",frame==90) end
 if scenario=="natural" then
  if frame==150 or frame==156 then input(":INPUTS","1 Player Start",frame==150) end
  if frame>220 then
   input(":INPUTS","P1 Right",frame%600<450)
   input(":INPUTS","P1 Button 1",frame%12<6)
   input(":INPUTS","P1 Button 2",frame%105<5)
  end
 end
 if frame==160 or frame==350 or frame==1000 then
  local f=assert(io.open(root..string.format("/screen_%04d.rgb",frame),"wb"))
  f:write(screen:pixels());f:close()
 end
 if frame%600==0 then note(parked and "parked_progress" or "progress");chips:flush() end
 if frame>=limit then
  note("end");commands:close();chips:close();status:close();machine:exit()
 end
end,"frame")
