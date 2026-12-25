--!nonstrict
-- Draws heroes and troops from the server's numbers. Models are reused, never rebuilt every frame.
local Players = game:GetService("Players"); local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config")); local Fx = require(script.Parent.Fx)
local Render = { ents = {}, me = nil }
local RGB = Color3.fromRGB; Render.team = { RGB(255, 196, 40), RGB(60, 138, 246) }
local folder = Instance.new("Folder"); folder.Name = "Army"; folder.Parent = workspace
local pool = {}; local FAR = CFrame.new(0, -500, 0)
local skins = { RGB(255, 219, 172), RGB(224, 172, 122), RGB(176, 120, 80), RGB(120, 78, 52) }
local function P(list, s, size, cf, color, shape, mat, tag)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Material = mat or Enum.Material.SmoothPlastic; p.Color = color; p.Size = size * s; p.CFrame = FAR
	if shape then p.Shape = shape end; p.CastShadow = tag ~= "small"; p.Parent = folder; table.insert(list, { p = p, o = cf.Rotation + cf.Position * s, tag = tag })
end
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles; local UP = A(0, 0, math.pi / 2); local BALL, CYL = Enum.PartType.Ball, Enum.PartType.Cylinder
local METAL, WHITE, DARK, WOOD = RGB(176, 184, 200), RGB(250, 250, 250), RGB(48, 44, 60), RGB(190, 136, 84)
local function eyes(l, s, y, z, r) for _, x in { -.27, .27 } do P(l, s, V(.2, .26, .2) * (r or 1), CF(x * (r or 1), y, z), DARK, BALL, nil, "small") end end
local M = Enum.Material; local GOLD, LEATHER, STEEL = RGB(222, 172, 66), RGB(92, 62, 42), RGB(150, 156, 168)
local function troop(kind, rank, team)
	local l = {}; local s = C.Merge.Scale[rank] * (rank == 4 and .95 or 1.3); local col = Render.team[team]; local deep = col:Lerp(RGB(30, 20, 40), .45); local skin = skins[(rank + team) % 3 + 1]
	P(l, s, V(1.2, 1.15, 1.3), CF(0, 1.28, 0) * UP, col, CYL, M.Fabric); P(l, s, V(.5, 1.32, 1.42), CF(0, .82, 0) * UP, deep, CYL, M.Fabric, "small"); P(l, s, V(.16, 1.24, 1.38), CF(0, 1.12, 0) * UP, LEATHER, CYL, M.Leather, "small"); P(l, s, V(.26, .24, .12), CF(0, 1.12, -.68), GOLD, nil, M.Metal, "small")
	P(l, s, V(1.12, 1.16, 1.12), CF(0, 2.32, 0), skin, BALL); eyes(l, s, 2.34, -.5, .8); P(l, s, V(.2, .18, .2), CF(0, 2.2, -.56), skin:Lerp(RGB(220, 110, 90), .3), BALL, nil, "small")
	for _, x in { -.32, .32 } do P(l, s, V(.44, .5, .66), CF(x, .26, -.06), LEATHER, nil, M.Leather, x < 0 and "footL" or "footR") end
	local hel = rank == 4 and GOLD or rank == 3 and RGB(196, 176, 130) or STEEL; P(l, s, V(1.24, .72, 1.24), CF(0, 2.78, .02), hel, BALL, M.Metal); P(l, s, V(.14, 1.46, 1.46), CF(0, 2.62, 0) * UP, hel:Lerp(RGB(40, 40, 50), .2), CYL, M.Metal, "small"); P(l, s, V(.26, .3, .26), CF(0, 3.2, 0), rank >= 2 and RGB(196, 60, 50) or hel, BALL, M.Metal, "small")
	P(l, s, V(.38, .95, .42), CF(-.78, 1.32, -.12) * A(.35, 0, -.12), deep, nil, M.Fabric); P(l, s, V(.38, .95, .42), CF(.78, 1.36, -.2) * A(.7, 0, .12), deep, nil, M.Fabric, "arm"); P(l, s, V(.36, .36, .36), CF(.84, 1.12, -.58), skin, BALL, nil, "arm")
	if kind == "Archer" then P(l, s, V(.16, .95, .2), CF(.86, 1.62, -.7) * A(.35, 0, 0), WOOD, nil, M.Wood, "arm"); P(l, s, V(.16, .95, .2), CF(.86, .74, -.7) * A(-.35, 0, 0), WOOD, nil, M.Wood, "arm"); P(l, s, V(.08, .08, 1.5), CF(.86, 1.18, -.75), RGB(230, 220, 200), nil, M.Wood, "arm"); P(l, s, V(1.1, .44, .44), CF(.25, 1.6, .72) * A(0, 0, 1.2), LEATHER, CYL, M.Leather)
	else P(l, s, V(1.7, .16, .16), CF(.86, 1.75, -.66) * UP, WOOD, CYL, M.Wood, "arm"); P(l, s, V(.52, .7, .24), CF(.86, 2.72, -.66), kind == "Guard" and STEEL or WOOD, BALL, kind == "Guard" and M.Metal or M.Wood, "arm") end
	if kind == "Guard" then P(l, s, V(.18, 1.5, 1.5), CF(-.62, 1.3, -.82) * A(0, math.pi / 2, 0), RGB(92, 94, 104), CYL, M.Metal); P(l, s, V(.22, .8, .8), CF(-.62, 1.3, -.86) * A(0, math.pi / 2, 0), col, CYL, M.Metal, "small") end
	if rank >= 2 then P(l, s, V(1.1, 1.35, .12), CF(0, 1.1, .74) * A(-.14, 0, 0), deep:Lerp(RGB(150, 30, 40), .4), nil, M.Fabric); for _, x in { -.68, .68 } do P(l, s, V(.56, .4, .62), CF(x, 1.86, 0), hel, BALL, M.Metal, "small") end end
	if rank >= 3 then for i = 0, 5 do local a = i / 6 * math.pi * 2; P(l, s, V(.2, .5, .2), CF(math.cos(a) * .58, 3.06, math.sin(a) * .58) * A(0, -a, 0), GOLD, nil, M.Metal, "small") end end
	return l
