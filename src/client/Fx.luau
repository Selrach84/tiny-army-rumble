--!nonstrict
-- Sounds, numbers, rings, confetti and camera shake. Everything is pooled.
local Tween = game:GetService("TweenService"); local Debris = game:GetService("Debris"); local SoundService = game:GetService("SoundService")
local Fx = { shake = 0 }
local folder = Instance.new("Folder"); folder.Name = "Fx"; folder.Parent = workspace
-- name = { file, volume, shortest wait between two plays, always allowed? }
local S = { hit = { "rbxasset://sounds/snap.mp3", .07, .4 }, pop = { "rbxasset://sounds/splat.wav", .11, .5 }, merge = { "rbxasset://sounds/electronicpingshort.wav", .4, .15, true }, boom = { "rbxasset://sounds/bass.wav", .6, .8 }, swing = { "rbxasset://sounds/swordlunge.wav", .2, .4 }, thud = { "rbxasset://sounds/collide.wav", .35, .4 }, click = { "rbxasset://sounds/button.wav", .3, .1, true }, win = { "rbxasset://sounds/victory.wav", .45, 1, true }, whoosh = { "rbxasset://sounds/Rocket whoosh 01.wav", .18, .5 } }
local MAX_AT_ONCE = 3
local group = Instance.new("SoundGroup"); group.Name = "Game"; group.Volume = .8; group.Parent = SoundService
do local eq = Instance.new("EqualizerSoundEffect"); eq.HighGain = -9; eq.MidGain = -2; eq.LowGain = 0; eq.Parent = group -- takes the harsh edge off
	local c = Instance.new("CompressorSoundEffect"); c.Threshold = -22; c.Ratio = 5; c.Attack = .01; c.Release = .15; c.Parent = group end
local sounds, last, all = {}, {}, {}
for k, v in S do local g = {}; for i = 1, 2 do local s = Instance.new("Sound"); s.Name = k; s.SoundId = v[1]; s.Volume = v[2]; s.SoundGroup = group; s.Parent = SoundService; g[i] = s; table.insert(all, s) end; sounds[k] = g end
function Fx.mute(on) group.Volume = on and 0 or .8 end
function Fx.sound(k, pitch, vol)
	local d = S[k]; local now = os.clock(); if last[k] and now - last[k] < d[3] then return end
	if not d[4] then local n = 0; for _, s in all do if s.IsPlaying then n += 1 end end; if n >= MAX_AT_ONCE then return end end
	last[k] = now; local g = sounds[k]; local s = table.remove(g, 1); table.insert(g, s); s.PlaybackSpeed = (pitch or 1) * (.96 + math.random() * .08); s.Volume = d[2] * math.min(vol or 1, 1.3); s.TimePosition = 0; s:Play()
end
local nums, ni = {}, 0
for i = 1, 36 do
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Transparency = 1; p.Size = Vector3.one; p.Parent = folder
	local b = Instance.new("BillboardGui"); b.Size = UDim2.fromScale(7, 2.6); b.AlwaysOnTop = true; b.LightInfluence = 0; b.Enabled = false; b.Parent = p
	local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Size = UDim2.fromScale(1, 1); t.TextScaled = true; t.Font = Enum.Font.FredokaOne; t.TextColor3 = Color3.new(1, 1, 1); t.TextStrokeTransparency = .3; t.Parent = b
	nums[i] = { p = p, b = b, t = t }
end
function Fx.number(pos, text, color, big)
	ni = ni % #nums + 1; local n = nums[ni]; n.p.Position = pos + Vector3.new(math.random() * 2 - 1, 0, 0); n.t.Text = text; n.t.TextColor3 = color; n.t.TextTransparency = 0; n.t.TextStrokeTransparency = .3; local k = big or 1
	n.b.Size = UDim2.fromScale(7 * k, 2.6 * k); n.b.Enabled = true; local token = {}; n.token = token
	Tween:Create(n.p, TweenInfo.new(.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = pos + Vector3.new(0, 4.5, 0) }):Play()
	Tween:Create(n.t, TweenInfo.new(.35, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, .4), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(.8, function() if n.token == token then n.b.Enabled = false end end)
end
local function disc(pos, r, color, trans, neon)
	local p = Instance.new("Part"); p.Shape = Enum.PartType.Cylinder; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Material = neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
	p.Color = color; p.Transparency = trans; p.Size = Vector3.new(.25, r * 2, r * 2); p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)); p.Parent = folder; return p
end
function Fx.ring(x, z, r, color, time)
	time = time or .45; local p = disc(Vector3.new(x, .4, z), 1, color, .25, true)
	Tween:Create(p, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(.25, r * 2, r * 2), Transparency = 1 }):Play(); Debris:AddItem(p, time + .05)
