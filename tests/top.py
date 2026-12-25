ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time,subprocess
R=ROOT+"/"
sys.path.insert(0,R+"tools")
from play import *
D="local s=game:GetService('StudioDeviceSimulatorService') "
hook=lambda c="state",v=0: lu(f"return game.ServerScriptService.Server.Main.TestHook:Invoke('{c}',{v})").strip()
if "Mode: Play" in call("get_studio_state"): sys.exit("USER IS PLAYING")
subprocess.run(["python3",R+"tools/push.py"])
try:
  for d in ("iphone_7","default"):
    lu(D+f"s:SetDeviceAsync('{d}') pcall(function() s:SetOrientationAsync(Enum.ScreenOrientation.LandscapeLeft) end)","Edit"); time.sleep(.8)
    call("start_stop_play",{"is_start":True}); time.sleep(5); hook("xp",70); time.sleep(.6); print(lu("local g=game.Players.LocalPlayer.PlayerGui for _,b in g.HudTop:GetDescendants() do if b:IsA('TextButton') then local p=b.AbsolutePosition return ('cards y %d-%d of %d high; click '):format(p.Y-g.HudTop.AbsolutePosition.Y,p.Y-g.HudTop.AbsolutePosition.Y+b.AbsoluteSize.Y,workspace.CurrentCamera.ViewportSize.Y) end end",'Client'))
    print(d,shot(d),lu("local g=game.Players.LocalPlayer.PlayerGui local a=g.HudTop:FindFirstChildOfClass('Frame') local b=game.GuiService.TopbarInset return ('bar x %d-%d y %d-%d | free topbar x %d-%d'):format(a.AbsolutePosition.X,a.AbsolutePosition.X+a.AbsoluteSize.X,a.AbsolutePosition.Y-g.HudTop.AbsolutePosition.Y,a.AbsolutePosition.Y-g.HudTop.AbsolutePosition.Y+a.AbsoluteSize.Y,b.Min.X,b.Max.X)","Client"))
    if d=="default": print("WINDOW READY"); time.sleep(float(sys.argv[1]) if len(sys.argv)>1 else 0)
    call('user_mouse_input',{'datamodel_type':'Client','actions':[{'action':'mouseButtonClick','instance_path':'LocalPlayer.PlayerGui.HudTop.Cards.Box.Card2','mouse_button':'left'}]}); time.sleep(.5); print('cards left after clicking Archers:',lu("return tostring(game.Players.LocalPlayer.PlayerGui.HudTop.Cards.Visible)",'Client'))
    print("console:",call("get_console_output")[-600:]); call("start_stop_play",{"is_start":False}); time.sleep(1.2)
finally: print(lu(D+"s:SetDeviceAsync('default') return s:GetDeviceAsync()","Edit"))
print(call("save_place",{})[:40])
