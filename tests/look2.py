ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time,subprocess;sys.path.insert(0,ROOT+"/tools")
from play import *
D="local s=game:GetService('StudioDeviceSimulatorService') "
hook=lambda c="state",v=0: lu(f"return game.ServerScriptService.Server.Main.TestHook:Invoke('{c}',{v})")
def hold(k,ms): call("user_keyboard_input",{"datamodel_type":"Client","actions":[{"action":"keyDown","key_code":k},{"action":"wait","wait_time_ms":ms},{"action":"keyUp","key_code":k}]})
if "Mode: Play" in call("get_studio_state"): sys.exit("USER IS PLAYING")
subprocess.run(["python3",ROOT+"/tools/push.py"])
P="local r=game.Players.LocalPlayer.Character.HumanoidRootPart return ('%.1f,%.1f height %.2f'):format(r.Position.X,r.Position.Z,r.Position.Y)"
try:
  for d in ("iphone_7","default"):
    lu(D+f"s:SetDeviceAsync('{d}') pcall(function() s:SetOrientationAsync(Enum.ScreenOrientation.LandscapeLeft) end)","Edit"); time.sleep(1)
    call("start_stop_play",{"is_start":True}); time.sleep(6)
    lu("game.ReplicatedStorage.Net.Ask:FireServer('test')","Client"); hook("xp",100); time.sleep(.5); lu("game.ReplicatedStorage.Net.Ask:FireServer('merge')","Client"); time.sleep(1.1); print(d,shot(d))
    print(lu("""local g=game.Players.LocalPlayer.PlayerGui.Hud local v=workspace.CurrentCamera.ViewportSize local inset=game.GuiService:GetGuiInset().Y local hits={} for _,o in g:GetDescendants() do if o:IsA('GuiObject') and o.Visible and (o:IsA('TextLabel') and o.Text~='' and o.TextTransparency<1) then local a,s=o.AbsolutePosition,o.AbsoluteSize local vis=true local q=o.Parent while q:IsA('GuiObject') do if not q.Visible then vis=false end q=q.Parent end
      local cx,cy=v.X/2,v.Y/2 if vis and a.X<cx+v.Y*.07 and a.X+s.X>cx-v.Y*.07 and a.Y+inset<cy+v.Y*.06 and a.Y+inset+s.Y>cy-v.Y*.09 then table.insert(hits,o.Text) end end end return 'text over the player: '..(#hits==0 and 'none' or table.concat(hits,', '))""","Client"))
    if d=="default":
      hold("W",3500); print("north",lu(P,"Client")); hold("A",2500); print("west",lu(P,"Client")); hold("D",3000); print("east",lu(P,"Client")); hold("W",3000); print("north",lu(P,"Client")); hold("D",3000); print("east",lu(P,"Client")); print(shot("rock"))
    print("console:",call("get_console_output")[-800:]); call("start_stop_play",{"is_start":False}); time.sleep(1.5)
finally: print(lu(D+"s:SetDeviceAsync('default') return s:GetDeviceAsync()","Edit"))
