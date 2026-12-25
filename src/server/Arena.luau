--!nonstrict
-- Builds the arena: a sunny meadow island with wooden forts, natural rocks, trees and water.
local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))
local Arena = {}
local RGB, M, V, CF, A = Color3.fromRGB, Enum.Material, Vector3.new, CFrame.new, CFrame.Angles
local BALL, CYL = Enum.PartType.Ball, Enum.PartType.Cylinder
local UP = A(0, 0, math.rad(90))
local function part(parent, name, size, cf, color, mat, shape, solid)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf; p.Color = color; p.Material = mat or M.SmoothPlastic
	if shape then p.Shape = shape end; if solid == false then p.CanCollide = false; p.CanQuery = false; p.CanTouch = false end; p.Parent = parent; return p
end
local function wedge(parent, size, cf, color, mat) local p = Instance.new("WedgePart"); p.Name = "Roof"; p.Anchored = true; p.Size = size; p.CFrame = cf; p.Color = color; p.Material = mat; p.Parent = parent; return p end
local function flat(parent, name, r, x, y, z, color, mat) local p = part(parent, name, V(.2, r * 2, r * 2), CF(x, y, z) * UP, color, mat, CYL, false); p.CastShadow = false; return p end
local function tree(m, x, z, s, rng)
	local h = 7 * s; part(m, "Trunk", V(h, 1.5 * s, 1.5 * s), CF(x, h / 2 - .5, z) * UP, RGB(104, 74, 50), M.Wood, CYL)
	for i = 1, 5 do local a = i * 1.26 + rng:NextNumber(0, .6); local d = i == 5 and 0 or 2.3 * s; local r = (i == 5 and 6.2 or 5) * s * rng:NextNumber(.85, 1.1)
		part(m, "Leaves", V(r, r * .85, r), CF(x + math.cos(a) * d, h + (i == 5 and 2.6 or .6) * s, z + math.sin(a) * d) * A(0, a, 0), RGB(78 + rng:NextInteger(-10, 14), 128 + rng:NextInteger(-12, 16), 58), M.Grass, BALL, false) end
