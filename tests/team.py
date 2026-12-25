ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time,subprocess
R=ROOT+"/"
sys.path.insert(0,R+"tools")
from play import *
hook=lambda c="state",v=0: lu(f"return game.ServerScriptService.Server.Main.TestHook:Invoke('{c}',{v})").strip()
if "Mode: Play" in call("get_studio_state"): sys.exit("USER IS PLAYING")
subprocess.run(["python3",R+"tools/push.py"])
call("start_stop_play",{"is_start":True}); time.sleep(4)
L="local n=0 for _,p in workspace.Fx:GetChildren() do if p.Name=='TeamLink' and p.Position.Y>0 then n+=1 end end return 'line parts showing '..n"
print("alone:",hook(),lu(L,"Client")); hook("pair",2); time.sleep(.5); print("paired:",hook(),lu(L,"Client")); lu("task.spawn(function() for _=1,40 do game.ServerScriptService.Server.Main.TestHook:Invoke(\"pair\",1) task.wait(.05) end end) return \"\""); time.sleep(.3); print(shot("team"))
time.sleep(5.5); print("later:",hook(),lu(L,"Client")); hook("pair",2); time.sleep(.3); hook("down"); time.sleep(.3); print("down:",hook(),lu(L,"Client"))
print("console:",call("get_console_output")[-600:]); call("start_stop_play",{"is_start":False}); time.sleep(1); print(call("save_place",{})[:30])