end
local function bram(team)
	local l = {}; local s = 1.65; local col = Render.team[team]; local HAIR = RGB(112, 62, 36); local skin = skins[1]
	P(l, s, V(1.5, 1.4, 1.7), CF(0, 1.5, 0) * UP, RGB(172, 74, 54), CYL, M.Fabric); P(l, s, V(.6, 1.5, 1.76), CF(0, .92, 0) * UP, RGB(74, 62, 80), CYL, M.Fabric, "small"); P(l, s, V(.2, 1.52, 1.8), CF(0, 1.24, 0) * UP, LEATHER, CYL, M.Leather, "small"); P(l, s, V(.34, .3, .14), CF(0, 1.24, -.88), GOLD, nil, M.Metal, "small"); P(l, s, V(.42, 1.66, 1.7), CF(0, 2.16, 0) * UP, col, CYL, M.Fabric); P(l, s, V(.5, 1.5, .14), CF(.3, 1.5, .92) * A(-.2, 0, .1), col, nil, M.Fabric)
	P(l, s, V(1.42, 1.46, 1.42), CF(0, 2.98, 0), skin, BALL); eyes(l, s, 3.0, -.64, 1); P(l, s, V(.26, .22, .26), CF(0, 2.84, -.72), skin:Lerp(RGB(224, 110, 90), .35), BALL, nil, "small"); for _, x in { -.27, .27 } do P(l, s, V(.34, .1, .12), CF(x, 3.24, -.64), HAIR, nil, nil, "small") end
	P(l, s, V(1.56, 1, 1.56), CF(0, 3.42, .14), HAIR, BALL, M.Fabric); for i = 1, 5 do local a = i * .75 - .7; P(l, s, V(.6, .55, .6), CF(math.cos(a) * .55, 3.66 + (i % 2) * .12, -math.sin(a) * .5), HAIR, BALL, M.Fabric, "small") end
	for _, x in { -.4, .4 } do P(l, s, V(.56, .66, .86), CF(x, .34, -.08), LEATHER, nil, M.Leather, x < 0 and "footL" or "footR") end
	for _, x in { -.98, .98 } do P(l, s, V(.46, 1.2, .52), CF(x, 1.6, -.34) * A(.8, 0, x * .12), RGB(172, 74, 54), nil, M.Fabric, "door"); P(l, s, V(.44, .44, .44), CF(x * .96, 1.34, -.86), skin, BALL, nil, "door") end
	for i = -2, 2 do P(l, s, V(.47, 3.2 + (2 - math.abs(i)) * .16, .26), CF(i * .48, 1.85, -1.22), RGB(140 + (i % 2) * 14, 98, 62), nil, M.WoodPlanks, "door") end; for _, y in { .8, 2.8 } do P(l, s, V(2.44, .26, .12), CF(0, y, -1.4), STEEL, nil, M.Metal, "door") end; P(l, s, V(.34, .34, .34), CF(.78, 1.8, -1.46), GOLD, BALL, M.Metal, "door"); P(l, s, V(.9, .9, .1), CF(0, 1.85, -1.38) * A(0, 0, math.pi / 4), col, nil, M.Metal, "door")
	return l
