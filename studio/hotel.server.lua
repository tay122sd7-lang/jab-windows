--[[
	ساحل الأثرياء | Billionaire Beach Tycoon
	الفندق v2 — إعادة بناء بمستوى منتجع فخم (بعد رفض جبو للمستوى الأول)

	منتجع متدرج: بوديوم زجاجي بلوبي مزدوج الارتفاع، 3 أدوار غرف
	بشرفات حقيقية ونوافذ مقوسة، برج مركزي بتاج وقبة ولوحة اسم
	الفندق (قابلة للتغيير: HotelNameLabel + StringValue HotelName)،
	تراسات سطح بمسبح إنفينيتي وبرجولات، ساحة بمسبح ونافورة
	وكابانات ولاندسكيب غني، جناح مفروش بالكامل.

	يعمل بعد islands.server.lua. إحداثيات محلية: x عرض،
	z عمق (+ للخلف)، y من سطح بلاطة الفندق. الواجهة نحو المركز.
]]

local Workspace = game:GetService("Workspace")

-- تعميم: يُبنى الفندق/التايكون على الجزر الست كلها
for ISLAND_INDEX = 1, 6 do
local ISLAND_DISTANCE = 310
local GROUND_Y = 6
local SLAB_TOP = GROUND_Y + 1.1 + 0.8

local a = math.rad((ISLAND_INDEX - 1) * 60)
local dir = Vector3.new(math.cos(a), 0, math.sin(a))
local center = dir * ISLAND_DISTANCE
local right = Vector3.new(0, 1, 0):Cross(dir)
local up = Vector3.new(0, 1, 0)

local map = Workspace:FindFirstChild("Map")
assert(map, "hotel.server.lua يحتاج تشغيل islands.server.lua أولاً")
local island = map:FindFirstChild("PlayerIslands"):FindFirstChild("PlayerIsland_" .. ISLAND_INDEX)
local old = island:FindFirstChild("Hotel")
if old then
	old:Destroy()
end
local hotel = Instance.new("Folder")
hotel.Name = "Hotel"
hotel.Parent = island

local hotelName = Instance.new("StringValue")
hotelName.Name = "HotelName"
hotelName.Value = "اسم فندقك"
hotelName.Parent = hotel

----------------------------------------------------------------------
-- لوحة ألوان مدروسة: عاجي + حجر رملي + برونز ذهبي + زجاج فيروزي
----------------------------------------------------------------------
local C = {
	Ivory = Color3.fromRGB(248, 243, 232),
	Sandstone = Color3.fromRGB(226, 205, 170),
	SandstoneDark = Color3.fromRGB(196, 172, 132),
	Bronze = Color3.fromRGB(176, 132, 62),
	Gold = Color3.fromRGB(212, 175, 85),
	GoldLight = Color3.fromRGB(242, 214, 140),
	TealGlass = Color3.fromRGB(72, 160, 185),
	DeepGlass = Color3.fromRGB(30, 92, 125),
	Navy = Color3.fromRGB(16, 42, 72),
	Marble = Color3.fromRGB(240, 236, 226),
	MarbleDark = Color3.fromRGB(58, 60, 70),
	Wood = Color3.fromRGB(146, 98, 58),
	WoodDark = Color3.fromRGB(96, 62, 36),
	Terracotta = Color3.fromRGB(178, 96, 64),
	Red = Color3.fromRGB(160, 30, 48),
	Teal = Color3.fromRGB(16, 122, 128),
	SofaBlue = Color3.fromRGB(34, 72, 118),
	SofaCream = Color3.fromRGB(240, 230, 212),
	Leaf = Color3.fromRGB(34, 138, 72),
	LeafDark = Color3.fromRGB(22, 102, 52),
	LeafLight = Color3.fromRGB(74, 172, 92),
	Trunk = Color3.fromRGB(104, 70, 42),
	Water = Color3.fromRGB(52, 172, 222),
	WaterDeep = Color3.fromRGB(24, 116, 176),
	LampGlow = Color3.fromRGB(255, 214, 138),
	WindowWarm = Color3.fromRGB(255, 196, 110),
	WindowCool = Color3.fromRGB(150, 205, 235),
	BedWhite = Color3.fromRGB(252, 250, 246),
	Blanket = Color3.fromRGB(18, 84, 128),
	Curtain = Color3.fromRGB(214, 188, 148),
	Black = Color3.fromRGB(26, 26, 32),
	Chrome = Color3.fromRGB(205, 210, 216),
	Stone = Color3.fromRGB(198, 188, 168),
	StoneDark = Color3.fromRGB(150, 140, 120),
}
-- هوية لونية لكل جزيرة حتى لا تكون الفنادق الستة نسخاً متطابقة
local ACCENTS = {
	[2] = { TealGlass = Color3.fromRGB(232, 130, 140), DeepGlass = Color3.fromRGB(150, 55, 85), Teal = Color3.fromRGB(190, 70, 95), Blanket = Color3.fromRGB(150, 45, 80), SofaBlue = Color3.fromRGB(130, 55, 90) },
	[3] = { TealGlass = Color3.fromRGB(80, 200, 160), DeepGlass = Color3.fromRGB(25, 120, 90), Teal = Color3.fromRGB(20, 150, 110), Blanket = Color3.fromRGB(15, 110, 85), SofaBlue = Color3.fromRGB(30, 110, 95) },
	[4] = { TealGlass = Color3.fromRGB(165, 130, 235), DeepGlass = Color3.fromRGB(95, 60, 165), Teal = Color3.fromRGB(120, 80, 190), Blanket = Color3.fromRGB(90, 55, 150), SofaBlue = Color3.fromRGB(85, 60, 140) },
	[5] = { TealGlass = Color3.fromRGB(245, 170, 90), DeepGlass = Color3.fromRGB(175, 95, 35), Teal = Color3.fromRGB(220, 120, 45), Blanket = Color3.fromRGB(180, 85, 30), SofaBlue = Color3.fromRGB(150, 85, 55) },
	[6] = { TealGlass = Color3.fromRGB(110, 160, 245), DeepGlass = Color3.fromRGB(45, 85, 190), Teal = Color3.fromRGB(55, 110, 215), Blanket = Color3.fromRGB(40, 80, 175), SofaBlue = Color3.fromRGB(45, 80, 160) },
}
if ACCENTS[ISLAND_INDEX] then
	for k, v in pairs(ACCENTS[ISLAND_INDEX]) do C[k] = v end
end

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
	Slate = Enum.Material.Slate,
}

local function toWorld(x, y, z)
	return center + right * x + up * (SLAB_TOP + y) + dir * z
end

local function part(name, sx, sy, sz, x, y, z, color, material, opts)
	opts = opts or {}
	local p = Instance.new(opts.class or "Part")
	p.Name = name
	p.Size = Vector3.new(sx, sy, sz)
	local cf = CFrame.fromMatrix(toWorld(x, y, z), right, up, dir)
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
	p.Parent = opts.parent or hotel
	return p
end

local function box(name, sx, sy, sz, x, y, z, color, material, opts)
	return part(name, sx, sy, sz, x, y, z, color, material, opts)
end

local function cyl(name, diameter, height, x, y, z, color, material, opts)
	opts = opts or {}
	opts.shape = Enum.PartType.Cylinder
	opts.angles = opts.angles or { 0, 0, math.rad(90) }
	return part(name, height, diameter, diameter, x, y, z, color, material, opts)
end

local function ball(name, diameter, x, y, z, color, material, opts)
	opts = opts or {}
	opts.shape = Enum.PartType.Ball
	return part(name, diameter, diameter, diameter, x, y, z, color, material, opts)
end

-- إسفين (سقف مائل / جملون)
local function wedge(name, sx, sy, sz, x, y, z, color, material, yaw)
	return part(name, sx, sy, sz, x, y, z, color, material,
		{ class = "WedgePart", angles = { 0, yaw or 0, 0 } })
end

local function light(parent, color, brightness, range)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Brightness = brightness
	l.Range = range
	l.Shadows = false
	l.Parent = parent
	return l
end

local function signText(board, text, fg, labelName)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.Name = labelName or "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = fg
	label.TextScaled = true
	if Font and Font.fromEnum then
		label.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	end
	label.Parent = gui
	return label
end

----------------------------------------------------------------------
-- نخل واقعي: جذع منحني مقسّم + طبقتا سعف متدلي + جوز هند
----------------------------------------------------------------------
local function palm(x, z, scale, lean, baseY)
	scale = scale or 1
	lean = lean or 0
	baseY = baseY or 0
	local segs = 6
	local segH = 2.6 * scale
	local px, py = x, baseY
	for i = 1, segs do
		local t = i / segs
		local nx = x + lean * t * t * 9 * scale
		cyl("PalmTrunk", (1.7 - t * 0.7) * scale, segH + 0.4, (px + nx) / 2, py + segH / 2, z,
			i % 2 == 0 and C.Trunk or Color3.fromRGB(122, 84, 50), M.Wood,
			{ angles = { 0, 0, math.rad(90) - lean * t * 0.55 } })
		px, py = nx, py + segH
	end
	local topX, topY = px, py + 0.5
	ball("PalmCrown", 2.2 * scale, topX, topY, z, C.LeafDark, M.Smooth, { collide = false })
	for layer = 0, 1 do
		local count = layer == 0 and 9 or 7
		local len = (layer == 0 and 11 or 8.5) * scale
		local droop = layer == 0 and 0.62 or 0.3
		for i = 1, count do
			local ang = (i / count) * math.pi * 2 + layer * 0.35
			local fx, fz = math.cos(ang), math.sin(ang)
			-- سعفة من مقطعين: قاعدة صاعدة وطرف متدلٍ
			box("PalmFrond", len * 0.55, 0.28, 1.7 * scale,
				topX + fx * len * 0.26, topY + 0.9 * scale - layer * 0.5, z + fz * len * 0.26,
				layer == 0 and C.Leaf or C.LeafLight, M.Smooth,
				{ angles = { math.sin(ang) * droop * 0.45, -ang, -math.cos(ang) * droop * 0.45 }, collide = false })
			box("PalmFrondTip", len * 0.52, 0.24, 1.25 * scale,
				topX + fx * len * 0.72, topY + 0.35 * scale - layer * 0.5, z + fz * len * 0.72,
				layer == 0 and C.LeafDark or C.Leaf, M.Smooth,
				{ angles = { math.sin(ang) * droop, -ang, -math.cos(ang) * droop }, collide = false })
		end
	end
	for i = 1, 3 do
		ball("Coconut", 1.15 * scale, topX + math.cos(i * 2.1) * 1.1, topY - 1.3, z + math.sin(i * 2.1) * 1.1,
			C.WoodDark, M.Smooth, { collide = false })
	end
