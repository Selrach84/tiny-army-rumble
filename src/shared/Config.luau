--!strict
-- Every adjustable number in the game lives here.
return {
	Match = { Length = 180, FrenzyAt = 90, FrenzySpawn = 3, Restart = 10, Tick = 0.1, TeamSize = 3, HalfX = 110, HalfZ = 60 },
	Map = {
		CoreX = 92, SpawnX = 82, BarracksX = 98, BarracksZ = 24,
		Rocks = { {38,20,7}, {-38,20,7}, {38,-20,7}, {-38,-20,7}, {0,31,9}, {0,-31,9}, {64,36,6}, {-64,36,6}, {64,-36,6}, {-64,-36,6} },
	},
	Core = { Health = 600, MaxLossPerSecond = 75, Radius = 5, PulseEvery = 3, PulseDamage = 60, PulseRadius = 20, RepairDelay = 10, RepairPerSecond = 0, FrenzyDamage = 2.5 },
	Army = { Start = 4, SpawnEvery = 5, SpawnCount = 2, Cap = 8, Speed = 18, CatchUp = 1.6, Chase = 25, HeroDamageFactor = 0.5 },
	Merge = { Mult = { 1, 3.3, 10.9, 32.7 }, Scale = { 1, 1.4, 2, 5 }, Names = { "Recruit", "Veteran", "Champion", "TITAN" }, Heal = 0.15, Radius = 10, Push = 9 },
	Team = { Radius = 22, Leave = 27, Fight = 3, Damage = 1.1 }, -- army hits harder beside a teammate who is also fighting; never stacks, never on the Core
	Titan = { Every = 2.5, Warn = 0.8, Radius = 14, Splash = 0.4, Speed = 13 },
	Troops = {
		Recruit = { Health = 100, Dps = 8, Range = 2.5, Every = 1 },
		Guard = { Health = 170, Dps = 9, Range = 2.5, Every = 1, Block = true },
		Archer = { Health = 90, Dps = 14, Range = 28, Every = 1.2, Ranged = true },
	},
	Hero = {
		Health = 1050, Dps = 36, Range = 6, Every = 0.6, Speed = 16, Growth = 0.08, MaxLevel = 10,
		Respawn = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }, -- seconds out, by level
		 HomeHeal = 0.08, HomeRadius = 24, ShareRadius = 40,
		Xp = { 0, 60, 160, 260, 430, 600, 790, 990, 1190, 1390 },
		XpPerSecond = 2, XpTroop = { 8, 24, 72, 150 }, XpHero = 60,
	},
	Bram = {
		TroopFactor = 3,
		Q = { Level = 1, Cooldown = 7, Damage = 90, Range = 14, HalfAngle = 30, Push = 10 },
		E = { Level = 2, Cooldown = 12, Time = 3, Width = 14, Ahead = 4.5 },
		R = { Level = 4, Cooldown = 50, Damage = 220, Length = 45, Width = 10, Time = 1.5 },
	},
	Cards = { Time = 10, PathLevel = 2, BoonLevel = 3 },
	Boons = { Bunk = { Cap = 2 }, Quick = { Cooldown = 0.88 }, Sticks = { Damage = 1.15 } },
	Bots = {
		Gentle = { React = 1.0, MergeWait = { 3, 8 }, Aim = 0.55 },
		Normal = { React = 0.5, MergeWait = { 1, 4 }, Aim = 0.8 },
		Clever = { React = 0.2, MergeWait = { 0.3, 1.5 }, Aim = 1 },
	},
}
