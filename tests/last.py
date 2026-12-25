ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time;sys.path.insert(0,ROOT+"/tools")
from play import *
D="local s=game:GetService('StudioDeviceSimulatorService') "
hook=lambda c="state",v=0: lu(f"return game.ServerScriptService.Server.Main.TestHook:Invoke('{c}',{v})")
try:
    lu(D+"s:SetDeviceAsync('iphone_7') pcall(function() s:SetOrientationAsync(Enum.ScreenOrientation.LandscapeLeft) end)","Edit"); time.sleep(1)
    call("start_stop_play",{"is_start":True}); time.sleep(6)
    print("down",hook("down")); time.sleep(1); print(shot("down"),hook()); time.sleep(6); print("back",hook())
    P="local r=game.Players.LocalPlayer.Character.HumanoidRootPart return tostring(r.Anchored)..' '..tostring(r.Position)"
    print(lu(P,"Client")); call("user_keyboard_input",{"datamodel_type":"Client","actions":[{"action":"keyDown","key_code":"D"},{"action":"wait","wait_time_ms":1200},{"action":"keyUp","key_code":"D"}]}); print("moves again",lu(P,"Client"))
    print(lu("local t,c,w=0,0,0 local n=game:GetService('RunService').RenderStepped:Connect(function(d) t+=d c+=1 w=math.max(w,d) end) task.wait(10) n:Disconnect() return ('fps %.0f worst frame %.0f ms'):format(c/t,w*1000)","Client"))
    print("console:",call("get_console_output")[-1500:])
finally:
    call("start_stop_play",{"is_start":False}); time.sleep(1.5); print(lu(D+"s:SetDeviceAsync('default') return s:GetDeviceAsync()","Edit"))
print("SAVE",call("save_place",{})[:500]); print(call("get_studio_state")[:200])
