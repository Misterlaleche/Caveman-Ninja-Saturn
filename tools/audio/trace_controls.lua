-- DIAGNOSTIC ONLY; never an asset source. Replace the natural coin command by
-- 9D and the natural start cue04 by01, then observe the original driver RAM.
-- This proves whether ALL OFF resets the field affected by9D.
local root=assert(os.getenv("CN_AUDIO_OUTPUT"))
local machine=manager.machine
local space=machine.devices[":audiocpu"].spaces["program"]
local frame,last28=0,-1
local out=assert(io.open(root.."/control_probe.tsv","w"))
out:write("event\tframe\ttime\toriginal\tdelivered\tfield28\n")
local function row(kind,original,delivered,value)
 out:write(string.format("%s\t%d\t%.12f\t%02X\t%02X\t%02X\n",kind,frame,
  machine.time:as_double(),original,delivered,value));out:flush()
end
local taps={}
taps[#taps+1]=space:install_read_tap(0x140000,0x140000,"cn_control_probe_read",function(_,value)
 local delivered=value
 if value==0x1e and frame==90 then delivered=0x9d end
 if value==4 and frame>=150 and frame<=152 then delivered=1 end
 row("latch",value,delivered,space:read_u8(0x1f0028))
 if delivered~=value then return delivered end
end)
taps[#taps+1]=space:install_write_tap(0x1f0028,0x1f0028,"cn_control_probe_field",function(_,value)
 if value~=last28 then row("field28_write",0,0,value);last28=value end
end)
local function input(port,key,value) machine.ioport.ports[port].fields[key]:set_value(value and 1 or 0) end
emu.register_frame_done(function()
 assert(#taps==2);frame=frame+1
 if frame==90 or frame==96 then input(":SYSTEM","Coin 1",frame==90) end
 if frame==150 or frame==156 then input(":INPUTS","1 Player Start",frame==150) end
 if frame==152 or frame==238 then row("after_all_off",0,0,space:read_u8(0x1f0028)) end
 if frame>=tonumber(os.getenv("CN_AUDIO_FRAMES") or "300") then
  row("end",0,0,space:read_u8(0x1f0028));out:close();machine:exit()
 end
end,"frame")