end
function Fx.warn(x, z, r, time, color)
	local base = disc(Vector3.new(x, .32, z), r, color, .72); local fill = disc(Vector3.new(x, .42, z), .5, color, .4, true)
	Tween:Create(fill, TweenInfo.new(time, Enum.EasingStyle.Linear), { Size = Vector3.new(.25, r * 2, r * 2) }):Play(); Debris:AddItem(base, time); Debris:AddItem(fill, time)
end
local emit, ei = {}, 0
for i = 1, 14 do
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Transparency = 1; p.Size = Vector3.new(1.5, 1.5, 1.5); p.Parent = folder
	local e = Instance.new("ParticleEmitter"); e.Enabled = false; e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Lifetime = NumberRange.new(.4, .8); e.Speed = NumberRange.new(9, 20); e.SpreadAngle = Vector2.new(75, 75); e.Acceleration = Vector3.new(0, -38, 0); e.Rotation = NumberRange.new(0, 360); e.RotSpeed = NumberRange.new(-300, 300); e.EmissionDirection = Enum.NormalId.Top; e.LightInfluence = .3; e.Parent = p
	emit[i] = { p = p, e = e }
end
function Fx.confetti(pos, color, n, size)
	ei = ei % #emit + 1; local q = emit[ei]; q.p.Position = pos; size = size or 1
	q.e.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, color), ColorSequenceKeypoint.new(1, color:Lerp(Color3.new(1, 1, 1), .5)) }); q.e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.1 * size), NumberSequenceKeypoint.new(1, .2 * size) }); q.e.Speed = NumberRange.new(9 * size ^ .6, 20 * size ^ .6); q.e:Emit(n or 12)
end
function Fx.flash(pos, size)
	local p = Instance.new("Part"); p.Shape = Enum.PartType.Ball; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false; p.Material = Enum.Material.Neon; p.Color = Color3.fromRGB(255, 250, 220); p.Size = Vector3.one * size * .4; p.Position = pos; p.Transparency = .1; p.Parent = folder
	Tween:Create(p, TweenInfo.new(.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.one * size, Transparency = 1 }):Play(); Debris:AddItem(p, .3)
end
function Fx.shot(from, to, color)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false; p.Material = Enum.Material.Neon; p.Color = color; p.Size = Vector3.new(.35, .35, 2.2); p.CFrame = CFrame.lookAt(from, to); p.Parent = folder
	Tween:Create(p, TweenInfo.new(.16, Enum.EasingStyle.Linear), { CFrame = CFrame.lookAt(to, to + (to - from)) }):Play(); Debris:AddItem(p, .17)
end
function Fx.coin(from, getTo)
	local p = Instance.new("Part"); p.Shape = Enum.PartType.Cylinder; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false; p.Material = Enum.Material.SmoothPlastic; p.Color = Color3.fromRGB(255, 206, 60); p.Size = Vector3.new(.25, 1, 1); p.Parent = folder
	task.spawn(function() local t = 0; while t < 1 do t += task.wait() / .5; local to = getTo(); local f = math.min(t, 1) ^ 2; p.CFrame = CFrame.new(from:Lerp(to, f) + Vector3.new(0, math.sin(f * math.pi) * 5, 0)) * CFrame.Angles(0, t * 12, 0) end; p:Destroy() end)
