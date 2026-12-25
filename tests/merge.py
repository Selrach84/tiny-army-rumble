# Not reliable: key presses arrive late through the bridge. Kept for reference; use press.py.
ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
# press Space for real, many times, and compare what the screen offers with what the server does
import sys,time;sys.path.insert(0,ROOT+"/tools")
from play import *
if "Mode: Play" in call("get_studio_state"): sys.exit("USER IS PLAYING")
call("start_stop_play",{"is_start":True}); time.sleep(5)
W="""local n=0 local L={} _G=_G local ev=game.ReplicatedStorage.Net.Events local me=game.Players.LocalPlayer local h=game.Players.LocalPlayer.PlayerGui.Hud
local btn for _,b in h:GetDescendants() do if b:IsA('TextButton') then local t=b:FindFirstChildOfClass('TextLabel') if t and (t.Text=='MERGE' or t.Text=='TITAN!') then btn=b end end end
local cnt=0 local owner={} local mine ev.OnClientEvent:Connect(function(k,l) if k=='batch' then for _,e in l do if e.e=='merge' then table.insert(L,e.owner..':'..e.rank..(e.auto and 'a' or '')) end end end end)
local out={} local t0=os.clock() while os.clock()-t0<SECS do local lit=btn.BackgroundColor3.R>.9 local a=h:GetDescendants() local army='' for _,t in a do if t:IsA('TextLabel') and t.Text:find('^Army') then army=t.Text end end table.insert(out,(lit and 'LIT ' or 'off ')..army..' ['..table.concat(L,',')..']') table.clear(L) task.wait(.5) end return table.concat(out,'\\n')"""
import threading
res=[]
th=threading.Thread(target=lambda:res.append(lu(W.replace("SECS","24"),"Client"))); th.start()
for i in range(8):
    time.sleep(2.2); call("user_keyboard_input",{"datamodel_type":"Client","actions":[{"action":"keyPress","key_code":"Space"}]})
th.join(); print(res[0]); print(lu("return game.ServerScriptService.Server.Main.TestHook:Invoke('state',0)")); print("console",call("get_console_output")[-500:]); call("start_stop_play",{"is_start":False})
