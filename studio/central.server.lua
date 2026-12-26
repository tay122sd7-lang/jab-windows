--[[
	ساحل الأثرياء | Billionaire Beach Tycoon
	الجزيرة المركزية v2 — سوق حيّ ببضائع حقيقية لكل كشك

	يعمل بعد islands.server.lua (وقبل/بعد الفنادق لا يهم).
	- ممشى حجري بحواف ذهبية يوصل الساحة بالأكشاك والجسور الستة.
	- بضائع مفصّلة على كل كشك: أدوات، بروبس، ملابس، أثاث، ديكور.
	- معرض سيارات رياضية (3 سيارات مفصّلة) أمام كشك السيارات.
	- مقاعد وأحواض ورد حول النافورة، سلاسل إضاءة، أعلام ملوّنة.
	- عربتا آيس كريم وقهوة، بالونات، قوس ترحيب عند السباون.
	- مرسى خشبي بين جسرين + يخت فخم وجت سكي وقارب شراعي.
	أسماء قابلة للأنيميشن لاحقاً: StringBulb, Flag, Yacht*, JetSki.
]]

local Workspace = game:GetService("Workspace")
local map = Workspace:FindFirstChild("Map")
assert(map, "central.server.lua يحتاج تشغيل islands.server.lua أولاً")
local centerFolder = map:FindFirstChild("CentralIsland")
local old = centerFolder:FindFirstChild("CentralDetails")
if old then
	old:Destroy()
end
local root = Instance.new("Folder")
root.Name = "CentralDetails"
root.Parent = centerFolder

local GROUND_Y = 6
local BASE = GROUND_Y + 0.4 -- سطح العشب

local C = {
	Ivory = Color3.fromRGB(248, 243, 232),
	Stone = Color3.fromRGB(214, 202, 180),
	StoneDark = Color3.fromRGB(170, 156, 132),
	Gold = Color3.fromRGB(212, 175, 85),
	GoldLight = Color3.fromRGB(242, 214, 140),
	Bronze = Color3.fromRGB(176, 132, 62),
	Navy = Color3.fromRGB(16, 42, 72),
	Marble = Color3.fromRGB(240, 236, 226),
	MarbleDark = Color3.fromRGB(58, 60, 70),
	Wood = Color3.fromRGB(146, 98, 58),
	WoodDark = Color3.fromRGB(96, 62, 36),
	Leaf = Color3.fromRGB(34, 138, 72),
	LeafDark = Color3.fromRGB(22, 102, 52),
	LeafLight = Color3.fromRGB(74, 172, 92),
	Black = Color3.fromRGB(26, 26, 32),
	Chrome = Color3.fromRGB(205, 210, 216),
	GlassBlue = Color3.fromRGB(90, 180, 215),
	LampGlow = Color3.fromRGB(255, 214, 138),
	Red = Color3.fromRGB(196, 40, 52),
	Pink = Color3.fromRGB(240, 130, 175),
	Teal = Color3.fromRGB(16, 150, 150),
	Purple = Color3.fromRGB(130, 92, 205),
	Orange = Color3.fromRGB(238, 138, 52),
	Yellow = Color3.fromRGB(248, 200, 70),
	Green = Color3.fromRGB(64, 190, 110),
	Blue = Color3.fromRGB(64, 145, 230),
	White = Color3.fromRGB(255, 252, 244),
}
local M = {
	Smooth = Enum.Material.SmoothPlastic,
	Marble = Enum.Material.Marble,
	Glass = Enum.Material.Glass,
	Metal = Enum.Material.Metal,
	Wood = Enum.Material.Wood,
	WoodPlanks = Enum.Material.WoodPlanks,
	Fabric = Enum.Material.Fabric,
	Neon = Enum.Material.Neon,
	Granite = Enum.Material.Granite,
	Concrete = Enum.Material.Concrete,
}

----------------------------------------------------------------------
-- إطار محلي: origin + right(x) + up(y) + fwd(z للخارج من المركز)
----------------------------------------------------------------------
local function makeFrame(origin, angleDeg)
	local a = math.rad(angleDeg)
	local fwd = Vector3.new(math.cos(a), 0, math.sin(a))
	local up = Vector3.new(0, 1, 0)
	local right = up:Cross(fwd)
	local F = { origin = origin, right = right, up = up, fwd = fwd }
	function F.part(name, sx, sy, sz, x, y, z, color, material, opts)
		opts = opts or {}
		local p = Instance.new(opts.class or "Part")
		p.Name = name
		p.Size = Vector3.new(sx, sy, sz)
		local pos = origin + right * x + up * y + fwd * z
		local cf = CFrame.fromMatrix(pos, right, up, fwd)
		if opts.angles then
			cf = cf * CFrame.Angles(opts.angles[1], opts.angles[2], opts.angles[3])
		end
		p.CFrame = cf
		p.Position = cf.Position
		p.Color = color
		p.Material = material or M.Smooth
		p.Anchored = true
		p.CanCollide = opts.collide ~= false
		p.Transparency = opts.transparency or 0
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if opts.shape then
			p.Shape = opts.shape
		end
		p.Parent = opts.parent or root
		return p
	end
	function F.box(name, sx, sy, sz, x, y, z, color, material, opts)
		return F.part(name, sx, sy, sz, x, y, z, color, material, opts)
	end
	-- أسطوانة قائمة افتراضياً
	function F.cyl(name, diameter, height, x, y, z, color, material, opts)
		opts = opts or {}
		opts.shape = Enum.PartType.Cylinder
		opts.angles = opts.angles or { 0, 0, math.rad(90) }
		return F.part(name, height, diameter, diameter, x, y, z, color, material, opts)
	end
	function F.ball(name, diameter, x, y, z, color, material, opts)
		opts = opts or {}
		opts.shape = Enum.PartType.Ball
		if opts.sy or opts.sz then
			return F.part(name, diameter, opts.sy or diameter, opts.sz or diameter, x, y, z, color, material, opts)
		end
		return F.part(name, diameter, diameter, diameter, x, y, z, color, material, opts)
	end
	function F.wedge(name, sx, sy, sz, x, y, z, color, material, yaw)
		return F.part(name, sx, sy, sz, x, y, z, color, material,
			{ class = "WedgePart", angles = { 0, yaw or 0, 0 } })
	end
	-- لوحة نص تواجه المركز (-z محلياً)
	function F.sign(name, sx, sy, x, y, z, text, bg, fg)
		local board = F.box(name, sx, sy, 0.6, x, y, z, bg or C.Navy, M.Smooth)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		gui.Parent = board
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Text = text
		label.TextColor3 = fg or C.White
		label.TextScaled = true
		if Font and Font.fromEnum then
			label.FontFace = Font.fromEnum(Enum.Font.GothamBold)
		end
		label.Parent = gui
		return board
	end
	function F.light(parentPart, color, brightness, range)
		local l = Instance.new("PointLight")
		l.Color = color or Color3.fromRGB(255, 196, 120)
		l.Brightness = brightness or 1.1
		l.Range = range or 24
		l.Shadows = false
		l.Parent = parentPart
		return l
	end
	return F
end

-- إطار عام للجزيرة المركزية كلها (زاوية 0: x شرق، z جنوب)
local G = makeFrame(Vector3.new(0, 0, 0), 0)

local function shrub(F, x, y, z, s, color)
	F.ball("Shrub", 3.4 * s, x, y + 1.5 * s, z, color or C.Leaf)
	F.ball("Shrub", 2.5 * s, x + 1.1 * s, y + 2.5 * s, z + 0.5 * s, C.LeafDark)
	F.ball("Shrub", 2.2 * s, x - 1.2 * s, y + 2.3 * s, z - 0.4 * s, C.LeafLight)
end

