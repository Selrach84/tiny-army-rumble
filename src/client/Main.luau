--!nonstrict
-- Camera, controls, and turning server news into pictures and sounds.
local Players = game:GetService("Players"); local RS = game:GetService("ReplicatedStorage"); local Run = game:GetService("RunService"); local UIS = game:GetService("UserInputService")
local C = require(RS:WaitForChild("Shared"):WaitForChild("Config")); local Fx = require(script.Parent:WaitForChild("Fx")); local Render = require(script.Parent:WaitForChild("Render")); local Hud = require(script.Parent:WaitForChild("Hud"))
local Net = RS:WaitForChild("Net"); local Events, Snap, Ask = Net:WaitForChild("Events"), Net:WaitForChild("Snap"), Net:WaitForChild("Ask")
pcall(function() local S = game:GetService("StarterGui"); S:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false); S:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false); S:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false); S:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, false) end)
local me = Players.LocalPlayer; local RGB = Color3.fromRGB; local WHITE = Color3.new(1, 1, 1); local V = Vector3.new; local cam = workspace.CurrentCamera
local my = { id = nil, team = 1, level = 1, dead = false, cap = C.Army.Cap, card = nil, moved = 0, used = false, merged = false }
local coreHp, matchT, tAt, frenzy, over = { C.Core.Health, C.Core.Health }, 0, os.clock(), false, false
local function root() return me.Character and me.Character:FindFirstChild("HumanoidRootPart") end
local function hide(c) local function h(d) if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = 1; d:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(function() if d.LocalTransparencyModifier ~= 1 then d.LocalTransparencyModifier = 1 end end); if d:IsA("BasePart") then d.CastShadow = false end elseif d:IsA("ParticleEmitter") or d:IsA("BillboardGui") then d.Enabled = false end end; for _, d in c:GetDescendants() do h(d) end; c.DescendantAdded:Connect(h) end
local function watch(p) if p.Character then hide(p.Character) end; p.CharacterAdded:Connect(hide) end; for _, p in Players:GetPlayers() do watch(p) end; Players.PlayerAdded:Connect(watch)
local function myHero() return my.id and Render.ents[my.id] end
local function army() local n, r = 0, { 0, 0, 0, 0 }; for _, e in Render.ents do if e.owner == my.id then n += 1; r[e.rank] += 1 end end
	local best; for i = 3, 1, -1 do if r[i] >= 3 and not (i == 3 and r[4] > 0) then best = i; break end end; return n, best, math.min(2, math.max(r[1], r[2], r[4] > 0 and 0 or r[3])) end
local function nearest(r) local h = myHero(); if not h then return nil end; local b, q; for _, e in Render.ents do if e.team ~= my.team and not e.dead then local d = (e.x - h.x) ^ 2 + (e.z - h.z) ^ 2; if d < r * r and (not q or d < q) then b, q = e, d end end end; return b end
local function aim(mouse) local h = myHero(); if not h then return 0, 0 end
	if mouse then local m = UIS:GetMouseLocation(); local ray = cam:ViewportPointToRay(m.X, m.Y); if ray.Direction.Y < -.01 then local p = ray.Origin + ray.Direction * (-ray.Origin.Y / ray.Direction.Y); return p.X - h.x, p.Z - h.z end end
	local e = nearest(30); if e then return e.x - h.x, e.z - h.z end; local fc = { x = (my.team == 1 and 1 or -1) * C.Map.CoreX, z = 0 }; if (fc.x - h.x) ^ 2 + (fc.z - h.z) ^ 2 < 900 then return fc.x - h.x, fc.z - h.z end; return -math.sin(h.vy), -math.cos(h.vy) end
local function use(s, mouse) if my.dead or over or not Hud.buttons[s].open or Hud.buttons[s].ready > os.clock() then return end; local x, z = aim(mouse); my.used = true; Ask:FireServer("use", s, x, z) end
local function merge()
	if my.dead or over then return end; local _, r = army()
	if r then my.merged = true; Ask:FireServer("merge")
	else local big = 0; for _, e in Render.ents do if e.owner == my.id and e.rank == 3 then big += 1 end end
		Fx.sound("click", .6); Hud.banner(big >= 3 and "Only one Titan at a time!" or "You need 3 soldiers of the same size", RGB(255, 255, 255), 1.5) end
