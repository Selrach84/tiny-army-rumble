--!nonstrict
-- Everything on the screen. Sizes scale with the screen, and buttons stay thumb-sized.
local Players = game:GetService("Players"); local Tween = game:GetService("TweenService"); local UIS = game:GetService("UserInputService")
local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config")); local Fx = require(script.Parent.Fx)
local Hud = {}; local RGB = Color3.fromRGB; local FONT = Enum.Font.FredokaOne
local INK, WHITE, YEL, BLU = RGB(38, 34, 56), RGB(255, 255, 255), RGB(255, 196, 40), RGB(60, 138, 246)
local gui = Instance.new("ScreenGui"); gui.Name = "Hud"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = false; gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local function new(class, props, parent) local o = Instance.new(class); for k, v in props do o[k] = v end; o.Parent = parent or gui; return o end
local function round(o, r) new("UICorner", { CornerRadius = r or UDim.new(0, 14) }, o); return o end
local function edge(o, c, t) return new("UIStroke", { Color = c or INK, Thickness = t or 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) end
local function text(parent, s, props) local t = new("TextLabel", { BackgroundTransparency = 1, Font = FONT, Text = s, TextColor3 = WHITE, TextScaled = true, Size = UDim2.fromScale(1, 1) }, parent); for k, v in props or {} do t[k] = v end; new("UIStroke", { Color = INK, Thickness = 2 }, t); return t end
local scales = {}; local function scaled(o) local s = new("UIScale", {}, o); table.insert(scales, s); return o end
local function resize() local v = workspace.CurrentCamera.ViewportSize; local k = math.clamp(math.min(v.Y / 720, v.X / 1000), .64, 1.5); for _, s in scales do s.Scale = k end; Hud.k = k; if Hud.place then Hud.place() end end
-- top: timer and Cores, level with the Roblox menu buttons
local topGui = Instance.new("ScreenGui"); topGui.Name = "HudTop"; topGui.ResetOnSpawn = false; topGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets; topGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; topGui.Parent = gui.Parent
local top = scaled(new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 5), Size = UDim2.fromOffset(510, 62), BackgroundTransparency = 1 }, topGui))
local clock = edge(round(new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromScale(.5, 0), Size = UDim2.fromOffset(110, 54), BackgroundColor3 = INK }, top)), WHITE, 3).Parent
local clockT = text(clock, "5:00", { Size = UDim2.fromScale(.86, .74), Position = UDim2.fromScale(.07, .13) })
local cores = {}
for i = 1, 2 do local f = edge(round(new("Frame", { AnchorPoint = Vector2.new(i == 1 and 1 or 0, 0), Position = UDim2.new(.5, i == 1 and -62 or 62, 0, 8), Size = UDim2.fromOffset(188, 36), BackgroundColor3 = INK, ClipsDescendants = true }, top)), INK, 4).Parent
	local b = round(new("Frame", { BackgroundColor3 = i == 1 and YEL or BLU, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), AnchorPoint = Vector2.new(i == 1 and 1 or 0, 0), Position = UDim2.fromScale(i == 1 and 1 or 0, 0) }, f)); cores[i] = { b = b, t = text(f, "CORE", { Size = UDim2.fromScale(.9, .7), Position = UDim2.fromScale(.05, .15) }) } end
