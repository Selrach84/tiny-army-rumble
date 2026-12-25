ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time,subprocess
R=ROOT+"/"
sys.path.insert(0,R+"tools")
from play import *
hook=lambda c="state",v=0: lu(f"return game.ServerScriptService.Server.Main.TestHook:Invoke('{c}',{v})").strip()
if "Mode: Play" in call("get_studio_state"): sys.exit("USER IS PLAYING")
subprocess.run(["python3",R+"tools/push.py"])
call("start_stop_play",{"is_start":True}); time.sleep(4.5)
L="local a,t=nil,os.clock() local P=game.Players.LocalPlayer.PlayerGui.Hud local function f() for _,x in P:GetDescendants() do if x:IsA('TextLabel') and x.Text:find('^Back in %d') and x.Parent.Name=='Knocked' then return x.Parent.Visible end end end while os.clock()-t<9 do if f() then a=a or os.clock() elseif a then return ('screen shown for %.1f s, colour now %.1f'):format(os.clock()-a,game.Lighting.KnockedGrey.Saturation) end task.wait() end return 'never '..tostring(a)"
P="local s for _,p in workspace:GetChildren() do if p.Name=='Spirit' and p.Shape==Enum.PartType.Ball and p.Size.X>3 then s=p.Position end end return ('spirit %.0f,%.0f  body anchored %s'):format(s.X,s.Z,tostring(game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored))"
key=lambda k,ms: call("user_keyboard_input",{"datamodel_type":"Client","actions":[{"action":"keyDown","key_code":k},{"action":"wait","wait_time_ms":ms},{"action":"keyUp","key_code":k}]})
t0=time.time(); hook("down")
while "alive false" in hook() and time.time()-t0<8: time.sleep(.05)
print("level 1 back after about %.1f s"%(time.time()-t0)); hook("xp",800); time.sleep(.3); print(hook()[:60]); t0=time.time(); hook("down"); time.sleep(.2); print(lu(P,"Client")); print(shot("waiting"))
print(lu("task.spawn(function() local h=game.Players.LocalPlayer.Character.Humanoid local m=0 local k=false local t=os.clock() while os.clock()-t<2.5 do m=math.max(m,h.MoveDirection.Magnitude) k=k or game.UserInputService:IsKeyDown(Enum.KeyCode.D) task.wait() end workspace:SetAttribute('Seen',tostring(m)..' '..tostring(k)) end) return ''","Client")); key("D",1500); print(lu(P,"Client"),hook()[:40]); print(shot('roam')); sx=float(lu(P,'Client').split()[1].split(',')[0]); print(call('screen_capture',{'datamodel_type':'Client','capture_id':'ghost','camera_position':[sx,11,13],'look_at_position':[sx,3.6,0]})); call("user_keyboard_input",{"datamodel_type":"Client","actions":[{"action":"keyPress","key_code":"Q"},{"action":"keyPress","key_code":"Space"}]})
print('move dir / key seen',lu("task.wait(1) return tostring(workspace:GetAttribute('Seen'))",'Client'))
while "alive false" in hook() and time.time()-t0<14: time.sleep(.05)
print("back after about %.1f s"%(time.time()-t0),hook()[:75]); time.sleep(.3); print(lu(P,"Client")); key("D",700); print(hook()[:30])
print("console:",call("get_console_output")[-800:]); call("start_stop_play",{"is_start":False}); time.sleep(1.2); print(call("save_place",{})[:45])