end

local function shrub(x, y, z, s, color)
	ball("Shrub", 3.4 * s, x, y + 1.5 * s, z, color or C.Leaf, M.Smooth)
	ball("Shrub", 2.5 * s, x + 1.1 * s, y + 2.5 * s, z + 0.5 * s, C.LeafDark, M.Smooth)
	ball("Shrub", 2.2 * s, x - 1.2 * s, y + 2.3 * s, z - 0.4 * s, C.LeafLight, M.Smooth)
end

local function planter(x, z, baseY, big)
	baseY = baseY or 0
	local s = big and 1.45 or 1
	cyl("Planter", 3.6 * s, 2.4 * s, x, baseY + 1.2 * s, z, C.MarbleDark, M.Granite)
	cyl("PlanterRim", 4 * s, 0.55, x, baseY + 2.4 * s, z, C.Bronze, M.Metal)
	shrub(x, baseY + 2.2 * s, z, s)
	for i = 1, 6 do
		local ang = i * 1.05
		ball("FlowerDot", 0.6, x + math.cos(ang) * 1.7 * s, baseY + 4.1 * s, z + math.sin(ang) * 1.7 * s,
			i % 2 == 0 and Color3.fromRGB(245, 120, 170) or Color3.fromRGB(250, 205, 90),
			M.Neon, { collide = false })
	end
end

local function lampPost(x, z, baseY, withLight)
	baseY = baseY or 0
	cyl("LampBase", 1.8, 1.1, x, baseY + 0.55, z, C.Navy, M.Metal)
	cyl("LampPole", 0.45, 9.5, x, baseY + 5.4, z, C.Navy, M.Metal)
	cyl("LampCollar", 1, 0.55, x, baseY + 9.6, z, C.Bronze, M.Metal)
	local bulb = ball("LampBulb", 1.9, x, baseY + 11, z, C.LampGlow, M.Neon, { collide = false })
	cyl("LampCap", 2.5, 0.55, x, baseY + 12.1, z, C.Bronze, M.Metal)
	ball("LampFinial", 0.7, x, baseY + 12.7, z, C.GoldLight, M.Metal)
	if withLight then
		light(bulb, Color3.fromRGB(255, 205, 130), 1.7, 38)
	end
end

local function bench(x, z, yaw)
	local o = { angles = { 0, yaw, 0 } }
	local c, s = math.cos(yaw), math.sin(yaw)
	local function lb(name, sx, sy, sz, lx, ly, lz, col, mat)
		box(name, sx, sy, sz, x + lx * c + lz * s, ly, z - lx * s + lz * c, col, mat, o)
	end
	for i = -1, 1 do
		lb("BenchSlat", 6.4, 0.35, 0.85, 0, 1.9, i * 0.95, C.Wood, M.Wood)
		lb("BenchBack", 6.4, 0.8, 0.3, 0, 3.1 + i * 0.95, 1.55, C.Wood, M.Wood)
	end
	for _, sx in ipairs({ -1, 1 }) do
		lb("BenchLeg", 0.5, 1.9, 2.6, 2.7 * sx, 0.95, 0, C.MarbleDark, M.Metal)
	end
end

----------------------------------------------------------------------
-- أبعاد المبنى: واجهة z=-4، خلف z=36، عرض 80
----------------------------------------------------------------------
local W, FRONT, BACK = 80, -4, 36
local PODIUM = 15 -- سقف البوديوم/اللوبي
local FLOOR_H = 11
local TOP = PODIUM + FLOOR_H * 3 -- 48 سقف الجناحين
local TOWER_TOP = 62

-- قاعدة حجرية للمبنى ودرجات محيطية
box("BuildingPlinth", W + 6, 1.6, BACK - FRONT + 6, 0, 0.8, (FRONT + BACK) / 2, C.Sandstone, M.Concrete)
box("PlinthTrim", W + 7, 0.7, BACK - FRONT + 7, 0, 1.75, (FRONT + BACK) / 2, C.Bronze, M.Metal)

-- الجدران الخلفية والجانبية بكتل متدرجة
box("BackWall", W, TOP, 1.8, 0, TOP / 2, BACK, C.Ivory, M.Concrete)
-- نوافذ الجدار الخلفي: 7 فتحات × 3 أدوار + زجاج بوديوم وباب خدمة
for f = 0, 2 do
	local wy = PODIUM + f * FLOOR_H + 5.6
	box("BackCornice", W + 2.4, 1.1, 2.6, 0, PODIUM + f * FLOOR_H, BACK + 0.4, C.Sandstone, M.Concrete)
	for i = -3, 3 do
		local x = i * 11
		local lit = (f + i) % 3 ~= 0
		box("BackWinFrame", 6.2, 8, 0.7, x, wy, BACK + 1, C.Sandstone, M.Concrete, { collide = false })
		box("BackWindow", 5.4, 7.3, 0.5, x, wy, BACK + 1.25,
			lit and C.WindowWarm or C.DeepGlass, M.Glass,
			{ transparency = lit and 0.08 or 0.25, collide = false })
		box("BackWinBar", 0.45, 7.3, 0.6, x, wy, BACK + 1.4, C.Bronze, M.Metal, { collide = false })
		box("BackWinBarH", 5.4, 0.45, 0.6, x, wy + 1.2, BACK + 1.4, C.Bronze, M.Metal, { collide = false })
		box("BackCurtain", 1.5, 7, 0.35, x + 1.9, wy, BACK + 1.5, C.Curtain, M.Fabric, { collide = false })
		box("BackFlowerBox", 5.6, 0.8, 1, x, wy - 4.3, BACK + 1.5, C.WoodDark, M.Wood, { collide = false })
		ball("BackFlower", 1, x - 1.8, wy - 3.6, BACK + 1.5, C.Red, M.Neon, { collide = false })
		ball("BackFlower", 1, x + 1.8, wy - 3.6, BACK + 1.5, C.GoldLight, M.Neon, { collide = false })
	end
end
box("BackCornice", W + 2.4, 1.1, 2.6, 0, TOP, BACK + 0.4, C.Sandstone, M.Concrete)
for _, s in ipairs({ -1, 1 }) do
	box("BackPodiumGlass", 30, 10.5, 0.6, 24 * s, 7.6, BACK + 1, C.TealGlass, M.Glass,
		{ transparency = 0.45, collide = false })
	for i = 0, 5 do
		box("BackPodiumMullion", 0.8, 11.4, 0.8, (10.5 + i * 5.4) * s, 7.6, BACK + 1.1, C.Bronze, M.Metal)
	end
end
box("ServiceDoor", 6, 11, 0.6, 0, 6.5, BACK + 1.1, C.Navy, M.Metal)
box("ServiceDoorTrim", 7, 0.6, 0.8, 0, 12.3, BACK + 1.1, C.Gold, M.Metal, { collide = false })
ball("ServiceLamp", 1, 0, 13.6, BACK + 1.6, C.LampGlow, M.Neon, { collide = false })
for _, s in ipairs({ -1, 1 }) do
	box("SideWall", 1.8, TOP - FLOOR_H, BACK - FRONT, (W / 2) * s, (TOP - FLOOR_H) / 2, (FRONT + BACK) / 2, C.Ivory, M.Concrete)
	box("SideWallTop", 1.8, FLOOR_H, BACK - FRONT - 8, (W / 2 - 3) * s, TOP - FLOOR_H / 2, (FRONT + BACK) / 2 + 2, C.Ivory, M.Concrete)
	-- نوافذ جانبية مقوسة مضيئة بدرجات متفاوتة
	for f = 0, 2 do
		for i = 0, 2 do
			local wy = PODIUM + f * FLOOR_H + 5.6
			local wz = 2 + i * 13
			local lit = (f + i) % 3 ~= 1
			box("SideWinFrame", 0.6, 7.6, 5.6, (W / 2 + 0.9) * s, wy, wz, C.Sandstone, M.Concrete, { collide = false })
			box("SideWindow", 0.5, 6.9, 4.8, (W / 2 + 1.05) * s, wy, wz,
				lit and C.WindowWarm or C.DeepGlass, M.Glass, { transparency = lit and 0.08 or 0.25, collide = false })
			box("SideWinBar", 0.55, 6.9, 0.45, (W / 2 + 1.15) * s, wy, wz, C.Bronze, M.Metal, { collide = false })
		end
	end
	-- نوافذ بوديوم جانبية زجاجية
	box("PodiumSideGlass", 0.6, 10.5, 30, (W / 2 + 0.95) * s, 7.6, 14, C.TealGlass, M.Glass,
		{ transparency = 0.45, collide = false })
	for i = 0, 5 do
		box("PodiumSideMullion", 0.8, 11.4, 0.8, (W / 2 + 1) * s, 7.6, 0.5 + i * 5.4, C.Bronze, M.Metal)
	end
end

-- أشرطة كورنيش بين الأدوار على الواجهة والجوانب
for f = 0, 3 do
	local y = PODIUM + f * FLOOR_H
	if f < 3 or true then
		box("Cornice", W + 2.4, 1.1, 2.6, 0, y, FRONT - 0.4, C.Sandstone, M.Concrete)
		box("CorniceGold", W + 2.8, 0.45, 2.9, 0, y - 0.75, FRONT - 0.4, C.Bronze, M.Metal, { collide = false })
		for _, s in ipairs({ -1, 1 }) do
			box("CorniceSide", 2.6, 1.1, BACK - FRONT + 2, (W / 2 + 0.4) * s, y, (FRONT + BACK) / 2, C.Sandstone, M.Concrete)
		end
	end
end

