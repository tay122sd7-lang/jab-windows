--[[
	ساحل الأثرياء | Billionaire Beach Tycoon
	نظام التايكون (البناء): أزرار شراء على الأرض + 5 ترقيات مخفية
	تُفتح بالتدريج + كاشير فلوس + لوحة نجوم + نقاط ضيوف.

	يعمل بعد hotel.server.lua على جزيرة لاعب 1 (نموذج يُعمَّم لاحقاً).
	الترقيات مبنية كاملة لكن مخفية (Transparency=1) وتُكشف وقت اللعب
	من gameplay.server.lua. كل جزء يحمل OrigTransparency/OrigCanCollide.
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
assert(map, "upgrades.server.lua يحتاج islands.server.lua أولاً")
local island = map:FindFirstChild("PlayerIslands"):FindFirstChild("PlayerIsland_" .. ISLAND_INDEX)
local hotel = island:FindFirstChild("Hotel")
assert(hotel, "upgrades.server.lua يحتاج hotel.server.lua أولاً")
local old = hotel:FindFirstChild("Tycoon")
if old then
	old:Destroy()
end
local tycoon = Instance.new("Folder")
tycoon.Name = "Tycoon"
tycoon.Parent = hotel

local C = {
	Ivory = Color3.fromRGB(248, 243, 232),
	Sandstone = Color3.fromRGB(226, 205, 170),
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
	Leaf = Color3.fromRGB(34, 138, 72),
	LeafDark = Color3.fromRGB(22, 102, 52),
	Water = Color3.fromRGB(52, 172, 222),
	LampGlow = Color3.fromRGB(255, 214, 138),
	WindowWarm = Color3.fromRGB(255, 196, 110),
	BedWhite = Color3.fromRGB(252, 250, 246),
	Blanket = Color3.fromRGB(18, 84, 128),
	Curtain = Color3.fromRGB(214, 188, 148),
	Black = Color3.fromRGB(26, 26, 32),
	Chrome = Color3.fromRGB(205, 210, 216),
	Stone = Color3.fromRGB(198, 188, 168),
	Green = Color3.fromRGB(46, 190, 96),
	MoneyGreen = Color3.fromRGB(64, 170, 84),
	Cream = Color3.fromRGB(240, 230, 212),
	Pink = Color3.fromRGB(245, 170, 195),
}
local ACCENTS = {
	[2] = { TealGlass = Color3.fromRGB(232, 130, 140), DeepGlass = Color3.fromRGB(150, 55, 85), Teal = Color3.fromRGB(190, 70, 95) },
	[3] = { TealGlass = Color3.fromRGB(80, 200, 160), DeepGlass = Color3.fromRGB(25, 120, 90), Teal = Color3.fromRGB(20, 150, 110) },
	[4] = { TealGlass = Color3.fromRGB(165, 130, 235), DeepGlass = Color3.fromRGB(95, 60, 165), Teal = Color3.fromRGB(120, 80, 190) },
	[5] = { TealGlass = Color3.fromRGB(245, 170, 90), DeepGlass = Color3.fromRGB(175, 95, 35), Teal = Color3.fromRGB(220, 120, 45) },
	[6] = { TealGlass = Color3.fromRGB(110, 160, 245), DeepGlass = Color3.fromRGB(45, 85, 190), Teal = Color3.fromRGB(55, 110, 215) },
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

local currentParent = tycoon
local hidden = false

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
	local collide = opts.collide ~= false
	local transparency = opts.transparency or 0
	p:SetAttribute("OrigTransparency", transparency)
	p:SetAttribute("OrigCanCollide", collide)
	if hidden then
		p.Transparency = 1
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
	else
		p.Transparency = transparency
		p.CanCollide = collide
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if opts.shape then
		p.Shape = opts.shape
	end
	p.Parent = opts.parent or currentParent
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
	l.Enabled = not hidden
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

local function folder(parent, name)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

----------------------------------------------------------------------
-- تعريف الترقيات (الترتيب إجباري: كل واحدة تفتح اللي بعدها)
----------------------------------------------------------------------
local UPGRADES = {
	{ id = "ExtraRooms", order = 1, price = 750,   name = "غرف فاخرة إضافية", icon = "🛏️", income = 15 },
	{ id = "Restaurant", order = 2, price = 2500,  name = "مطعم البحر الفخم", icon = "🍽️", income = 25 },
	{ id = "SpaJacuzzi", order = 3, price = 6000,  name = "سبا وجاكوزي",       icon = "🧖", income = 40 },
	{ id = "RoyalVilla", order = 4, price = 15000, name = "الفيلا الملكية",    icon = "👑", income = 80 },
	{ id = "Helipad",    order = 5, price = 40000, name = "مهبط وهليكوبتر",    icon = "🚁", income = 150 },
}

----------------------------------------------------------------------
-- أزرار الشراء على الأرض + الكاشير + لوحة النجوم (ظاهرة دائماً)
----------------------------------------------------------------------
local padsFolder = folder(tycoon, "BuyPads")
currentParent = padsFolder
hidden = false

local padX = { -33, -21, -9, 9, 21, 33 }
for i, upg in ipairs(UPGRADES) do
	local x, z = padX[i], -48
	local pad = cyl("Pad_" .. upg.id, 8.6, 0.7, x, 0.55, z, C.Green, M.Neon)
	pad:SetAttribute("UpgradeId", upg.id)
	pad:SetAttribute("Price", upg.price)
	pad:SetAttribute("Order", upg.order)
	pad:SetAttribute("DisplayName", upg.name)
	pad:SetAttribute("IncomeBonus", upg.income)
	cyl("PadRing", 9.8, 0.45, x, 0.32, z, C.Gold, M.Metal, { collide = false })
	cyl("PadPost", 0.5, 6.4, x, 3.6, z + 4.6, C.Navy, M.Metal)
	local board = box("PadSign", 10.5, 4.6, 0.5, x, 8.2, z + 4.6, C.Navy, M.Smooth)
	box("PadSignTrim", 11, 0.45, 0.65, x, 10.6, z + 4.6, C.Gold, M.Metal, { collide = false })
	signText(board, upg.icon .. " " .. upg.name .. "\n$" .. upg.price, C.GoldLight, "PadLabel")
	ball("PadGlow", 1, x, 11.4, z + 4.6, C.LampGlow, M.Neon, { collide = false })
end

-- الكاشير: الضيوف يدفعون هنا، والمالك يمشي عليه ليجمع
do
	local x, z = padX[6], -48
	local pad = cyl("CollectorPad", 8.6, 0.7, x, 0.55, z, C.Gold, M.Neon)
	pad:SetAttribute("IsCollector", true)
	cyl("CollectorRing", 9.8, 0.45, x, 0.32, z, C.MoneyGreen, M.Metal, { collide = false })
	cyl("CollectorPost", 0.5, 6.4, x, 3.6, z + 4.6, C.Navy, M.Metal)
	local board = box("CollectorSign", 10.5, 4.6, 0.5, x, 8.2, z + 4.6, C.Navy, M.Smooth)
	box("CollectorSignTrim", 11, 0.45, 0.65, x, 10.6, z + 4.6, C.Gold, M.Metal, { collide = false })
	signText(board, "💰 الكاشير\n$0", Color3.fromRGB(140, 255, 170), "CollectorLabel")
	-- كومة فلوس بصرية بجانب الكاشير
	for i = 0, 4 do
		box("CashStack", 3.2, 0.55, 1.7, x - 6.4, 0.9 + i * 0.58, z + 1.5, C.MoneyGreen, M.Smooth,
			{ angles = { 0, (i % 2) * 0.35 - 0.17, 0 }, collide = false })
	end
	box("CashBand", 0.7, 3.1, 1.85, x - 6.4, 2.1, z + 1.5, C.GoldLight, M.Smooth, { collide = false })
end

-- لوحة نجوم الفندق عند مدخل السجادة
do
	for _, s in ipairs({ -1, 1 }) do
		cyl("StarsPost", 0.55, 9, 7.5 * s, 4.5, -52, C.Navy, M.Metal)
		ball("StarsPostTop", 1.1, 7.5 * s, 9.4, -52, C.GoldLight, M.Neon, { collide = false })
	end
	local board = box("StarsBoard", 16, 4.2, 0.6, 0, 8.6, -52, C.Navy, M.Smooth)
	box("StarsTrim", 16.6, 0.5, 0.75, 0, 10.9, -52, C.Gold, M.Metal, { collide = false })
	signText(board, "⭐ فندقك", C.GoldLight, "StarsLabel")
end

-- نقاط غير مرئية للضيوف والمالك
local markers = folder(tycoon, "Markers")
currentParent = markers
local function marker(name, x, y, z)
	local p = box(name, 2, 2, 2, x, y, z, C.Red, M.Smooth,
		{ transparency = 1, collide = false })
	p.CanQuery = false
	p.CanTouch = false
	return p
end
marker("GuestSpawn", 0, 2, -60)
marker("GuestMid", 0, 2, -30)
marker("ReceptionPoint", 0, 3.5, 13)
marker("OwnerSpawn", 0, 3, -40)

----------------------------------------------------------------------
-- الترقيات المخفية
----------------------------------------------------------------------
local upgradesFolder = folder(tycoon, "Upgrades")
hidden = true

local function beginUpgrade(id)
	local f = folder(upgradesFolder, id)
	currentParent = f
	return f
end

-- 1) غرف فاخرة إضافية: جناح جانبي 3 أدوار بشرفات (يمين الفندق)
beginUpgrade("ExtraRooms")
do
	local cx, cz = 56, 16
	box("AnnexSlab", 28, 1.4, 26, cx, 0.7, cz, C.Sandstone, M.Concrete)
	box("AnnexBody", 25, 33, 22, cx, 17.9, cz, C.Ivory, M.Concrete)
	box("AnnexBack", 25, 33, 1.4, cx, 17.9, cz + 11.4, C.Sandstone, M.Concrete)
	for f = 0, 2 do
		local fy = 1.4 + f * 11
		box("AnnexBand", 26.4, 0.9, 23.4, cx, fy + 10.6, cz, C.Bronze, M.Metal, { collide = false })
		for i = -1, 1 do
			local x = cx + i * 7.6
			box("AnnexWinFrame", 5.6, 7.6, 0.7, x, fy + 5.6, cz - 11.2, C.Sandstone, M.Concrete, { collide = false })
			box("AnnexWindow", 4.8, 6.9, 0.5, x, fy + 5.6, cz - 11.45,
				(f + i) % 2 == 0 and C.WindowWarm or C.TealGlass, M.Glass,
				{ transparency = 0.12, collide = false })
			box("AnnexWinBar", 0.4, 6.9, 0.6, x, fy + 5.6, cz - 11.6, C.Bronze, M.Metal, { collide = false })
			box("AnnexCurtain", 1.3, 6.6, 0.35, x + 1.7, fy + 5.6, cz - 11.75, C.Curtain, M.Fabric, { collide = false })
			-- شرفة فرنسية
			box("BalconySlab", 6.4, 0.5, 2.6, x, fy + 1.9, cz - 12.6, C.Marble, M.Marble)
			box("BalconyRail", 6.4, 0.4, 0.4, x, fy + 4.6, cz - 13.8, C.Gold, M.Metal)
			for j = -3, 3 do
				cyl("BalconyBar", 0.22, 2.5, x + j * 0.95, fy + 3.3, cz - 13.8, C.Gold, M.Metal, { collide = false })
			end
			ball("BalconyFlower", 1.1, x - 2.4, fy + 4.9, cz - 13.8, C.Pink, M.Neon, { collide = false })
			ball("BalconyFlower", 1.1, x + 2.4, fy + 4.9, cz - 13.8, C.Red, M.Neon, { collide = false })
		end
	end
	-- نوافذ الجدار الجانبي (+x) والخلفي حتى لا يبقى الجناح أملس من الخلف
	for f = 0, 2 do
		local fy = 1.4 + f * 11
		for i = -1, 1 do
			local z = cz + i * 6.4
			box("AnnexSideWinFrame", 0.7, 7.6, 5.2, cx + 12.6, fy + 5.6, z, C.Sandstone, M.Concrete, { collide = false })
			box("AnnexSideWindow", 0.5, 6.9, 4.4, cx + 12.85, fy + 5.6, z,
				(f + i) % 2 == 0 and C.TealGlass or C.WindowWarm, M.Glass,
				{ transparency = 0.12, collide = false })
			box("AnnexSideWinBar", 0.6, 6.9, 0.4, cx + 13, fy + 5.6, z, C.Bronze, M.Metal, { collide = false })
			box("AnnexSideCurtain", 0.35, 6.6, 1.2, cx + 13.05, fy + 5.6, z + 1.5, C.Curtain, M.Fabric, { collide = false })
			box("AnnexSideFlowerBox", 0.9, 0.8, 4.6, cx + 13.1, fy + 1.7, z, C.WoodDark, M.Wood, { collide = false })
			ball("AnnexSideFlower", 1, cx + 13.1, fy + 2.4, z - 1.5, C.Pink, M.Neon, { collide = false })
			ball("AnnexSideFlower", 1, cx + 13.1, fy + 2.4, z + 1.5, C.Red, M.Neon, { collide = false })
			local x = cx + i * 7.6
			box("AnnexBackWinFrame", 5.6, 7.6, 0.7, x, fy + 5.6, cz + 12.2, C.Sandstone, M.Concrete, { collide = false })
			box("AnnexBackWindow", 4.8, 6.9, 0.5, x, fy + 5.6, cz + 12.45,
				(f - i) % 2 == 0 and C.WindowWarm or C.TealGlass, M.Glass,
				{ transparency = 0.12, collide = false })
			box("AnnexBackWinBar", 0.4, 6.9, 0.6, x, fy + 5.6, cz + 12.6, C.Bronze, M.Metal, { collide = false })
			box("AnnexBackCurtain", 1.3, 6.6, 0.35, x - 1.7, fy + 5.6, cz + 12.75, C.Curtain, M.Fabric, { collide = false })
			box("AnnexBackFlowerBox", 5, 0.8, 0.9, x, fy + 1.7, cz + 12.7, C.WoodDark, M.Wood, { collide = false })
			ball("AnnexBackFlower", 1, x - 1.6, fy + 2.4, cz + 12.7, C.Red, M.Neon, { collide = false })
			ball("AnnexBackFlower", 1, x + 1.6, fy + 2.4, cz + 12.7, C.Pink, M.Neon, { collide = false })
		end
	end
	box("AnnexRoof", 27.5, 1.5, 24.5, cx, 35.2, cz, C.Sandstone, M.Concrete)
	box("AnnexRoofTrim", 28.2, 0.6, 25.2, cx, 36.1, cz, C.Bronze, M.Metal, { collide = false })
	local sign = box("AnnexSign", 18, 3.6, 0.7, cx, 38.4, cz - 8, C.Navy, M.Smooth)
	signText(sign, "🛏️ غرف فاخرة", C.GoldLight, "Label")
	for _, sx in ipairs({ -1, 1 }) do
		cyl("AnnexSignPost", 0.45, 3.4, cx + 7 * sx, 36.6, cz - 8, C.Navy, M.Metal)
	end
	-- برجولا سطح وكراسي
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			box("AnnexPergolaPost", 0.7, 7, 0.7, cx + 6 * sx, 39.4, cz + 5 + 4 * sz, C.WoodDark, M.Wood)
		end
	end
	for i = 0, 5 do
		box("AnnexPergolaBeam", 14, 0.5, 1, cx, 43.1, cz + 1.4 + i * 1.5, C.Wood, M.Wood)
	end
	local glow = ball("AnnexGlow", 1.2, cx, 41, cz - 10, C.LampGlow, M.Neon, { collide = false })
	light(glow, Color3.fromRGB(255, 205, 130), 1.6, 36)
end

-- 2) مطعم البحر: جناح زجاجي بطاولات وكراسي وكونتر (يسار الفندق)
beginUpgrade("Restaurant")
do
	local cx, cz = -56, 14
	box("RestSlab", 30, 1.2, 25, cx, 0.6, cz, C.Wood, M.WoodPlanks)
	box("RestBackWall", 28, 11, 1.4, cx, 6.7, cz + 11.5, C.Ivory, M.Concrete)
	for _, sx in ipairs({ -1, 1 }) do
		box("RestSideGlass", 0.6, 9.5, 22, cx + 13.8 * sx, 6, cz, C.TealGlass, M.Glass,
			{ transparency = 0.35, collide = false })
		for i = 0, 3 do
			cyl("RestColumn", 1.1, 11, cx + 13.8 * sx, 6.7, cz - 9 + i * 6, C.Bronze, M.Metal)
		end
	end
	box("RestFrontGlass", 27, 9.5, 0.6, cx, 6, cz - 11, C.TealGlass, M.Glass,
		{ transparency = 0.35, collide = false })
	for i = -2, 2 do
		cyl("RestFrontColumn", 1.1, 11, cx + i * 6.6, 6.7, cz - 11, C.Bronze, M.Metal)
	end
	box("RestRoof", 31, 1.4, 26.5, cx, 12.9, cz, C.Sandstone, M.Concrete)
	box("RestRoofTrim", 31.8, 0.6, 27.3, cx, 13.8, cz, C.Bronze, M.Metal, { collide = false })
	wedge("RestRoofTopL", 15.5, 4, 24, cx - 7.7, 16.4, cz, C.Terracotta, M.Slate, math.rad(90))
	wedge("RestRoofTopR", 15.5, 4, 24, cx + 7.7, 16.4, cz, C.Terracotta, M.Slate, math.rad(-90))
	local sign = box("RestSign", 20, 3.8, 0.7, cx, 15.6, cz - 12.6, C.Navy, M.Smooth)
	signText(sign, "🍽️ مطعم البحر", C.GoldLight, "Label")
	-- كونتر مطبخ + رفوف
	box("RestCounter", 20, 3.4, 3, cx, 2.9, cz + 8.6, C.MarbleDark, M.Granite)
	box("RestCounterTop", 21, 0.5, 3.8, cx, 4.85, cz + 8.6, C.Marble, M.Marble)
	for i = 0, 5 do
		cyl("RestBottle", 0.55, 1.9, cx - 8 + i * 3.2, 6, cz + 9.4,
			i % 2 == 0 and C.Teal or C.Red, M.Glass, { collide = false })
		ball("RestDish", 1.3, cx - 8 + i * 3.2, 5.35, cz + 8, C.BedWhite, M.Smooth, { collide = false })
	end
	-- طاولات دائرية بكراسي وأطباق وشموع
	for tx = -1, 1 do
		for tz = 0, 1 do
			local x, z = cx + tx * 8.4, cz - 6 + tz * 8
			cyl("TableTop", 4.6, 0.4, x, 3.1, z, C.BedWhite, M.Fabric)
			cyl("TableLeg", 0.5, 2.6, x, 1.7, z, C.Chrome, M.Metal)
			cyl("TableBase", 2.2, 0.35, x, 1.35, z, C.MarbleDark, M.Granite)
			ball("TableCandle", 0.65, x, 3.75, z, C.LampGlow, M.Neon, { collide = false })
			for ci = 0, 3 do
				local ang = ci * math.pi / 2 + 0.4
				local hx, hz = x + math.cos(ang) * 3.6, z + math.sin(ang) * 3.6
				box("ChairSeat", 1.9, 0.4, 1.9, hx, 2.2, hz, C.Teal, M.Fabric, { angles = { 0, -ang, 0 } })
				box("ChairBack", 1.9, 2.6, 0.35, hx + math.cos(ang) * 0.85, 3.6, hz + math.sin(ang) * 0.85,
					C.WoodDark, M.Wood, { angles = { 0, -ang, 0 } })
				ball("Plate", 1.05, x + math.cos(ang) * 1.45, 3.42, z + math.sin(ang) * 1.45,
					C.BedWhite, M.Smooth, { collide = false })
			end
		end
	end
	for i = -1, 1 do
		local bulb = ball("RestPendant", 1, cx + i * 8.4, 10.2, cz - 2, C.LampGlow, M.Neon, { collide = false })
		cyl("RestPendantRod", 0.16, 2.4, cx + i * 8.4, 11.6, cz - 2, C.Bronze, M.Metal, { collide = false })
		if i == 0 then
			light(bulb, Color3.fromRGB(255, 205, 130), 1.8, 40)
		end
	end
	-- لوحة منيو خارجية
	box("MenuBoard", 4.6, 6, 0.4, cx + 11, 3.6, cz - 14.5, C.Navy, M.Smooth, { angles = { 0, math.rad(-18), 0 } })
end

-- 3) سبا وجاكوزي خلف الفندق يسار
beginUpgrade("SpaJacuzzi")
do
	local cx, cz = -30, 54
	box("SpaDeck", 30, 1.1, 20, cx, 0.55, cz, C.Wood, M.WoodPlanks)
	box("SpaDeckTrim", 30.8, 0.5, 20.8, cx, 1.2, cz, C.Bronze, M.Metal, { collide = false })
	-- جاكوزي دائري بفقاعات وبخار
	cyl("JacuzziBase", 13, 2.6, cx - 6, 2.4, cz, C.Marble, M.Marble)
	cyl("JacuzziRim", 13.8, 0.7, cx - 6, 3.9, cz, C.Bronze, M.Metal)
	cyl("JacuzziWater", 11.6, 0.5, cx - 6, 3.85, cz, C.Water, M.Glass, { transparency = 0.15, collide = false })
	for i = 1, 10 do
		local ang = i * math.pi / 5
		ball("JacuzziBubble", 0.8, cx - 6 + math.cos(ang) * 4.4, 4.3, cz + math.sin(ang) * 4.4,
			C.BedWhite, M.Neon, { transparency = 0.35, collide = false })
		ball("SpaSteam", 1.7, cx - 6 + math.cos(ang * 2) * 3, 6.2 + (i % 3), cz + math.sin(ang * 2) * 3,
			C.BedWhite, M.Smooth, { transparency = 0.55, collide = false })
	end
	-- ساونا خشبية بزجاج
	box("SaunaBody", 11, 9.5, 10, cx + 8.5, 5.9, cz + 3, C.Wood, M.WoodPlanks)
	box("SaunaGlass", 8.5, 7, 0.5, cx + 8.5, 5.4, cz - 2.2, C.TealGlass, M.Glass,
		{ transparency = 0.3, collide = false })
	box("SaunaGlow", 8, 6.5, 0.4, cx + 8.5, 5.4, cz - 1.2, C.WindowWarm, M.Neon, { collide = false })
	wedge("SaunaRoofL", 6.4, 3, 11.5, cx + 5.4, 12.1, cz + 3, C.WoodDark, M.Slate, math.rad(90))
	wedge("SaunaRoofR", 6.4, 3, 11.5, cx + 11.6, 12.1, cz + 3, C.WoodDark, M.Slate, math.rad(-90))
	-- أسرّة مساج ومناشف وشموع
	for i = 0, 2 do
		local x = cx + 3 + i * 5.4
		box("MassageBed", 3.2, 1.1, 8, x, 2.6, cz - 6.4, C.Cream, M.Fabric)
		box("MassagePillow", 2.6, 0.7, 2, x, 3.4, cz - 9.2, C.Teal, M.Fabric)
		box("MassageLegs", 2.8, 1.6, 7.4, x, 1.5, cz - 6.4, C.WoodDark, M.Wood)
		ball("SpaCandle", 0.6, x + 2.2, 2, cz - 9.6, C.LampGlow, M.Neon, { collide = false })
	end
	local sign = box("SpaSign", 16, 3.4, 0.7, cx, 10.6, cz - 10.6, C.Navy, M.Smooth)
	signText(sign, "🧖 سبا وجاكوزي", C.GoldLight, "Label")
	for _, sx in ipairs({ -1, 1 }) do
		cyl("SpaSignPost", 0.45, 9.6, cx + 6.5 * sx, 5.6, cz - 10.6, C.Navy, M.Metal)
	end
	local glow = ball("SpaGlow", 1.1, cx - 6, 8.6, cz, C.LampGlow, M.Neon, { collide = false })
	light(glow, Color3.fromRGB(170, 230, 255), 1.6, 34)
