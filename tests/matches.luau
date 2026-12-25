local SS=game:GetService("ServerScriptService").Server; local box=Instance.new("Folder")
for _,n in {"Sim","Bots"} do SS[n]:Clone().Parent=box end; game.ReplicatedStorage.Shared.Config:Clone().Parent=box
local C=require(box.Config); local Sim,Bots=require(box.Sim),require(box.Bots)
local skill=SKILL; local N=COUNT; local out,wins,len,ft,tit,core={}, {0,0,[0]=0},0,{},0,0; local maxBodies,merges,auto,hd,deaths=0,0,0,0,0; local lv={}; local c0=os.clock(); local worst=0
for m=1,N do local s=Sim.new(m*77); for team=1,2 do for k=1,3 do local h=s:addHero(team,"Bot "..k,k); h.skill=skill end end
 while not s.over do s.tf=not s.tf; for i=1,6 do Bots.step(s,s.heroes[s.tf and i or 7-i],.1) end; local a=os.clock(); s:step(.1); worst=math.max(worst,os.clock()-a); s:flush(); maxBodies=math.max(maxBodies,#s.list)
  for _,e in s.list do if e.x~=e.x or math.abs(e.x)>C.Match.HalfX+1 or math.abs(e.z)>C.Match.HalfZ+1 then error(("bad position %s %s rank %s alive %s x %.1f z %.1f t %.1f"):format(tostring(e.hero),tostring(e.kind),tostring(e.rank),tostring(e.alive),e.x,e.z,s.t)) end end
  for _,h in s.heroes do if #h.army>s:cap(h) then error("army over limit") end; local n=0 for _,u in h.army do if u.rank==4 then n+=1 end end if n>1 then error("two titans") end end
  if os.clock()-c0>40 then break end end
 wins[s.winner or 0]+=1; table.insert(out,math.floor(s.t)..':'..math.floor(s.cores[1].hp)..'/'..math.floor(s.cores[2].hp)); len+=s.t; if s.why=="core" then core+=1 end; if s.stats.firstTitan then table.insert(ft,math.floor(s.stats.firstTitan)) end; tit+=s.stats.titans; merges+=s.stats.merges; auto+=s.stats.autoMerges; hd+=s.stats.heroDeaths; deaths+=s.stats.deaths
 for _,h in s.heroes do table.insert(lv,h.level) end; task.wait() end
local L=0 for _,x in lv do L+=x end
return ("%s x%d | wins Y%d B%d draw%d | avg %.0fs | by core %d | matches with titan %d (first at %s) titans/match %.1f | merges %.1f auto %.0f%% | troop deaths %.0f hero deaths %.1f | end level %.1f | max bodies %d | worst step %.1f ms | took %.1fs | %s"):format(skill,N,wins[1],wins[2],wins[0],len/N,core,#ft,table.concat(ft,","),tit/N,merges/N,auto/merges*100,deaths/N,hd/N,L/#lv,maxBodies,worst*1000,os.clock()-c0,table.concat(out,' '))
