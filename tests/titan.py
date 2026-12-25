ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time;sys.path.insert(0,ROOT+"/tools")
from play import *
def key(k,ms=0): return call("user_keyboard_input",{"datamodel_type":"Client","actions":[{"action":"keyPress","key_code":k} if not ms else {"action":"keyDown","key_code":k}]+([{"action":"wait","wait_time_ms":ms},{"action":"keyUp","key_code":k}] if ms else [])})
print(key("D",2500)[:200]); print(shot("walk"))
print(lu("game.ReplicatedStorage.Net.Ask:FireServer('test') return 'asked'","Client")); time.sleep(.8)
print(key("Space")[:200]); time.sleep(.45); print(shot("merge")); time.sleep(1.2); print(shot("titan"))
print(shot('later')) if time.sleep(3) is None else 0; print(call("get_console_output")[-1500:])
