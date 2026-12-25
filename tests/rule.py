ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys
R=ROOT+"/"
sys.path.insert(0,R+"tools")
from bridge import call
print(call("execute_luau",{"datamodel_type":"Edit","code":"""local SS=game.ServerScriptService.Server local box=Instance.new('Folder') SS.Sim:Clone().Parent=box game.ReplicatedStorage.Shared.Config:Clone().Parent=box
local C=require(box.Config) local Sim=require(box.Sim) local o={}
local function try(name,mates,gap,team) local s=Sim.new(1) local h={} for i=1,3 do h[i]=s:addHero(team,'a',i) end local f=s:addHero(3-team,'f',1)
 for i=1,3 do h[i].x=i<=mates+1 and (i-1)*gap or 90 h[i].z=0 h[i].fightAt=0 end s:teamUp()
 local u=f.army[1] u.hp=1000 s:damage(h[1].army[1],u,100,'hit') local a=1000-u.hp f.hp=1000 s:damage(h[1],f,100,'hit') local b=1000-f.hp
 local c=s.cores[3-team] c.budget=999 local before=c.hp s:damageCore(c,100,h[1]) table.insert(o,('%s: soldier hit %.0f, hero hit %.0f, base hit %.0f'):format(name,a,b,before-c.hp)) end
try('alone',0,10,1) try('one mate',1,10,1) try('two mates',2,10,1) try('mate too far',1,40,1) try('blue one mate',1,10,2)
return table.concat(o,'\\n')"""}))