----------------------------------------------------------------------
-- واجهة البوديوم: زجاج فيروزي بأقواس وأعمدة حجرية
----------------------------------------------------------------------
for _, s in ipairs({ -1, 1 }) do
	box("PodiumGlass", 27, 11.8, 0.6, 25 * s, 7.8, FRONT, C.TealGlass, M.Glass,
		{ transparency = 0.42, collide = false })
	-- إضاءة داخلية دافئة خلف الزجاج
	box("PodiumGlow", 26, 10.5, 0.4, 25 * s, 7.6, FRONT + 2.2, C.WindowWarm, M.Neon,
		{ transparency = 0.55, collide = false })
	for i = 0, 5 do
		local x = (12.5 + i * 5.2) * s
		cyl("PodiumColumn", 1.9, 13.4, x, 7.5, FRONT - 0.9, C.Sandstone, M.Concrete)
		cyl("PodiumColumnBase", 2.7, 1.1, x, 1.4, FRONT - 0.9, C.Bronze, M.Metal)
		cyl("PodiumColumnCap", 2.7, 1.1, x, 13.9, FRONT - 0.9, C.Bronze, M.Metal)
	end
	-- أقواس حجرية فوق فتحات الزجاج
	for i = 0, 4 do
		local cx = (15.1 + i * 5.2) * s
		for j = 0, 6 do
			local ang = math.pi * (j / 6)
			box("PodiumArch", 1.5, 1.1, 1.1, cx + math.cos(ang) * 2.2 * s, 13.4 + math.sin(ang) * 1.7, FRONT - 0.9,
				C.SandstoneDark, M.Concrete, { angles = { 0, 0, (ang - math.pi / 2) * s }, collide = false })
		end
	end
	box("PodiumSill", 28, 1.3, 1.8, 25 * s, 1.6, FRONT - 0.4, C.MarbleDark, M.Granite)
	-- ستائر داخلية
	for i = 0, 3 do
		box("PodiumCurtain", 3.2, 10.8, 0.5, (16 + i * 6.4) * s, 7.6, FRONT + 1.4, C.Curtain, M.Fabric, { collide = false })
	end
end

----------------------------------------------------------------------
-- المدخل المهيب: رواق بأعمدة + جملون + باب دوّار زجاجي
----------------------------------------------------------------------
box("PorticoPlatform", 34, 1.8, 15, 0, 0.9, FRONT - 7.5, C.Marble, M.Marble)
for i = 0, 3 do
	box("PorticoStep", 30 - i * 2.4, 0.6, 2.4, 0, 0.3 + i * 0.45, FRONT - 16.2 + i * 1.25, C.Marble, M.Marble)
	box("PorticoStepTrim", 30 - i * 2.4, 0.22, 0.5, 0, 0.62 + i * 0.45, FRONT - 17.2 + i * 1.25, C.Bronze, M.Metal, { collide = false })
end
for _, sx in ipairs({ -14, -8.4, 8.4, 14 }) do
	cyl("PorticoColumn", 2.4, 15.5, sx, 9.4, FRONT - 12.5, C.Marble, M.Marble)
	cyl("PorticoColumnBase", 3.4, 1.4, sx, 2.4, FRONT - 12.5, C.Bronze, M.Metal)
	cyl("PorticoColumnCap", 3.4, 1.4, sx, 16.6, FRONT - 12.5, C.Bronze, M.Metal)
	-- أخاديد العمود
	for g = 0, 5 do
		local ga = g * math.pi / 3
		box("ColumnFlute", 0.35, 13.5, 0.35, sx + math.cos(ga) * 1.22, 9.4, FRONT - 12.5 + math.sin(ga) * 1.22,
			C.Sandstone, M.Concrete, { collide = false })
	end
end
box("PorticoBeam", 34, 2.6, 4.4, 0, 18.4, FRONT - 12.5, C.Ivory, M.Concrete)
box("PorticoBeamTrim", 34.8, 0.7, 4.9, 0, 16.9, FRONT - 12.5, C.Bronze, M.Metal, { collide = false })
-- جملون مثلثي (إسفينان متقابلان) بزخرفة ذهبية
wedge("PedimentL", 17.5, 5.2, 4.2, -8.6, 22.3, FRONT - 12.5, C.Sandstone, M.Concrete, math.rad(90))
wedge("PedimentR", 17.5, 5.2, 4.2, 8.6, 22.3, FRONT - 12.5, C.Sandstone, M.Concrete, math.rad(-90))
ball("PedimentOrb", 3, 0, 23.2, FRONT - 14.8, C.GoldLight, M.Neon, { collide = false })
box("PedimentBand", 35, 0.8, 4.6, 0, 19.9, FRONT - 12.5, C.Bronze, M.Metal, { collide = false })
-- سقف رواق زجاجي مائل بين الأعمدة والمبنى
box("PorticoRoof", 32, 0.5, 13, 0, 17.6, FRONT - 6.4, C.TealGlass, M.Glass,
	{ transparency = 0.35, angles = { math.rad(-7), 0, 0 }, collide = false })
for i = -3, 3 do
	box("PorticoRoofRib", 0.6, 0.7, 13.2, i * 4.6, 17.75, FRONT - 6.4, C.Bronze, M.Metal,
		{ angles = { math.rad(-7), 0, 0 }, collide = false })
end
for i = -3, 3 do
	local b = ball("PorticoLight", 1, i * 4.4, 16.2, FRONT - 12.5, C.LampGlow, M.Neon, { collide = false })
	if i == 0 then
		light(b, Color3.fromRGB(255, 212, 142), 2, 42)
	end
end
-- باب دوّار + أبواب جانبية
cyl("RevolvingDoorGlass", 7.6, 10.5, 0, 7, FRONT - 1, C.TealGlass, M.Glass, { transparency = 0.4 })
cyl("RevolvingDoorTop", 8.4, 0.9, 0, 12.7, FRONT - 1, C.Bronze, M.Metal)
cyl("RevolvingDoorBase", 8.4, 0.7, 0, 2, FRONT - 1, C.MarbleDark, M.Granite)
for i = 0, 3 do
	local ang = i * math.pi / 2 + 0.4
	box("RevolvingWing", 3.6, 9.8, 0.3, math.cos(ang) * 1.8, 7, FRONT - 1 + math.sin(ang) * 1.8,
		C.DeepGlass, M.Glass, { transparency = 0.3, angles = { 0, -ang, 0 }, collide = false })
end
for _, s in ipairs({ -1, 1 }) do
	box("SideDoor", 4.8, 10.5, 0.45, 8.2 * s, 7, FRONT, C.DeepGlass, M.Glass, { transparency = 0.3 })
	box("SideDoorFrame", 5.6, 11.3, 0.35, 8.2 * s, 7, FRONT + 0.25, C.Bronze, M.Metal, { collide = false })
	cyl("DoorHandle", 0.32, 4.6, 6.4 * s, 6.4, FRONT - 0.6, C.GoldLight, M.Metal)
	planter(12.5 * s, FRONT - 13.5, 1.8, true)
end
box("WelcomeMat", 13, 0.3, 6, 0, 1.95, FRONT - 8.5, C.Navy, M.Fabric, { collide = false })
box("WelcomeMatTrim", 13.6, 0.26, 6.6, 0, 1.9, FRONT - 8.5, C.Gold, M.Metal, { collide = false })

----------------------------------------------------------------------
-- أدوار الغرف: نوافذ مقوسة + شرفات حقيقية بدرابزين زجاجي
----------------------------------------------------------------------
local function guestBay(x, floorY, litSeed, withBalcony)
	-- جدار الواجهة حول النافذة
	box("BayWall", 10.6, FLOOR_H, 1.5, x, floorY + FLOOR_H / 2, FRONT + 1.6, C.Ivory, M.Concrete)
	-- إطار حجري ونافذة مقوسة
	box("WinFrame", 6.6, 8.6, 0.8, x, floorY + 5.7, FRONT + 0.75, C.Sandstone, M.Concrete, { collide = false })
	local lit = litSeed % 4 ~= 2
	box("WinGlass", 5.7, 7.8, 0.55, x, floorY + 5.7, FRONT + 0.55,
		lit and (litSeed % 2 == 0 and C.WindowWarm or Color3.fromRGB(255, 220, 165)) or C.DeepGlass,
		M.Glass, { transparency = lit and 0.06 or 0.22, collide = false })
	for j = 0, 6 do
		local ang = math.pi * (j / 6)
		box("WinArch", 1.7, 1.15, 0.95, x + math.cos(ang) * 3.1, floorY + 9.9 + math.sin(ang) * 1.55, FRONT + 0.7,
			C.SandstoneDark, M.Concrete, { angles = { 0, 0, ang - math.pi / 2 }, collide = false })
	end
	ball("WinKeystone", 1.15, x, floorY + 11.6, FRONT + 0.55, C.Bronze, M.Metal, { collide = false })
	box("WinBarV", 0.42, 7.8, 0.65, x, floorY + 5.7, FRONT + 0.45, C.Bronze, M.Metal, { collide = false })
	box("WinBarH", 5.7, 0.42, 0.65, x, floorY + 7.6, FRONT + 0.45, C.Bronze, M.Metal, { collide = false })
	for _, s in ipairs({ -1, 1 }) do
		box("WinCurtain", 1.55, 7.6, 0.4, x + 2.05 * s, floorY + 5.7, FRONT + 0.3, C.Curtain, M.Fabric, { collide = false })
		box("WinShutter", 1.7, 7.8, 0.35, x + 4.35 * s, floorY + 5.7, FRONT + 0.65, C.Teal, M.Wood, { collide = false })
		for slat = 0, 4 do
			box("ShutterSlat", 1.5, 0.32, 0.42, x + 4.35 * s, floorY + 3 + slat * 1.35, FRONT + 0.6,
				C.LeafDark, M.Wood, { collide = false })
		end
	end
	box("WinSill", 7.4, 0.7, 1.6, x, floorY + 1.15, FRONT + 0.4, C.Sandstone, M.Concrete, { collide = false })
	if withBalcony then
		box("BalconySlab", 9.2, 0.75, 4.6, x, floorY + 1.35, FRONT - 1.9, C.Marble, M.Marble)
		box("BalconyApron", 9.2, 1.1, 0.6, x, floorY + 0.7, FRONT - 4, C.Sandstone, M.Concrete, { collide = false })
		-- درابزين زجاجي بإطار برونزي وأعمدة
		box("BalconyGlass", 9.2, 2.5, 0.3, x, floorY + 3.1, FRONT - 4.05, C.TealGlass, M.Glass,
			{ transparency = 0.45, collide = false })
		box("BalconyRail", 9.5, 0.45, 0.6, x, floorY + 4.5, FRONT - 4.05, C.Bronze, M.Metal)
		for _, s in ipairs({ -1, 1 }) do
			box("BalconyGlassSide", 0.3, 2.5, 4.4, x + 4.5 * s, floorY + 3.1, FRONT - 1.95, C.TealGlass, M.Glass,
				{ transparency = 0.45, collide = false })
			box("BalconyRailSide", 0.6, 0.45, 4.6, x + 4.5 * s, floorY + 4.5, FRONT - 1.95, C.Bronze, M.Metal)
			cyl("BalconyPost", 0.42, 3.1, x + 4.5 * s, floorY + 3.2, FRONT - 4.05, C.Bronze, M.Metal)
			ball("BalconyPostTop", 0.72, x + 4.5 * s, floorY + 4.95, FRONT - 4.05, C.GoldLight, M.Metal)
			-- كرسي وطاولة صغيرة على الشرفة
			box("BalconyChair", 1.9, 0.45, 1.9, x + 2.9 * s, floorY + 2.5, FRONT - 2.6, C.SofaCream, M.Fabric)
			box("BalconyChairBack", 1.9, 2.2, 0.4, x + 2.9 * s, floorY + 3.6, FRONT - 1.75, C.Teal, M.Fabric)
		end
		cyl("BalconyTable", 1.7, 0.35, x, floorY + 3.3, FRONT - 2.7, C.Marble, M.Marble)
		cyl("BalconyTableLeg", 0.35, 1.6, x, floorY + 2.5, FRONT - 2.7, C.Bronze, M.Metal)
		-- صندوق ورد على الدرابزين
		box("FlowerBox", 6.8, 0.9, 1, x, floorY + 4.1, FRONT - 4.5, C.WoodDark, M.Wood, { collide = false })
		for i = 0, 6 do
			ball("BalconyFlower", 0.85, x - 2.9 + i * 0.97, floorY + 4.85, FRONT - 4.5,
				i % 2 == 0 and Color3.fromRGB(238, 96, 140) or Color3.fromRGB(250, 205, 90),
				M.Smooth, { collide = false })
			ball("BalconyLeaf", 0.8, x - 2.4 + i * 0.97, floorY + 4.6, FRONT - 4.35, C.Leaf, M.Smooth, { collide = false })
		end
		-- مصباح حائط دافئ
		local wl = ball("WallLantern", 0.85, x + 4.9, floorY + 8.6, FRONT + 0.2, C.LampGlow, M.Neon, { collide = false })
		if litSeed % 3 == 0 then
			light(wl, Color3.fromRGB(255, 208, 138), 0.9, 20)
		end
	end