end
local function mode() if not over then Fx.sound("click"); Ask:FireServer("mode") end end
local function pick(o) if my.card then my.card = nil; Hud.cards(nil); Ask:FireServer("choose", o) end end
for _, s in { "Q", "E", "R" } do Hud.buttons[s].b.Activated:Connect(function() use(s, false) end) end
Hud.buttons.merge.b.Activated:Connect(merge); Hud.buttons.mode.b.Activated:Connect(mode)
local K = Enum.KeyCode
UIS.InputBegan:Connect(function(i, busy) if busy and i.KeyCode ~= K.Space then return end; local k = i.KeyCode
	if k == K.Q or k == K.E or k == K.R then use(k.Name, true) elseif k == K.ButtonX then use("Q") elseif k == K.ButtonY then use("E") elseif k == K.ButtonB then use("R") elseif k == K.Space or k == K.ButtonA then merge() elseif k == K.F or k == K.ButtonL1 then mode()
	elseif my.card and (k == K.One or k == K.Two or k == K.Three) then local o = Hud.cardAt(my.card, k == K.One and 1 or k == K.Two and 2 or 3); if o then pick(o) end end end)
local function input() Hud.keys(UIS.PreferredInput == Enum.PreferredInput.KeyboardAndMouse) end; input(); UIS:GetPropertyChangedSignal("PreferredInput"):Connect(input)
local teamColor = Render.team; local dash
-- while knocked out you float round the map as a spirit; it can look, but not touch
local spirit = { on = false, x = 0, z = 0, parts = {}, t = 0, vx = 0, vz = 0 }
do
	local SHEET, INKY, V3, CFN, ANG = RGB(238, 244, 255), RGB(24, 24, 40), Vector3.new, CFrame.new, CFrame.Angles; local UPR = ANG(0, 0, math.pi / 2)
	local function bit(shape, size, off, color, trans, hem) local p = Instance.new("Part"); p.Shape = shape; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Material = Enum.Material.SmoothPlastic; p.Size = size; p.Transparency = trans or 0; p.Color = color; p.Name = "Spirit"; p.CFrame = CFN(0, -500, 0); p.Parent = workspace; table.insert(spirit.parts, { p = p, off = off, hem = hem }); return p end
	local BALL, CYL, BLOCK = Enum.PartType.Ball, Enum.PartType.Cylinder, Enum.PartType.Block
	local function oval(size, off, color, trans) local p = bit(BLOCK, size, off, color, trans); local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p; return p end
	local head = bit(BALL, V3(3.2, 3.2, 3.2), CFN(0, 3.5, 0), SHEET) -- sheet over a round head
	bit(CYL, V3(1.6, 3.2, 3.2), CFN(0, 2.7, 0) * UPR, SHEET); bit(CYL, V3(1.3, 3.5, 3.5), CFN(0, 1.45, 0) * UPR, SHEET); bit(CYL, V3(.7, 3.8, 3.8), CFN(0, .55, 0) * UPR, SHEET)
	for k = 1, 10 do local a = k / 10 * math.pi * 2; bit(BALL, V3(1.25, 1.25, 1.25), CFN(math.cos(a) * 1.4, .15, math.sin(a) * 1.4), k % 2 == 0 and SHEET or RGB(218, 228, 248), 0, k) end
	for _, x in { -1, 1 } do oval(V3(1, 1.9, 1), CFN(x * 1.95, 2.75, .5) * ANG(-.5, 0, -x * .95), SHEET)
		for _, z in { -1, 1 } do bit(BLOCK, V3(.26, 1.15, .22), CFN(x * .66, 3.85, 1.52) * ANG(-.2, x * .38, 0) * ANG(0, 0, z * math.pi / 4), INKY) end; oval(V3(.5, .28, .3), CFN(x * 1.02, 3.1, 1.24) * ANG(0, x * .6, 0), RGB(255, 176, 196)) end
	oval(V3(1.25, .62, .4), CFN(0, 2.92, 1.5), INKY) -- silly open mouth with the tongue hanging out
	bit(BLOCK, V3(.58, .95, .2), CFN(.16, 2.42, 1.86) * ANG(-.25, 0, .12), RGB(255, 104, 132)); spirit.parts[#spirit.parts].tongue = true; oval(V3(.58, .56, .22), CFN(.21, 1.95, 1.97) * ANG(-.25, 0, .12), RGB(255, 104, 132)); spirit.parts[#spirit.parts].tongue = true
	for k = 1, 6 do local a = k * 1.05; bit(BALL, V3(1, .9, 1) * (k == 6 and 1.15 or 1), CFN(k == 6 and 0 or math.cos(a) * .75, k == 6 and 5.3 or 4.95, k == 6 and 0 or math.sin(a) * .7 - .1), RGB(124, 70, 42)) end
	local glow = Instance.new("PointLight"); glow.Color = RGB(190, 220, 255); glow.Range = 15; glow.Brightness = 1.6; glow.Shadows = false; glow.Parent = head
	local mist = Instance.new("ParticleEmitter"); mist.Texture = "rbxasset://textures/particles/smoke_main.dds"; mist.Color = ColorSequence.new(RGB(214, 230, 255)); mist.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, .65), NumberSequenceKeypoint.new(1, 1) }); mist.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, .4) }); mist.Lifetime = NumberRange.new(.5, .9); mist.Rate = 22; mist.Speed = NumberRange.new(0, .8); mist.LightEmission = .3; mist.Enabled = false; mist.Parent = spirit.parts[4].p
	local controls; task.spawn(function() local ok, m = pcall(function() return require(me:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 10)) end); if ok and m then controls = m:GetControls() end end)
	function spirit.start(x, z) spirit.on = true; spirit.x, spirit.z, spirit.vx, spirit.vz = x, z, 0, 0; mist.Enabled = true end
	function spirit.stop() spirit.on = false; mist.Enabled = false; for _, q in spirit.parts do q.p.CFrame = CFrame.new(0, -500, 0) end end
	function spirit.frame(dt)
		if not spirit.on then return end; spirit.t += dt; local mv = controls and controls:GetMoveVector() or Vector3.zero
		if mv.Magnitude < .05 then local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid"); if hum then mv = hum.MoveDirection end end
		if mv.Magnitude < .05 then local function down(a, b) return (UIS:IsKeyDown(a) or UIS:IsKeyDown(b)) and 1 or 0 end; mv = Vector3.new(down(Enum.KeyCode.D, Enum.KeyCode.Right) - down(Enum.KeyCode.A, Enum.KeyCode.Left), 0, down(Enum.KeyCode.S, Enum.KeyCode.Down) - down(Enum.KeyCode.W, Enum.KeyCode.Up)) end
		if mv.Magnitude > 1 then mv = mv.Unit end; local k = math.min(1, dt * 7)
		spirit.vx += (mv.X * 46 - spirit.vx) * k; spirit.vz += (mv.Z * 46 - spirit.vz) * k
		spirit.x = math.clamp(spirit.x + spirit.vx * dt, -C.Match.HalfX, C.Match.HalfX); spirit.z = math.clamp(spirit.z + spirit.vz * dt, -C.Match.HalfZ, C.Match.HalfZ)
		local base = CFN(spirit.x, 1.5 + math.sin(spirit.t * 2.6) * .35, spirit.z) * ANG(spirit.vz * .008 - .3, spirit.vx * .01, -spirit.vx * .008 + math.sin(spirit.t * 3.4) * .1)
		for _, q in spirit.parts do local o = q.off; if q.hem then o = CFN(-spirit.vx * .012, math.sin(spirit.t * 6 + q.hem * 1.9) * .28, -spirit.vz * .012) * o elseif q.tongue then o = CFN(0, 2.8, 1.8) * ANG(0, 0, math.sin(spirit.t * 7) * .28) * CFN(0, -2.8, -1.8) * o end; q.p.CFrame = base * o end
	end
