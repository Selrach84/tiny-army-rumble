--!nonstrict
-- The whole match as plain data. It never touches Workspace, so it can be tested at any speed.
local RS = game:GetService("ReplicatedStorage")
local C = require(script.Parent:FindFirstChild("Config") or RS:WaitForChild("Shared"):WaitForChild("Config"))
local Sim = {}
Sim.__index = Sim
local CELL = 10

function Sim.new(seed)
	local s = setmetatable({}, Sim)
	s.rng = Random.new(seed or 1); s.t = 0; s.nextId = 1
	s.byId = {}; s.list = {}; s.heroes = {}; s.events = {}; s.grid = {}
	s.over = false; s.winner = nil
	s.stats = { firstTitan = nil, merges = 0, autoMerges = 0, titans = 0, deaths = 0, heroDeaths = 0, manual = 0 }
	s.cores = {}
	for team = 1, 2 do
		s.cores[team] = { team = team, x = (team == 1 and -1 or 1) * C.Map.CoreX, z = 0, hp = C.Core.Health, r = C.Core.Radius, budget = 0, lastHit = -99, pulse = C.Core.PulseEvery, core = true, alive = true }
	end
	return s
end
function Sim:emit(kind, data) data = data or {}; data.e = kind; table.insert(self.events, data) end
function Sim:flush() local e = self.events; self.events = {}; return e end
local function d2(a, b) local x, z = a.x - b.x, a.z - b.z; return x * x + z * z end
local function dist(a, b) return math.sqrt(d2(a, b)) end
function Sim:id() local i = self.nextId; self.nextId = i % 65000 + 1; while self.byId[self.nextId] do self.nextId = self.nextId % 65000 + 1 end; return i end

function Sim:addHero(team, name, slot)
	local side = team == 1 and -1 or 1
	local h = { id = self:id(), team = team, hero = true, name = name, slot = slot, x = side * C.Map.SpawnX, z = (slot - 2) * 14, fx = -side, fz = 0,
		alive = true, level = 1, xp = 0, r = 1.6, cd = 0, seq = 0, cds = { Q = 0, E = 0, R = 0 }, charge = false, path = "Recruit",
		boons = {}, army = {}, best = 1, spawnAt = C.Army.SpawnEvery, px = 0, pz = 0, tookAt = -99, respawnAt = 0, kills = 0, coreDamage = 0 }
	h.maxHp = C.Hero.Health; h.hp = h.maxHp
	self.byId[h.id] = h; table.insert(self.list, h); table.insert(self.heroes, h)
	for _ = 1, C.Army.Start do self:addTroop(h, 1) end
	return h
end
function Sim:cap(h) return C.Army.Cap + (h.boons.Bunk and C.Boons.Bunk.Cap or 0) end
function Sim:setStats(u, keep)
	local k = C.Troops[u.kind]; local m = C.Merge.Mult[u.rank]
	local frac = keep and u.hp / u.maxHp or 1
	u.maxHp = k.Health * m; u.hp = u.maxHp * frac
	u.dps = k.Dps * m; u.every = u.rank == 4 and C.Titan.Every or k.Every; u.range = k.Range; u.ranged = k.Ranged or false
	if u.rank == 4 then u.range = math.min(u.range, 12); u.ranged = false end
	u.block = k.Block or false; u.r = 1.1 * C.Merge.Scale[u.rank]; u.speed = u.rank == 4 and C.Titan.Speed or C.Army.Speed
end
function Sim:addTroop(h, rank, x, z)
	local side = h.team == 1 and -1 or 1
	local u = { id = self:id(), team = h.team, owner = h, kind = h.path, rank = rank, alive = true, cd = self.rng:NextNumber(0, .5), seq = 0,
		x = x or side * (C.Map.BarracksX - 6) + self.rng:NextNumber(-3, 3), z = z or C.Map.BarracksZ * (h.slot == 1 and -1 or h.slot == 3 and 1 or .5) + self.rng:NextNumber(-3, 3),
		fx = -side, fz = 0, px = 0, pz = 0, think = self.rng:NextNumber(0, .4), hp = 1, maxHp = 1 }
	self:setStats(u)
	self.byId[u.id] = u; table.insert(self.list, u); table.insert(h.army, u)
	self:emit("spawn", self:describe(u))
	return u
