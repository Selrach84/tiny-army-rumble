ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time,subprocess;sys.path.insert(0,ROOT+"/tools")
from play import *
hook=lambda c="state",v=0: lu(f"return game.ServerScriptService.Server.Main.TestHook:Invoke('{c}',{v})").strip()
if "Mode: Play" in call("get_studio_state"): sys.exit("USER IS PLAYING")
subprocess.run(["python3",ROOT+"/tools/push.py"])
# how often a soldier appears and is merged away in the same instant
src=open(ROOT+"/tests/matches.luau").read().replace("SKILL",'"Normal"').replace("COUNT","30").replace("s:flush();","do local sp={} for _,e in s:flush() do if e.e=='spawn' then sp[e.id]=true elseif e.e=='merge' then for _,i in e.from do if sp[i] then _G.gh=(_G.gh or 0)+1 end end end end end;").replace('return ("%s','return "same-instant ghosts in 30 matches: "..tostring(_G.gh or 0)..(" | %s')
print(call("execute_luau",{"datamodel_type":"Edit","code":src})[:190])
call("start_stop_play",{"is_start":True}); time.sleep(5)
pos=lu("local g=game.GuiService:GetGuiInset() for _,b in game.Players.LocalPlayer.PlayerGui.Hud:GetDescendants() do if b:IsA('TextButton') then local t=b:FindFirstChildOfClass('TextLabel') if t and t.Text=='MERGE' then local c=b.AbsolutePosition+b.AbsoluteSize/2+g return math.floor(c.X)..' '..math.floor(c.Y) end end end","Client").split()
print("button at",pos)
import re
def tryit(name,fn):
    lu("game.ReplicatedStorage.Net.Ask:FireServer('test')","Client"); time.sleep(.5); a=hook("count"); fn(); time.sleep(.35); b=hook("count"); print(name,"army/offer before",a,"after",b,"MERGED" if int(b.split()[0])<int(a.split()[0]) else "NOTHING")
space=lambda: call("user_keyboard_input",{"datamodel_type":"Client","actions":[{"action":"keyPress","key_code":"Space"}]})
def click():
    r=call("user_mouse_input",{"datamodel_type":"Client","actions":[{"action":"moveTo","x":int(pos[0]),"y":int(pos[1])},{"action":"mouseButtonClick","x":int(pos[0]),"y":int(pos[1]),"mouse_button":"left"}]})
    if "uccess" not in r: print("mouse:",r[:300])
for i in range(2): tryit("space",space); tryit("click",click)
lu("game.ReplicatedStorage.Net.Ask:FireServer('test')","Client"); time.sleep(.4)
print("holding W + space"); call("user_keyboard_input",{"datamodel_type":"Client","actions":[{"action":"keyDown","key_code":"D"},{"action":"wait","wait_time_ms":400},{"action":"keyPress","key_code":"Space"},{"action":"wait","wait_time_ms":300},{"action":"keyUp","key_code":"D"}]}); print(hook("count"))
print("console",call("get_console_output")[-900:]); call("start_stop_play",{"is_start":False})
