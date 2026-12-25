import sys,os,time;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from bridge import call
import subprocess
if "Play" in call("get_studio_state").split("\n")[0:2].__str__(): print(call("start_stop_play",{"is_start":False}))
subprocess.run([sys.executable,os.path.join(os.path.dirname(os.path.abspath(__file__)),"push.py")])
if "arena" in sys.argv: print(call("execute_luau",{"datamodel_type":"Edit","code":"local a=game.ServerScriptService.Server.Arena:Clone() a.Parent=workspace local ok,m=pcall(function() return require(a).build() end) a:Destroy() return ok and #m:GetDescendants() or tostring(m)"}))