end
function Arena.build()
	for _, n in { "TestArena", "Baseplate", "SpawnLocation" } do local o = workspace:FindFirstChild(n); if o then o:Destroy() end end
	local T = workspace.Terrain; T:Clear()
	local m = Instance.new("Model"); m.Name = "TestArena"; local rng = Random.new(7); local HX, HZ = C.Match.HalfX, C.Match.HalfZ
	T:FillBlock(CF(0, -14, 0), V(820, 12, 720), M.Water); T:FillBlock(CF(0, -22, 0), V(820, 8, 720), M.Sand)
	T:FillBlock(CF(0, -10, 0), V(HX * 2 + 84, 16, HZ * 2 + 84), M.Sand); T:FillBlock(CF(0, -5.5, 0), V(HX * 2 + 56, 8, HZ * 2 + 56), M.Grass)
	for i = 1, 26 do local a = i / 26 * math.pi * 2; T:FillBall(V(math.cos(a) * (HX + 40), -8, math.sin(a) * (HZ + 38)), rng:NextNumber(9, 15), i % 3 == 0 and M.Rock or M.Sand) end
	T:FillBlock(CF(0, 14, 0), V(HX * 2 + 14, 44, HZ * 2 + 14), M.Air)
	T.WaterColor = RGB(46, 128, 156); T.WaterTransparency = .55; T.WaterWaveSize = .12; T.WaterReflectance = .6; pcall(function() T:SetMaterialColor(M.Grass, RGB(98, 138, 66)); T:SetMaterialColor(M.Sand, RGB(214, 190, 142)); T:SetMaterialColor(M.Rock, RGB(118, 114, 112)) end)
	part(m, "Ground", V(HX * 2 + 10, 4, HZ * 2 + 10), CF(0, -2, 0), RGB(124, 158, 84), M.Grass)
	for _, z in { 0, 45, -45 } do local l = part(m, "Lane", V(z == 0 and 150 or 156, .1, z == 0 and 13 or 10), CF(0, .04, z), RGB(186, 156, 112), M.Ground, nil, false); l.CastShadow = false
		for _ = 1, 26 do local x = rng:NextNumber(-76, 76); local r = rng:NextNumber(1.5, 3.4); flat(m, "Dirt", r, x, .03, z + (rng:NextNumber() < .5 and -1 or 1) * (z == 0 and 6.2 or 4.8), RGB(178, 148, 106), M.Ground) end end
	for _ = 1, 90 do local x, z = rng:NextNumber(-HX + 4, HX - 4), rng:NextNumber(-HZ + 4, HZ - 4); if math.abs(z) > 9 and math.abs(math.abs(z) - 45) > 7 and math.abs(x) < 72 then
		local k = rng:NextNumber(); if k < .6 then for _ = 1, 3 do local p = part(m, "Tuft", V(.18, rng:NextNumber(.7, 1.3), .5), CF(x + rng:NextNumber(-.6, .6), .4, z + rng:NextNumber(-.6, .6)) * A(rng:NextNumber(-.3, .3), rng:NextNumber(0, 6), rng:NextNumber(-.3, .3)), RGB(122, 164, 78), M.Grass, nil, false); p.CastShadow = false end
		else local c = ({ RGB(250, 246, 240), RGB(255, 214, 90), RGB(232, 120, 130) })[rng:NextInteger(1, 3)]; for _ = 1, 3 do local fx, fz = x + rng:NextNumber(-1, 1), z + rng:NextNumber(-1, 1); local p = part(m, "Flower", V(.45, .3, .45), CF(fx, .7, fz), c, M.SmoothPlastic, BALL, false); p.CastShadow = false; local st = part(m, "Stem", V(.1, .7, .1), CF(fx, .35, fz), RGB(86, 130, 60), M.Grass, nil, false); st.CastShadow = false end end end end
	-- log fence
	local function log(x, z) local h = rng:NextNumber(4.2, 5.4); part(m, "Log", V(h, 2.2, 2.2), CF(x, h / 2 - .2, z) * UP * A(rng:NextNumber(0, 6), 0, 0), RGB(126 + rng:NextInteger(-12, 12), 90, 58), M.Wood, CYL) end
	for x = -HX - 2, HX + 2, 2.25 do log(x, -HZ - 2.6); if math.abs(x) > 58 then log(x, HZ + 2.6) end end; for z = -HZ, HZ, 2.25 do log(-HX - 3, z); log(HX + 3, z) end
	for _, w in { { 0, HZ + 3, HX * 2 + 10, 2 }, { 0, -HZ - 3, HX * 2 + 10, 2 }, { HX + 3, 0, 2, HZ * 2 + 10 }, { -HX - 3, 0, 2, HZ * 2 + 10 } } do local p = part(m, "Wall", V(w[3], 60, w[4]), CF(w[1], 28, w[2]), RGB(255, 255, 255)); p.Transparency = 1; p.CanQuery = false; p.CastShadow = false end
	for n, k in C.Map.Rocks do local r = k[3]
		local col = part(m, "RockBody", V(16, r * 2 + 1, r * 2 + 1), CF(k[1], 8, k[2]) * UP, RGB(120, 116, 112), M.Rock, CYL); col.Transparency = 1; col.CastShadow = false
		T:FillBall(V(k[1], r * .2, k[2]), r * .72, M.Rock); T:FillBall(V(k[1] + r * .15, r * .7, k[2] - r * .1), r * .52, M.Rock); T:FillBall(V(k[1] - r * .25, r * .3, k[2] + r * .2), r * .45, M.Slate)
		for i = 1, 3 do local a = i * 2.1 + n * 2; part(m, "Moss", V(r * .55, r * .3, r * .5), CF(k[1] + math.cos(a) * r * .72, .5, k[2] + math.sin(a) * r * .72), RGB(84, 124, 58), M.Grass, BALL, false) end end
	flat(m, "KingHill", 12, 0, .05, 0, RGB(150, 144, 134), M.Cobblestone); flat(m, "HillInner", 8.6, 0, .09, 0, RGB(196, 180, 146), M.Pavement); flat(m, "HillStar", 3.4, 0, .13, 0, RGB(226, 178, 74), M.Foil)
	for team = 1, 2 do
		local s = team == 1 and -1 or 1; local col = team == 1 and RGB(240, 176, 34) or RGB(46, 108, 214); local X = s * C.Map.CoreX
		flat(m, "BasePad" .. team, 20, X, .05, 0, RGB(168, 160, 148), M.Cobblestone); flat(m, "BaseRing", 14, X, .08, 0, col:Lerp(RGB(150, 146, 140), .55), M.Pavement)
		local base = Instance.new("Model"); base.Name = team == 1 and "YellowBase" or "BlueBase"; base.Parent = m
		part(base, "Plinth", V(1.4, 10.8, 10.8), CF(X, .7, 0) * UP, RGB(142, 136, 130), M.Cobblestone, CYL, false); local body = part(base, "CoreBody", V(16, 11, 11), CF(X, 8, 0) * UP, col, M.SmoothPlastic, CYL); body.Transparency = 1; body.CastShadow = false; part(base, "Plinth2", V(1.2, 8.6, 8.6), CF(X, 1.9, 0) * UP, RGB(172, 166, 158), M.Slate, CYL, false)
		local core = part(base, "Core", V(4.6, 9.5, 4.6), CF(X, 8, 0) * A(0, math.rad(45), 0), col, M.Glass); core.Transparency = .22; core.Reflectance = .12
		local inner = part(base, "CoreLight", V(2.2, 7.4, 2.2), core.CFrame, col:Lerp(RGB(255, 255, 255), .45), M.Neon, nil, false); inner.CastShadow = false
		for i = 1, 5 do local a = i * 1.257; local h = 3 + i % 3; local p = part(base, "Shard", V(1.3, h, 1.3), CF(X + math.cos(a) * 3.8, 2.2 + h * .35, math.sin(a) * 3.8) * A(math.sin(a) * .4, a, -math.cos(a) * .4), col, M.Glass, nil, false); p.Transparency = .15 end
		local li = Instance.new("PointLight"); li.Color = col; li.Range = 24; li.Brightness = 1.6; li.Shadows = false; li.Parent = core
		for _, e in { -1, 1 } do local x, z = s * C.Map.BarracksX, e * C.Map.BarracksZ
			part(base, "Foundation", V(11.4, 1.6, 13.4), CF(x, .8, z), RGB(136, 130, 124), M.Cobblestone); part(base, "Barracks", V(10, 6.6, 12), CF(x, 4.8, z), RGB(166, 124, 82), M.WoodPlanks)
			for _, cx in { -5, 5 } do for _, cz in { -6, 6 } do part(base, "Beam", V(.9, 7.4, .9), CF(x + cx, 4.8, z + cz), RGB(98, 68, 44), M.Wood) end end
			part(base, "Door", V(.5, 5, 4.4), CF(x - s * 5.1, 3.6, z), RGB(84, 56, 38), M.WoodPlanks); part(base, "DoorTop", V(.8, .8, 5.6), CF(x - s * 5.2, 6.4, z), RGB(98, 68, 44), M.Wood)
			for _, w in { 0, 180 } do wedge(base, V(12, 4.6, 7.4), CF(x, 10.3, z) * A(0, math.rad(w), 0) * CF(0, 0, -3.7), col:Lerp(RGB(110, 60, 40), .25), M.RoofShingles) end
			for _, dz in { -3.6, 3.6 } do local f = part(base, "Lamp", V(.6, .9, .6), CF(x - s * 5.7, 5.2, z + dz), RGB(255, 206, 130), M.Neon, nil, false); local l = Instance.new("PointLight"); l.Color = RGB(255, 190, 110); l.Range = 10; l.Brightness = .8; l.Parent = f end end
		for _, z in { -36, 36 } do part(base, "Pole", V(13, .5, .5), CF(s * 80, 6.4, z) * UP, RGB(110, 80, 54), M.Wood, CYL); part(base, "Flag", V(6, 3.6, .2), CF(s * 80 - s * 3.2, 10.8, z), col, M.Fabric); part(base, "PoleTop", V(.9, .9, .9), CF(s * 80, 13, z), RGB(226, 178, 74), M.Metal, BALL) end
		for k = 1, 3 do local sp = Instance.new("SpawnLocation"); sp.Name = "Spawn" .. k; sp.Anchored = true; sp.Size = V(5, .2, 5); sp.CFrame = CF(s * C.Map.SpawnX, .1, (k - 2) * 14); sp.Color = RGB(176, 168, 156); sp.Material = M.Pavement; sp.Duration = 0; sp.CanCollide = false; sp.Neutral = true; sp.Parent = base; for _, d in sp:GetChildren() do d:Destroy() end end
	end
	for x = -HX - 14, HX + 14, 11 do tree(m, x + rng:NextNumber(-2, 2), -HZ - rng:NextNumber(11, 21), rng:NextNumber(1, 1.5), rng) end
	for z = -HZ, HZ, 15 do for _, s in { -1, 1 } do tree(m, s * (HX + rng:NextNumber(11, 21)), z, rng:NextNumber(.9, 1.4), rng) end end
	for _, x in { -96, -78, 80, 97 } do tree(m, x, HZ + 14, .9, rng) end
	m.Parent = workspace
	local L = game:GetService("Lighting"); L.ClockTime = 15.4; L.GeographicLatitude = 24; L.Brightness = 2.7; L.Ambient = RGB(62, 66, 78); L.OutdoorAmbient = RGB(112, 118, 132); L.ShadowSoftness = .25; L.EnvironmentDiffuseScale = .7; L.EnvironmentSpecularScale = .8; L.ExposureCompensation = -.05; L.GlobalShadows = true
	for _, n in { "Atmosphere", "BloomEffect", "ColorCorrectionEffect", "SunRaysEffect", "DepthOfFieldEffect" } do for _, o in L:GetChildren() do if o.ClassName == n then o:Destroy() end end end
	local function add(c, p) local o = Instance.new(c); for k, v in p do o[k] = v end; o.Parent = L end
	add("Atmosphere", { Density = .22, Offset = .1, Color = RGB(206, 220, 236), Decay = RGB(120, 140, 170), Glare = .1, Haze = 1 }); add("BloomEffect", { Intensity = .35, Size = 22, Threshold = 1.6 }); add("ColorCorrectionEffect", { Contrast = .1, Saturation = .12, TintColor = RGB(255, 249, 238) }); add("SunRaysEffect", { Intensity = .05, Spread = .6 })
	return m
end
return Arena