end
local H = {}
function H.spawn(e) Render.add(e, my.hideNew and my.hideNew[e.id]) end
function H.die(e) local p = Render.pos(e.id); if p then local u = Render.ents[e.id]; local k = C.Merge.Scale[e.rank]; Fx.confetti(p, teamColor[u.team], 8 + 6 * e.rank, k ^ .7); if e.by == my.id or u.owner == my.id then Fx.sound("pop", 1.3 - e.rank * .2) end
		if e.by == my.id and e.by ~= 0 then for _ = 1, e.rank do Fx.coin(p, function() local h = myHero(); return h and V(h.x, 3, h.z) or p end) end end; if e.rank == 4 then Fx.bump(1.4); Fx.sound("boom"); Hud.banner("TITAN DOWN!", WHITE) end end; Render.remove(e.id) end
function H.hit(e) local u = Render.ents[e.id]; if not u then return end; u.squash = 0; local mine = e.by == my.id or e.id == my.id; if mine or e.n >= 100 then local p = Render.pos(e.id); Fx.number(p + V(0, 1, 0), tostring(e.n), e.id == my.id and RGB(255, 110, 100) or e.n >= 150 and RGB(255, 220, 80) or WHITE, math.clamp(e.n / 160, .55, 1.5)) end
	local h = myHero(); if h and (u.x - h.x) ^ 2 + (u.z - h.z) ^ 2 < 2500 then if mine then Fx.sound("hit", .85) end end end