end
function Sim:describe(u)
	if u.hero then return { id = u.id, team = u.team, hero = true, name = u.name, uid = u.uid, x = u.x, z = u.z, level = u.level, dead = not u.alive, buddy = u.buddy } end
	return { id = u.id, team = u.team, owner = u.owner.id, kind = u.kind, rank = u.rank, x = u.x, z = u.z }
end
function Sim:rebuildGrid()
	local g = {}
	for _, e in self.list do if e.alive then
		local k = math.floor(e.x / CELL) * 1000 + math.floor(e.z / CELL); local b = g[k]
		if b then b[#b + 1] = e else g[k] = { e } end
	end end
	self.grid = g
end
function Sim:near(x, z, r, fn)
	for cx = math.floor((x - r) / CELL), math.floor((x + r) / CELL) do for cz = math.floor((z - r) / CELL), math.floor((z + r) / CELL) do
		local b = self.grid[cx * 1000 + cz]
		if b then for _, e in b do if e.alive then local dx, dz = e.x - x, e.z - z; local q = dx * dx + dz * dz; if q <= (r + e.r) ^ 2 then fn(e, q) end end end end
	end end
end
function Sim:gainXp(h, n)
	if h.level >= C.Hero.MaxLevel then return end
	h.xp += n
	while h.level < C.Hero.MaxLevel and h.xp >= C.Hero.Xp[h.level + 1] do
		h.level += 1; local old = h.maxHp; h.maxHp = C.Hero.Health * (1 + C.Hero.Growth * (h.level - 1)); if h.alive then h.hp += h.maxHp - old end
		self:emit("level", { id = h.id, level = h.level })
		if h.level == C.Cards.PathLevel then self:offer(h, "path") elseif h.level == C.Cards.BoonLevel then self:offer(h, "boon") end
	end
end
function Sim:offer(h, what)
	if h.card then self:choose(h, h.card.what == "path" and "Guard" or "Sticks") end
	h.card = { what = what, untilT = self.t + C.Cards.Time }; self:emit("card", { id = h.id, what = what, time = C.Cards.Time })
end
function Sim:choose(h, pick)
	local c = h.card; if not c or type(pick) ~= "string" then return false end
	if c.what == "path" then
		if pick ~= "Guard" and pick ~= "Archer" then return false end
		h.path = pick; for _, u in h.army do u.kind = pick; self:setStats(u, true); self:emit("morph", { id = u.id, kind = pick }) end
	else
		if not C.Boons[pick] then return false end
		h.boons[pick] = true
	end
	h.card = nil; self:emit("chose", { id = h.id, what = c.what, pick = pick }); return true
end
function Sim:shareXp(x, z, team, n)
	for _, h in self.heroes do if h.team == team and h.alive and (h.x - x) ^ 2 + (h.z - z) ^ 2 <= C.Hero.ShareRadius ^ 2 then self:gainXp(h, n) end end
end
function Sim:teamUp()
	for _, h in self.heroes do local best, bq = nil, nil
		if h.alive and self.t - (h.fightAt or -99) <= C.Team.Fight then for _, o in self.heroes do
			if o ~= h and o.team == h.team and o.alive and self.t - (o.fightAt or -99) <= C.Team.Fight then local q = d2(h, o); local r = h.buddy and C.Team.Leave or C.Team.Radius
				if q <= r * r and (not bq or q < bq) then best, bq = o, q end end end end
		local id = best and best.id or nil
		if id ~= h.buddy then h.buddy = id; self:emit("team", { id = h.id, buddy = id or 0 }) end end
end
function Sim:damage(src, u, n, how)
	if not u.alive or self.over then return end
	local from = src and not src.core and (src.hero and src or src.owner); if from then from.fightAt = self.t; (u.hero and u or u.owner).fightAt = self.t
		if not src.hero and from.buddy then n *= C.Team.Damage end end
	if u.block and how ~= "ability" then u.block = false; self:emit("block", { id = u.id }); return end
	if src and how == "shot" then for _, h in self.heroes do local w = h.wall
		if w and h.team == u.team then
			local a = (src.x - w.x) * w.nx + (src.z - w.z) * w.nz; local b = (u.x - w.x) * w.nx + (u.z - w.z) * w.nz
			if a * b < 0 then local f = a / (a - b); local ix, iz = src.x + (u.x - src.x) * f, src.z + (u.z - src.z) * f
				if math.abs((ix - w.x) * -w.nz + (iz - w.z) * w.nx) <= C.Bram.E.Width / 2 then self:emit("wallhit", { x = ix, z = iz }); return end end
		end end end
	if src and not src.hero and not src.core and u.hero then n *= C.Army.HeroDamageFactor end
	u.hp -= n; u.tookAt = self.t
	self:emit("hit", { id = u.id, n = math.floor(n + .5), by = src and (src.hero and src.id or src.owner and src.owner.id) or 0 })
	if u.hp <= 0 then self:kill(u, src) end
end
function Sim:kill(u, src)
	u.alive = false; u.hp = 0
	local by = src and (src.hero and src or src.owner)
	if by then by.kills += 1 end
	if u.hero then
		self.stats.heroDeaths += 1; u.respawnAt = self.t + C.Hero.Respawn[math.min(u.level, #C.Hero.Respawn)]; u.dash = nil; u.wall = nil
		self:shareXp(u.x, u.z, 3 - u.team, C.Hero.XpHero)
		self:emit("down", { id = u.id, by = by and by.id or 0, back = u.respawnAt - self.t, hx = (u.team == 1 and -1 or 1) * C.Map.SpawnX, hz = (u.slot - 2) * 14 })
	else
		self.stats.deaths += 1; self:shareXp(u.x, u.z, 3 - u.team, C.Hero.XpTroop[u.rank])
		self:remove(u); self:emit("die", { id = u.id, by = by and by.id or 0, rank = u.rank })
	end
end
function Sim:remove(u)
	u.alive = false; self.byId[u.id] = nil
	local a = u.owner.army; local i = table.find(a, u); if i then table.remove(a, i) end
end
function Sim:damageCore(core, n, by)
	if self.frenzy then n *= C.Core.FrenzyDamage end
	if self.over then return end
	n = math.min(n, core.budget); if n <= 0 then return end
	core.budget -= n; core.hp -= n; core.lastHit = self.t; if by then by.coreDamage += n end
	if core.hp <= 0 then core.hp = 0; self:finish(3 - core.team, "core") end
end
function Sim:finish(team, why)
	if self.over then return end
	self.over = true; self.winner = team; self.why = why
	local best = {}; for _, h in self.heroes do best[tostring(h.id)] = { name = h.name, best = h.best, kills = h.kills, team = h.team, uid = h.uid } end
	self:emit("over", { winner = team, why = why, best = best })
end
function Sim:canMerge(h, lowest)
	local n = { 0, 0, 0, 0 }; for _, u in h.army do n[u.rank] += 1 end
	local a, b, st = 3, 1, -1; if lowest then a, b, st = 1, 3, 1 end
	for r = a, b, st do if n[r] >= 3 and not (r == 3 and n[4] >= 1) then return r end end
	return nil
end
function Sim:merge(h, auto)
	if not h.alive and not auto then return false end
	local r = self:canMerge(h, auto); if not r then return false end
	local pick = {}; for _, u in h.army do if u.rank == r then table.insert(pick, u) end end
	table.sort(pick, function(a, b) local p, q = d2(a, h), d2(b, h); if p == q then return a.id < b.id end; return p < q end)
	local x, z, ids = 0, 0, {}
	for i = 1, 3 do local u = pick[i]; x += u.x / 3; z += u.z / 3; ids[i] = u.id; self:remove(u) end
	local u = self:addTroop(h, r + 1, x, z); h.best = math.max(h.best, r + 1); self.stats.merges += 1
	if auto then self.stats.autoMerges += 1 end
	if r == 3 then self.stats.titans += 1; self.stats.firstTitan = self.stats.firstTitan or self.t end
	self:emit("merge", { from = ids, id = u.id, rank = r + 1, x = x, z = z, owner = h.id, auto = auto or false })
	if not auto then
		for _, e in self.list do if e.alive and (e.x - x) ^ 2 + (e.z - z) ^ 2 <= (C.Merge.Radius + e.r) ^ 2 then
			if e.team == h.team then e.hp = math.min(e.maxHp, e.hp + e.maxHp * C.Merge.Heal) else self:push(e, e.x - x, e.z - z, C.Merge.Push) end
		end end
	end
	return true
end
function Sim:push(e, dx, dz, n)
	if e.rank == 4 then return end
	local l = math.max(.01, math.sqrt(dx * dx + dz * dz)); e.px += dx / l * n * 5; e.pz += dz / l * n * 5
	if e.uid then self:emit("shove", { id = e.id, x = dx / l * n, z = dz / l * n }) end
end
function Sim:power(h) return 1 + C.Hero.Growth * (h.level - 1) end
function Sim:use(h, slot, dx, dz)
	local a = C.Bram[slot]
	if type(slot) ~= "string" or (slot ~= "Q" and slot ~= "E" and slot ~= "R") or not h.alive or self.over or h.level < a.Level or h.cds[slot] > 0 or h.dash then return false end
	local l = math.sqrt(dx * dx + dz * dz); if l < .01 or l ~= l or l == math.huge then dx, dz, l = h.fx, h.fz, 1 end
	dx /= l; dz /= l; h.fx, h.fz = dx, dz
	h.cds[slot] = a.Cooldown * (h.boons.Quick and C.Boons.Quick.Cooldown or 1)
	self:emit("cast", { id = h.id, slot = slot, x = h.x, z = h.z, dx = dx, dz = dz, cd = h.cds[slot] })
	if slot == "Q" then
		local cosA = math.cos(math.rad(a.HalfAngle)); local n = a.Damage * self:power(h)
		local hit = {}
		self:near(h.x, h.z, a.Range, function(e, q) if e.team ~= h.team then local L = math.sqrt(q); if L < 3 or ((e.x - h.x) * dx + (e.z - h.z) * dz) / L >= cosA then table.insert(hit, e) end end end)
		for _, e in hit do self:damage(h, e, n * (e.hero and 1 or C.Bram.TroopFactor), "ability"); if e.alive then self:push(e, dx, dz, a.Push) end end
		local c = self.cores[3 - h.team]; if dist(h, c) < a.Range + c.r then self:damageCore(c, n, h) end
	elseif slot == "E" then h.wall = { x = h.x + dx * a.Ahead, z = h.z + dz * a.Ahead, nx = dx, nz = dz, untilT = self.t + a.Time }
	else h.dash = { dx = dx, dz = dz, untilT = self.t + a.Time, hit = {} } end
	return true
end
-- solid things troops may not stand inside: rocks, barracks and Core stands
local Solid, Around = {}, {}
for _, k in C.Map.Rocks do table.insert(Solid, k); table.insert(Around, k) end
for _, sx in { -1, 1 } do table.insert(Solid, { sx * C.Map.CoreX, 0, C.Core.Radius + .5 })
	for _, sz in { -1, 1 } do local b = { sx * C.Map.BarracksX, sz * C.Map.BarracksZ, 7.2 }; table.insert(Solid, b); table.insert(Around, b) end end
local function fix(e)
	local r = e.r
	e.x = math.clamp(e.x, -C.Match.HalfX + r, C.Match.HalfX - r); e.z = math.clamp(e.z, -C.Match.HalfZ + r, C.Match.HalfZ - r)
	for _, k in Solid do local dx, dz = e.x - k[1], e.z - k[2]; local m = k[3] + math.min(r, 2.5); local q = dx * dx + dz * dz
		if q < m * m then local l = math.sqrt(q); if l < .01 then dx, dz, l = 1, 0, 1 end; e.x = k[1] + dx / l * m; e.z = k[2] + dz / l * m end end
end
function Sim:walk(e, gx, gz, speed, dt, stop)
	local dx, dz = gx - e.x, gz - e.z; local l = math.sqrt(dx * dx + dz * dz)
	if l <= (stop or .6) then return true end
	dx /= l; dz /= l
	for _, k in Around do -- steer round a rock that blocks the way
		local rx, rz = k[1] - e.x, k[2] - e.z; local along = rx * dx + rz * dz; local m = k[3] + math.min(e.r, 2.5) + 1
		if along > 0 and along < math.min(l, 16 + k[3]) then local side = rx * -dz + rz * dx
			if math.abs(side) < m then local w = (m - math.abs(side)) / m * 1.6; local sg = (side > .01 or (side >= -.01 and e.team == 1)) and -1 or 1; dx, dz = dx + -dz * sg * w, dz + dx * sg * w end end
	end
	local n = math.sqrt(dx * dx + dz * dz); dx /= n; dz /= n
	local st = math.min(l, speed * dt)
	if e.rank ~= 4 then for _, h in self.heroes do local w = h.wall
		if w and h.team ~= e.team then local a = (e.x - w.x) * w.nx + (e.z - w.z) * w.nz; local into = dx * w.nx + dz * w.nz
			if a * into < 0 and math.abs(a) < 1.2 + e.r + st and math.abs((e.x - w.x) * -w.nz + (e.z - w.z) * w.nx) <= C.Bram.E.Width / 2 then dx -= w.nx * into; dz -= w.nz * into end end end end
	e.x += dx * st; e.z += dz * st; e.fx, e.fz = dx, dz; fix(e)
	return false
end
function Sim:strike(e, t, dt)
	e.cd -= dt; local dx, dz = t.x - e.x, t.z - e.z; local l = math.max(.01, math.sqrt(dx * dx + dz * dz)); e.fx, e.fz = dx / l, dz / l
	if e.cd > 0 then return end
	e.cd = e.every or C.Hero.Every; e.seq = (e.seq + 1) % 16
	local n = e.hero and C.Hero.Dps * self:power(e) * C.Hero.Every or e.dps * e.every * (e.owner.boons.Sticks and C.Boons.Sticks.Damage or 1)
	if e.rank == 4 then e.stomp = { x = t.x, z = t.z, at = self.t + C.Titan.Warn, n = n, main = t }; self:emit("warn", { x = t.x, z = t.z, r = C.Titan.Radius, time = C.Titan.Warn, team = e.team }); return end
	if e.ranged then self:emit("shot", { id = e.id, x = t.x, z = t.z }) end
	if t.core then self:damageCore(t, n, e.hero and e or e.owner) else self:damage(e, t, n, e.ranged and "shot" or "hit") end
end
function Sim:findTarget(e, r, cx, cz, leash)
	local best, bq
	self:near(e.x, e.z, r, function(o, q) if o.team ~= e.team and (not leash or (o.x - cx) ^ 2 + (o.z - cz) ^ 2 <= leash * leash) then
		q = (math.max(0, math.sqrt(q) - o.r)) ^ 2; if not bq or q < bq or (q == bq and o.id < best.id) then best, bq = o, q end end end)
	return best
end
function Sim:troop(e, dt)
	local h = e.owner; local foe = self.cores[3 - e.team]
	if e.stomp then if self.t >= e.stomp.at then local s = e.stomp; e.stomp = nil; self:emit("stomp", { x = s.x, z = s.z, r = C.Titan.Radius })
			local hit = {}; self:near(s.x, s.z, C.Titan.Radius, function(o) if o.team ~= e.team then table.insert(hit, o) end end)
			for _, o in hit do self:damage(e, o, s.n * (o == s.main and 1 or C.Titan.Splash), "hit") end
			if (foe.x - s.x) ^ 2 + (foe.z - s.z) ^ 2 < (C.Titan.Radius + foe.r) ^ 2 then self:damageCore(foe, s.n, h) end end; return end
	e.think -= dt
	local t = e.target
	local free = h.charge or not h.alive
	if t and (not t.alive or (not free and d2(t, h) > (C.Army.Chase + 12) ^ 2)) then t = nil; e.target = nil end
	if e.think <= 0 then e.think = .4
		t = free and self:findTarget(e, math.max(18, e.range + 2)) or self:findTarget(e, math.max(C.Army.Chase, e.range), h.x, h.z, C.Army.Chase + 8)
		if not t and (h.charge and dist(e, foe) < 40 or (not free and dist(h, foe) < C.Army.Chase)) then t = foe end
		e.target = t end
	if t then local gap = dist(e, t) - e.r - t.r; if gap > e.range then self:walk(e, t.x, t.z, e.speed, dt) else self:strike(e, t, dt) end; return end
	e.cd = math.max(0, e.cd - dt)
	if h.charge then self:walk(e, foe.x, foe.z + math.clamp(e.z, -14, 14), e.speed, dt, 6)
	elseif h.alive then
		local i = table.find(h.army, e) or 1; local a = i * 2.4; local R = 3.2 + 2.1 * math.sqrt(i) + (e.rank >= 3 and e.r or 0)
		local gx, gz = h.x - h.fx * 5 + math.cos(a) * R * (h.team == 1 and 1 or -1), h.z - h.fz * 5 + math.sin(a) * R; local far = d2(e, h) > 22 * 22
		self:walk(e, gx, gz, e.speed * (far and C.Army.CatchUp or 1), dt, 1.2)
	end
end
function Sim:heroStep(h, dt)
	for k, v in h.cds do h.cds[k] = math.max(0, v - dt) end
	if h.card and self.t >= h.card.untilT then self:choose(h, h.card.what == "path" and "Guard" or "Sticks") end
	if self.t >= h.spawnAt then h.spawnAt = self.t + (self.frenzy and C.Match.FrenzySpawn or C.Army.SpawnEvery)
		for _ = 1, C.Army.SpawnCount do while #h.army >= self:cap(h) and self:merge(h, true) do end
			if #h.army < self:cap(h) then self:addTroop(h, 1) end end end
	self:gainXp(h, C.Hero.XpPerSecond * dt)
	local side = h.team == 1 and -1 or 1
	if not h.alive then if self.t >= h.respawnAt then h.alive = true; h.hp = h.maxHp; h.x = side * C.Map.SpawnX; h.z = (h.slot - 2) * 14; h.fx = -side; h.fz = 0; h.px = 0; h.pz = 0; self:emit("back", { id = h.id, x = h.x, z = h.z }) end; return end
	if h.wall and self.t >= h.wall.untilT then h.wall = nil end
	local own = self.cores[h.team]
	if dist(h, own) < C.Hero.HomeRadius and self.t - h.tookAt > 2 then h.hp = math.min(h.maxHp, h.hp + h.maxHp * C.Hero.HomeHeal * dt) end
	local D = h.dash
	if D then local a = C.Bram.R; if not h.uid then h.x += D.dx * a.Length / a.Time * dt; h.z += D.dz * a.Length / a.Time * dt; fix(h) end
		local hit = {}; self:near(h.x + D.dx * 2, h.z + D.dz * 2, a.Width / 2, function(e) if e.team ~= h.team then table.insert(hit, e) end end)
		for _, e in hit do if not D.hit[e.id] then D.hit[e.id] = true; self:damage(h, e, a.Damage * self:power(h) * (e.hero and 1 or C.Bram.TroopFactor), "ability") end; if e.alive and e.rank ~= 4 and not e.uid then e.x += D.dx * 26 * dt; e.z += D.dz * 26 * dt; fix(e) end end
		local c = self.cores[3 - h.team]; if not D.core and dist(h, c) < a.Width / 2 + c.r + 2 then D.core = true; self:damageCore(c, a.Damage * self:power(h), h) end
		if self.t >= D.untilT then h.dash = nil end; return end
	local t = self:findTarget(h, C.Hero.Range); local c = self.cores[3 - h.team]
	if not t and dist(h, c) < C.Hero.Range + c.r + h.r then t = c end
	if t then local fx, fz = h.fx, h.fz; self:strike(h, t, dt); if h.uid then h.fx, h.fz = fx, fz end else h.cd = math.max(0, h.cd - dt) end
end
function Sim:step(dt)
	if self.over then return end
	self.t += dt
	if not self.frenzy and self.t >= C.Match.FrenzyAt then self.frenzy = true; for _, h in self.heroes do h.spawnAt = math.min(h.spawnAt, self.t + C.Match.FrenzySpawn) end; self:emit("frenzy") end
	self:rebuildGrid(); self:teamUp()
	for _, c in self.cores do c.budget = C.Core.MaxLossPerSecond * dt
		if not self.frenzy and self.t - c.lastHit > C.Core.RepairDelay then c.hp = math.min(C.Core.Health, c.hp + C.Core.RepairPerSecond * dt) end
		c.pulse -= dt
		if c.pulse <= 0 and not self.frenzy then c.pulse = C.Core.PulseEvery; local hit = {}
			self:near(c.x, c.z, C.Core.PulseRadius, function(e) if e.team ~= c.team then table.insert(hit, e) end end)
			if #hit > 0 then self:emit("pulse", { team = c.team }); for _, e in hit do self:damage(c, e, C.Core.PulseDamage, "pulse") end end end
	end
	self.flip = not self.flip; local count = #self.list
	for k = 1, count do local e = self.list[self.flip and k or count + 1 - k]
		if self.over then break end
		if e.hero then self:heroStep(e, dt) elseif e.alive then self:troop(e, dt) end end
	local keep = {}
	for _, e in self.list do if e.alive or e.hero then keep[#keep + 1] = e end end
	self.list = keep
	for _, e in keep do if e.alive and not e.uid then
		if e.px ~= 0 or e.pz ~= 0 then e.x += e.px * dt; e.z += e.pz * dt; e.px *= .55; e.pz *= .55; if math.abs(e.px) + math.abs(e.pz) < .5 then e.px = 0; e.pz = 0 end end
		if not e.hero then self:near(e.x, e.z, e.r + 1, function(o) if o ~= e and not o.hero then local dx, dz = e.x - o.x, e.z - o.z; local m = (e.r + o.r) * .9; local q = dx * dx + dz * dz
			if q < m * m then local l = math.sqrt(q); if l < .05 then dx, dz, l = self.rng:NextNumber(-1, 1), self.rng:NextNumber(-1, 1), 1 end; local p = (m - l) * .35; e.x += dx / l * p; e.z += dz / l * p end end end) end
		fix(e)
	end end
	if self.t >= C.Match.Length and not self.over then local a, b = self.cores[1].hp, self.cores[2].hp; self:finish(a > b and 1 or b > a and 2 or 0, "time") end
end
return Sim