end
local function bar(w, y, name)
	local g = Instance.new("BillboardGui"); g.Size = UDim2.fromScale(w, name and w * .42 or .55); g.StudsOffsetWorldSpace = V(0, y, 0); g.LightInfluence = 0; g.AlwaysOnTop = name ~= nil; g.MaxDistance = 400
	local h = name and .3 or 1; local back = Instance.new("Frame"); back.BackgroundColor3 = DARK; back.BorderSizePixel = 0; back.Size = UDim2.fromScale(1, h); back.Position = UDim2.fromScale(0, 1 - h); back.Parent = g; Instance.new("UICorner", back).CornerRadius = UDim.new(.5, 0)
	local f = Instance.new("Frame"); f.BorderSizePixel = 0; f.Size = UDim2.fromScale(1, 1); f.Parent = back; Instance.new("UICorner", f).CornerRadius = UDim.new(.5, 0); local t
	if name then t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Size = UDim2.fromScale(1, .66); t.TextScaled = true; t.Font = Enum.Font.FredokaOne; t.TextColor3 = WHITE; t.TextStrokeTransparency = .2; t.Parent = g end
	return g, f, t
end
local function get(key, make) local q = pool[key]; if q and #q > 0 then return table.remove(q) end; return make() end
function Render.add(d, hidden)
	if Render.ents[d.id] then Render.remove(d.id) end
	local e = { id = d.id, team = d.team, hero = d.hero, owner = d.owner, kind = d.kind, rank = d.rank, x = d.x, z = d.z, ax = d.x, az = d.z, bx = d.x, bz = d.z, at = os.clock(), yaw = d.team == 1 and -math.pi / 2 or math.pi / 2, hp = 255, swing = 9, walk = math.random() * 6, uid = d.uid, name = d.name, level = d.level or 1, dead = d.dead, hideUntil = hidden and os.clock() + hidden or 0, born = os.clock() + (hidden or 0), squash = 9 }
	e.vy = e.yaw
	if d.hero then e.key = "Bram" .. d.team; e.m = get(e.key, function() local l = bram(d.team); local g, f, t = bar(5.5, 8.2, true); g.Adornee = l[1].p; g.Parent = folder; return { l = l, g = g, f = f, t = t } end)
	else e.key = d.kind .. d.rank .. d.team; e.m = get(e.key, function() local l = troop(d.kind, d.rank, d.team); local m = { l = l }; if d.rank >= 2 then local w = math.min(6, 2.2 * C.Merge.Scale[d.rank]); m.g, m.f = bar(w, (d.rank == 4 and 3.6 or 3.8) * C.Merge.Scale[d.rank]); m.g.Adornee = l[1].p; m.g.Parent = folder end; return m end) end
	if e.m.g then e.m.g.Enabled = false; e.m.f.BackgroundColor3 = Render.team[d.team]; e.m.f.Size = UDim2.fromScale(1, 1) end
	Render.ents[d.id] = e; Render.label(e); return e
end
function Render.label(e) if not e.m.t then return end
	if e.hero then e.m.t.Text = ("%s  %d"):format(e.id == Render.me and "YOU" or (e.name or ""):gsub("^Bot ", ""):sub(1, 12), e.level); e.m.t.TextColor3 = e.id == Render.me and RGB(255, 250, 160) or WHITE
	else local o = Render.ents[e.owner]; e.m.t.Text = (o and o.name or "") .. "'s TITAN" end end