end

for f = 0, 2 do
	local floorY = PODIUM + f * FLOOR_H
	local setback = f == 2 and 1 or 0
	for i = 0, 6 do
		local x = -33 + i * 11
		if not (f == 2 and (i == 0 or i == 6)) then
			guestBay(x, floorY, i + f * 3, true)
		end
	end
	-- أعمدة واجهة بين الفتحات بكامل ارتفاع الدور
	for i = 0, 7 do
		local x = -38.5 + i * 11
		if not (f == 2 and (i == 0 or i == 7)) then
			box("FacadePilaster", 1.7, FLOOR_H, 1.1, x, floorY + FLOOR_H / 2, FRONT + 0.75, C.Sandstone, M.Concrete, { collide = false })
			box("PilasterCapital", 2.3, 0.9, 1.5, x, floorY + FLOOR_H - 0.6, FRONT + 0.75, C.Bronze, M.Metal, { collide = false })
		end
	end
	if setback == 1 then
		for _, s in ipairs({ -1, 1 }) do
			box("TopFloorSide", 11, FLOOR_H, 1.5, 34.5 * s, floorY + FLOOR_H / 2, FRONT + 4.6, C.Ivory, M.Concrete)
			box("TerraceFloor", 13, 0.8, 12, 34.5 * s, floorY + 0.4, FRONT + 1, C.Wood, M.WoodPlanks)
			box("TerraceRail", 13, 0.45, 0.6, 34.5 * s, floorY + 3.4, FRONT - 4.6, C.Bronze, M.Metal)
			box("TerraceGlass", 13, 2.4, 0.3, 34.5 * s, floorY + 2, FRONT - 4.6, C.TealGlass, M.Glass,
				{ transparency = 0.45, collide = false })
			palm(37.5 * s, FRONT + 1, 0.62, -0.08 * s, floorY + 0.8)
			planter(30.5 * s, FRONT - 2.5, floorY + 0.8, false)
		end
	end
end

----------------------------------------------------------------------
-- البرج المركزي: كتلة متقدمة + تاج + قبة + لوحة اسم الفندق
----------------------------------------------------------------------
box("TowerBody", 26, TOWER_TOP - PODIUM, 30, 0, (PODIUM + TOWER_TOP) / 2, 9, C.Ivory, M.Concrete)
box("TowerFront", 22, TOWER_TOP - PODIUM, 2, 0, (PODIUM + TOWER_TOP) / 2, FRONT - 2.6, C.Sandstone, M.Concrete)
for _, s in ipairs({ -1, 1 }) do
	box("TowerCorner", 2.2, TOWER_TOP - PODIUM, 2.2, 12.4 * s, (PODIUM + TOWER_TOP) / 2, FRONT - 2.6, C.SandstoneDark, M.Concrete, { collide = false })
	cyl("TowerColumn", 1.7, TOWER_TOP - PODIUM - 2, 10.6 * s, (PODIUM + TOWER_TOP) / 2, FRONT - 4.2, C.Marble, M.Marble)
end
-- نوافذ البرج: 3 فتحات × 4 أدوار بقوس ودرجات إضاءة
for f = 0, 3 do
	local wy = PODIUM + 6 + f * 11.5
	if wy < TOWER_TOP - 4 then
		for i = -1, 1 do
			local x = i * 6.8
			local lit = (f + i) % 3 ~= 0
			box("TowerWinFrame", 4.9, 8.4, 0.8, x, wy, FRONT - 3.8, C.Bronze, M.Metal, { collide = false })
			box("TowerWindow", 4.1, 7.6, 0.55, x, wy, FRONT - 4,
				lit and C.WindowWarm or C.DeepGlass, M.Glass, { transparency = lit and 0.07 or 0.22, collide = false })
			box("TowerWinBar", 0.4, 7.6, 0.65, x, wy, FRONT - 4.1, C.Bronze, M.Metal, { collide = false })
			for j = 0, 5 do
				local ang = math.pi * (j / 5)
				box("TowerWinArch", 1.4, 1, 0.9, x + math.cos(ang) * 2.35, wy + 4.1 + math.sin(ang) * 1.25, FRONT - 3.8,
					C.SandstoneDark, M.Concrete, { angles = { 0, 0, ang - math.pi / 2 }, collide = false })
			end
		end
		box("TowerBand", 27.5, 0.9, 3.2, 0, wy - 5.4, FRONT - 3.2, C.Sandstone, M.Concrete, { collide = false })
	end
end
-- تاج البرج وقبته
box("TowerCrown", 29, 2.2, 33, 0, TOWER_TOP + 1.1, 9, C.Sandstone, M.Concrete)
box("TowerCrownTrim", 30, 0.7, 34, 0, TOWER_TOP + 2.4, 9, C.Bronze, M.Metal, { collide = false })
for i = -4, 4 do
	ball("CrownLight", 0.95, i * 3.2, TOWER_TOP + 3.1, FRONT - 6.6, C.LampGlow, M.Neon, { collide = false })
end
cyl("DomeBase", 19, 3.4, 0, TOWER_TOP + 4.2, 12, C.Sandstone, M.Concrete)
for i = 0, 11 do
	local ang = i * math.pi / 6
	cyl("DomeColumn", 0.85, 4.6, math.cos(ang) * 8.6, TOWER_TOP + 8, 12 + math.sin(ang) * 8.6, C.Marble, M.Marble)
	ball("DomeLantern", 0.8, math.cos(ang) * 9.6, TOWER_TOP + 6.4, 12 + math.sin(ang) * 9.6, C.LampGlow, M.Neon, { collide = false })
end
-- قبة من طبقات كروية مقصوصة تقريبياً + هلال/كرة ذهبية
ball("Dome", 18.5, 0, TOWER_TOP + 9.2, 12, C.Teal, M.Metal)
ball("DomeUpper", 13, 0, TOWER_TOP + 13.4, 12, Color3.fromRGB(22, 140, 148), M.Metal)
cyl("DomeSpire", 0.7, 6.5, 0, TOWER_TOP + 19.5, 12, C.Bronze, M.Metal)
local spireOrb = ball("DomeOrb", 2.5, 0, TOWER_TOP + 23.4, 12, C.GoldLight, M.Neon, { collide = false })
light(spireOrb, Color3.fromRGB(255, 216, 150), 2, 60)
-- لوحة اسم الفندق أنيقة تحت التاج (النص يغيّره اللاعب)
local nameBoard = box("HotelNameBoard", 30, 4.6, 1.1, 0, TOWER_TOP - 2.6, FRONT - 5.2, C.Navy, M.Smooth)
box("HotelNameBoardTrim", 31, 0.55, 1.4, 0, TOWER_TOP - 0.1, FRONT - 5.2, C.Gold, M.Metal, { collide = false })
box("HotelNameBoardTrim2", 31, 0.55, 1.4, 0, TOWER_TOP - 5.1, FRONT - 5.2, C.Gold, M.Metal, { collide = false })
for _, s in ipairs({ -1, 1 }) do
	ball("SignStar", 1.7, 16.4 * s, TOWER_TOP - 2.6, FRONT - 5.2, C.GoldLight, M.Neon, { collide = false })
end
signText(nameBoard, "✦ " .. hotelName.Value .. " ✦", C.GoldLight, "HotelNameLabel")