function H.merge(e)
	local mine = e.owner == my.id; local at = V(e.x, 2, e.z); local col = Render.ents[e.id] and teamColor[Render.ents[e.id].team] or WHITE; local s = C.Merge.Scale[e.rank]
	for _, id in e.from do Render.mergeAway(id, e.x, e.z, .45) end
	if mine then Fx.sound("whoosh", 1.6 - e.rank * .2) end; if mine or e.rank >= 3 then Fx.swirl(e.x, e.z, 3 + 2 * s, col) end
	task.delay(.43, function() Fx.beam(e.x, e.z, s, col)
		Fx.flash(at + V(0, 1.5 * s, 0), math.min(5 * s, 11)); Fx.ring(e.x, e.z, e.auto and 5 or C.Merge.Radius * (e.rank == 4 and 2.2 or 1), col, .5); Fx.confetti(at, col, 14 + 8 * e.rank, s ^ .6)
		if mine then Fx.sound("merge", 1.5 - e.rank * .22); if e.rank >= 3 then Fx.sound("thud", .8) end end
		if mine then Fx.bump(.15 + e.rank * .2) end
		if e.rank == 4 then Fx.bump(2.2); Fx.sound("boom", .8, mine and 1 or .5); local o = Render.ents[e.owner]; Hud.banner((mine and "YOUR" or (o and o.name or "A") .. "'S") .. " TITAN HAS ARRIVED!", col, 2.6) elseif mine then Hud.banner(e.rank == 2 and "VETERAN!" or "CHAMPION!", col, .9) end end)
end
function H.team(e) if e.id ~= my.id then return end; my.buddy = e.buddy ~= 0 and e.buddy or nil
	if my.buddy and not my.teamTold then my.teamTold = true; Hud.banner("TEAM POWER! Your army hits harder", RGB(255, 240, 150), 2.2) end end
