--!nonstrict
-- Runs matches: joins players to heroes, steps the simulation, sends the results to everyone.
local Players = game:GetService("Players"); local RS = game:GetService("ReplicatedStorage"); local Run = game:GetService("RunService")
local C = require(RS:WaitForChild("Shared"):WaitForChild("Config")); local Sim = require(script.Parent.Sim); local Bots = require(script.Parent.Bots); local Arena = require(script.Parent.Arena)
local Net = Instance.new("Folder"); Net.Name = "Net"
local Events = Instance.new("RemoteEvent"); Events.Name = "Events"; Events.Parent = Net
local Ask = Instance.new("RemoteEvent"); Ask.Name = "Ask"; Ask.Parent = Net
local Snap = Instance.new("UnreliableRemoteEvent"); Snap.Name = "Snap"; Snap.Parent = Net
if not workspace:FindFirstChild("TestArena") then Arena.build() end
Net.Parent = RS
local TICK = C.Match.Tick
local sim, heroOf, ready, rate, nextMatchAt, seq = nil, {}, {}, {}, nil, 0
local function place(p, h)
	local c = p.Character; local root = c and c:FindFirstChild("HumanoidRootPart"); if not root then return end
	h.budget = 60; root.AssemblyLinearVelocity = Vector3.zero; c:PivotTo(CFrame.lookAt(Vector3.new(h.x, 3, h.z), Vector3.new(0, 3, h.z)))
end
local function freeze(p, on) local c = p.Character; local r = c and c:FindFirstChild("HumanoidRootPart"); if r then r.Anchored = on end end
local function full(p)
	local list = {}; for _, e in sim.list do if e.alive or e.hero then table.insert(list, sim:describe(e)) end end
	Events:FireClient(p, "full", { list = list, me = heroOf[p] and heroOf[p].id, t = sim.t, frenzy = sim.frenzy, over = sim.over, studio = Run:IsStudio() })
end
local function join(p)
	if not p.Parent or heroOf[p] then return end
	local n = { 0, 0 }; for _, h in heroOf do n[h.team] += 1 end
	local team = n[1] <= n[2] and 1 or 2; local pick
	for _, h in sim.heroes do if h.team == team and not h.uid and (not pick or h.slot == 2) then pick = h end end
	if not pick then return end
	pick.uid = p.UserId; pick.name = p.DisplayName; pick.brain = nil; pick.dash = nil; pick.charge = false; heroOf[p] = pick
	sim:emit("owner", { id = pick.id, uid = p.UserId, name = p.DisplayName }); place(p, pick); freeze(p, not pick.alive)
	if ready[p] then full(p) end
end
local function newMatch()
	sim = Sim.new(os.time() % 100000); heroOf = {}; nextMatchAt = nil
	local names = { "Biscuit", "Pickle", "Noodle", "Waffles", "Button", "Turnip" }
	for team = 1, 2 do for k = 1, 3 do local h = sim:addHero(team, "Bot " .. names[(team - 1) * 3 + k], k); h.skill = "Gentle" end end
	sim:flush(); for _, p in Players:GetPlayers() do join(p) end; sim:flush()
	for p in ready do if p.Parent then full(p) end end
end
local function setup(p)
	p.CharacterAdded:Connect(function(c)
		local hum = c:WaitForChild("Humanoid"); local root = c:WaitForChild("HumanoidRootPart")
		hum.WalkSpeed = C.Hero.Speed; hum.UseJumpPower = false; hum.JumpHeight = 0; hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff; hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
		for _, d in c:GetDescendants() do if d:IsA("BasePart") then d.CollisionGroup = "Hero" end end
		c.DescendantAdded:Connect(function(d) if d:IsA("BasePart") then d.CollisionGroup = "Hero" end end)
		task.wait(.1); if root.Parent and heroOf[p] then place(p, heroOf[p]); freeze(p, not heroOf[p].alive) end
	end)
	if sim then join(p) end
end
local Phys = game:GetService("PhysicsService"); pcall(function() Phys:RegisterCollisionGroup("Hero") end); Phys:CollisionGroupSetCollidable("Hero", "Hero", false)
Players.PlayerRemoving:Connect(function(p) local h = heroOf[p]; if h then h.uid = nil; h.name = "Bot Button"; h.brain = nil; h.dash = nil; sim:emit("owner", { id = h.id, name = h.name }) end; heroOf[p] = nil; ready[p] = nil; rate[p] = nil end)
local function num(v) return type(v) == "number" and v == v and math.abs(v) < 1e5 end
Ask.OnServerEvent:Connect(function(p, what, a, b, c)
	local r = rate[p] or { n = 20, t = os.clock() }; rate[p] = r; local now = os.clock(); r.n = math.min(20, r.n + (now - r.t) * 12); r.t = now
	if r.n < 1 then return end; r.n -= 1
	if what == "ready" then if not ready[p] then ready[p] = true; full(p) end; return end
	local h = heroOf[p]; if not h or not sim or sim.over then return end
	if what == "merge" then sim:merge(h)
	elseif what == "mode" then h.charge = not h.charge; sim:emit("mode", { id = h.id, charge = h.charge })
	elseif what == "use" then if type(a) == "string" and num(b) and num(c) then sim:use(h, a, b, c) end
	elseif what == "choose" then if type(a) == "string" then sim:choose(h, a) end
	elseif what == "test" and Run:IsStudio() then
		for i = #h.army, 1, -1 do local u = h.army[i]; if #h.army > sim:cap(h) - 3 then sim:emit("die", { id = u.id, by = 0, rank = u.rank }); sim:remove(u) end end
		for _ = 1, 3 do sim:addTroop(h, 3, h.x + math.random(-5, 5), h.z + math.random(-5, 5)) end
	end
end)
local function readPlayers(dt)
	for p, h in heroOf do
		local c = p.Character; local root = c and c:FindFirstChild("HumanoidRootPart")
		if root and h.alive then
			local x, z = root.Position.X, root.Position.Z; local d = math.sqrt((x - h.x) ^ 2 + (z - h.z) ^ 2)
			h.budget = math.min((h.budget or 10) + (h.dash and 46 or 24) * dt, h.dash and 40 or 26)
			if d <= h.budget and math.abs(x) <= C.Match.HalfX + 2 and math.abs(z) <= C.Match.HalfZ + 2 then h.budget -= d * .85; if d > .05 then h.fx, h.fz = (x - h.x) / d, (z - h.z) / d end; h.x, h.z = x, z
			else place(p, h) end
		end
	end
