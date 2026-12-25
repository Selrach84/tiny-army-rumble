ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time,subprocess;sys.path.insert(0,ROOT+"/tools")
from play import *
hook=lambda c="state",v=0: lu(f"return game.ServerScriptService.Server.Main.TestHook:Invoke('{c}',{v})")
if "Mode: Play" in call("get_studio_state"): sys.exit("USER IS PLAYING")
subprocess.run(["python3",ROOT+"/tools/push.py"])
call("start_stop_play",{"is_start":True}); time.sleep(5.5)
lu("game.ReplicatedStorage.Net.Ask:FireServer('test')","Client"); hook("xp",100); time.sleep(.5); lu("game.ReplicatedStorage.Net.Ask:FireServer('merge')","Client"); time.sleep(3); print(shot("fade"))
