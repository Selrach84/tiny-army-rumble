#!/usr/bin/env python3
"""Copies src/ into the open Studio place."""
import os,sys;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from bridge import call,R
MAP=[("shared/Config","ModuleScript","ReplicatedStorage.Shared"),("server/Sim","ModuleScript","ServerScriptService.Server"),("server/Bots","ModuleScript","ServerScriptService.Server"),("server/Arena","ModuleScript","ServerScriptService.Server"),("server/Main","Script","ServerScriptService.Server"),("client/Fx","ModuleScript","StarterPlayer.StarterPlayerScripts.Client"),("client/Render","ModuleScript","StarterPlayer.StarterPlayerScripts.Client"),("client/Hud","ModuleScript","StarterPlayer.StarterPlayerScripts.Client"),("client/Main","LocalScript","StarterPlayer.StarterPlayerScripts.Client")]
code="local function dir(p) local o=game for i,n in p:split('.') do if i==1 then o=game:GetService(n) else local c=o:FindFirstChild(n) if not c then c=Instance.new('Folder') c.Name=n c.Parent=o end o=c end end return o end\nlocal function put(p,n,k,s) local d=dir(p) local x=d:FindFirstChild(n) if x and x.ClassName~=k then x:Destroy() x=nil end if not x then x=Instance.new(k) x.Name=n x.Parent=d end x.Source=s end\n"
n=0
for f,k,p in MAP:
    q=f"{R}/src/{f}.luau"
    if os.path.exists(q): code+=f"put('{p}','{os.path.basename(f)}','{k}',[=====[{chr(10)}{open(q).read()}]=====])\n";n+=1
print(call("execute_luau",{"code":code+f"return 'pushed {n}'","datamodel_type":"Edit"}))