-- bottom left: hero
local hero = scaled(new("Frame", { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -10), Size = UDim2.fromOffset(330, 66), BackgroundTransparency = 1 }))
local lvl = edge(round(new("Frame", { Size = UDim2.fromOffset(60, 60), BackgroundColor3 = RGB(126, 92, 220) }, hero), UDim.new(.5, 0)), WHITE, 3).Parent; local lvlT = text(lvl, "1", { Size = UDim2.fromScale(.7, .7), Position = UDim2.fromScale(.15, .15) })
local hpF = edge(round(new("Frame", { Position = UDim2.fromOffset(68, 6), Size = UDim2.fromOffset(258, 28), BackgroundColor3 = INK, ClipsDescendants = true }, hero))).Parent; local hpB = round(new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(88, 208, 110), BorderSizePixel = 0 }, hpF)); local hpT = text(hpF, "", { Size = UDim2.fromScale(1, .74), Position = UDim2.fromScale(0, .13) })
local armyT = text(hero, "Army 4 / 8", { Position = UDim2.fromOffset(72, 38), Size = UDim2.fromOffset(250, 24), TextXAlignment = Enum.TextXAlignment.Left })
-- right: buttons
local pad = scaled(new("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12), Size = UDim2.fromOffset(330, 300), BackgroundTransparency = 1 }))
local function button(x, y, d, color, label, sub) local b = new("TextButton", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(d, d), BackgroundColor3 = color, Text = "", AutoButtonColor = false }, pad); round(b, UDim.new(.5, 0)); local st = edge(b, WHITE, 4)
	local t = text(b, label, { Size = UDim2.fromScale(.8, .34), Position = UDim2.fromScale(.1, .33) }); local k = text(b, sub or "", { Size = UDim2.fromScale(.5, .2), Position = UDim2.fromScale(.25, .7), TextTransparency = .1 }); local sc = new("UIScale", {}, b)
	b.MouseButton1Down:Connect(function() sc.Scale = .9; Tween:Create(sc, TweenInfo.new(.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play() end); return { b = b, t = t, k = k, st = st, sc = sc, color = color } end
local B = { merge = button(262, 232, 128, RGB(255, 128, 60), "MERGE", "Space"), Q = button(142, 256, 84, RGB(84, 150, 240), "SLAM", "Q"), E = button(160, 160, 84, RGB(70, 190, 140), "BLOCK", "E"), R = button(250, 106, 88, RGB(190, 90, 230), "CHARGE", "R"), mode = button(48, 270, 74, RGB(90, 84, 120), "FOLLOW", "F") }
Hud.buttons = B
for _, s in { "Q", "E", "R" } do local b = B[s]; b.cd = text(b.b, "", { Size = UDim2.fromScale(.7, .7), Position = UDim2.fromScale(.15, .15), ZIndex = 3 }); b.ready = 0 end
local banner = scaled(new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .2), Size = UDim2.fromOffset(380, 42), BackgroundTransparency = 1 })); local bannerT = text(banner, "", { TextTransparency = 1 }); local bannerS = bannerT:FindFirstChildOfClass("UIStroke"); bannerS.Transparency = 1; bannerS.Thickness = 3
local bannerN = 0
function Hud.banner(s, color, time) bannerN += 1; local n = bannerN; bannerT.Text = s; bannerT.TextColor3 = color or WHITE; bannerT.TextTransparency = 0; bannerS.Transparency = 0; Hud.place(); banner.Size = UDim2.fromOffset(300, 34); Tween:Create(banner, TweenInfo.new(.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(380, 42) }):Play()
	task.delay(time or 1.8, function() if n == bannerN then Tween:Create(bannerT, TweenInfo.new(.3), { TextTransparency = 1 }):Play(); Tween:Create(bannerS, TweenInfo.new(.3), { Transparency = 1 }):Play() end end) end
