ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time;sys.path.insert(0,ROOT+"/tools")
from play import *
hook=lambda c="state",v=0: lu(f"return game.ServerScriptService.Server.Main.TestHook:Invoke('{c}',{v})")
if "Mode: Play" in call("get_studio_state"): sys.exit("USER IS PLAYING")
call("start_stop_play",{"is_start":True}); time.sleep(5); hook("time",111); t=time.time(); bad=0; n=0
while time.time()-t<20:
    s=hook("count").strip(); c=lu("local m=game.Players.LocalPlayer return m:GetAttribute('ArmySeen')..' '..m:GetAttribute('Offer')","Client").strip(); s2=hook("count").strip()
    if s==s2: n+=1; bad+= c!=s; last=(s,c)
    call("user_keyboard_input",{"datamodel_type":"Client","actions":[{"action":"keyPress","key_code":"Space"}]}) if n%6==3 else None
    time.sleep(.25)
print("checks",n,"screen disagrees with game",bad,"last game/screen",last); print("console",call("get_console_output")[-500:]); call("start_stop_play",{"is_start":False})