local function planter(F, x, z, baseY, big)
	local s = big and 1.4 or 1
	F.cyl("Planter", 3.6 * s, 2.4 * s, x, baseY + 1.2 * s, z, C.MarbleDark, M.Granite)
	F.cyl("PlanterRim", 4 * s, 0.55, x, baseY + 2.4 * s, z, C.Bronze, M.Metal)
	shrub(F, x, baseY + 2.2 * s, z, s)
	local flowerCols = { C.Pink, C.Yellow, C.Red, C.White }
	for i = 1, 6 do
		local ang = i * 1.05
		F.ball("FlowerDot", 0.65, x + math.cos(ang) * 1.7 * s, baseY + 4.2 * s,
			z + math.sin(ang) * 1.7 * s, flowerCols[(i % 4) + 1], M.Neon, { collide = false })
	end
end

----------------------------------------------------------------------
-- 1) الممشى: حلقة حول الساحة + طرق للأكشاك والجسور
----------------------------------------------------------------------
G.cyl("PromenadeGold", 118, 0.5, 0, BASE + 0.1, 0, C.Gold, M.Metal, { collide = false })
G.cyl("Promenade", 114, 0.6, 0, BASE + 0.16, 0, C.Stone, M.Concrete, { collide = false })
-- بلاطات حلقية متناوبة اللون على الممشى
for i = 1, 36 do
	local a = math.rad((i - 1) * 10)
	local F = makeFrame(Vector3.new(0, 0, 0), (i - 1) * 10)
	if i % 2 == 0 then
		F.box("PromenadeTile", 7.5, 0.25, 8, 0, BASE + 0.5, 51.5, C.StoneDark, M.Concrete, { collide = false })
	end
	-- نقطة ذهبية صغيرة على الحافة
	F.cyl("PromenadeDot", 1.1, 0.3, 0, BASE + 0.55, 56.5, C.GoldLight, M.Neon, { collide = false })
	local _ = a
end

local function radialPath(angleDeg, fromR, toR, width)
	local F = makeFrame(Vector3.new(0, 0, 0), angleDeg)
	local len = toR - fromR
	local mid = (fromR + toR) / 2
	F.box("Path", width, 0.55, len, 0, BASE + 0.14, mid, C.Stone, M.Concrete, { collide = false })
	for _, s in ipairs({ -1, 1 }) do
		F.box("PathEdge", 0.8, 0.7, len, s * (width / 2 - 0.4), BASE + 0.2, mid, C.Gold, M.Metal, { collide = false })
	end
	local tiles = math.floor(len / 9)
	for i = 1, tiles do
		local r = fromR + i * 9 - 4.5
		if i % 2 == 0 then
			F.box("PathTile", width - 2.4, 0.2, 4.4, 0, BASE + 0.48, r, C.StoneDark, M.Concrete, { collide = false })
		end
	end
	return F
end
for i = 1, 6 do
	radialPath((i - 1) * 60, 44, 100, 13) -- للجسور
	radialPath((i - 1) * 60 + 30, 44, 63, 15) -- للأكشاك
end

----------------------------------------------------------------------
-- 2) حول النافورة: مقاعد، أحواض، سلاسل إضاءة، أعلام
----------------------------------------------------------------------
for i = 1, 6 do
	local ang = (i - 1) * 60 + 30
	local F = makeFrame(Vector3.new(0, 0, 0), ang)
	-- مقعد يواجه النافورة
	local bx, bz = 0, 19
	F.box("BenchSeat", 9, 0.7, 2.6, bx, BASE + 2.6, bz, C.Wood, M.WoodPlanks)
	F.box("BenchBack", 9, 2.6, 0.6, bx, BASE + 4.4, bz + 1.3, C.Wood, M.WoodPlanks)
	for _, s in ipairs({ -1, 1 }) do
		F.box("BenchLeg", 0.7, 2.4, 2.4, bx + s * 3.9, BASE + 1.2, bz, C.Navy, M.Metal)
		F.ball("BenchOrb", 1, bx + s * 3.9, BASE + 6.1, bz + 1.3, C.Gold, M.Metal)
	end
	planter(F, -9.5, 20, BASE + 0.6, false)
	planter(F, 9.5, 20, BASE + 0.6, false)
end

-- سلاسل إضاءة بين مصابيح الساحة (r=50 عند زوايا الجسور)
local lampPts = {}
for i = 1, 6 do
	local a = math.rad((i - 1) * 60)
	lampPts[i] = Vector3.new(math.cos(a) * 50, BASE + 8.6, math.sin(a) * 50)