function Render.remove(id)
	local e = Render.ents[id]; if not e then return end; Render.ents[id] = nil
	for _, q in e.m.l do q.p.CFrame = FAR end; if e.m.g then e.m.g.Enabled = false end
	pool[e.key] = pool[e.key] or {}; table.insert(pool[e.key], e.m)
end
local spin = {}
function Render.mergeAway(id, x, z, time) -- the soldier leaves the army list at once; only its body stays to spin in
	local e = Render.ents[id]; if not e then return end; Render.ents[id] = nil
	if e.m.g then e.m.g.Enabled = false end; e.sx, e.sz, e.cx, e.cz, e.st, e.sd = e.x, e.z, x, z, 0, time; table.insert(spin, e)
end
local function recycle(e) for _, q in e.m.l do q.p.CFrame = FAR end; pool[e.key] = pool[e.key] or {}; table.insert(pool[e.key], e.m) end
function Render.clear() for id in Render.ents do Render.remove(id) end; for _, e in spin do recycle(e) end; table.clear(spin) end
function Render.morph(id, kind) local e = Render.ents[id]; if e then local x, z, hp = e.x, e.z, e.hp; Render.remove(id); local n = Render.add({ id = id, team = e.team, owner = e.owner, kind = kind, rank = e.rank, x = x, z = z }); n.hp = hp; n.yaw = e.yaw; Fx.confetti(V(x, 2, z), Render.team[e.team], 6) end end
function Render.pos(id, y) local e = Render.ents[id]; if not e then return nil end; return V(e.x, y or (e.hero and 4 or 2.4 * C.Merge.Scale[e.rank]), e.z) end
local lastSeq = -1
function Render.snap(b)
	local seq = buffer.readu16(b, 0); if lastSeq >= 0 and (seq - lastSeq) % 65536 > 32768 then return nil end; lastSeq = seq
	local n, now, o = buffer.readu16(b, 2), os.clock(), 14
	for _ = 1, n do local e = Render.ents[buffer.readu16(b, o)]
		if e then e.ax, e.az = e.x, e.z; e.bx = buffer.readu16(b, o + 2) / 100 - 300; e.bz = buffer.readu16(b, o + 4) / 100 - 300; e.at = now; if (e.bx - e.x) ^ 2 + (e.bz - e.z) ^ 2 > 900 then e.ax, e.az = e.bx, e.bz; e.x, e.z = e.bx, e.bz end
			e.hp = buffer.readu8(b, o + 6); e.yaw = buffer.readu8(b, o + 7) / 255 * 2 * math.pi + math.pi; local s = buffer.readu8(b, o + 8) % 16; if e.seq and s ~= e.seq then e.swing = 0 end; e.seq = s end
		o += 9 end
	return { t = buffer.readf32(b, 4), core = { buffer.readu16(b, 8), buffer.readu16(b, 10) } }
