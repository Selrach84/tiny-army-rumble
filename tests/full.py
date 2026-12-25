ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time;sys.path.insert(0,ROOT+"/tools")
from play import *
def keys(*a): return call("user_keyboard_input",{"datamodel_type":"Client","actions":list(a)})[:120]
def hold(k,ms): return keys({"action":"keyDown","key_code":k},{"action":"wait","wait_time_ms":ms},{"action":"keyUp","key_code":k})
press=lambda k: keys({"action":"keyPress","key_code":k})
def hook(c="state",v=0): return lu(f"return game.ServerScriptService.Server.Main.TestHook:Invoke('{c}',{v})")
st=hook
print(call("start_stop_play",{"is_start":True})[:60]); time.sleep(7)
print("start",st()); print("walk",hold("D",2000),st()); print(shot("a"))
print("slam",press("Q"),st()); print("mode",press("F"),st()); press("F")
lu("game.ReplicatedStorage.Net.Ask:FireServer('test')","Client"); time.sleep(.6); print("merge",press("Space")); time.sleep(1.5); print(shot("b"))
# rude requests
print(lu("""local a=game.ReplicatedStorage.Net.Ask; for _,x in {{},{'use'},{'use','Z',1,1},{'use','Q',0/0,1},{'use','Q',math.huge,1},{'use',{},1,1},{'choose',5},{'choose','Titan'},{'merge',{}},{'mode',{}},{12},{'owner'}} do a:FireServer(table.unpack(x)) end
local r=game.Players.LocalPlayer.Character.HumanoidRootPart r.CFrame+=Vector3.new(90,0,0) task.wait(.6) return 'after teleport try '..tostring(r.Position)""","Client")); print("rude",st())
print("hurt",hook("hurt")); time.sleep(3); print("knocked",st()); time.sleep(4); print("later",st()); print(hook("time",291)); time.sleep(4); print(shot("frenzy")); time.sleep(8); print(st()); print(shot("end")); time.sleep(10); print("next",st()); print(shot("next"))
print("CONSOLE",call("get_console_output")[-2500:])
