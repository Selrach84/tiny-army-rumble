ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time;sys.path.insert(0,ROOT+"/tools")
from play import *
D="local s=game:GetService('StudioDeviceSimulatorService') "
hook=lambda c="state",v=0: lu(f"return game.ServerScriptService.Server.Main.TestHook:Invoke('{c}',{v})")
call("start_stop_play",{"is_start":False}); time.sleep(1.5)
print(lu("game.StarterGui.ScreenOrientation=Enum.ScreenOrientation.LandscapeSensor return 'landscape'","Edit"))
orig=lu(D+"return s:GetDeviceAsync()","Edit"); print("orig",orig)
ids=[x for x in lu(D+"local o={} for _,i in s:GetDeviceListAsync() do table.insert(o,i) end return table.concat(o,',')","Edit").strip().split(",")]
ip=[i for i in ids if "iphone_1" in i][-1]; pad=[i for i in ids if "ipad" in i.lower()][-1]; print(ip,pad)
CHK="""local g=game.Players.LocalPlayer.PlayerGui; local v=workspace.CurrentCamera.ViewportSize; local o={('view %dx%d input %s'):format(v.X,v.Y,tostring(game.UserInputService.PreferredInput))}
for _,b in g.Hud:GetDescendants() do if b:IsA('TextButton') and b.Visible and b.AbsoluteSize.X>1 then local l=b:FindFirstChildOfClass('TextLabel') table.insert(o,('%s %d,%d %dx%d'):format(l and l.Text or b.Text,b.AbsolutePosition.X,b.AbsolutePosition.Y,b.AbsoluteSize.X,b.AbsoluteSize.Y)) end end
local t=g:FindFirstChild('TouchGui') if t then for _,b in t:GetDescendants() do if b.Name=='JumpButton' or b.Name=='DynamicThumbstickFrame' then table.insert(o,b.Name..' vis '..tostring(b.Visible)..(' %d,%d %dx%d'):format(b.AbsolutePosition.X,b.AbsolutePosition.Y,b.AbsoluteSize.X,b.AbsoluteSize.Y)) end end end return table.concat(o,'\\n')"""
try:
    for k,d in enumerate(("iphone_7",ip,pad)):
        print("==",d,lu(D+f"s:SetDeviceAsync('{d}') pcall(function() s:SetOrientationAsync(Enum.ScreenOrientation.LandscapeLeft) end) return 'set'","Edit")); time.sleep(1)
        call("start_stop_play",{"is_start":True}); time.sleep(6)
        print(lu(CHK,"Client")); print(shot(d))
        if k==0:
            lu("game.ReplicatedStorage.Net.Ask:FireServer('test')","Client"); hook("hurt"); time.sleep(14); print("cards",shot("cards"))
            print(hook("core",2)); time.sleep(1.5); print("win",shot("win"))
        print("console",call("get_console_output")[-900:]); call("start_stop_play",{"is_start":False}); time.sleep(1.5)
finally:
    print("restore",lu(D+(f"s:SetDeviceAsync('{orig.strip()}')" if orig.strip() in ids else "s:StopSimulationAsync()")+" return tostring(s:GetDeviceAsync())","Edit"))
