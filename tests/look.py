ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time;sys.path.insert(0,ROOT+"/tools")
from play import *
D="local s=game:GetService('StudioDeviceSimulatorService') "
if "Mode: Play" in call("get_studio_state"): sys.exit("USER IS PLAYING")
import subprocess; subprocess.run(["python3",ROOT+"/tools/push.py"])
try:
  for d in ("default","iphone_7"):
    lu(D+f"s:SetDeviceAsync('{d}') pcall(function() s:SetOrientationAsync(Enum.ScreenOrientation.LandscapeLeft) end)","Edit"); time.sleep(1)
    call("start_stop_play",{"is_start":True}); time.sleep(6)
    # show the three-card choice and a message together
    print(lu("local H=require(game.Players.LocalPlayer.PlayerScripts.Client.Hud) H.cards('boon',9,function() end) H.banner('YOUR TITAN HAS ARRIVED!',Color3.new(1,.8,.2),6) return 'ok'","Client")); time.sleep(.7); print(d,shot(d+"_cards"))
    if d=="default":
      for (x,z) in ((-38,-13),(-108,-57),(-92,12)):
        call("character_navigation",{"datamodel_type":"Client","x":x,"y":3,"z":z}); 
        r=lu("""local r=game.Players.LocalPlayer.Character.HumanoidRootPart local o={} local h=game.Players.LocalPlayer.Character.Humanoid for _,d in {Vector3.new(0,0,-1),Vector3.new(-1,0,0),Vector3.new(0,0,1)} do local e=os.clock()+.9 while os.clock()<e do h:Move(d) task.wait() end table.insert(o,('%.1f,%.1f height %.2f'):format(r.Position.X,r.Position.Z,r.Position.Y)) end return table.concat(o,' | ')""","Client"); print((x,z),r)
      print(shot("rock"))
    print("console:",call("get_console_output")[-800:]); call("start_stop_play",{"is_start":False}); time.sleep(1.5)
finally: print(lu(D+"s:SetDeviceAsync('default') return s:GetDeviceAsync()","Edit"))