----------------------------------------------------------------------
-- تراسات السطح: مسبح إنفينيتي + برجولات + كراسي + نخل
----------------------------------------------------------------------
box("RoofSlab", W + 3, 1.5, BACK - FRONT + 3, 0, TOP + 0.75, (FRONT + BACK) / 2, C.Sandstone, M.Concrete)
box("RoofTrim", W + 4, 0.65, BACK - FRONT + 4, 0, TOP + 1.7, (FRONT + BACK) / 2, C.Bronze, M.Metal, { collide = false })
for _, s in ipairs({ -1, 1 }) do
	local cx = 26 * s
	box("RoofDeck", 27, 0.55, 30, cx, TOP + 1.8, 12, C.Wood, M.WoodPlanks)
	-- درابزين زجاجي حول التراس
	box("RoofRailGlass", 27, 2.5, 0.3, cx, TOP + 3.4, FRONT - 1.6, C.TealGlass, M.Glass,
		{ transparency = 0.45, collide = false })
	box("RoofRail", 27.4, 0.45, 0.6, cx, TOP + 4.8, FRONT - 1.6, C.Bronze, M.Metal)
	for i = 0, 6 do
		cyl("RoofRailPost", 0.4, 2.9, cx - 13 + i * 4.33, TOP + 3.5, FRONT - 1.6, C.Bronze, M.Metal)
		ball("RoofRailLight", 0.7, cx - 13 + i * 4.33, TOP + 5.35, FRONT - 1.6, C.LampGlow, M.Neon, { collide = false })
	end
	-- برجولا خشبية بستائر
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			box("PergolaPost", 0.85, 8.6, 0.85, cx + 8 * sx, TOP + 6.2, 20 + 6.5 * sz, C.WoodDark, M.Wood)
		end
	end
	for i = 0, 7 do
		box("PergolaBeam", 18, 0.6, 1.15, cx, TOP + 10.8, 13 + i * 2.05, C.Wood, M.Wood)
	end
	box("PergolaCurtain", 0.45, 7.6, 12, cx - 8, TOP + 6, 20, C.SofaCream, M.Fabric, { collide = false })
	box("PergolaSofa", 11, 1.9, 4.4, cx, TOP + 3.1, 23.5, C.SofaCream, M.Fabric)
	box("PergolaSofaBack", 11, 3.4, 1.3, cx, TOP + 5.2, 25.4, C.Teal, M.Fabric)
	for i = -1, 1 do
		box("PergolaPillow", 2.2, 2.2, 0.8, cx + i * 3.4, TOP + 4.9, 24.6,
			i == 0 and C.Red or C.Gold, M.Fabric, { collide = false })
	end
	palm(cx + 11.5 * s, 2, 0.72, -0.07 * s, TOP + 2)
	planter(cx - 11 * s, 26, TOP + 2, false)
end
-- مسبح إنفينيتي على تراس يسار
do
	local px, pz, py = -26, 4, TOP + 2
	box("InfinityBasin", 23, 2.2, 12.5, px, py + 1.1, pz, C.Marble, M.Marble)
	box("InfinityWater", 21.6, 0.55, 11.1, px, py + 2.25, pz, C.Water, M.Glass, { transparency = 0.16, collide = false })
	box("InfinityEdge", 23, 2.6, 0.4, px, py + 2.2, pz - 6.4, C.TealGlass, M.Glass, { transparency = 0.4, collide = false })
	for i = 0, 3 do
		box("InfinityLane", 20, 0.14, 0.5, px, py + 2.56, pz - 3.6 + i * 2.4, C.Navy, M.Smooth, { collide = false })
	end
	for i = 0, 2 do
		box("RoofLounger", 3.1, 0.65, 6.8, px - 7 + i * 6.5, py + 0.75, pz + 9.6, C.SofaCream, M.Fabric)
		box("RoofLoungerBack", 3.1, 0.65, 3.2, px - 7 + i * 6.5, py + 1.7, pz + 12.6, C.Teal, M.Fabric,
			{ angles = { math.rad(-38), 0, 0 } })
	end
end
-- بار سطح يمين
do
	local bx, bz, by = 26, 4, TOP + 2
	box("RoofBar", 16, 3.6, 3.4, bx, by + 1.8, bz + 3, C.WoodDark, M.Wood)
	box("RoofBarTop", 17, 0.6, 4.2, bx, by + 3.9, bz + 3, C.Marble, M.Marble)
	box("RoofBarGlow", 16.2, 0.5, 0.35, bx, by + 3.1, bz + 1.2, C.GoldLight, M.Neon, { collide = false })
	for i = 0, 4 do
		cyl("BarStoolSeat", 2, 0.55, bx - 6 + i * 3, by + 2.5, bz - 1.4, C.Teal, M.Fabric)
		cyl("BarStoolLeg", 0.4, 2.3, bx - 6 + i * 3, by + 1.2, bz - 1.4, C.Chrome, M.Metal)
		cyl("BarBottle", 0.55, 1.8, bx - 6 + i * 3, by + 5.1, bz + 3.6,
			i % 2 == 0 and C.Teal or C.Red, M.Glass, { collide = false })
	end
	for i = -2, 2 do
		ball("BarPendant", 0.9, bx + i * 3.6, by + 8.6, bz + 2, C.LampGlow, M.Neon, { collide = false })
		cyl("BarPendantRod", 0.18, 2.6, bx + i * 3.6, by + 10, bz + 2, C.Bronze, M.Metal, { collide = false })
	end
end

----------------------------------------------------------------------
-- الساحة الأمامية: بلاط حجري، سجادة، مسبح، نافورة، كابانات
----------------------------------------------------------------------
box("Plaza", 86, 0.7, 40, 0, 0.35, -24, C.Stone, M.Concrete)
for i = -5, 5 do
	box("PlazaJoint", 0.55, 0.78, 39, i * 8, 0.38, -24, C.StoneDark, M.Concrete, { collide = false })
	box("PlazaJointZ", 85, 0.78, 0.55, 0, 0.38, -24 + i * 4, C.StoneDark, M.Concrete, { collide = false })
end
cyl("PlazaMedallion", 17, 0.85, 0, 0.45, -30, C.Navy, M.Marble)
cyl("PlazaMedallionRing", 18.4, 0.8, 0, 0.42, -30, C.Bronze, M.Metal)
cyl("PlazaMedallionInner", 10, 0.9, 0, 0.48, -30, C.Sandstone, M.Marble)
-- سجادة حمراء من الجسر للمدخل
box("RedCarpet", 7.5, 0.25, 26, 0, 0.85, -31, C.Red, M.Fabric, { collide = false })
for _, s in ipairs({ -1, 1 }) do
	box("CarpetTrim", 0.55, 0.3, 26, 4 * s, 0.87, -31, C.Gold, M.Metal, { collide = false })
	for i = 0, 4 do
		cyl("RopePost", 0.42, 2.8, 5.8 * s, 2.1, -21 - i * 5.2, C.Gold, M.Metal)
		ball("RopePostTop", 0.8, 5.8 * s, 3.7, -21 - i * 5.2, C.GoldLight, M.Metal)
		if i < 4 then
			box("VelvetRope", 0.38, 0.38, 5.2, 5.8 * s, 3.25, -23.6 - i * 5.2, C.Red, M.Fabric, { collide = false })
		end
	end
	lampPost(10.5 * s, -24, 0.7, s == 1)
	lampPost(10.5 * s, -39, 0.7, false)
	bench(14 * s, -36, math.rad(90 * s))
end

-- مسبح منتجع يسار: شكل حر تقريبي + شلال + بار مائي
do
	local px, pz = -27, -27
	box("PoolDeck", 30, 0.9, 25, px, 0.75, pz, C.Wood, M.WoodPlanks)
	cyl("PoolBasinRound", 24, 1.7, px, 1.35, pz, C.Marble, M.Marble)
	cyl("PoolWaterRound", 22.4, 0.55, px, 2.1, pz, C.Water, M.Glass, { transparency = 0.16, collide = false })
	cyl("PoolIsland", 6.5, 1.9, px, 1.9, pz, C.Sandstone, M.Concrete)
	palm(px, pz, 0.78, 0.1, 2.6)
	for i = 1, 10 do
		local ang = i * math.pi / 5
		ball("PoolGlow", 0.75, px + math.cos(ang) * 10.2, 2.35, pz + math.sin(ang) * 10.2,
			C.LampGlow, M.Neon, { collide = false })
	end
	-- جدار شلال حجري
	box("WaterfallWall", 15, 9, 2.2, px, 5.2, pz + 12.6, C.StoneDark, M.Slate)
	box("WaterfallSheet", 11, 7.6, 0.5, px, 4.6, pz + 11.3, C.Water, M.Glass, { transparency = 0.35, collide = false })
	for i = -2, 2 do
		box("WaterfallStream", 0.7, 7.8, 0.6, px + i * 2.4, 4.5, pz + 11.15, C.WindowCool, M.Neon,
			{ transparency = 0.3, collide = false })
	end
	-- كراسي ومظلات مخططة
	local function lounger(x, z, yaw)
		local c, s = math.cos(yaw), math.sin(yaw)
		local function lb(name, sx, sy, sz, lx, ly, lz, col, mat, tilt)
			box(name, sx, sy, sz, x + lx * c + lz * s, ly, z - lx * s + lz * c, col, mat,
				{ angles = { tilt or 0, yaw, 0 } })
		end
		lb("LoungerBase", 3.2, 0.65, 7.2, 0, 1.55, 0, C.Ivory, M.Fabric)
		lb("LoungerBack", 3.2, 0.65, 3.6, 0, 2.6, 3.8, C.Teal, M.Fabric, math.rad(-40))
		lb("LoungerTowel", 2.4, 0.28, 4.6, 0, 2, -0.8, Color3.fromRGB(250, 200, 80), M.Fabric)
	end
	lounger(px - 10, pz - 13.5, 0)
	lounger(px - 4, pz - 13.5, 0)
	lounger(px + 4, pz - 13.5, 0)
	lounger(px + 10, pz - 13.5, 0)
	local function umbrella(x, z, color)
		cyl("UmbrellaPole", 0.38, 8.6, x, 5.2, z, C.Ivory, M.Metal)
		for i = 0, 7 do
			local ang = i * math.pi / 4
			wedge("UmbrellaPanel", 5.2, 1.6, 3.4, x + math.cos(ang) * 2.6, 9.9, z + math.sin(ang) * 2.6,
				i % 2 == 0 and color or C.Ivory, M.Fabric, -ang)
		end
		ball("UmbrellaTip", 0.85, x, 11, z, C.GoldLight, M.Metal)
	end
	umbrella(px - 7, pz - 14.5, C.Red)
	umbrella(px + 7, pz - 14.5, C.Teal)
end