end

-- 4) الفيلا الملكية خلف الفندق يمين + مسبح خاص
beginUpgrade("RoyalVilla")
do
	local cx, cz = 31, 54
	box("VillaSlab", 32, 1.3, 22, cx, 0.65, cz, C.Sandstone, M.Concrete)
	box("VillaBody", 24, 13, 16, cx, 7.8, cz + 2, C.Ivory, M.Concrete)
	box("VillaBand", 25.4, 0.9, 17.4, cx, 14.6, cz + 2, C.Bronze, M.Metal, { collide = false })
	for i = -1, 1 do
		local x = cx + i * 7.4
		box("VillaWinFrame", 5.8, 8.4, 0.7, x, 8, cz - 6.2, C.Sandstone, M.Concrete, { collide = false })
		box("VillaWindow", 5, 7.7, 0.5, x, 8, cz - 6.45, C.WindowWarm, M.Glass,
			{ transparency = 0.1, collide = false })
		box("VillaWinBar", 0.4, 7.7, 0.6, x, 8, cz - 6.6, C.Bronze, M.Metal, { collide = false })
	end
	box("VillaDoor", 4.6, 9, 0.6, cx, 5.8, cz - 6.5, C.WoodDark, M.Wood)
	ball("VillaDoorKnob", 0.6, cx + 1.6, 5.6, cz - 7, C.GoldLight, M.Metal)
	for _, sx in ipairs({ -1, 1 }) do
		cyl("VillaColumn", 1.5, 12.6, cx + 9.5 * sx, 7.6, cz - 8.6, C.Marble, M.Marble)
		cyl("VillaColumnCap", 2.2, 0.9, cx + 9.5 * sx, 14.2, cz - 8.6, C.Bronze, M.Metal)
	end
	box("VillaPortico", 23, 1.2, 6.5, cx, 14.9, cz - 7.6, C.Sandstone, M.Concrete)
	wedge("VillaRoofL", 13.5, 5, 19, cx - 6.6, 18, cz + 2, C.Teal, M.Slate, math.rad(90))
	wedge("VillaRoofR", 13.5, 5, 19, cx + 6.6, 18, cz + 2, C.Teal, M.Slate, math.rad(-90))
	ball("VillaOrb", 2.2, cx, 21.6, cz + 2, C.GoldLight, M.Neon, { collide = false })
	local sign = box("VillaSign", 18, 3.6, 0.7, cx, 17, cz - 8.8, C.Navy, M.Smooth)
	signText(sign, "👑 الفيلا الملكية", C.GoldLight, "Label")
	-- مسبح خاص أمام الفيلا + كراسي
	box("VillaPoolBasin", 20, 1.7, 8.5, cx, 1.9, cz - 13.5, C.Marble, M.Marble)
	box("VillaPoolWater", 18.6, 0.5, 7.1, cx, 2.8, cz - 13.5, C.Water, M.Glass,
		{ transparency = 0.15, collide = false })
	for i = 0, 2 do
		local x = cx - 6.5 + i * 6.5
		box("VillaLounger", 3, 0.6, 6.4, x, 1.7, cz - 20, C.Cream, M.Fabric)
		box("VillaLoungerBack", 3, 0.6, 3, x, 2.6, cz - 22.6, C.Red, M.Fabric,
			{ angles = { math.rad(-38), 0, 0 } })
	end
	local glow = ball("VillaGlow", 1.2, cx, 12.8, cz - 9.4, C.LampGlow, M.Neon, { collide = false })
	light(glow, Color3.fromRGB(255, 205, 130), 1.8, 38)
