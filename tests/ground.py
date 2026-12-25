ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys,time;sys.path.insert(0,ROOT+"/tools")
from play import *
print(lu("""local C=require(game.ReplicatedStorage.Shared.Config) local out={} local n,bad=0,{}
local solid={} for _,k in C.Map.Rocks do table.insert(solid,k) end for _,s in {-1,1} do table.insert(solid,{s*C.Map.CoreX,0,5.5}) for _,z in {-1,1} do table.insert(solid,{s*C.Map.BarracksX,z*C.Map.BarracksZ,8.8}) end end
local ok={Tuft=1,Flower=1,Stem=1,Wall=1,Flag=1,Pole=1,PoleTop=1,Log=1,Lamp=1,Leaves=1,Moss=1}
for x=-109,109,1 do for z=-59,59,1 do n+=1 local near=1e9 for _,k in solid do near=math.min(near,math.sqrt((x-k[1])^2+(z-k[2])^2)-k[3]) end
 if near>.6 then for _,p in workspace:GetPartBoundsInBox(CFrame.new(x,2.2,z),Vector3.new(.6,3.6,.6)) do if not ok[p.Name] and p.Transparency<1 and not p:FindFirstAncestorOfClass('Tool') then table.insert(bad,p.Name..(' %d,%d'):format(x,z)) end end
 local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} local h=workspace:Raycast(Vector3.new(x,60,z),Vector3.new(0,-60,0),rp) if h and h.Position.Y>.15 then table.insert(bad,('EARTH %d,%d y%.1f'):format(x,z,h.Position.Y)) end end end end
return n..' spots checked, scenery in walkable places: '..#bad..' '..table.concat(bad,' ; ',1,math.min(#bad,25))""","Edit"))