function H.morph(e) Render.morph(e.id, e.kind) end
function H.warn(e) Fx.warn(e.x, e.z, e.r, e.time, e.team == my.team and RGB(255, 236, 150) or RGB(255, 80, 70)) end
function H.stomp(e) Fx.ring(e.x, e.z, e.r, WHITE, .4); Fx.confetti(V(e.x, 1, e.z), RGB(196, 170, 120), 16, 1.6); local h = myHero(); if h then local d = math.sqrt((h.x - e.x) ^ 2 + (h.z - e.z) ^ 2); if d < 60 then Fx.bump(1.1 * (1 - d / 60)); Fx.sound("thud", .6, .7 * (1 - d / 60)) end end end
function H.shot(e) local p = Render.pos(e.id); if p then Fx.shot(p, V(e.x, 2.4, e.z), RGB(255, 244, 190)) end end
function H.block(e) local p = Render.pos(e.id); if p then Fx.number(p + V(0, 1, 0), "BLOCK", RGB(190, 220, 255), .5) end end
function H.wallhit(e) Fx.confetti(V(e.x, 3, e.z), RGB(255, 230, 150), 7, .9); Fx.flash(V(e.x, 3, e.z), 1.6); end
function H.pulse(e) Fx.ring((e.team == 1 and -1 or 1) * C.Map.CoreX, 0, C.Core.PulseRadius, teamColor[e.team], .5) end
function H.level(e) local u = Render.ents[e.id]; if u then u.level = e.level; Render.label(u) end; if e.id == my.id then my.level = e.level; local p = Render.pos(e.id); if p then Fx.confetti(p, RGB(255, 230, 110), 22, 1.2); Fx.number(p + V(0, 3, 0), "LEVEL " .. e.level .. "!", RGB(255, 230, 110), 1) end; Fx.sound("merge", 1.5, .8); if e.level == C.Bram.E.Level then Hud.banner("BLOCK: a wall enemies can't cross!", RGB(130, 235, 190), 3.5) elseif e.level == C.Bram.R.Level then Hud.banner("CHARGE: run enemies over!", RGB(220, 150, 255), 3.5) end end end
function H.card(e) if e.id == my.id then my.card = e.what; Hud.cards(e.what, e.time, pick) end end
function H.chose(e) if e.id == my.id then my.card = nil; Hud.cards(nil); if e.pick == "Bunk" then my.cap = C.Army.Cap + C.Boons.Bunk.Cap end end end
function H.down(e) local u = Render.ents[e.id]; if not u then return end; Fx.confetti(V(u.x, 3, u.z), teamColor[u.team], 34, 1.6); if e.id == my.id or e.by == my.id then Fx.sound("pop", .7, 1.3) end; local fx, fz = u.x, u.z; u.dead = true; u.waiting = true; u.x, u.z, u.ax, u.az, u.bx, u.bz = e.hx, e.hz, e.hx, e.hz, e.hx, e.hz; if e.id == my.id then spirit.start(fx, fz); my.dead = true; my.backAt = os.clock() + e.back; Fx.bump(1); dash = nil elseif e.by == my.id then Hud.banner("KNOCKOUT!", RGB(255, 220, 80), 1.1) end end
function H.back(e) local u = Render.ents[e.id]; if u then u.dead = false; u.x, u.z, u.ax, u.az, u.bx, u.bz = e.x, e.z, e.x, e.z, e.x, e.z end; if u then u.waiting = nil end; if e.id == my.id then my.dead = false; spirit.stop(); Fx.beam(e.x, e.z, 1.6, teamColor[my.team]); Fx.sound("merge", 1.3, .7) end end
function H.owner(e) local u = Render.ents[e.id]; if u then u.uid = e.uid; u.name = e.name; Render.label(u) end end
function H.mode(e) if e.id == my.id then Hud.mode(e.charge) end end
function H.frenzy() frenzy = true; Hud.banner("FRENZY! TROOPS x2", RGB(255, 90, 100), 2.4); Fx.sound("win", 1.2, .6) end
function H.cast(e) local u = Render.ents[e.id]; if not u then return end; u.aim = math.atan2(-e.dx, -e.dz); u.aimT = os.clock() + (e.slot == "R" and C.Bram.R.Time or .4); u.vy = u.aim; if e.id == my.id then Hud.cool(e.slot, e.cd) end
	if e.slot == "Q" then u.slam = 0; u.swing = 9; if e.id == my.id then Fx.sound("swing", .7) end
		task.delay(.18, function() Fx.slam(e.x, e.z, e.dx, e.dz, C.Bram.Q.Range, math.rad(C.Bram.Q.HalfAngle), teamColor[u.team]); local mine = e.id == my.id; if mine then Fx.sound("thud", .7, 1.3); Fx.bump(1.3) end end)
	elseif e.slot == "E" then Fx.wall(e.x + e.dx * C.Bram.E.Ahead, e.z + e.dz * C.Bram.E.Ahead, e.dx, e.dz, C.Bram.E.Width, C.Bram.E.Time, teamColor[u.team], u.team ~= my.team); if e.id == my.id then Fx.sound("thud", .8); Fx.bump(.7) end
	else for i = 0, 16 do task.delay(i * .09, function() local p = Render.pos(e.id, .8); if p and not u.dead then Fx.confetti(p, i % 2 == 0 and teamColor[u.team] or RGB(188, 158, 112), 8, 1.3) end end) end
		if e.id == my.id then Fx.sound("whoosh", .7, 1.3); dash = { x = e.dx, z = e.dz, untilT = os.clock() + C.Bram.R.Time }; Fx.bump(.6) end end end