-- نافورة متدرجة وكابانات يمين
do
	local fx, fz = 27, -24
	cyl("FountainBasin", 19, 2.4, fx, 1.9, fz, C.Marble, M.Marble)
	cyl("FountainRim", 20.2, 0.8, fx, 3.2, fz, C.Bronze, M.Metal)
	cyl("FountainWater", 17.4, 0.55, fx, 3, fz, C.Water, M.Glass, { transparency = 0.2, collide = false })
	cyl("FountainStem", 2.2, 6, fx, 5.8, fz, C.Marble, M.Marble)
	cyl("FountainBowl1", 9.5, 1.2, fx, 9.2, fz, C.Marble, M.Marble)
	cyl("FountainBowl1Water", 8.6, 0.45, fx, 9.8, fz, C.Water, M.Glass, { transparency = 0.2, collide = false })
	cyl("FountainStem2", 1.5, 4.4, fx, 11.6, fz, C.Marble, M.Marble)
	cyl("FountainBowl2", 6, 1, fx, 14.2, fz, C.Marble, M.Marble)
	ball("FountainOrb", 2.6, fx, 16.4, fz, C.GoldLight, M.Neon, { collide = false })
	for i = 1, 12 do
		local ang = i * math.pi / 6
		ball("FountainSpray", 0.85, fx + math.cos(ang) * 6.8, 7.6, fz + math.sin(ang) * 6.8,
			C.WindowCool, M.Neon, { collide = false, transparency = 0.3 })
		ball("FountainSpray2", 0.65, fx + math.cos(ang) * 4.2, 12.6, fz + math.sin(ang) * 4.2,
			C.WindowCool, M.Neon, { collide = false, transparency = 0.3 })
		ball("FountainGlow", 0.7, fx + math.cos(ang) * 8.4, 3.5, fz + math.sin(ang) * 8.4,
			C.LampGlow, M.Neon, { collide = false })
	end
	-- كابانات بستائر وأسرّة نهارية
	local function cabana(x, z)
		box("CabanaDeck", 11, 0.8, 10, x, 1.1, z, C.Wood, M.WoodPlanks)
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				box("CabanaPost", 0.7, 8.4, 0.7, x + 4.8 * sx, 5.6, z + 4.3 * sz, C.WoodDark, M.Wood)
			end
		end
		wedge("CabanaRoofL", 6.4, 2.6, 11, x - 3, 11.1, z, C.Terracotta, M.Slate, math.rad(90))
		wedge("CabanaRoofR", 6.4, 2.6, 11, x + 3, 11.1, z, C.Terracotta, M.Slate, math.rad(-90))
		box("CabanaCurtain", 0.45, 7.4, 8.4, x - 4.8, 5.4, z, C.SofaCream, M.Fabric, { collide = false })
		box("CabanaCurtain2", 9.4, 7.4, 0.45, x, 5.4, z + 4.3, C.SofaCream, M.Fabric, { collide = false })
		box("Daybed", 7.6, 1.7, 5.4, x, 2.4, z + 0.8, C.SofaCream, M.Fabric)
		box("DaybedBack", 7.6, 3, 1.2, x, 4.4, z + 3.2, C.Teal, M.Fabric)
		for i = -1, 1 do
			box("DaybedPillow", 2, 2, 0.8, x + i * 2.4, 4.4, z + 2.4, i == 0 and C.Red or C.Gold, M.Fabric, { collide = false })
		end
		ball("CabanaLantern", 0.9, x, 8.8, z - 2, C.LampGlow, M.Neon, { collide = false })
	end
	cabana(19, -39)
	cabana(35, -39)
end

-- لاندسكيب: أسوار نباتية، أحواض ورد، نخل، أعلام
for _, s in ipairs({ -1, 1 }) do
	for i = 0, 4 do
		shrub((17 + i * 5.6) * s, 0.7, -13.5, 1.05)
	end
	box("FlowerBed", 24, 1, 3.4, 27 * s, 1.2, -16.5, C.MarbleDark, M.Granite)
	for i = 0, 11 do
		ball("BedFlower", 0.95, (16.5 + i * 1.95) * s, 2.3, -16.5 + (i % 2 == 0 and 0.8 or -0.8),
			i % 3 == 0 and Color3.fromRGB(238, 96, 140) or (i % 3 == 1 and Color3.fromRGB(250, 205, 90) or Color3.fromRGB(255, 255, 255)),
			M.Smooth, { collide = false })
		ball("BedLeaf", 0.9, (17.4 + i * 1.95) * s, 2, -16.5, C.Leaf, M.Smooth, { collide = false })
	end
	palm(41 * s, -20, 1.18, -0.1 * s, 0.7)
	palm(40 * s, -40, 1.02, 0.08 * s, 0.7)
	palm(13.5 * s, -42, 0.95, -0.06 * s, 0.7)
	-- أعلام على أعمدة طويلة
	cyl("FlagPole", 0.38, 21, 17 * s, 11.2, -19, C.Chrome, M.Metal)
	ball("FlagPoleTop", 0.9, 17 * s, 22, -19, C.GoldLight, M.Metal)
	for seg = 0, 2 do
		box("Flag", 2.5, 3.6, 0.25, 17 * s + (1.6 + seg * 2.4) * s, 19.4 - seg * 0.35, -19,
			seg == 1 and C.GoldLight or (s == 1 and C.Teal or C.Red), M.Fabric,
			{ angles = { 0, math.rad((8 + seg * 7) * s), math.rad(-4 * seg) }, collide = false })
	end
end
palm(-38, 30, 1.1, 0.08)
palm(38, 32, 1.05, -0.08)
palm(-40, 8, 0.95, 0.05)
palm(40, 6, 0.95, -0.05)

----------------------------------------------------------------------
-- اللوبي: رخام، أعمدة، ثريا، استقبال، جلوس، مصعد، سلّم منحني
----------------------------------------------------------------------
box("LobbyFloor", W, 0.8, BACK - FRONT, 0, 2.1, (FRONT + BACK) / 2, C.Marble, M.Marble)
for i = -4, 4 do
	box("FloorInlay", 0.8, 0.88, BACK - FRONT - 3, i * 9, 2.14, (FRONT + BACK) / 2, C.Bronze, M.Metal, { collide = false })
	box("FloorInlayZ", W - 4, 0.88, 0.8, 0, 2.14, 16 + i * 4.5, C.SandstoneDark, M.Concrete, { collide = false })
end
cyl("LobbyMedallion", 15, 0.95, 0, 2.2, 6, C.Navy, M.Marble)
cyl("LobbyMedallionRing", 16.6, 0.9, 0, 2.16, 6, C.Bronze, M.Metal)
cyl("LobbyMedallionStar", 7, 1, 0, 2.24, 6, C.GoldLight, M.Neon, { collide = false })
box("LobbyCeiling", W, 1.2, BACK - FRONT, 0, PODIUM - 0.6, (FRONT + BACK) / 2, C.Ivory, M.Concrete)
for i = -3, 3 do
	box("CeilingBeam", 1.6, 1, BACK - FRONT - 2, i * 11, PODIUM - 1.5, (FRONT + BACK) / 2, C.WoodDark, M.Wood, { collide = false })
	box("CeilingGlow", 0.7, 0.5, BACK - FRONT - 4, i * 11, PODIUM - 2.1, (FRONT + BACK) / 2, C.LampGlow, M.Neon, { collide = false })
end
-- أعمدة داخلية رخامية
for _, sx in ipairs({ -28, -14, 14, 28 }) do
	for _, sz in ipairs({ 2, 18 }) do
		cyl("LobbyColumn", 2.6, PODIUM - 2.5, sx, (PODIUM + 2.5) / 2, sz, C.Marble, M.Marble)
		cyl("LobbyColumnBase", 3.6, 1.3, sx, 3.1, sz, C.Bronze, M.Metal)
		cyl("LobbyColumnCap", 3.6, 1.3, sx, PODIUM - 2.2, sz, C.Bronze, M.Metal)
	end
end
-- جدار خلفي مزخرف ولوحة
box("LobbyBackPanel", 44, 12.5, 0.9, 0, 8.6, 27.5, C.Navy, M.Smooth)
for i = -5, 5 do
	box("LobbyPanelStrip", 0.6, 11.5, 0.55, i * 4.1, 8.6, 26.95, C.Bronze, M.Metal, { collide = false })
end
local lobbySign = box("LobbySign", 26, 4, 0.7, 0, 12.6, 26.8, C.Navy, M.Smooth)
signText(lobbySign, "★ ساحل الأثرياء ★", C.GoldLight, "LobbySignLabel")
-- قوس زخرفي خلف الاستقبال
for j = 0, 12 do
	local ang = math.pi * (j / 12)
	box("LobbyArch", 2.6, 1.5, 1, math.cos(ang) * 13.5, 9.5 + math.sin(ang) * 4.6, 26.9,
		C.Gold, M.Metal, { angles = { 0, 0, ang - math.pi / 2 }, collide = false })
end

-- كاونتر استقبال منحني فخم
for i = -3, 3 do
	local x = i * 5.2
	local z = 21.5 + math.abs(i) * 0.85
	local yaw = math.rad(-i * 6)
	box("ReceptionDesk", 5.5, 4.4, 2.8, x, 4.7, z, C.WoodDark, M.Wood, { angles = { 0, yaw, 0 } })
	box("ReceptionFront", 4.6, 3.2, 0.4, x, 4.5, z - 1.5, C.Teal, M.Smooth, { angles = { 0, yaw, 0 }, collide = false })
	box("ReceptionTop", 6, 0.6, 3.5, x, 7.2, z, C.Marble, M.Marble, { angles = { 0, yaw, 0 } })
	box("ReceptionGlow", 5.6, 0.5, 0.35, x, 6.4, z - 1.62, C.GoldLight, M.Neon, { angles = { 0, yaw, 0 }, collide = false })
end
for _, s in ipairs({ -1, 1 }) do
	box("DeskMonitor", 3.6, 2.4, 0.3, 7 * s, 9, 22.6, C.Black, M.Smooth, { angles = { 0, math.rad(-16 * s), 0 } })
	box("DeskScreen", 3.3, 2.1, 0.22, 7 * s, 9, 22.42, C.TealGlass, M.Neon, { angles = { 0, math.rad(-16 * s), 0 }, collide = false })
	box("DeskStand", 0.45, 1.3, 0.45, 7 * s, 8, 22.8, C.Chrome, M.Metal)
	planter(16.5 * s, 20, 2.5, false)
