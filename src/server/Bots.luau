--!nonstrict
-- Computer players. They only press the same buttons a person has.
local RS = game:GetService("ReplicatedStorage")
local C = require(script.Parent:FindFirstChild("Config") or RS:WaitForChild("Shared"):WaitForChild("Config"))
local Bots = {}
local function strength(sim, x, z, r, team) local n = 0; sim:near(x, z, r, function(e) if e.team == team then n += e.hero and 3 or C.Merge.Mult[e.rank] end end); return n end
function Bots.step(sim, h, dt)
	if not h.alive or h.uid or sim.over then return end
	local L = C.Bots[h.skill or "Gentle"]; local rng = sim.rng; local b = h.brain
	if not b then b = { think = rng:NextNumber(0, 1), mergeAt = nil, lane = (h.slot - 2) * 38, gx = h.x, gz = h.z }; h.brain = b end
	if sim:canMerge(h) then b.mergeAt = b.mergeAt or sim.t + rng:NextNumber(L.MergeWait[1], L.MergeWait[2]); if sim.t >= b.mergeAt then b.mergeAt = nil; sim:merge(h) end else b.mergeAt = nil end
	if h.card and h.card.untilT - sim.t < C.Cards.Time - 1 - L.React then
		local o = h.card.what == "path" and { "Guard", "Archer" } or { "Bunk", "Quick", "Sticks" }; sim:choose(h, o[rng:NextInteger(1, #o)]) end
	b.think -= dt
	if b.think <= 0 then
		b.think = L.React * rng:NextNumber(.8, 1.3)
		local side = h.team == 1 and 1 or -1; local own, foe = sim.cores[h.team], sim.cores[3 - h.team]
		local target = sim:findTarget(h, 34); local mine, theirs = strength(sim, h.x, h.z, 26, h.team), strength(sim, h.x, h.z, 30, 3 - h.team)
		if h.hp < h.maxHp * .25 then b.retreat = true elseif h.hp > h.maxHp * .8 then b.retreat = false end
		local threat = nil; if sim.t - own.lastHit < 4 then threat = own end
		h.charge = false
		if b.retreat then b.gx, b.gz = own.x + side * 9, (h.slot - 2) * 10
		elseif threat and math.abs(h.x - own.x) < 120 and h.slot == 1 then b.gx, b.gz = own.x + side * 10, rng:NextNumber(-10, 10)
		elseif target then
			local brave = mine > theirs * (sim.frenzy and .45 or .7); b.gx, b.gz = target.x - side * (brave and 5 or 20), target.z
			local dx, dz = target.x - h.x, target.z - h.z; local gap = math.sqrt(dx * dx + dz * dz)
			if rng:NextNumber() < L.Aim then
				if gap < C.Bram.Q.Range and h.cds.Q <= 0 then sim:use(h, "Q", dx, dz)
				elseif h.level >= 4 and gap < 26 and h.cds.R <= 0 and theirs > 8 then sim:use(h, "R", dx, dz)
				elseif h.level >= 2 and h.cds.E <= 0 and h.hp < h.maxHp * .6 and gap < 30 then sim:use(h, "E", dx, dz) end end
		else
			local total = 0; for _, u in h.army do total += C.Merge.Mult[u.rank] end
			if total > 4 + sim.t / 25 or sim.frenzy then b.gx, b.gz = foe.x - side * 11, 0; if math.abs(h.x - foe.x) > 45 then b.gz = sim.frenzy and 0 or b.lane; end; if math.abs(h.x - foe.x) < 60 then h.charge = true end
			else b.gx, b.gz = -side * 10 + rng:NextNumber(-6, 6), b.lane * .6 end end
	end
	if not h.dash then sim:walk(h, b.gx, b.gz, C.Hero.Speed, dt, 1.5) end
end
return Bots
