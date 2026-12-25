print("HELLO", version(), game.Name, game.PlaceId)
local RS=game:GetService("RunService")
print("edit",RS:IsEdit(),"studio",RS:IsStudio(),"server",RS:IsServer())
local f=Instance.new("ModuleScript") f.Source="return 41+1" f.Parent=game:GetService("ReplicatedStorage") print("module",require(f))