end
ball("ServiceBell", 0.95, 0, 7.9, 20.2, C.GoldLight, M.Metal)
box("KeyWall", 20, 6.5, 0.55, 0, 7.6, 26.9, C.WoodDark, M.Wood)
for r = 0, 2 do
	for i = 0, 9 do
		box("RoomKey", 0.75, 1.2, 0.32, -8.1 + i * 1.8, 5.6 + r * 1.9, 26.55, C.GoldLight, M.Metal, { collide = false })
	end
end
-- ثريا كريستال ضخمة 4 حلقات
do
	local cx, cz = 0, 6
	cyl("ChandelierRod", 0.4, 3.4, cx, PODIUM - 2.6, cz, C.Bronze, M.Metal)
	for ring = 1, 4 do
		local radius = 8.6 - ring * 1.75
		local y = 8.2 + ring * 1.45
		for i = 1, 18 do
			local ang = i * math.pi / 9
			ball("ChandelierCrystal", 0.95, cx + math.cos(ang) * radius, y, cz + math.sin(ang) * radius,
				C.LampGlow, M.Neon, { collide = false })
			if i % 3 == 0 then
				cyl("CrystalDrop", 0.32, 1.7, cx + math.cos(ang) * radius, y - 1.1, cz + math.sin(ang) * radius,
					C.WindowCool, M.Glass, { transparency = 0.3, collide = false })
			end
		end
	end
	local core = ball("ChandelierCore", 3.1, cx, 11, cz, C.GoldLight, M.Neon, { collide = false })
	light(core, Color3.fromRGB(255, 214, 150), 2.6, 62)
end
-- مناطق جلوس متناسقة
local function sofa(x, z, yaw, color, baseY)
	baseY = baseY or 2.5
	local c, s = math.cos(yaw), math.sin(yaw)
	local function lb(name, sx, sy, sz, lx, ly, lz, col, mat)
		box(name, sx, sy, sz, x + lx * c + lz * s, baseY + ly, z - lx * s + lz * c, col, mat,
			{ angles = { 0, yaw, 0 } })
	end
	lb("SofaBase", 11.5, 1.9, 4.6, 0, 1.15, 0, color, M.Fabric)
	lb("SofaBack", 11.5, 3.9, 1.35, 0, 3.3, 2, color, M.Fabric)
	for _, sx in ipairs({ -1, 1 }) do
		lb("SofaArm", 1.6, 2.8, 4.6, 5.5 * sx, 2.2, 0, color, M.Fabric)
		lb("SofaCushion", 4.6, 0.95, 3.7, 2.5 * sx, 2.45, -0.25, C.SofaCream, M.Fabric)
		lb("SofaPillow", 2, 2, 0.75, 4.3 * sx, 3.7, 1.15, sx == 1 and C.Gold or C.Red, M.Fabric)
		lb("SofaLeg", 0.5, 0.7, 0.5, 5 * sx, 0.35, -1.8, C.Bronze, M.Metal)
	end
end
local function armchair(x, z, yaw, color)
	local c, s = math.cos(yaw), math.sin(yaw)
	local function lb(name, sx, sy, sz, lx, ly, lz, col, mat)
		box(name, sx, sy, sz, x + lx * c + lz * s, 2.5 + ly, z - lx * s + lz * c, col, mat,
			{ angles = { 0, yaw, 0 } })
	end
	lb("ArmchairBase", 4.4, 1.8, 4.2, 0, 1.1, 0, color, M.Fabric)
	lb("ArmchairBack", 4.4, 3.8, 1.2, 0, 3.2, 1.8, color, M.Fabric)
	for _, sx in ipairs({ -1, 1 }) do
		lb("ArmchairArm", 1.1, 2.6, 4.2, 2 * sx, 2.1, 0, color, M.Fabric)
	end
	lb("ArmchairCushion", 3.2, 0.8, 3.2, 0, 2.3, -0.3, C.SofaCream, M.Fabric)
end
for _, s in ipairs({ -1, 1 }) do
	local cx = 21 * s
	box("LobbyRug", 27, 0.32, 16, cx, 2.66, 5, C.Red, M.Fabric, { collide = false })
	box("LobbyRugInner", 24, 0.36, 13.5, cx, 2.68, 5, C.SofaCream, M.Fabric, { collide = false })
	box("LobbyRugCenter", 15, 0.4, 8, cx, 2.7, 5, C.Teal, M.Fabric, { collide = false })
	sofa(cx, 10.5, math.pi, C.SofaBlue)
	armchair(cx - 8.5 * s, 3.5, math.pi / 2 * s, C.Teal)
	armchair(cx + 8.5 * s, 3.5, -math.pi / 2 * s, C.Teal)
	box("CoffeeTable", 8, 0.55, 4, cx, 4.1, 5, C.MarbleDark, M.Granite)
	box("CoffeeTableBase", 6.5, 1.3, 2.8, cx, 3.35, 5, C.Bronze, M.Metal)
	ball("TableBowl", 1.8, cx, 4.85, 5, C.Gold, M.Metal)
	for i = 1, 6 do
		ball("Fruit", 0.8, cx + math.cos(i * 1.05) * 0.85, 5.45, 5 + math.sin(i * 1.05) * 0.85,
			i % 2 == 0 and Color3.fromRGB(245, 150, 50) or Color3.fromRGB(200, 40, 60), M.Smooth, { collide = false })
	end
	local function floorLamp(x, z, withLight)
		cyl("FloorLampBase", 1.8, 0.5, x, 2.95, z, C.Bronze, M.Metal)
		cyl("FloorLampPole", 0.32, 6.8, x, 6.6, z, C.Bronze, M.Metal)
		local shade = cyl("FloorLampShade", 2.9, 2.6, x, 10.9, z, C.LampGlow, M.Fabric, { collide = false })
		if withLight then
			light(shade, Color3.fromRGB(255, 212, 145), 1.5, 32)
		end
	end
	floorLamp(cx - 11 * s, 11, s == 1)
	floorLamp(cx + 11 * s, 11, false)
end
-- لوحات وساعة ونباتات داخلية
local function painting(x, y, z, yaw, color)
	local o = { angles = { 0, yaw, 0 } }
	box("PaintingFrame", 7, 5, 0.45, x, y, z, C.Bronze, M.Metal, o)
	box("PaintingCanvas", 6.1, 4.1, 0.5, x, y, z, color, M.Smooth, o)
	ball("PaintingSun", 1.6, x, y + 0.8, z, C.LampGlow, M.Neon, { collide = false })
end
painting(-38.9, 9.5, 8, math.pi / 2, C.DeepGlass)
painting(38.9, 9.5, 8, math.pi / 2, C.Teal)
painting(-24, 10, 27.2, 0, C.Terracotta)
painting(24, 10, 27.2, 0, C.DeepGlass)
do
	cyl("LobbyClock", 5, 0.55, 0, 13.8, 27.1, C.Ivory, M.Smooth, { angles = { math.rad(90), 0, 0 } })
	cyl("LobbyClockRim", 5.5, 0.45, 0, 13.8, 27.25, C.Bronze, M.Metal, { angles = { math.rad(90), 0, 0 } })
	box("ClockHandH", 0.32, 1.9, 0.32, 0, 14.5, 26.75, C.Navy, M.Smooth, { collide = false })
	box("ClockHandM", 2.5, 0.32, 0.32, 0.9, 13.8, 26.75, C.Navy, M.Smooth, { collide = false })
end
palm(-34, -0.5, 0.72, 0.07, 2.5)
palm(34, -0.5, 0.72, -0.07, 2.5)
-- مصعدان زجاجيان
for _, s in ipairs({ -1, 1 }) do
	local ex, ez = 33 * s, 22
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			box("ElevatorPost", 0.85, PODIUM - 2.5, 0.85, ex + 3.8 * sx, (PODIUM + 2.5) / 2, ez + 3.8 * sz, C.Bronze, M.Metal)
		end
	end
	box("ElevatorGlassBack", 8, PODIUM - 2.5, 0.4, ex, (PODIUM + 2.5) / 2, ez + 4, C.TealGlass, M.Glass, { transparency = 0.5, collide = false })
	box("ElevatorCabin", 6.8, 0.75, 6.8, ex, 3.1, ez, C.MarbleDark, M.Granite)
	box("ElevatorCabinRoof", 6.8, 0.65, 6.8, ex, 11.6, ez, C.Bronze, M.Metal)
	for _, ds in ipairs({ -1, 1 }) do
		box("ElevatorDoor", 3.1, 8.4, 0.38, ex + 1.6 * ds, 7.4, ez - 3.7, C.Chrome, M.Metal)
		box("ElevatorDoorGlow", 0.4, 8.4, 0.42, ex + 0.25 * ds, 7.4, ez - 3.75, C.GoldLight, M.Neon, { collide = false })
	end
	local eSign = box("ElevatorSign", 6.4, 1.9, 0.45, ex, 13.2, ez - 4.1, C.Navy, M.Smooth)
	signText(eSign, "مصعد ⬆", C.GoldLight, "ElevatorLabel")
end
-- سلّم منحني فخم يمين اللوبي
for i = 0, 13 do
	local t = i / 13
	local ang = t * 1.25
	box("StairStep", 8, 0.95, 2.3, 24 + math.sin(ang) * 7, 3 + i * 0.92, 16 - t * 15 + math.cos(ang) * 2,
		C.Marble, M.Marble, { angles = { 0, -ang * 0.7, 0 } })
	if i % 2 == 0 then
		cyl("StairRailPost", 0.36, 3.6, 20.4 + math.sin(ang) * 7, 4.8 + i * 0.92, 16 - t * 15 + math.cos(ang) * 2,
			C.Bronze, M.Metal, { collide = false })
		ball("StairRailOrb", 0.72, 20.4 + math.sin(ang) * 7, 6.8 + i * 0.92, 16 - t * 15 + math.cos(ang) * 2,
			C.GoldLight, M.Metal, { collide = false })
	end
end

