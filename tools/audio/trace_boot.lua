-- Read-only timing of the original 68000's source writes and the HuC6280's
-- actual reads.  Unlike the source-write queue, the real latch has one byte.
local root=assert(os.getenv("CN_AUDIO_OUTPUT"))
local machine=manager.machine
local main=machine.devices[":maincpu"]
local audio=machine.devices[":audiocpu"]
local ms=main.spaces["program"]
local as=audio.spaces["program"]
local frame=0
local out=assert(io.open(root.."/boot_timing.tsv","w"))
out:write("event\tframe\ttime\taddress\tvalue\tmain_pc\taudio_pc\tfield28\n")
local function row(event,address,value)
 out:write(string.format("%s\t%d\t%.12f\t%06X\t%04X\t%06X\t%06X\t%02X\n",
  event,frame,machine.time:as_double(),address,value,main.state["PC"].value,
  audio.state["PC"].value,as:read_u8(0x1f0028)))
 out:flush()
end
local taps={}
taps[#taps+1]=ms:install_write_tap(0x1bc000,0x1bffff,"cn_main_sound_write",function(address,value)
 if (address&0xff)==0xa8 then row("main_write",address,value) end
end)
taps[#taps+1]=as:install_read_tap(0x140000,0x140000,"cn_latch_read",function(address,value)
 row("audio_read",address,value)
end)
taps[#taps+1]=as:install_write_tap(0x1f0027,0x1f002b,"cn_control_field",function(address,value)
 row("audio_field_write",address,value)
end)
emu.register_frame_done(function()
 assert(#taps==3);frame=frame+1
 if frame<=3 then row("frame_end",0,0) end
 if frame>=tonumber(os.getenv("CN_AUDIO_FRAMES") or "30") then
  row("end",0,0);out:close();machine:exit()
 end
end,"frame")