local hint = scaled(new("Frame", { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -96), Size = UDim2.fromOffset(330, 36), BackgroundColor3 = INK, BackgroundTransparency = .15, Visible = false })); round(hint); local hintT = text(hint, "", { Size = UDim2.fromScale(.92, .64), Position = UDim2.fromScale(.04, .18) })
local cards, ko
function Hud.hint(s) hint.Visible = s ~= nil and not cards.Visible; hintT.Text = s or "" end
-- cards
cards = scaled(new("Frame", { Name = "Cards", AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 74), Size = UDim2.fromOffset(500, 78), BackgroundTransparency = 1, Visible = false }, topGui)); local cardTitle = text(cards, "", { Size = UDim2.new(1, 0, 0, 15) }); local cardBox = new("Frame", { Name = "Box", Position = UDim2.fromOffset(0, 17), Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1 }, cards); new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 8) }, cardBox)
local timer = round(new("Frame", { Position = UDim2.fromOffset(110, 74), Size = UDim2.fromOffset(280, 4), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, cards))
local info = { path = { title = "Choose your army!", { "Guard", "SHIELDS", "Tough. Blocks first hit", RGB(120, 130, 160) }, { "Archer", "ARCHERS", "Hits from far away", RGB(110, 180, 90) } }, boon = { title = "Pick a power!", { "Bunk", "EXTRA BUNK", "2 more troops", RGB(240, 150, 60) }, { "Quick", "QUICK HANDS", "Faster abilities", RGB(84, 150, 240) }, { "Sticks", "POINTY STICKS", "Army hits harder", RGB(220, 84, 96) } } }
function Hud.cards(what, time, onPick)
	for _, c in cardBox:GetChildren() do if c:IsA("TextButton") then c:Destroy() end end; cards.Visible = what ~= nil; Hud.place(); if not what then return end
	local d = info[what]; cardTitle.Text = d.title
	for i, o in ipairs(d) do local b = new("TextButton", { Name = "Card" .. i, Size = UDim2.fromOffset(146, 54), BackgroundColor3 = o[4], BackgroundTransparency = .1, Text = "", AutoButtonColor = true, LayoutOrder = i }, cardBox); round(b, UDim.new(0, 12)); edge(b, WHITE, 2); text(b, o[2], { Size = UDim2.fromScale(.84, .4), Position = UDim2.fromScale(.08, .1) }); text(b, o[3], { Size = UDim2.fromScale(.88, .3), Position = UDim2.fromScale(.06, .57) }); text(b, tostring(i), { Size = UDim2.fromScale(.1, .24), Position = UDim2.fromScale(.02, .04) }); b.Activated:Connect(function() Fx.sound("click"); onPick(o[1]) end) end
	timer.Size = UDim2.fromOffset(280, 4); Hud.place(); Tween:Create(timer, TweenInfo.new(time, Enum.EasingStyle.Linear), { Size = UDim2.fromOffset(0, 4) }):Play()
end
function Hud.place() local k = Hud.k or 1; local y = math.max(3, 8 + 60 * k - (gui.AbsolutePosition.Y - topGui.AbsolutePosition.Y)); cards.Position = UDim2.new(.5, 0, 0, 7 + 55 * k); banner.Position = cards.Visible and UDim2.new(.5, 0, 1, (ko and ko.Visible and -190 or -112) * k) or UDim2.new(.5, 0, 0, y + 14 * k) end
function Hud.cardAt(what, i) local d = info[what]; return d and d[i] and d[i][1] end
-- end screen
local fin = scaled(new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromOffset(600, 420), BackgroundColor3 = INK, BackgroundTransparency = .08, Visible = false, ZIndex = 5 })); round(fin, UDim.new(0, 26)); edge(fin, WHITE, 5); local finT = text(fin, "", { Size = UDim2.fromScale(.9, .2), Position = UDim2.fromScale(.05, .04) }); local rows = new("Frame", { Position = UDim2.fromScale(.06, .27), Size = UDim2.fromScale(.88, .5), BackgroundTransparency = 1 }, fin); new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, rows)
local again = new("TextButton", { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -14), Size = UDim2.fromOffset(330, 60), BackgroundColor3 = RGB(88, 208, 110), Text = "" }, fin); round(again); edge(again, WHITE, 4); local againT = text(again, "PLAY AGAIN", { Size = UDim2.fromScale(.86, .66), Position = UDim2.fromScale(.07, .17) })
again.Activated:Connect(function() Fx.sound("click"); fin.Visible = false end)
function Hud.finish(d, team, me)
	if not d then fin.Visible = false; return end
	for _, c in rows:GetChildren() do if c:IsA("Frame") then c:Destroy() end end
	finT.Text = d.winner == 0 and "SO CLOSE! A TIE" or d.winner == team and "VICTORY!" or "GOOD TRY!"; finT.TextColor3 = d.winner == team and YEL or WHITE
	local l = {}; for id, r in d.best do r.id = tonumber(id); table.insert(l, r) end; table.sort(l, function(a, b) if a.best == b.best then return a.kills > b.kills end; return a.best > b.best end)
	for i, r in l do local f = round(new("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = r.team == 1 and YEL or BLU, BackgroundTransparency = r.id == me and .1 or .65, LayoutOrder = i }, rows), UDim.new(0, 8)); text(f, r.name, { Size = UDim2.fromScale(.42, .74), Position = UDim2.fromScale(.03, .13), TextXAlignment = Enum.TextXAlignment.Left }); text(f, "Biggest: " .. C.Merge.Names[r.best], { Size = UDim2.fromScale(.32, .7), Position = UDim2.fromScale(.44, .15) }); text(f, r.kills .. " popped", { Size = UDim2.fromScale(.2, .7), Position = UDim2.fromScale(.78, .15) }) end
	fin.Visible = true; local ends = os.clock() + C.Match.Restart; task.spawn(function() while fin.Visible and os.clock() < ends do againT.Text = ("PLAY AGAIN  %d"):format(math.ceil(ends - os.clock())); task.wait(.2) end end)
end
ko = scaled(new("Frame", { Name = "Knocked", AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -84), Size = UDim2.fromOffset(340, 78), BackgroundTransparency = 1, Visible = false })); text(ko, "KNOCKED OUT!", { Size = UDim2.fromScale(1, .52), TextColor3 = RGB(255, 110, 100) }); local koT = text(ko, "", { Size = UDim2.fromScale(1, .36), Position = UDim2.fromScale(0, .58) })
local L = game:GetService("Lighting"); local grey = L:FindFirstChild("KnockedGrey") or new("ColorCorrectionEffect", { Name = "KnockedGrey" }, L)
function Hud.knocked(left) -- nil hides it
	local on = left ~= nil; if on then koT.Text = ("Back in %d  -  roam as a spirit!"):format(math.max(1, math.ceil(left))) end
	if ko.Visible ~= on then ko.Visible = on; Hud.place(); Tween:Create(grey, TweenInfo.new(.25), { Saturation = on and -.5 or 0, Brightness = on and -.03 or 0 }):Play() end
end
local quiet = false; local snd = new("TextButton", { Name = "SoundButton", Position = UDim2.new(0, 8, 0, 6), Size = UDim2.fromOffset(104, 34), BackgroundColor3 = INK, BackgroundTransparency = .3, Text = "Sound: ON", Font = FONT, TextSize = 15, TextColor3 = WHITE }); round(snd)
snd.Activated:Connect(function() quiet = not quiet; Fx.mute(quiet); snd.Text = quiet and "Sound: OFF" or "Sound: ON" end)
local test
function Hud.testButton(fn) if test then return end; test = new("TextButton", { Position = UDim2.new(0, 8, .3, 0), Size = UDim2.fromOffset(120, 40), BackgroundColor3 = RGB(60, 60, 60), BackgroundTransparency = .3, Text = "TEST: Titan", Font = FONT, TextSize = 16, TextColor3 = WHITE }); round(test); test.Activated:Connect(fn) end
function Hud.clock(t, frenzy, coreHp) local left = math.max(0, math.ceil(C.Match.Length - t)); clockT.Text = ("%d:%02d"):format(left // 60, left % 60); clock.BackgroundColor3 = frenzy and RGB(220, 60, 80) or INK
	for i = 1, 2 do local f = coreHp[i] / C.Core.Health; cores[i].b.Size = UDim2.fromScale(math.max(0, f), 1); cores[i].t.Text = tostring(coreHp[i]) end end
function Hud.hero(level, hp, dead) lvlT.Text = tostring(level); hpB.Size = UDim2.fromScale(dead and 0 or math.max(.01, hp), 1); hpB.BackgroundColor3 = hp > .5 and RGB(88, 208, 110) or hp > .25 and RGB(255, 180, 60) or RGB(235, 80, 80); hpT.Text = dead or math.ceil(hp * 100) .. "%"
	for _, s in { "Q", "E", "R" } do B[s].open = level >= C.Bram[s].Level end end
function Hud.army(n, cap, rank, have) armyT.Text = ("Army %d / %d"):format(n, cap) .. (Hud.paired and ("   TEAM +%d%%"):format(math.floor((C.Team.Damage - 1) * 100 + .5)) or ""); armyT.TextColor3 = Hud.paired and RGB(255, 240, 150) or WHITE; local on = rank ~= nil; B.merge.on = on; B.merge.rank = rank; B.merge.t.Text = rank == 3 and "TITAN!" or rank and "MERGE" or (have or 0) .. "/3" end
function Hud.mode(charge) B.mode.t.Text = charge and "ATTACK" or "FOLLOW"; B.mode.b.BackgroundColor3 = charge and RGB(230, 70, 80) or B.mode.color; if charge then Hud.modeOn = true else Hud.modeOn = false end end
function Hud.cool(s, t) B[s].ready = os.clock() + t end
function Hud.keys(show) for _, b in B do b.k.Visible = show end end
function Hud.frame()
	local now = os.clock()
	for _, s in { "Q", "E", "R" } do local b = B[s]; local left = b.ready - now; local on = b.open and left <= 0; b.b.BackgroundColor3 = on and b.color or RGB(74, 72, 92); b.st.Transparency = on and 0 or .55; b.t.TextTransparency = (b.open and left > 0) and 1 or on and 0 or .4; b.t:FindFirstChildOfClass("UIStroke").Transparency = b.t.TextTransparency; b.cd.Text = b.open and left > 0 and tostring(math.ceil(left)) or ""; if not b.open then b.t.Text = "LV " .. C.Bram[s].Level else b.t.Text = s == "Q" and "SLAM" or s == "E" and "BLOCK" or "CHARGE" end end
	local m = B.merge; m.b.BackgroundColor3 = m.on and (m.rank == 3 and RGB(255, 200, 40) or m.color) or RGB(74, 72, 92); m.st.Transparency = m.on and 0 or .6; m.t.TextTransparency = m.on and 0 or .5; if m.on then m.b.Rotation = math.sin(now * 9) * 3; m.b.Size = UDim2.fromOffset(128 + math.abs(math.sin(now * 5)) * 12, 128 + math.abs(math.sin(now * 5)) * 12) else m.b.Rotation = 0; m.b.Size = UDim2.fromOffset(128, 128) end
end
resize(); workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
return Hud