----------------------------------------------------------------------
-- جناح مفروش بالكامل (دور أول يسار) مع حمّام وإطلالة
----------------------------------------------------------------------
local SY = PODIUM -- أرضية الجناح
box("SuiteFloor", 24, 0.7, 26, -26, SY + 0.35, 20, C.Wood, M.WoodPlanks)
box("SuiteWallFront", 24, FLOOR_H, 1.2, -26, SY + FLOOR_H / 2, 7.4, C.SofaCream, M.Smooth)
box("SuiteWallSide", 1.2, FLOOR_H, 26, -14.4, SY + FLOOR_H / 2, 20, C.SofaCream, M.Smooth)
box("SuiteDoorFrame", 4.8, 9.2, 0.7, -18, SY + 4.9, 6.7, C.WoodDark, M.Wood)
box("SuiteDoor", 4.1, 8.6, 0.45, -18, SY + 4.6, 6.6, C.Wood, M.Wood)
ball("SuiteDoorKnob", 0.58, -19.6, SY + 4.4, 6.2, C.GoldLight, M.Metal)
local suiteSign = box("SuiteSign", 5.2, 1.9, 0.45, -18, SY + 10.2, 6.6, C.Navy, M.Smooth)
signText(suiteSign, "جناح 101", C.GoldLight, "Suite101Label")
box("SuiteRug", 15, 0.32, 12, -27, SY + 0.9, 18, C.Teal, M.Fabric, { collide = false })
box("SuiteRugInner", 13, 0.36, 10, -27, SY + 0.92, 18, C.SofaCream, M.Fabric, { collide = false })
-- سرير ملكي
do
	local bx, bz = -29, 24
	box("BedFrame", 10.5, 1.7, 13.5, bx, SY + 1.55, bz, C.WoodDark, M.Wood)
	box("Headboard", 10.5, 7.2, 1.2, bx, SY + 4.4, bz + 6.5, C.WoodDark, M.Wood)
	for i = -1, 1 do
		box("HeadboardPanel", 3, 5.6, 0.55, bx + i * 3.4, SY + 4.7, bz + 5.85, C.Teal, M.Fabric, { collide = false })
		ball("HeadboardButton", 0.5, bx + i * 3.4, SY + 6.4, bz + 5.5, C.GoldLight, M.Metal, { collide = false })
	end
	box("Mattress", 9.8, 1.8, 12.7, bx, SY + 3.2, bz, C.BedWhite, M.Fabric)
	box("Blanket", 10.1, 0.85, 9, bx, SY + 4, bz - 1.7, C.Blanket, M.Fabric)
	box("BlanketFold", 10.1, 0.95, 1.8, bx, SY + 4.2, bz + 2.7, C.GoldLight, M.Fabric)
	box("BedRunner", 10.2, 0.5, 2.6, bx, SY + 4.35, bz - 5, C.Red, M.Fabric, { collide = false })
	for _, s in ipairs({ -1, 1 }) do
		box("Pillow", 4.1, 1.3, 2.9, bx + 2.6 * s, SY + 4.6, bz + 4.7, C.BedWhite, M.Fabric,
			{ angles = { math.rad(-15), 0, 0 } })
		box("PillowAccent", 2.4, 2.1, 0.85, bx + 2.6 * s, SY + 4.8, bz + 3.1, C.Red, M.Fabric,
			{ angles = { math.rad(-20), 0, 0 } })
		local nx = bx + 7.2 * s
		box("Nightstand", 3.2, 3.2, 3.2, nx, SY + 2.3, bz + 4.9, C.WoodDark, M.Wood)
		box("NightstandDrawer", 2.7, 1, 0.32, nx, SY + 3, bz + 3.25, C.Wood, M.Wood, { collide = false })
		ball("DrawerKnob", 0.42, nx, SY + 3, bz + 3.05, C.GoldLight, M.Metal)
		cyl("BedLampBase", 1.05, 0.42, nx, SY + 4.1, bz + 5.3, C.Bronze, M.Metal)
		cyl("BedLampPole", 0.26, 2.2, nx, SY + 5.3, bz + 5.3, C.Bronze, M.Metal)
		local shade = cyl("BedLampShade", 2.2, 2, nx, SY + 6.9, bz + 5.3, C.LampGlow, M.Fabric, { collide = false })
		if s == -1 then
			light(shade, Color3.fromRGB(255, 214, 150), 1.4, 28)
		end
		box("Book", 1.6, 0.38, 2.2, nx, SY + 4.1, bz + 3.9, C.Red, M.Smooth, { angles = { 0, math.rad(16 * s), 0 } })
	end
	-- مقعد عند طرف السرير
	box("BedBench", 9, 1.5, 2.8, bx, SY + 1.6, bz - 8.6, C.Teal, M.Fabric)
	for _, s in ipairs({ -1, 1 }) do
		box("BedBenchLeg", 0.6, 1.1, 2.2, bx + 3.8 * s, SY + 0.85, bz - 8.6, C.WoodDark, M.Wood)
	end
end
-- تلفزيون وخزانة ومكتب وكنبة جناح
box("TVStand", 12, 2.8, 2.6, -29, SY + 2.1, 10.4, C.WoodDark, M.Wood)
box("TV", 10.5, 6, 0.5, -29, SY + 6.6, 10.3, C.Black, M.Smooth)
box("TVScreen", 10, 5.5, 0.32, -29, SY + 6.6, 10.62, C.DeepGlass, M.Neon, { collide = false })
ball("TVSun", 1.8, -32, SY + 7.8, 10.85, C.LampGlow, M.Neon, { collide = false })
box("TVSea", 10, 1.7, 0.34, -29, SY + 4.7, 10.63, C.Teal, M.Neon, { collide = false })
box("Wardrobe", 3.4, 10.8, 10, -16.4, SY + 6.1, 27, C.WoodDark, M.Wood)
for _, s in ipairs({ -1, 1 }) do
	box("WardrobeDoor", 0.38, 9.9, 4.6, -18.3, SY + 6.1, 27 + 2.45 * s, C.Wood, M.Wood, { collide = false })
	cyl("WardrobeHandle", 0.24, 2.8, -18.62, SY + 6, 27 + 0.55 * s, C.GoldLight, M.Metal)
end
box("Desk", 8.4, 0.65, 3.5, -19.5, SY + 4, 12.5, C.WoodDark, M.Wood)
for _, sx in ipairs({ -1, 1 }) do
	box("DeskLeg", 0.65, 3.6, 3, -19.5 + 3.7 * sx, SY + 2.2, 12.5, C.WoodDark, M.Wood)
end
box("LaptopBase", 2.9, 0.28, 2.1, -20.5, SY + 4.5, 12.5, C.Chrome, M.Metal)
box("LaptopScreen", 2.9, 2.1, 0.24, -20.5, SY + 5.5, 13.45, C.Black, M.Smooth, { angles = { math.rad(-12), 0, 0 } })
box("DeskChairSeat", 3.3, 0.65, 3.3, -19.5, SY + 2.7, 16.4, C.SofaBlue, M.Fabric)
box("DeskChairBack", 3.3, 4, 0.65, -19.5, SY + 4.9, 17.9, C.SofaBlue, M.Fabric)
cyl("DeskChairPost", 0.42, 1.9, -19.5, SY + 1.7, 16.4, C.Chrome, M.Metal)
sofa(-20, 27.5, -math.pi / 2, C.Teal, SY + 0.7)
box("Minibar", 3.6, 4.5, 3.2, -16.2, SY + 3, 15.5, C.MarbleDark, M.Granite)
for i = 1, 4 do
	cyl("MinibarBottle", 0.58, 1.9, -17.3 + i * 0.82, SY + 6.2, 15.5,
		i % 2 == 0 and C.Teal or C.Red, M.Glass, { collide = false })
end
box("Suitcase", 4.6, 1.8, 2.7, -36, SY + 1.7, 13, C.Red, M.Fabric)
box("SuitcaseStrap", 4.75, 1.9, 0.55, -36, SY + 1.7, 13, C.Gold, M.Metal, { collide = false })
cyl("SuitcaseHandle", 0.28, 2.4, -36, SY + 3.4, 13, C.Chrome, M.Metal, { angles = { 0, 0, math.rad(90) } })
-- نافذة جناح خلفية وستائر ولوحة
box("SuiteWinFrame", 14, 9, 0.75, -29, SY + 6.2, BACK - 1, C.Bronze, M.Metal, { collide = false })
box("SuiteWindow", 13.1, 8.1, 0.55, -29, SY + 6.2, BACK - 0.85, C.WindowWarm, M.Glass,
	{ transparency = 0.12, collide = false })
for _, s in ipairs({ -1, 1 }) do
	box("SuiteCurtain", 2.5, 9, 0.55, -29 + 6.1 * s, SY + 6.2, BACK - 1.7, C.Curtain, M.Fabric, { collide = false })
end
painting(-15.2, SY + 6.6, 20, math.pi / 2, C.DeepGlass)
-- حمّام الجناح
box("BathWall", 1.1, 9.5, 9, -21.5, SY + 5.4, 28.5, C.Ivory, M.Smooth)
box("BathFloor", 7, 0.45, 9, -18, SY + 0.95, 28.5, C.Marble, M.Marble)
box("Bathtub", 6, 2.8, 3.8, -18, SY + 2.5, 30.8, C.Ivory, M.Marble)
box("BathWater", 5.2, 0.45, 3, -18, SY + 3.8, 30.8, C.Water, M.Glass, { transparency = 0.18, collide = false })
cyl("Faucet", 0.32, 1.8, -20.6, SY + 4.6, 30.8, C.Chrome, M.Metal)
for i = 1, 5 do
	ball("BathBubble", 0.75, -19.5 + i * 0.8, SY + 4.25, 30.8 + (i % 2 == 0 and 0.7 or -0.7),
		C.BedWhite, M.Smooth, { collide = false })
end
box("SinkCounter", 5.6, 3, 2.7, -18, SY + 2.6, 25.6, C.MarbleDark, M.Granite)
cyl("SinkBasin", 2.2, 0.75, -18, SY + 4.4, 25.6, C.Ivory, M.Marble)
box("Mirror", 4.9, 5, 0.38, -18, SY + 7.6, 24.1, C.TealGlass, M.Glass, { transparency = 0.22, collide = false })
box("MirrorFrame", 5.5, 5.6, 0.28, -18, SY + 7.6, 24.28, C.Bronze, M.Metal, { collide = false })
box("Towel", 2.5, 3.8, 0.38, -21.9, SY + 5.4, 26.5, C.BedWhite, M.Fabric, { collide = false })
box("TowelStripe", 2.5, 0.65, 0.42, -21.9, SY + 4.1, 26.5, C.Teal, M.Fabric, { collide = false })

print("✅ فندق v2 انبنى على جزيرة لاعب " .. ISLAND_INDEX .. " بمستوى منتجع فخم")
end -- for ISLAND_INDEX