function H.shove(e) if e.id == my.id and root() then local r = root(); task.spawn(function() for _ = 1, 8 do if my.dead then break end; r.CFrame += V(e.x, 0, e.z) / 16; task.wait() end end) end end
function H.over(d) over = true; my.card = nil; Hud.cards(nil); Hud.hint(nil); Hud.finish(d, my.team, my.id); Fx.sound(d.winner == my.team and "win" or "merge", d.winner == my.team and 1 or .6) end
Events.OnClientEvent:Connect(function(kind, d)
	if kind == "full" then
		Render.clear(); spirit.stop(); over = d.over or false; frenzy = d.frenzy or false; my.id = d.me; Render.me = d.me; my.level = 1; my.dead = false; my.buddy = nil; my.teamTold = nil; my.cap = C.Army.Cap; my.card = nil; dash = nil; Hud.cards(nil); Hud.mode(false); if not over then Hud.finish(nil) end; for _, s in { "Q", "E", "R" } do Hud.buttons[s].ready = 0 end
		table.sort(d.list, function(a, b) return (a.hero and 0 or 1) < (b.hero and 0 or 1) end); for _, e in d.list do Render.add(e); if e.id == my.id then my.team = e.team; my.level = e.level; my.dead = e.dead or false; my.buddy = e.buddy; my.backAt = os.clock() + 5 end end
		if d.studio then Hud.testButton(function() Ask:FireServer("test") end) end
		if not over then Hud.banner(my.team == 1 and "YOU ARE YELLOW!" or "YOU ARE BLUE!", teamColor[my.team]) end
	else
		my.hideNew = {}
		for _, e in d do if e.e == "merge" then my.hideNew[e.id] = .45 end end
		for _, e in d do local f = H[e.e]; if f then f(e) end end
	end
end)
Snap.OnClientEvent:Connect(function(b) local s = Render.snap(b); if s then matchT = s.t; tAt = os.clock(); coreHp = s.core end end)
local focus = V(0, 0, 0); local uiAt = 0
Run:BindToRenderStep("TAR", Enum.RenderPriority.Camera.Value + 1, function(dt)
	Render.frame(dt); cam.CameraType = Enum.CameraType.Scriptable; cam.FieldOfView = 50
	spirit.frame(dt); local h = myHero(); if h then local sx, sz = h.x, h.z; if spirit.on then sx, sz = spirit.x, spirit.z end; focus = focus:Lerp(V(math.clamp(sx, -84, 84), 0, math.clamp(sz, -52, 48)), math.min(1, dt * 9)) end
	local o = my.buddy and Render.ents[my.buddy]; local paired = h and o and not my.dead and not o.dead and not over
	if paired then Fx.link(V(h.x, 2.6, h.z), V(o.x, 2.6, o.z), teamColor[my.team]) else Fx.link() end; Hud.paired = paired and true or false
	Fx.shake = math.max(0, Fx.shake - dt * 4); local s = math.min(Fx.shake, 1.5) * .7; local v = cam.ViewportSize; local far = v.X < v.Y and 1.6 or 1
	cam.CFrame = CFrame.lookAt(focus + V(0, 41, 34) * far + V(0, 0, -4), focus + V(0, 1, -6)) * CFrame.new((math.random() - .5) * s, (math.random() - .5) * s, 0); cam.Focus = CFrame.new(focus)
	Hud.frame()
	if os.clock() - uiAt > .1 then uiAt = os.clock(); Hud.clock(matchT + (over and 0 or math.min(1, os.clock() - tAt)), frenzy, coreHp); local n, r, have = army(); if Run:IsStudio() then me:SetAttribute("ArmySeen", n); me:SetAttribute("Offer", r or 0) end; Hud.army(n, my.cap, not my.dead and not over and r or nil, have)
		if h then Hud.hero(my.level, h.hp / 255, my.dead and ("Back in " .. math.max(1, math.ceil((my.backAt or 0) - os.clock()))) or nil); if (h.sp or 0) > 4 then my.moved += .1 end end
		Hud.knocked(my.dead and not over and (my.backAt or 0) - os.clock() or nil)
		if over or my.dead then Hud.hint(nil) elseif my.moved < 1.5 then Hud.hint("Move! Your army follows you") elseif not my.merged and r then Hud.hint("Three match! Tap MERGE") elseif my.merged and not my.used and nearest(16) then Hud.hint("SLAM hits everyone in front!") else Hud.hint(nil) end end
end)
Run.PreSimulation:Connect(function() local r = root(); if dash and r and not r.Anchored then if os.clock() > dash.untilT or my.dead or over then dash = nil; r.AssemblyLinearVelocity = Vector3.zero else local sp = C.Bram.R.Length / C.Bram.R.Time; r.AssemblyLinearVelocity = V(dash.x * sp, r.AssemblyLinearVelocity.Y, dash.z * sp) end end end)
if not game:IsLoaded() then game.Loaded:Wait() end
Ask:FireServer("ready")
