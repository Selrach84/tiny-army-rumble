ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys;sys.path.insert(0,ROOT+"/tools")
from play import *
print(call("get_studio_state")[:300])
print(lu("""local n=0 for _,p in workspace.Army:GetChildren() do if p:IsA('BasePart') and p.Position.Y>-100 then n+=1 end end
local t=0 local c=0 local cn=game:GetService('RunService').RenderStepped:Connect(function(d) t+=d c+=1 end) task.wait(2) cn:Disconnect()
local g=game.Players.LocalPlayer.PlayerGui.Hud; local s={} for _,o in g:GetDescendants() do if o:IsA('TextLabel') and o.Text~='' then table.insert(s,o.Text) end end
local r=game.Players.LocalPlayer.Character.HumanoidRootPart.Position
return ('visible parts %d fps %.0f pos %s texts %s'):format(n,c/t,tostring(r),table.concat(s,' | '))""","Client"))
print(call("get_console_output")[-1500:])