end

-- 5) مهبط + هليكوبتر ذهبية خلف الفندق في المنتصف
beginUpgrade("Helipad")
do
	local cx, cz = 0, 60
	cyl("HelipadBase", 27, 1.6, cx, 0.8, cz, C.MarbleDark, M.Concrete)
	cyl("HelipadRing", 23.5, 0.5, cx, 1.75, cz, C.Gold, M.Neon, { collide = false })
	cyl("HelipadInner", 21, 0.55, cx, 1.78, cz, C.Navy, M.Concrete, { collide = false })
	-- حرف H
	box("HelipadH1", 1.8, 0.35, 11, cx - 3.6, 2.15, cz, C.GoldLight, M.Neon, { collide = false })
	box("HelipadH2", 1.8, 0.35, 11, cx + 3.6, 2.15, cz, C.GoldLight, M.Neon, { collide = false })
	box("HelipadH3", 5.6, 0.35, 1.8, cx, 2.15, cz, C.GoldLight, M.Neon, { collide = false })
	for i = 1, 12 do
		local ang = i * math.pi / 6
		ball("HelipadLight", 0.85, cx + math.cos(ang) * 12.6, 2.1, cz + math.sin(ang) * 12.6,
			C.LampGlow, M.Neon, { collide = false })
	end
	-- الهليكوبتر
	local hy = 6.4
	ball("HeliBody", 9.5, cx, hy, cz - 1, C.Navy, M.Metal)
	box("HeliStripe", 8.2, 1.1, 8.6, cx, hy - 1.6, cz - 1, C.Gold, M.Metal, { collide = false })
	ball("HeliCockpit", 6.4, cx, hy + 0.9, cz - 4.6, C.TealGlass, M.Glass, { transparency = 0.25 })
	box("HeliTail", 1.7, 1.9, 13, cx, hy + 1.2, cz + 8.5, C.Navy, M.Metal,
		{ angles = { math.rad(-6), 0, 0 } })
	box("HeliTailFin", 0.5, 4.6, 3, cx, hy + 3.4, cz + 14.6, C.Gold, M.Metal)
	box("HeliTailRotor", 0.35, 5.4, 0.8, cx + 0.8, hy + 3.2, cz + 14.6, C.Chrome, M.Metal, { collide = false })
	cyl("HeliMast", 0.8, 2.6, cx, hy + 5.4, cz - 1, C.Chrome, M.Metal)
	box("HeliRotor1", 30, 0.35, 1.5, cx, hy + 6.8, cz - 1, C.Black, M.Metal, { collide = false })
	box("HeliRotor2", 1.5, 0.35, 30, cx, hy + 6.8, cz - 1, C.Black, M.Metal, { collide = false })
	ball("HeliRotorHub", 1.7, cx, hy + 6.8, cz - 1, C.Gold, M.Metal)
	for _, sx in ipairs({ -1, 1 }) do
		cyl("HeliSkid", 0.55, 11, cx + 3.4 * sx, 2.9, cz - 1, C.Gold, M.Metal,
			{ angles = { math.rad(90), 0, 0 } })
		for _, sz in ipairs({ -1, 1 }) do
			cyl("HeliLeg", 0.45, 3.4, cx + 3 * sx, 4.4, cz - 1 + 3.2 * sz, C.Chrome, M.Metal,
				{ angles = { 0, 0, math.rad(18 * sx) } })
		end
	end
	local beacon = ball("HeliBeacon", 1, cx, hy + 3.4, cz + 2.5, C.Red, M.Neon, { collide = false })
	light(beacon, Color3.fromRGB(255, 90, 90), 1.6, 30)
	local sign = box("HeliSign", 17, 3.4, 0.7, cx, 9.6, cz - 15.5, C.Navy, M.Smooth)
	signText(sign, "🚁 مهبط الأثرياء", C.GoldLight, "Label")
	for _, sx in ipairs({ -1, 1 }) do
		cyl("HeliSignPost", 0.45, 8.6, cx + 6.5 * sx, 5, cz - 15.5, C.Navy, M.Metal)
	end
end

hidden = false
currentParent = tycoon
print("Tycoon upgrades built: " .. #UPGRADES .. " upgrades, pads + collector + stars")
end -- for ISLAND_INDEX