end
local bulbCols = { C.LampGlow, C.Pink, C.Teal, C.Yellow }
for i = 1, 6 do
	local p1 = lampPts[i]
	local p2 = lampPts[(i % 6) + 1]
	local bulbs = 13
	for k = 0, bulbs do
		local t = k / bulbs
		local sag = math.sin(t * math.pi) * 5.5
		local pos = p1:Lerp(p2, t) - Vector3.new(0, sag, 0)
		local bulb = G.ball("StringBulb", 0.85, pos.X, pos.Y, pos.Z,
			bulbCols[(k % #bulbCols) + 1], M.Neon, { collide = false })
		if k == math.floor(bulbs / 2) then
			G.light(bulb, Color3.fromRGB(255, 205, 140), 0.9, 30)
		end
		if k < bulbs then
			local t2 = (k + 0.5) / bulbs
			local sag2 = math.sin(t2 * math.pi) * 5.5
			local mid = p1:Lerp(p2, t2) - Vector3.new(0, sag2 + 0.35, 0)
			local segLen = (p2 - p1).Magnitude / bulbs
			local yaw = -math.atan2(p2.Z - p1.Z, p2.X - p1.X)
			G.box("StringWire", segLen + 0.4, 0.14, 0.14, mid.X, mid.Y, mid.Z, C.Black, M.Smooth,
				{ collide = false, angles = { 0, yaw, 0 } })
		end
	end
end

-- أعلام مثلثة ملوّنة على أعمدة حول الممشى
local flagCols = { C.Red, C.Orange, C.Yellow, C.Green, C.Blue, C.Purple }
for i = 1, 12 do
	local ang = (i - 1) * 30 + 15
	local F = makeFrame(Vector3.new(0, 0, 0), ang)
	F.cyl("FlagPole", 0.5, 15, 0, BASE + 7.5, 58, C.Navy, M.Metal)
	F.ball("FlagOrb", 1.1, 0, BASE + 15.4, 58, C.Gold, M.Metal)
	for k = 1, 3 do
		F.wedge("Flag", 3.6 - k * 0.5, 1.7, 0.25, 1.9, BASE + 14 - (k - 1) * 2.1, 58,
			flagCols[((i + k) % #flagCols) + 1], M.Fabric, math.rad(180))
	end
end

----------------------------------------------------------------------
-- 3) قوس الترحيب عند السباون (جنوب الساحة)
----------------------------------------------------------------------
do
	local F = makeFrame(Vector3.new(0, BASE, 44), 90) -- z محلي = جنوب
	for _, s in ipairs({ -1, 1 }) do
		F.box("ArchPillar", 2.6, 15, 2.6, s * 10, 7.5, 0, C.Marble, M.Marble)
		F.box("ArchPillarTrim", 3.2, 1.2, 3.2, s * 10, 1.2, 0, C.Gold, M.Metal)
		F.box("ArchPillarCap", 3.4, 1.4, 3.4, s * 10, 15.4, 0, C.Bronze, M.Metal)
		F.ball("ArchOrb", 2.2, s * 10, 17.4, 0, C.GoldLight, M.Neon, { collide = false })
		planter(F, s * 13.5, 0, 0, true)
	end
	-- قوس من مقاطع
	for k = -4, 4 do
		local t = k / 4
		local x = t * 10
		local y = 16.2 + (1 - t * t) * 4.6
		F.box("ArchTop", 3.4, 1.8, 2.4, x, y, 0, k % 2 == 0 and C.Navy or C.Gold, M.Metal,
			{ angles = { 0, 0, -t * 0.62 } })
	end
	F.sign("WelcomeSign", 19, 4.2, 0, 19.6, -0.4, "أهلاً بك في ساحل الأثرياء ⭐", C.Navy, C.GoldLight)
	F.light(F.ball("ArchGlow", 1.4, 0, 17.6, -1.6, C.LampGlow, M.Neon, { collide = false }),
		Color3.fromRGB(255, 205, 140), 1.2, 34)
end

----------------------------------------------------------------------
-- 4) بضائع الأكشاك الستة
----------------------------------------------------------------------
local SHOP_COLORS = {
	Color3.fromRGB(232, 126, 58), Color3.fromRGB(64, 145, 220),
	Color3.fromRGB(219, 84, 120), Color3.fromRGB(120, 92, 200),
	Color3.fromRGB(46, 174, 120), Color3.fromRGB(230, 180, 60),
}

local function shelfUnit(F, x, z, accent)
	-- رف خلفي بثلاثة مستويات وبضائع ملوّنة
	for _, s in ipairs({ -1, 1 }) do
		F.box("ShelfSide", 0.6, 9, 2.4, x + s * 6.8, 4.5, z, C.WoodDark, M.Wood)
	end
	for level = 0, 2 do
		local y = 1.6 + level * 3.1
		F.box("ShelfBoard", 14.2, 0.5, 2.6, x, y, z, C.Wood, M.WoodPlanks)
		for k = 1, 6 do
			local gx = x - 5.6 + (k - 1) * 2.25
			local col = flagCols[((level * 6 + k) % #flagCols) + 1]
			if (k + level) % 3 == 0 then
				F.cyl("ShelfJar", 1.5, 2.1, gx, y + 1.3, z, col, M.Glass, { transparency = 0.25 })
				F.cyl("ShelfJarLid", 1.6, 0.4, gx, y + 2.55, z, C.Gold, M.Metal)
			elseif (k + level) % 3 == 1 then
				F.box("ShelfBox", 1.8, 2, 1.8, gx, y + 1.25, z, col, M.Smooth)
				F.box("ShelfBoxRibbon", 1.9, 0.45, 1.9, gx, y + 1.9, z, C.White, M.Fabric)
			else
				F.ball("ShelfBall", 1.9, gx, y + 1.2, z, accent, M.Smooth)
			end
		end
	end
end

local function priceTag(F, x, y, z, text)
	F.sign("PriceTag", 4.6, 1.7, x, y, z, text, C.White, C.Navy)
end

-- كشك 1: أدوات
local function toolsStall(F, accent)
	shelfUnit(F, 0, 4.6, accent)
	-- لوح تعليق أدوات خلف الكاونتر
	F.box("Pegboard", 13, 5.5, 0.5, 0, 7.6, 3.1, C.WoodDark, M.Wood)
	for k = 1, 5 do
		local x = -5 + (k - 1) * 2.5
		-- مطرقة / مفتاح / مفك بأشكال مبسطة ملوّنة
		F.box("ToolHandle", 0.55, 3.4, 0.55, x, 7.4, 2.7, flagCols[k], M.Smooth, { angles = { 0, 0, 0.12 } })
		if k % 2 == 1 then
			F.box("ToolHead", 2, 1, 0.8, x + 0.2, 9.2, 2.7, C.Chrome, M.Metal)
		else
			F.cyl("ToolHead", 1.5, 0.7, x + 0.2, 9.2, 2.7, C.Chrome, M.Metal,
				{ angles = { 0, math.rad(90), 0 } })
		end
	end
	-- صندوق عدة أحمر على الكاونتر + دريل
	F.box("Toolbox", 4.6, 2.2, 2.4, -4.6, 6.4, -0.6, C.Red, M.Metal)
	F.box("ToolboxHandle", 2.6, 0.5, 0.6, -4.6, 7.9, -0.6, C.Black, M.Metal)
	F.box("DrillBody", 3, 1.3, 1.3, 1.2, 6.6, -0.8, accent, M.Smooth)
	F.box("DrillGrip", 0.9, 2, 1.1, 0.2, 5.9, -0.8, C.Black, M.Smooth)
	F.cyl("DrillBit", 0.35, 1.8, 3.5, 6.6, -0.8, C.Chrome, M.Metal, { angles = { 0, 0, 0 } })
	-- منشار + خوذة
	F.box("SawBlade", 4.4, 1.1, 0.25, 5.6, 5.9, -0.4, C.Chrome, M.Metal, { angles = { 0, 0, -0.18 } })
	F.ball("Helmet", 2.6, 6.4, 6.2, 1.4, C.Yellow, M.Smooth, { sy = 1.8 })
	-- مخاريط وسلّم وإطارات على الجانبين
	for k = 1, 3 do
		local x = -12.5 + (k - 1) * 2.6
		F.wedge("Cone", 1.9, 3.2, 1.9, x, 1.6, -4.5, accent, M.Smooth, math.rad(45))
		F.box("ConeStripe", 1.5, 0.7, 1.5, x, 1.7, -4.5, C.White, M.Smooth, { angles = { 0, math.rad(45), 0 } })
	end
	for _, s in ipairs({ -1, 1 }) do
		F.box("LadderRail", 0.5, 11, 0.5, 12.6 + s * 1.1, 5.2, 1.5, C.Chrome, M.Metal,
			{ angles = { 0.22, 0, 0 } })
	end
	for k = 1, 4 do
		F.box("LadderRung", 2.6, 0.4, 0.4, 12.6, 1.6 + k * 2.3, 1.5 - (1.6 + k * 2.3) * 0.22, C.Chrome, M.Metal)
	end
	for k = 0, 2 do
		F.cyl("Tire", 3.6, 1.5, -13, 0.9 + k * 1.55, 2.5, C.Black, M.Smooth)
		F.cyl("TireHub", 1.8, 1.6, -13, 0.9 + k * 1.55, 2.5, C.Chrome, M.Metal)
	end
	priceTag(F, 0, 3.4, -3.6, "عدة كاملة $50")
end

-- كشك 2: بروبس
local function propsStall(F, accent)
	shelfUnit(F, 0, 4.6, accent)
	-- ألواح ركوب أمواج مائلة
	local surfCols = { C.Teal, C.Pink, C.Yellow, C.Purple }
	for k = 1, 4 do
		local x = -13.5 + (k - 1) * 2.2
		F.box("Surfboard", 1.9, 9.5, 0.45, x, 4.4, -2.5, surfCols[k], M.Smooth,
			{ angles = { 0.28, 0, 0.06 * (k - 2) } })
		F.box("SurfStripe", 0.6, 9.5, 0.55, x, 4.4, -2.5, C.White, M.Smooth,
			{ angles = { 0.28, 0, 0.06 * (k - 2) } })
	end
	-- كرات شاطئ + عوامة
	for k = 1, 3 do
		F.ball("BeachBall", 2.6, -4 + (k - 1) * 3.4, 6.6, -0.6, surfCols[k], M.Smooth)
		F.ball("BeachBallPatch", 2.65, -4 + (k - 1) * 3.4, 6.6, -0.6, C.White, M.Smooth, { sy = 1.1 })
	end
	F.cyl("LifeRing", 4.4, 1.3, 12.8, 3.4, -3, C.White, M.Smooth, { angles = { 0, math.rad(90), 0 } })
	for k = 1, 4 do
		local a = k * math.pi / 2 + 0.4
		F.box("LifeRingStripe", 1.5, 1.5, 1.45, 12.8 + math.cos(a) * 1.85, 3.4 + math.sin(a) * 1.85, -3,
			C.Red, M.Smooth, { angles = { 0, 0, a } })
	end
	-- صندوق كنز ذهبي مفتوح
	F.box("TreasureChest", 5.4, 2.8, 3.6, 6.8, 1.5, -5.2, C.WoodDark, M.Wood)
	F.box("TreasureLid", 5.4, 0.7, 3.6, 6.8, 4.6, -3.9, C.Wood, M.Wood, { angles = { -0.85, 0, 0 } })
	for k = 1, 7 do
		F.ball("GoldCoin", 1.15, 5 + (k % 4) * 1.25, 3.3 + math.floor(k / 4) * 0.7, -5.2,
			C.GoldLight, M.Neon, { collide = false })
	end
	F.box("ChestTrim", 5.6, 0.6, 3.8, 6.8, 2.9, -5.2, C.Gold, M.Metal)
	-- مظلة شاطئ + كرسي
	F.cyl("BeachUmbrellaPole", 0.4, 9, -11, 4.5, 3.5, C.White, M.Metal)
	F.wedge("BeachUmbrella", 9, 2.6, 9, -11, 9.6, 3.5, accent, M.Fabric, math.rad(45))
	F.box("BeachChair", 3.2, 0.5, 6.5, -11, 1.6, -0.5, C.Teal, M.Fabric, { angles = { -0.35, 0, 0 } })
	priceTag(F, 0, 3.4, -3.6, "بروبس $25")
end

-- كشك 3: محلات / ملابس
local function fashionStall(F, accent)
	shelfUnit(F, 0, 4.6, accent)
	-- رف ملابس بقمصان ملوّنة
	for _, s in ipairs({ -1, 1 }) do
		F.cyl("RackPost", 0.45, 8.4, s * 6.4, 4.2, -5.6, C.Chrome, M.Metal)
	end
	F.cyl("RackBar", 0.4, 13.4, 0, 8.4, -5.6, C.Chrome, M.Metal, { angles = { 0, 0, 0 } })
	local shirtCols = { C.Red, C.Blue, C.Green, C.Yellow, C.Purple, C.Pink, C.Teal, C.Orange }
	for k = 1, 8 do
		local x = -5.6 + (k - 1) * 1.6
		F.box("Shirt", 1.45, 3.6, 0.5, x, 6.2, -5.6, shirtCols[k], M.Fabric)
		F.box("ShirtSleeve", 2.3, 1.1, 0.5, x, 7.6, -5.6, shirtCols[k], M.Fabric)
	end
	-- مانيكان بفستان وقبعة
	F.cyl("MannequinStand", 2.4, 0.5, 11.6, 0.4, -4.6, C.Navy, M.Metal)
	F.cyl("MannequinPole", 0.4, 3.6, 11.6, 2.2, -4.6, C.Chrome, M.Metal)
	F.wedge("Dress", 3.6, 5.2, 3.6, 11.6, 5.4, -4.6, accent, M.Fabric, math.rad(45))
	F.ball("MannequinHead", 1.7, 11.6, 9.3, -4.6, C.Ivory, M.Smooth)
	F.cyl("HatBrim", 3.4, 0.35, 11.6, 10.1, -4.6, C.Yellow, M.Fabric)
	F.cyl("HatTop", 2, 1.1, 11.6, 10.7, -4.6, C.Yellow, M.Fabric)
	-- أكياس تسوق + نظارات شمسية عملاقة للعرض
	for k = 1, 4 do
		local x = -5.4 + (k - 1) * 3.1
		F.box("ShoppingBag", 2.3, 3, 1.2, x, 6.9, -0.7, shirtCols[k + 2], M.Smooth)
		F.box("BagHandle", 1.4, 0.35, 0.3, x, 8.7, -0.7, C.White, M.Smooth)
	end
	for _, s in ipairs({ -1, 1 }) do
		F.box("SunglassLens", 2.6, 2, 0.4, -11.8 + s * 1.7, 7.2, -3.4, C.Black, M.Glass,
			{ transparency = 0.2 })
	end
	F.box("SunglassBridge", 1.2, 0.45, 0.4, -11.8, 7.7, -3.4, C.Gold, M.Metal)
	F.cyl("SunglassStand", 0.4, 5.6, -11.8, 2.8, -3.4, C.Chrome, M.Metal)
	priceTag(F, 0, 3.4, -3.6, "أزياء $80")
end

-- كشك 4: أثاث
local function furnitureStall(F, accent)
	shelfUnit(F, 0, 4.6, accent)
	-- كنبة عرض كاملة
	local sx, sz = -11.5, -4.2
	F.box("DisplaySofaBase", 9, 2.2, 4.2, sx, 1.7, sz, accent, M.Fabric)
	F.box("DisplaySofaBack", 9, 4.4, 1.4, sx, 4.2, sz + 1.6, accent, M.Fabric)
	for _, s in ipairs({ -1, 1 }) do
		F.box("DisplaySofaArm", 1.6, 3.4, 4.2, sx + s * 4.4, 3.2, sz, accent, M.Fabric)
		F.box("DisplayCushion", 3.4, 1.1, 3.4, sx + s * 1.9, 3.2, sz - 0.2, C.Ivory, M.Fabric)
		F.box("DisplayPillow", 2, 2, 0.8, sx + s * 2.6, 4.6, sz + 0.7, s < 0 and C.Yellow or C.Pink, M.Fabric,
			{ angles = { -0.25, 0, s * 0.2 } })
	end
	F.box("DisplayRug", 11, 0.25, 7.5, sx, 0.35, sz - 1.5, C.Red, M.Fabric, { collide = false })
	F.box("DisplayRugInner", 9.4, 0.3, 6, sx, 0.38, sz - 1.5, C.Ivory, M.Fabric, { collide = false })
	-- طاولة قهوة + مصباح أرضي
	F.cyl("CoffeeTable", 4.6, 0.6, sx, 2, sz - 5.4, C.Marble, M.Marble)
	F.cyl("CoffeeTableLeg", 0.7, 1.8, sx, 1, sz - 5.4, C.Bronze, M.Metal)
	F.ball("TableFruit", 1.1, sx - 0.8, 2.8, sz - 5.4, C.Orange, M.Smooth)
	F.ball("TableFruit", 1.1, sx + 0.9, 2.8, sz - 5.8, C.Red, M.Smooth)
	F.cyl("FloorLampPole", 0.4, 8.6, 12.4, 4.3, -4.6, C.Bronze, M.Metal)
	F.wedge("FloorLampShade", 3.6, 2.8, 3.6, 12.4, 9.6, -4.6, C.LampGlow, M.Neon, math.rad(45))
	F.light(F.ball("FloorLampGlow", 1.2, 12.4, 9, -4.6, C.LampGlow, M.Neon, { collide = false }),
		Color3.fromRGB(255, 205, 140), 1, 22)
	-- كرسي + مكتبة كتب صغيرة على الكاونتر
	F.box("ArmchairSeat", 4, 1.8, 3.8, 7.6, 1.6, -4.8, C.Teal, M.Fabric)
	F.box("ArmchairBack", 4, 4, 1.2, 7.6, 4, -3.2, C.Teal, M.Fabric)
	for k = 1, 6 do
		F.box("Book", 0.75, 2.6 + (k % 3) * 0.35, 1.9, -3.6 + (k - 1) * 0.95, 6.7, -0.8,
			flagCols[k], M.Smooth, { angles = { 0, 0, k == 6 and -0.22 or 0 } })
	end
	F.box("BookShelf", 7, 0.5, 2.6, -1.2, 5.4, -0.8, C.WoodDark, M.Wood)
	priceTag(F, 0, 3.4, -3.6, "أثاث $300")
end

-- كشك 5: ديكور
local function decorStall(F, accent)
	shelfUnit(F, 0, 4.6, accent)
	-- مزهريات بأحجام وألوان
	local vaseCols = { C.Teal, C.Pink, C.Gold, C.Purple, C.Blue }
	for k = 1, 5 do
		local x = -5.6 + (k - 1) * 2.8
		F.ball("Vase", 2.1, x, 6.3, -0.7, vaseCols[k], M.Glass, { sy = 2.7, transparency = 0.15 })
		F.cyl("VaseNeck", 1, 1.2, x, 8.1, -0.7, vaseCols[k], M.Glass, { transparency = 0.15 })
		F.ball("VaseFlower", 1.15, x, 9.2, -0.7, flagCols[k], M.Neon, { collide = false })
		F.cyl("VaseStem", 0.22, 1.6, x, 8.5, -0.7, C.LeafDark, M.Smooth)
	end
	-- لوحات مؤطرة مائلة على الجانبين
	for k = 1, 3 do
		local x = -13 + (k - 1) * 3.4
		F.box("PaintingFrame", 3.1, 4.4, 0.45, x, 2.6, -3.6, C.Bronze, M.Metal, { angles = { -0.16, 0, 0 } })
		F.box("PaintingArt", 2.5, 3.8, 0.55, x, 2.6, -3.6, flagCols[k + 1], M.Smooth, { angles = { -0.16, 0, 0 } })
		F.ball("PaintingSun", 1.1, x + 0.5, 3.6, -3.95, C.Yellow, M.Neon, { collide = false })
	end
	-- فلامينغو وردي + نباتات
	F.ball("FlamingoBody", 3.4, 12.2, 4.6, -4.4, C.Pink, M.Smooth, { sy = 2.6, sz = 4.6 })
	F.cyl("FlamingoNeck", 0.65, 4.4, 12.2, 7.6, -6.2, C.Pink, M.Smooth, { angles = { 0.5, 0, math.rad(90) } })
	F.ball("FlamingoHead", 1.5, 12.2, 9.6, -7.3, C.Pink, M.Smooth)
	F.wedge("FlamingoBeak", 0.9, 0.9, 2, 12.2, 9.4, -8.6, C.Orange, M.Smooth, 0)
	F.cyl("FlamingoLeg", 0.35, 3.6, 12.2, 1.8, -4.4, C.Pink, M.Smooth)
	planter(F, 8.6, -5.4, 0, false)
	planter(F, -8.8, 2.8, 0, false)
	-- سلاسل إضاءة صغيرة تحت المظلة
	for k = 0, 8 do
		local x = -7 + k * 1.75
		local sag = math.sin(k / 8 * math.pi) * 1.3
		F.ball("StringBulb", 0.62, x, 10.2 - sag, -3.9, bulbCols[(k % 4) + 1], M.Neon, { collide = false })
	end
	priceTag(F, 0, 3.4, -3.6, "ديكور $60")
end

----------------------------------------------------------------------
-- 5) معرض السيارات الرياضية أمام كشك السيارات
----------------------------------------------------------------------
local function sportsCar(F, cx, cz, bodyColor, name)
	local car = Instance.new("Folder")
	car.Name = name
	car.Parent = root
	local o = { parent = car }
	-- جسم منخفض عريض + مقدمة إسفينية (المقدمة نحو -z أي المركز)
	F.box("CarBody", 6.4, 1.7, 13.5, cx, 2.1, cz, bodyColor, M.Metal, o)
	F.wedge("CarNose", 6.2, 1.9, 4.6, cx, 2, cz - 8.6, bodyColor, M.Metal, math.rad(180))
	F.box("CarHoodStripe", 1.7, 0.35, 11, cx, 3.1, cz - 2.6, C.White, M.Metal, o)
	-- مقصورة زجاجية
	F.box("CarCabin", 5.2, 1.9, 6.4, cx, 3.8, cz + 0.9, C.Black, M.Glass,
		{ parent = car, transparency = 0.25 })
	F.box("CarRoof", 4.6, 0.55, 4.6, cx, 4.95, cz + 1.3, bodyColor, M.Metal, o)
	F.wedge("CarWindshield", 5, 2, 2.6, cx, 3.9, cz - 2.9, C.GlassBlue, M.Glass, math.rad(180))
	-- جناح خلفي
	for _, s in ipairs({ -1, 1 }) do
		F.box("SpoilerPost", 0.55, 2.2, 0.9, cx + s * 2.5, 3.9, cz + 6.4, C.Black, M.Metal, o)
	end
	F.box("Spoiler", 7.4, 0.5, 2.1, cx, 5.15, cz + 6.7, C.Black, M.Metal,
		{ parent = car, angles = { 0.16, 0, 0 } })
	-- عجلات بإطارات وجنوط ذهبية
	for _, sx in ipairs({ -1, 1 }) do
		for _, zz in ipairs({ -5.6, 4.9 }) do
			F.cyl("CarWheel", 3.1, 1.5, cx + sx * 3.1, 1.55, cz + zz, C.Black, M.Smooth,
				{ parent = car, angles = { 0, 0, 0 } })
			F.cyl("CarRim", 1.9, 1.65, cx + sx * 3.1, 1.55, cz + zz, C.Gold, M.Metal,
				{ parent = car, angles = { 0, 0, 0 } })
			F.cyl("CarHub", 0.7, 1.8, cx + sx * 3.1, 1.55, cz + zz, C.Black, M.Metal,
				{ parent = car, angles = { 0, 0, 0 } })
		end
		-- مرايا + مقابض + خط جانبي
		F.box("CarMirror", 1.3, 0.8, 0.6, cx + sx * 3.6, 4.1, cz - 2.2, bodyColor, M.Metal, o)
		F.box("CarSideLine", 0.3, 0.5, 10.5, cx + sx * 3.3, 2.5, cz, C.GoldLight, M.Neon,
			{ parent = car, collide = false })
	end
	-- أنوار أمامية وخلفية وشبك وعوادم
	for _, s in ipairs({ -1, 1 }) do
		F.box("Headlight", 1.9, 0.75, 0.6, cx + s * 2, 2.5, cz - 10.6, C.LampGlow, M.Neon,
			{ parent = car, collide = false })
		F.box("Taillight", 2.1, 0.7, 0.6, cx + s * 2, 2.7, cz + 6.9, C.Red, M.Neon,
			{ parent = car, collide = false })
		F.cyl("Exhaust", 0.75, 1.4, cx + s * 2.2, 1.2, cz + 7.1, C.Chrome, M.Metal,
			{ parent = car, angles = { 0, math.rad(90), 0 } })
	end
	F.box("CarGrille", 3.6, 1, 0.6, cx, 1.6, cz - 10.7, C.Black, M.Metal, o)
	F.box("CarPlate", 2.4, 0.9, 0.3, cx, 1.7, cz + 7, C.White, M.Smooth, o)
	return car
end

local function carsStall(F, accent)
	shelfUnit(F, 0, 4.6, accent)
	-- منصة عرض دوّارة الشكل أمام الكشك
	F.box("ShowroomPlatform", 52, 0.9, 27, 0, -0.32, -17.5, C.MarbleDark, M.Granite)
	F.box("ShowroomTrim", 53.4, 0.55, 28.4, 0, -0.55, -17.5, C.Gold, M.Metal)
	for k = 1, 9 do
		F.cyl("ShowroomLight", 1, 0.3, -24 + (k - 1) * 6, 0.2, -30.2, C.LampGlow, M.Neon,
			{ collide = false })
	end
	sportsCar(F, -16.5, -16.5, C.Red, "SportsCarRed")
	sportsCar(F, 0, -18, C.Gold, "SportsCarGold")
	sportsCar(F, 16.5, -16.5, C.Teal, "SportsCarTeal")
	-- لافتات أسعار فوق السيارات
	priceTag(F, -16.5, 8.6, -24, "رياضية حمراء $9,999")
	priceTag(F, 0, 8.6, -25.5, "ذهبية ملكية $24,999")
	priceTag(F, 16.5, 8.6, -24, "فيروزية $12,999")
	for _, x in ipairs({ -16.5, 0, 16.5 }) do
		F.cyl("PricePole", 0.35, 7.6, x + 3.4, 4.6, -24, C.Chrome, M.Metal)
	end
	-- حبال مخملية حول المنصة
	for _, zz in ipairs({ -31.5 }) do
		for k = 0, 6 do
			local x = -25.5 + k * 8.5
			F.cyl("RopePost", 0.5, 3.6, x, 1.8, zz, C.Gold, M.Metal)
			F.ball("RopeOrb", 0.95, x, 3.9, zz, C.GoldLight, M.Metal)
			if k < 6 then
				F.box("VelvetRope", 8.5, 0.55, 0.55, x + 4.25, 3.1, zz, C.Red, M.Fabric,
					{ angles = { 0, 0, 0 } })
			end
		end
	end
	-- إطارات وقطع غيار على الكاونتر
	for k = 1, 3 do
		F.cyl("SpareTire", 2.9, 1.3, -4.6 + (k - 1) * 3.6, 6.9, -0.6, C.Black, M.Smooth,
			{ angles = { 0, math.rad(90), 0 } })
		F.cyl("SpareRim", 1.6, 1.45, -4.6 + (k - 1) * 3.6, 6.9, -0.6, C.Gold, M.Metal,
			{ angles = { 0, math.rad(90), 0 } })
	end
	priceTag(F, 0, 3.4, -3.6, "معرض السيارات 🚗")
	-- أزرار شراء قابلة للقيادة + مواقف استلام على الساحة (منطقها في gameplay)
	local carDefs = {
		{ id = "Red", x = -16.5, price = 9999, label = "رياضية حمراء" },
		{ id = "Gold", x = 0, price = 24999, label = "ذهبية ملكية" },
		{ id = "Teal", x = 16.5, price = 12999, label = "فيروزية" },
	}
	for _, def in ipairs(carDefs) do
		local pad = F.box("CarBuyPad", 8, 0.55, 4.2, def.x, 0.45, -29.6,
			Color3.fromRGB(46, 190, 96), M.Neon, { collide = false })
		pad:SetAttribute("CarId", def.id)
		pad:SetAttribute("Price", def.price)
		pad:SetAttribute("DisplayName", def.label)
		F.box("CarBuyPadTrim", 8.7, 0.35, 4.9, def.x, 0.28, -29.6, C.Gold, M.Metal,
			{ collide = false })
		F.sign("CarBuySign", 6.6, 1.6, def.x + 5.4, 1.7, -28.6,
			"🚗 اشترِ وادعس! $" .. def.price, C.Navy, C.GoldLight)
		-- موقف استلام: أسفلت داكن بإطار ذهبي وسهم اتجاه، السيارة تظهر هنا
		local spot = F.box("CarSpawn", 8, 0.32, 15.5, def.x, 1.02, -36.5,
			C.MarbleDark, M.Concrete,
			{ collide = false, angles = { 0, -math.pi / 2, 0 } })
		spot:SetAttribute("CarId", def.id)
		F.box("CarSpawnTrim", 8.8, 0.2, 16.3, def.x, 0.92, -36.5, C.Gold, M.Metal,
			{ collide = false, angles = { 0, -math.pi / 2, 0 } })
		F.wedge("CarSpawnArrow", 3.4, 0.35, 4.4, def.x + 3.4, 1.3, -36.5,
			C.GoldLight, M.Neon, math.rad(90))
		for _, dz in ipairs({ -3.4, 3.4 }) do
			F.cyl("ParkingCone", 1.15, 2.2, def.x - 6.4, 2.2, -36.5 + dz,
				C.Orange, M.Smooth, { angles = { 0, 0, math.rad(90) } })
			F.cyl("ParkingConeBand", 1.28, 0.5, def.x - 6.4, 2.45, -36.5 + dz,
				C.White, M.Smooth, { angles = { 0, 0, math.rad(90) } })
		end
	end
	F.sign("ParkingSign", 11, 2.2, -25, 5.4, -36.5, "🅿️ مواقف الأثرياء — سيارتك توصلك هنا", C.Navy, C.GoldLight)
	for _, sx in ipairs({ -29.4, -20.6 }) do
		F.cyl("ParkingSignPole", 0.4, 5.2, sx, 2.8, -36.5, C.Chrome, M.Metal)
	end
end

local stallBuilders = { toolsStall, propsStall, fashionStall, furnitureStall, decorStall, carsStall }
for i = 1, 6 do
	local a = math.rad((i - 1) * 60 + 30)
	local pos = Vector3.new(math.cos(a) * 66, BASE, math.sin(a) * 66)
	local F = makeFrame(pos, (i - 1) * 60 + 30)
	-- سجادة مدخل بلون الكشك + مصباحا واجهة
	F.box("StallRug", 15, 0.28, 7, 0, 0.35, -6.4, SHOP_COLORS[i], M.Fabric, { collide = false })
	F.box("StallRugTrim", 13.4, 0.32, 5.6, 0, 0.36, -6.4, C.Ivory, M.Fabric, { collide = false })
	for _, s in ipairs({ -1, 1 }) do
		local bulb = F.ball("StallLamp", 1.15, s * 8.6, 9.8, -4.4, C.LampGlow, M.Neon, { collide = false })
		F.light(bulb, Color3.fromRGB(255, 205, 140), 0.85, 20)
	end
	stallBuilders[i](F, SHOP_COLORS[i])
end

----------------------------------------------------------------------
-- 6) عربتا طعام + بالونات + تمثال العملة الذهبية
----------------------------------------------------------------------
local function foodCart(angleDeg, radius, bodyColor, signText, topping)
	local F = makeFrame(Vector3.new(0, 0, 0), angleDeg)
	local z = radius
	F.box("CartBody", 10, 4.6, 5.4, 0, BASE + 3.4, z, bodyColor, M.Metal)
	F.box("CartCounter", 11, 0.7, 6.4, 0, BASE + 6, z, C.White, M.Marble)
	F.box("CartStripe", 10.2, 1, 5.6, 0, BASE + 2.2, z, C.White, M.Metal)
	for _, sx in ipairs({ -1, 1 }) do
		F.cyl("CartWheel", 2.7, 0.9, sx * 3.6, BASE + 1.35, z + 2.2, C.Black, M.Smooth,
			{ angles = { 0, 0, 0 } })
		F.cyl("CartPole", 0.4, 8.6, sx * 4.6, BASE + 9.6, z, C.Chrome, M.Metal)
	end
	-- مظلة مخططة
	for k = 0, 4 do
		F.box("CartAwning", 2.7, 0.45, 8.6, -5.4 + k * 2.7, BASE + 14.1, z,
			k % 2 == 0 and bodyColor or C.White, M.Fabric, { angles = { 0.13, 0, 0 } })
	end
	F.sign("CartSign", 9.6, 2.6, 0, BASE + 11.6, z - 2.9, signText, C.Navy, C.GoldLight)
	-- معروضات على الكاونتر
	for k = 1, 4 do
		local x = -3.9 + (k - 1) * 2.6
		if topping == "icecream" then
			F.wedge("IceCone", 1.15, 2.2, 1.15, x, BASE + 7.4, z - 1.4, Color3.fromRGB(205, 150, 90),
				M.Smooth, math.rad(180))
			F.ball("IceScoop", 1.75, x, BASE + 9, z - 1.4, flagCols[k + 1], M.Smooth)
		else
			F.cyl("CoffeeCup", 1.35, 1.9, x, BASE + 7.3, z - 1.4, C.White, M.Smooth)
			F.cyl("CoffeeTop", 1.45, 0.4, x, BASE + 8.4, z - 1.4, Color3.fromRGB(110, 70, 40), M.Smooth)
			F.ball("CoffeeSteam", 0.8, x, BASE + 9.5, z - 1.4, C.White, M.Neon, { collide = false })
		end
	end
	planter(F, -7.6, z - 2, BASE + 0.4, false)
	planter(F, 7.6, z - 2, BASE + 0.4, false)
	return F
end
foodCart(15, 54, C.Pink, "آيس كريم 🍦", "icecream")
foodCart(195, 54, Color3.fromRGB(120, 78, 48), "قهوة الأثرياء ☕", "coffee")

-- بالونات عند عربة الآيس كريم
do
	local F = makeFrame(Vector3.new(0, 0, 0), 15)
	F.cyl("BalloonStand", 0.4, 7, 8.6, BASE + 3.5, 50, C.Chrome, M.Metal)
	for k = 1, 7 do
		local ang = k * 0.9
		F.ball("Balloon", 2.5, 8.6 + math.cos(ang) * 2.1, BASE + 9.4 + (k % 3) * 1.5,
			50 + math.sin(ang) * 2.1, flagCols[(k % 6) + 1], M.Smooth, { sy = 3.1, collide = false })
	end
end

-- تمثال العملة الذهبية العملاقة (رمز الأثرياء)
do
	local F = makeFrame(Vector3.new(0, 0, 0), 45)
	F.cyl("StatueBase", 11, 2.2, 0, BASE + 1.4, 49, C.MarbleDark, M.Granite)
	F.cyl("StatueBaseTrim", 12, 0.8, 0, BASE + 0.7, 49, C.Gold, M.Metal)
	F.box("StatuePedestal", 5.6, 5.4, 5.6, 0, BASE + 5.2, 49, C.Marble, M.Marble)
	F.cyl("GoldenCoin", 11.5, 1.5, 0, BASE + 13.6, 49, C.Gold, M.Metal,
		{ angles = { 0, math.rad(90), 0 } })
	F.cyl("GoldenCoinFace", 9.4, 1.7, 0, BASE + 13.6, 49, C.GoldLight, M.Neon,
		{ angles = { 0, math.rad(90), 0 } })
	F.sign("CoinSign", 6.4, 6.4, 0, BASE + 13.6, 47.9, "$", C.Gold, C.Navy)
	F.sign("StatueSign", 12, 2.6, 0, BASE + 3.4, 45.9, "رمز الأثرياء 💰", C.Navy, C.GoldLight)
	for _, s in ipairs({ -1, 1 }) do
		local bulb = F.ball("StatueLamp", 1.1, s * 6.4, BASE + 3.2, 44.5, C.LampGlow, M.Neon,
			{ collide = false })
		F.cyl("StatueLampPole", 0.4, 3.2, s * 6.4, BASE + 1.6, 44.5, C.Navy, M.Metal)
		F.light(bulb, Color3.fromRGB(255, 205, 140), 0.9, 22)
	end
end

----------------------------------------------------------------------
-- 7) المرسى واليخت (بين جسرَي 180 و240)
----------------------------------------------------------------------
do
	local F = makeFrame(Vector3.new(0, 0, 0), 210)
	-- رصيف خشبي من الشاطئ للبحر
	for k = 0, 11 do
		local r = 102 + k * 4.4
		F.box("DockPlank", 11, 0.9, 4.1, 0, 4.6, r, k % 2 == 0 and C.Wood or Color3.fromRGB(164, 110, 64),
			M.WoodPlanks)
	end
	for _, s in ipairs({ -1, 1 }) do
		F.box("DockBeam", 1.1, 1.3, 54, s * 5.2, 4, 126, C.WoodDark, M.Wood)
		for k = 0, 4 do
			F.cyl("DockPillar", 2, 9, s * 5.2, 0.5, 104 + k * 11, C.WoodDark, M.Wood)
		end
		for k = 1, 3 do
			local bulb = F.ball("DockLamp", 1.15, s * 5.6, 9.6, 108 + k * 15, C.LampGlow, M.Neon,
				{ collide = false })
			F.cyl("DockLampPole", 0.42, 5, s * 5.6, 7.1, 108 + k * 15, C.Navy, M.Metal)
			if k == 2 then
				F.light(bulb, Color3.fromRGB(255, 205, 140), 1, 26)
			end
		end
	end
	F.sign("MarinaSign", 15, 3.6, 0, 12.4, 101, "مرسى اليخوت ⚓", C.Navy, C.GoldLight)
	for _, s in ipairs({ -1, 1 }) do
		F.box("MarinaPost", 1, 9, 1, s * 7.4, 8.4, 101, C.WoodDark, M.Wood)
	end
	-- صناديق وبراميل وحبال على الرصيف
	for k = 1, 3 do
		F.box("DockCrate", 3.6, 3.6, 3.6, -3.6, 6.9, 112 + k * 12, C.Wood, M.WoodPlanks,
			{ angles = { 0, k * 0.4, 0 } })
		F.cyl("DockBarrel", 3, 4, 3.8, 7.1, 118 + k * 12, flagCols[k + 2], M.Wood)
	end

	-- اليخت: هيكل متدرج + سطحان + كابينة زجاجية + مسبح علوي
	local yacht = Instance.new("Folder")
	yacht.Name = "Yacht"
	yacht.Parent = root
	local yo = { parent = yacht }
	local yx, yz = 24, 138 -- بجانب الرصيف، المقدمة نحو الخارج (+z)
	F.box("YachtHull", 15, 6.5, 46, yx, 3.4, yz, C.White, M.Metal, yo)
	F.wedge("YachtBow", 15, 6.5, 17, yx, 3.4, yz + 31.5, C.White, M.Metal, 0)
	F.box("YachtStripe", 15.4, 1.5, 46, yx, 5.6, yz, C.Navy, M.Metal, yo)
	F.box("YachtGoldLine", 15.5, 0.6, 46, yx, 6.6, yz, C.Gold, M.Neon, { parent = yacht, collide = false })
	for k = 1, 6 do
		for _, s in ipairs({ -1, 1 }) do
			F.cyl("YachtPorthole", 1.9, 0.5, yx + s * 7.7, 3.8, yz - 17 + k * 6.4, C.GlassBlue, M.Neon,
				{ parent = yacht, angles = { 0, 0, 0 }, collide = false })
		end
	end
	F.box("YachtDeck", 16.4, 1, 50, yx, 7.2, yz + 1, Color3.fromRGB(196, 156, 104), M.WoodPlanks, yo)
	-- كابينة رئيسية زجاجية
	F.box("YachtCabin", 12.6, 6, 26, yx, 10.7, yz - 2, C.White, M.Metal, yo)
	F.box("YachtCabinGlass", 13, 3.4, 24, yx, 11.4, yz - 2, C.GlassBlue, M.Glass,
		{ parent = yacht, transparency = 0.3 })
	F.box("YachtCabinRoof", 13.6, 0.9, 27.5, yx, 14.1, yz - 2, C.Navy, M.Metal, yo)
	-- سطح علوي: مسبح وكراسي وبار
	F.box("YachtTopDeck", 12, 0.8, 20, yx, 14.9, yz - 4, Color3.fromRGB(196, 156, 104), M.WoodPlanks, yo)
	F.box("YachtPool", 8.4, 1.1, 11, yx, 15.8, yz + 1.5, Color3.fromRGB(64, 190, 235), M.Glass,
		{ parent = yacht, transparency = 0.25 })
	F.box("YachtPoolRim", 9.4, 0.7, 12, yx, 15.4, yz + 1.5, C.White, M.Marble, yo)
	for k = 1, 3 do
		F.box("YachtLounger", 2.6, 0.7, 6, yx - 4 + (k - 1) * 4, 15.7, yz - 10.5, C.Teal, M.Fabric,
			{ parent = yacht, angles = { -0.3, 0, 0 } })
	end
	F.box("YachtBar", 9, 2.6, 2.6, yx, 16.6, yz - 13.4, C.WoodDark, M.Wood, yo)
	for k = 1, 4 do
		F.ball("YachtBottle", 0.85, yx - 3 + (k - 1) * 2, 18.4, yz - 13.4, flagCols[k], M.Neon,
			{ parent = yacht, collide = false })
	end
	-- صارية ورادار وعلم
	F.cyl("YachtMast", 0.55, 17, yx, 23, yz - 12, C.Chrome, M.Metal, yo)
	F.box("YachtRadar", 5.6, 0.8, 1.6, yx, 29.6, yz - 12, C.White, M.Metal, yo)
	F.ball("YachtRadarDome", 2.6, yx + 3.6, 27.6, yz - 12, C.White, M.Smooth, yo)
	F.wedge("Flag", 5.4, 3, 0.3, yx + 2.9, 30.6, yz - 12, C.Gold, M.Fabric, math.rad(180))
	-- مؤخرة: منصة سباحة وسلّم
	F.box("YachtSwimDeck", 13, 0.9, 7, yx, 3.2, yz - 26.5, Color3.fromRGB(196, 156, 104), M.WoodPlanks, yo)
	for k = 1, 3 do
		F.box("YachtLadder", 3.4, 0.4, 1, yx - 4, 2.6 - k * 0.9, yz - 30.4, C.Chrome, M.Metal, yo)
	end
	F.sign("YachtName", 13, 2.8, yx, 8.6, yz - 23.4, "يخت جبو 👑", C.Navy, C.GoldLight)

	-- مقاعد ركاب جولة اليخت على السطح الأمامي (6 مقاعد تواجه المقدمة)
	for row = 0, 1 do
		for k = -1, 1 do
			F.part("YachtSeat", 3.2, 1.1, 3.2, yx + k * 4.4, 8.3, yz + 16 + row * 5.5,
				C.Navy, M.Fabric, { parent = yacht, class = "Seat", angles = { 0, math.pi, 0 } })
			F.box("YachtSeatTrim", 3.5, 0.35, 3.5, yx + k * 4.4, 7.65, yz + 16 + row * 5.5,
				C.Gold, M.Metal, yo)
		end
	end
	-- زر صعود جولة اليخت على الرصيف
	F.box("YachtTourPadFrame", 9.4, 0.5, 9.4, 0, 5.25, 132, C.Gold, M.Metal, { collide = false })
	local tourPad = F.box("YachtTourPad", 8.4, 0.8, 8.4, 0, 5.6, 132, C.Green, M.Neon, { collide = false })
	tourPad:SetAttribute("TicketPrice", 250)
	F.sign("YachtTourSign", 17, 3.8, 0, 11.6, 124, "🛥️ جولة يخت جبو $250", C.Navy, C.GoldLight)
	for _, s2 in ipairs({ -1, 1 }) do
		F.box("YachtTourPost", 0.9, 7.5, 0.9, s2 * 8.2, 8.6, 124, C.WoodDark, M.Wood)
		local bulb = F.ball("DockLamp", 1.1, s2 * 8.2, 13.9, 124, C.LampGlow, M.Neon, { collide = false })
		F.light(bulb, Color3.fromRGB(255, 205, 140), 0.9, 24)
	end

	-- جت سكي عدد 2
	for k = 1, 2 do
		local jx, jz = -17 - (k - 1) * 11, 126 + (k - 1) * 9
		local col = k == 1 and C.Red or C.Teal
		F.box("JetSkiBody", 4.4, 2, 10.5, jx, 1.7, jz, col, M.Metal)
		F.wedge("JetSkiNose", 4.2, 2, 4, jx, 1.7, jz + 7, col, M.Metal, 0)
		F.box("JetSkiSeat", 3.2, 1.3, 6.4, jx, 3.2, jz - 1.2, C.Black, M.Fabric)
		F.box("JetSkiBars", 3.6, 0.55, 0.8, jx, 4.6, jz + 3.4, C.Black, M.Metal)
		F.cyl("JetSkiPost", 0.5, 2.2, jx, 3.7, jz + 3.2, C.Chrome, M.Metal,
			{ angles = { 0.4, 0, math.rad(90) } })
	end
	-- قارب شراعي صغير
	local bx, bz = -30, 152
	F.box("SailHull", 7, 3.6, 19, bx, 2, bz, C.Navy, M.Wood)
	F.wedge("SailBow", 7, 3.6, 8, bx, 2, bz + 13.5, C.Navy, M.Wood, 0)
	F.box("SailDeck", 7.6, 0.7, 20, bx, 4.1, bz, C.Wood, M.WoodPlanks)
	F.cyl("SailMast", 0.5, 24, bx, 16, bz + 2, C.WoodDark, M.Wood)
	F.wedge("SailMain", 0.35, 19, 12.5, bx, 15.5, bz - 4.6, C.White, M.Fabric, math.rad(90))
	F.wedge("SailFront", 0.35, 15, 9, bx, 13.5, bz + 7.6, C.GoldLight, M.Fabric, math.rad(-90))
	F.wedge("Flag", 4.4, 2.4, 0.3, bx + 2.4, 27.4, bz + 2, C.Red, M.Fabric, math.rad(180))
end


----------------------------------------------------------------------
-- 8) سباق الأثرياء 🏁 بوابات حول الممشى (منطقه في gameplay)
-- خط البداية/النهاية عند زاوية 330 قرب مواقف السيارات، ثم 7 بوابات
-- كل 45 درجة باتجاه تزايد الزاوية، واللفة تنتهي بالرجوع لخط النهاية.
-- البوابة تعبر الممشى شعاعياً (أعمدة عند r=44 وr=60) والسيارة تمر
-- تحتها مماسياً؛ عارضة كل بوابة اسمها RaceGate وخاصيتها Order.
----------------------------------------------------------------------
do
	local gateCols = { C.Red, C.Orange, C.Yellow, C.Green, C.Teal, C.Blue, C.Purple, C.Pink }
	for order = 0, 7 do
		local angle = 330 + order * 45
		local F = makeFrame(Vector3.new(0, 0, 0), angle)
		local col = gateCols[order + 1]
		local isStart = order == 0
		-- أعمدة البوابة بقواعد رخامية وكرات ذهبية
		for _, r in ipairs({ 44, 60 }) do
			F.box("RaceGateBase", 3.4, 1.6, 3.4, 0, BASE + 0.8, r, C.MarbleDark, M.Granite)
			F.cyl("RaceGatePillar", 1.7, 13, 0, BASE + 8, r, isStart and C.Navy or col, M.Metal)
			F.ball("RaceGateOrb", 2.3, 0, BASE + 15.2, r, C.GoldLight, M.Neon, { collide = false })
		end
		-- العارضة العلوية (هي مرجع كشف المرور في gameplay)
		local beam = F.box("RaceGate", 2.6, 2.4, 19.5, 0, BASE + 14.2, 52,
			isStart and C.Gold or col, M.Neon, { collide = false })
		beam:SetAttribute("Order", order)
		beam:SetAttribute("AngleDeg", angle % 360)
		-- لافتتا رقم تواجهان اتجاهي القيادة المماسيين
		local label = isStart and "🏁 سباق الأثرياء" or ("🏎️ " .. order)
		for _, yaw in ipairs({ math.pi / 2, -math.pi / 2 }) do
			local board = F.box("RaceGateSign", 12, 3, 0.6, 0, BASE + 11.4, 52,
				C.Navy, M.Smooth, { collide = false, angles = { 0, yaw, 0 } })
			local gui = Instance.new("SurfaceGui")
			gui.Face = Enum.NormalId.Front
			gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			gui.PixelsPerStud = 40
			gui.Parent = board
			local text = Instance.new("TextLabel")
			text.Size = UDim2.fromScale(1, 1)
			text.BackgroundTransparency = 1
			text.Text = label
			text.TextColor3 = C.GoldLight
			text.TextScaled = true
			if Font and Font.fromEnum then
				text.FontFace = Font.fromEnum(Enum.Font.GothamBold)
			end
			text.Parent = gui
		end
		-- حلقة نيون على الأرض تحت البوابة + سهم اتجاه السباق
		F.cyl("RaceGateRing", 11, 0.35, 0, BASE + 0.72, 52, col, M.Neon, { collide = false })
		F.wedge("RaceGateArrow", 4.6, 0.4, 5.6, -8.5, BASE + 0.8, 52,
			C.GoldLight, M.Neon, math.rad(-90))
		if isStart then
			-- شريط شطرنجي لخط البداية/النهاية عبر الممشى
			for k = 0, 7 do
				for _, x in ipairs({ -1.6, 1.6 }) do
					F.box("RaceStartTile", 3.2, 0.3, 2.1, x, BASE + 0.78, 44.6 + k * 2.15,
						(k + (x > 0 and 1 or 0)) % 2 == 0 and C.Black or C.White,
						M.Smooth, { collide = false })
				end
			end
			-- لوحة شرح بجانب خط البداية
			F.sign("RaceInfoSign", 17, 4.4, -13, BASE + 6.4, 58,
				"🏁 سباق الأثرياء\nادعس بسيارتك عبر البوابة ولفّ الساحة!", C.Navy, C.GoldLight)
			for _, x in ipairs({ -20.5, -5.5 }) do
				F.cyl("RaceInfoPost", 0.5, 6.4, x, BASE + 3.2, 58, C.Navy, M.Metal)
			end
		end
	end
end

print("✅ الجزيرة المركزية v2: سوق كامل + معرض سيارات + مرسى يخت + بوابات سباق")
