ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time,subprocess;sys.path.insert(0,ROOT+"/tools")
from play import *
hook=lambda c="state",v=0: lu(f"return game.ServerScriptService.Server.Main.TestHook:Invoke('{c}',{v})")
if "Mode: Play" in call("get_studio_state"): sys.exit("USER IS PLAYING")
subprocess.run(["python3",ROOT+"/tools/push.py"])
call("start_stop_play",{"is_start":True}); time.sleep(5.5)
call("user_keyboard_input",{"datamodel_type":"Client","actions":[{"action":"keyDown","key_code":"D"},{"action":"wait","wait_time_ms":2600},{"action":"keyUp","key_code":"D"}]})
for d in (.12,):
    hook("ready"); time.sleep(.15)
    lu(f"game.ReplicatedStorage.Net.Ask:FireServer('use','Q',1,0) local done=false local c c=game.ReplicatedStorage.Net.Events.OnClientEvent:Connect(function(k,l) if k=='batch' then for _,e in l do if e.e=='cast' and e.slot=='Q' then done=true end end end end) local t=os.clock() while not done and os.clock()-t<1 do task.wait() end c:Disconnect() task.wait({d})","Client")
    print(d,shot("slam")); time.sleep(.9)
hook("xp",430); hook("ready"); time.sleep(.6); lu("game.ReplicatedStorage.Net.Ask:FireServer('use','R',1,0) task.wait(.7)","Client"); print("charge",shot("charge")); time.sleep(1.5)
print(hook()); print("console:",call("get_console_output")[-1200:]); call("start_stop_play",{"is_start":False})