end
local function u16(v) return math.clamp(math.floor((v + 300) * 100 + .5), 0, 65535) end
local function sendSnap()
	seq = (seq + 1) % 65536; local list = {}; for _, e in sim.list do if e.alive then table.insert(list, e) end end
	local i = 1
	while i <= #list do
		local n = math.min(95, #list - i + 1); local b = buffer.create(14 + n * 9); buffer.writeu16(b, 0, seq); buffer.writeu16(b, 2, n); buffer.writef32(b, 4, sim.t)
		buffer.writeu16(b, 8, math.floor(sim.cores[1].hp)); buffer.writeu16(b, 10, math.floor(sim.cores[2].hp)); local o = 14
		for k = i, i + n - 1 do local e = list[k]
			buffer.writeu16(b, o, e.id); buffer.writeu16(b, o + 2, u16(e.x)); buffer.writeu16(b, o + 4, u16(e.z)); buffer.writeu8(b, o + 6, math.clamp(math.ceil(e.hp / e.maxHp * 255), 0, 255))
			buffer.writeu8(b, o + 7, math.floor((math.atan2(e.fx, e.fz) / (2 * math.pi) % 1) * 255)); buffer.writeu8(b, o + 8, e.seq + (e.hero and 16 or 0)); o += 9 end
		Snap:FireAllClients(b); i += n
	end
end
local function sendEvents()
	local ev = sim:flush(); if #ev == 0 then return end
	local out, hits = {}, {}
	for _, e in ev do
		if e.e == "hit" then local k = e.id .. ":" .. e.by; if hits[k] then hits[k].n += e.n else hits[k] = e; table.insert(out, e) end
		else table.insert(out, e) end
		if e.e == "down" or e.e == "back" then for p, h in heroOf do if h.id == e.id then if e.e == "back" then place(p, h) end; freeze(p, e.e == "down") end end end
	end
	for p in ready do if p.Parent then Events:FireClient(p, "batch", out) end end
end
newMatch()
Players.PlayerAdded:Connect(setup); for _, p in Players:GetPlayers() do task.spawn(setup, p) end
local acc, flip = 0, false
Run.Heartbeat:Connect(function(dt)
	acc = math.min(acc + dt, .5)
	while acc >= TICK do acc -= TICK
		for _, p in Players:GetPlayers() do if not heroOf[p] and sim then join(p) end end
		if not sim.over then readPlayers(TICK); flip = not flip; for i = 1, #sim.heroes do Bots.step(sim, sim.heroes[flip and i or #sim.heroes + 1 - i], TICK) end; sim:step(TICK) end
		sendEvents(); sendSnap()
		if sim.over then nextMatchAt = nextMatchAt or os.clock() + C.Match.Restart; if os.clock() >= nextMatchAt then newMatch() end end
	end
end)
if Run:IsStudio() then -- only exists in Studio, for automatic tests
	local hook = Instance.new("BindableFunction"); hook.Name = "TestHook"; hook.Parent = script
	hook.OnInvoke = function(cmd, v)
		if cmd == "time" then sim.t = v elseif cmd == "core" then sim.cores[v].hp = 1; sim:damageCore(sim.cores[v], 5) elseif cmd == "down" then for _, h in heroOf do sim:kill(h) end elseif cmd == "xp" then for _, h in heroOf do sim:gainXp(h, v) end elseif cmd == "ready" then for _, h in heroOf do h.cds.Q = 0; h.cds.E = 0; h.cds.R = 0 end elseif cmd == "pair" then for _, h in heroOf do for _, o in sim.heroes do if o ~= h and o.team == h.team then o.x = h.x + 14; o.z = h.z + 6; h.fightAt = sim.t + v; o.fightAt = sim.t + v; break end end end elseif cmd == "hurt" then for _, h in heroOf do h.hp = 1 end end
		if cmd == "count" then for _, h in heroOf do return #h.army .. " " .. (sim:canMerge(h) or 0) end end
		local h; for _, x in heroOf do h = x end; if not h then return "no player" end
		return ("t %.0f me %.0f,%.0f hp %.0f alive %s lvl %d army %d buddy %s attack %s cdQ %.1f cores %.0f/%.0f over %s winner %s"):format(sim.t, h.x, h.z, h.hp, tostring(h.alive), h.level, #h.army, tostring(h.buddy), tostring(h.charge), h.cds.Q, sim.cores[1].hp, sim.cores[2].hp, tostring(sim.over), tostring(sim.winner))
	end
end