end
function Fx.wall(x, z, nx, nz, w, time, color, solid)
	local face = CFrame.lookAt(Vector3.new(x, 0, z), Vector3.new(x + nx, 0, z + nz)); local n = 7; local cw = w / n
	local function piece(size, off, col, mat, delay) local h = off.Position.Y + size.Y
		local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Material = mat; p.Color = col; p.Size = size; local up = face * off; p.CFrame = up - Vector3.new(0, h + 1, 0); p.Parent = folder
		task.delay(delay, function() Tween:Create(p, TweenInfo.new(.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { CFrame = up }):Play() end)
		task.delay(time - .1 + delay, function() Tween:Create(p, TweenInfo.new(.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = (up - Vector3.new(0, h + 1, 0)) * CFrame.Angles((math.random() - .5) * .7, 0, (math.random() - .5) * .7) }):Play() end); Debris:AddItem(p, time + .6) end
	for i = 1, n do local k = i - (n + 1) / 2; local delay = math.abs(k) * .035; local edge = i == 1 or i == n; local h = edge and 7.4 or i % 2 == 0 and 5.2 or 6.2; local shade = 132 + (i * 37) % 22
		piece(Vector3.new(cw * (edge and 1.12 or 1), h, edge and 2.2 or 1.5), CFrame.new(k * cw, h / 2, 0), Color3.fromRGB(shade, shade - 5, shade - 12), Enum.Material.Cobblestone, delay)
		piece(Vector3.new(cw * (edge and 1.3 or 1.02), .5, edge and 2.6 or 1.9), CFrame.new(k * cw, h + .2, 0), Color3.fromRGB(104, 98, 92), Enum.Material.Slate, delay)
		if edge then piece(Vector3.new(.7, 1, .7), CFrame.new(k * cw, h + .9, 0), color, Enum.Material.Neon, delay) end
		if k == 0 then for _, side in { -1, 1 } do piece(Vector3.new(cw * 1.2, 3.4, .12), CFrame.new(0, 3.8, side * .85), color, Enum.Material.Fabric, delay) end end
		task.delay(delay, function() Fx.confetti((face * CFrame.new(k * cw, .6, 0)).Position, Color3.fromRGB(188, 168, 132), 6, 1.2) end); task.delay(time + .05, function() Fx.confetti((face * CFrame.new(k * cw, 1, 0)).Position, Color3.fromRGB(170, 162, 150), 6, 1.2) end) end
	if solid then local p = Instance.new("Part"); p.Anchored = true; p.Transparency = 1; p.CanQuery = false; p.Size = Vector3.new(w, 12, 1.5); p.CFrame = face + Vector3.new(0, 6, 0); p.Parent = folder; Debris:AddItem(p, time) end
end
function Fx.swirl(x, z, r, color) -- a ring that closes in on the merge point
	local p = disc(Vector3.new(x, .4, z), r, color, .75, true); Tween:Create(p, TweenInfo.new(.43, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = Vector3.new(.25, 1, 1), Transparency = .1 }):Play(); Debris:AddItem(p, .45)
end
function Fx.beam(x, z, s, color)
	for i = 1, 2 do local p = Instance.new("Part"); p.Shape = Enum.PartType.Cylinder; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Material = Enum.Material.Neon; p.Color = i == 1 and Color3.fromRGB(255, 252, 230) or color; p.Transparency = i == 1 and .25 or .65
		local w = (i == 1 and 1.1 or 2) * s ^ .55; local h = 16 + 8 * s; p.Size = Vector3.new(h, w, w); p.CFrame = CFrame.new(x, h / 2, z) * CFrame.Angles(0, 0, math.rad(90)); p.Parent = folder
		Tween:Create(p, TweenInfo.new(.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = Vector3.new(h * 1.2, .1, .1), Transparency = 1 }):Play(); Debris:AddItem(p, .5) end
end
local link -- glowing line to the teammate fighting beside you
function Fx.link(a, b, color)
	if not link then link = {}; for i = 1, 2 do local p = Instance.new("Part"); p.Shape = Enum.PartType.Cylinder; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Material = Enum.Material.Neon; p.Transparency = i == 1 and .15 or .7; p.Name = "TeamLink"; p.Parent = folder; link[i] = p end end
	if not a then for _, p in link do p.CFrame = CFrame.new(0, -500, 0) end; return end
	local n = (b - a).Magnitude; if n < .5 then return end; local w = 1 + math.sin(os.clock() * 6) * .25
	for i, p in link do p.Color = i == 1 and Color3.fromRGB(255, 252, 220) or color; p.Size = Vector3.new(n, (i == 1 and .22 or .8) * w, (i == 1 and .22 or .8) * w); p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0) end
end
function Fx.slam(x, z, dx, dz, range, half, color)
	local sx, sz = -dz, dx; local front = Vector3.new(x + dx * 5, .6, z + dz * 5)
	Fx.flash(front + Vector3.new(0, 1, 0), 9); Fx.ring(front.X, front.Z, 8, Color3.fromRGB(255, 244, 214), .35)
	for row = 1, 4 do local d = range * (.3 + row * .19); local spread = math.tan(half) * d
		task.delay((row - 1) * .035, function()
			for i = 0, row do local s = row == 0 and 0 or (i / row * 2 - 1) * spread * .9; local px, pz = x + dx * d + sx * s, z + dz * d + sz * s; local h = 1.3 + math.random() * 1.5 + row * .25
				local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Material = Enum.Material.Slate; p.Color = Color3.fromRGB(122, 104, 84); p.Size = Vector3.new(1.5, h, 1.1)
				local rest = CFrame.new(px, h * .3, pz) * CFrame.Angles(0, math.atan2(-dx, -dz) + (math.random() - .5), 0) * CFrame.Angles(-.5, 0, (math.random() - .5) * .6); p.CFrame = rest - Vector3.new(0, h, 0); p.Parent = folder
				Tween:Create(p, TweenInfo.new(.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { CFrame = rest }):Play()
				task.delay(.5, function() Tween:Create(p, TweenInfo.new(.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = rest - Vector3.new(0, h + .6, 0) }):Play() end); Debris:AddItem(p, .9) end
			Fx.confetti(Vector3.new(x + dx * d, .8, z + dz * d), Color3.fromRGB(188, 158, 112), 14, 1.5) end) end
end
function Fx.bump(n) Fx.shake = math.max(Fx.shake, n) end
return Fx
