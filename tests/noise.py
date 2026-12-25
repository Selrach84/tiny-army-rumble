ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time,subprocess
R=ROOT+"/"
sys.path.insert(0,R+"tools")
from play import *
hook=lambda c="state",v=0: lu(f"return game.ServerScriptService.Server.Main.TestHook:Invoke('{c}',{v})").strip()
if "Mode: Play" in call("get_studio_state"): sys.exit("USER IS PLAYING")
subprocess.run(["python3",R+"tools/push.py"])
call("start_stop_play",{"is_start":True}); time.sleep(4.5)
call("user_keyboard_input",{"datamodel_type":"Client","actions":[{"action":"keyDown","key_code":"D"},{"action":"wait","wait_time_ms":4500},{"action":"keyUp","key_code":"D"}]}); hook("time",95)
print(lu("""local n,names,peak,sum,fr=0,{},0,0,0 local cs={} for _,s in game.SoundService:GetDescendants() do if s:IsA('Sound') then table.insert(cs,s) local last=-1 end end
local lastp={} local t=os.clock() while os.clock()-t<16 do local on=0 for _,s in cs do if s.IsPlaying then on+=1 end local p=s.IsPlaying and s.TimePosition or -1 if p>=0 and (lastp[s]==nil or lastp[s]<0 or p<lastp[s]) then n+=1 names[s.Name]=(names[s.Name] or 0)+1 end lastp[s]=p end peak=math.max(peak,on) sum+=on fr+=1 task.wait() end
local o={} for k,v in names do table.insert(o,k..' '..v) end table.sort(o) return ('sounds per second %.1f | most at once %d | average at once %.1f | %s'):format(n/16,peak,sum/fr,table.concat(o,', '))""","Client"))
print(shot("snd")); [ (call('user_mouse_input',{'datamodel_type':'Client','actions':[{'action':'mouseButtonClick','instance_path':'LocalPlayer.PlayerGui.Hud.SoundButton','mouse_button':'left'}]}), time.sleep(.3), print(lu("return game.Players.LocalPlayer.PlayerGui.Hud.SoundButton.Text..' volume '..tostring(game.SoundService.Game.Volume)","Client"))) for _ in range(2) ]
print("console:",call("get_console_output")[-600:]); call("start_stop_play",{"is_start":False}); time.sleep(1); print(call("save_place",{})[:30])