end
local parts, cfs = {}, {}
function Render.frame(dt)
	local now = os.clock(); table.clear(parts); table.clear(cfs); local n = 0
	for i = #spin, 1, -1 do local e = spin[i]; e.st += dt; local f = e.st / e.sd
		if f >= 1 then recycle(e); table.remove(spin, i) else
			local g = f * f; local a = g * 7; local dx, dz = (e.sx - e.cx) * (1 - g), (e.sz - e.cz) * (1 - g); local s = C.Merge.Scale[e.rank]
			local base = CF(e.cx + dx * math.cos(a) - dz * math.sin(a), (1 - (1 - f) ^ 2) * (4 + 2 * s), e.cz + dx * math.sin(a) + dz * math.cos(a)) * A(0, e.vy + a * 2.5, 0) * A(-.35 * f, 0, 0)
			for _, q in e.m.l do n += 1; parts[n] = q.p; cfs[n] = base * q.o end end end
	for id, e in Render.ents do if not e.hero and now - e.at > 2 then Render.remove(id) end end -- safety net: the server stopped mentioning it
	for id, e in Render.ents do
		local ox, oz = e.x, e.z; local root
		if e.uid then local p = Players:GetPlayerByUserId(e.uid); root = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") end
		if root and not e.dead then e.x, e.z = root.Position.X, root.Position.Z
		else local f = math.min((now - e.at) / .11, 1.25); e.x = e.ax + (e.bx - e.ax) * f; e.z = e.az + (e.bz - e.az) * f end
		local vx, vz = e.x - ox, e.z - oz; local sp = math.sqrt(vx * vx + vz * vz) / math.max(dt, .001); e.sp = (e.sp or 0) + (math.min(sp, 30) - (e.sp or 0)) * math.min(1, dt * 10)
		local yaw = e.yaw; if e.id == Render.me and e.sp > 2 and sp > 2 then yaw = math.atan2(-vx, -vz) end; if e.id == Render.me and e.sp <= 2 then yaw = e.swing < .5 and e.yaw or e.vy end; if e.aim and now < e.aimT then yaw = e.aim end
		local dy = (yaw - e.vy + math.pi) % (2 * math.pi) - math.pi; e.vy += dy * math.min(1, dt * 14)
		e.swing += dt; e.squash += dt; e.walk += dt * e.sp * (e.rank == 4 and .35 or .75)
		local shown = (not e.dead or e.waiting) and now >= e.hideUntil; local s = e.hero and 1.65 or C.Merge.Scale[e.rank] * (e.rank == 4 and .95 or 1.3)
		local moving = math.min(e.sp / 8, 1); local bob = math.abs(math.sin(e.walk)) * .28 * moving * s; local age = now - e.born; local drop = 0
		if not e.hero and e.rank >= 2 and age < .5 then drop = age < .16 and (1 - age / .16) * 9 * s ^ .5 or math.abs(math.sin((age - .16) * 14)) * math.max(0, .5 - age) * 2 * s end
		local lean = e.squash < .12 and .22 or .1 * moving; local hop, tilt = 0, 0
		if e.slam then e.slam += dt; local k = e.slam -- leap, swing the door overhead, smash it flat, recover
			if k < .13 then tilt = k / .13 * 1.1; hop = math.sin(k / .13 * math.pi / 2) * 4.2 elseif k < .2 then local f = (k - .13) / .07; tilt = 1.1 - f * 2.5; hop = 4.2 * (1 - f * f) elseif k < .42 then tilt = -1.4 elseif k < .6 then tilt = -1.4 * (1 - (k - .42) / .18) else e.slam = nil end end
		local base = CF(e.x, bob + drop + hop, e.z) * A(0, e.vy, 0) * A(-lean, 0, math.sin(e.walk) * .07 * moving)
		local sw = e.swing < .3 and math.sin(e.swing / .3 * math.pi) or 0
		for _, q in e.m.l do n += 1; parts[n] = q.p
			if not shown then cfs[n] = FAR else local o = q.o; local t = q.tag
				if t == "arm" then o = CF(0, 0, -sw * .9 * s) * A(-sw * .5, 0, 0) * o elseif t == "door" then o = tilt ~= 0 and CF(0, 1.4, -1.2) * A(tilt, 0, 0) * CF(0, -1.4, 1.2) * o or CF(0, 0, -sw * 1.6) * o
				elseif t == "footL" then o = CF(0, math.max(0, math.sin(e.walk)) * .3 * moving * s, math.cos(e.walk) * .3 * moving * s) * o elseif t == "footR" then o = CF(0, math.max(0, -math.sin(e.walk)) * .3 * moving * s, -math.cos(e.walk) * .3 * moving * s) * o end
				cfs[n] = base * o end end
		if e.hero then local pale = e.dead and .6 or 0; if e.m.fade ~= pale then e.m.fade = pale; for _, q in e.m.l do q.p.Transparency = pale end end end
		if e.rank == 4 then local h = Render.ents[Render.me]; local hide = (h and math.abs(e.x - h.x) < 10 and e.z - h.z > -3 and e.z - h.z < 24) and .65 or 0
			if e.m.fade ~= hide then e.m.fade = hide; for _, q in e.m.l do q.p.Transparency = hide end end end
		if e.m.g then local on = shown and not e.dead and (e.hero or e.rank == 4 or e.hp < 250); if e.m.g.Enabled ~= on then e.m.g.Enabled = on end; if e.shownHp ~= e.hp then e.shownHp = e.hp; e.m.f.Size = UDim2.fromScale(math.max(.02, e.hp / 255), 1) end end
	end
	if n > 0 then workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
end
return Render
