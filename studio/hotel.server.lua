--[[
	ساحل الأثرياء | Billionaire Beach Tycoon
	الخطوة 2: الفندق الأساسي المفصّل (جزيرة لاعب 1 كنموذج)

	فندق دورين بواجهة بيضاء/ذهبية وزجاج أزرق: مدخل بأعمدة وقوس،
	لوبي مفروش بإضاءة دافئة، استقبال، غرفة ضيوف مفروشة بالكامل
	مع حمّام، مصعد زجاجي، سلّم، شرفات، سطح بتراس ومسبح صغير،
	مسبح خارجي ونافورة وسجادة حمراء. لوحة اسم الفندق قابلة
	للتغيير (HotelNameLabel + StringValue باسم HotelName).

	يعمل بعد islands.server.lua (يحتاج Workspace/Map/PlayerIslands).
	إحداثيات محلية: x عرض، z عمق (+ للخلف بعيداً عن المركز)،
	y ارتفاع من سطح بلاطة الفندق. الواجهة تواجه الجزيرة المركزية.
]]

local Workspace = game:GetService("Workspace")

local ISLAND_INDEX = 1
local ISLAND_DISTANCE = 310
local GROUND_Y = 6
local SLAB_TOP = GROUND_Y + 1.1 + 0.8 -- سطح بلاطة الفندق

local a = math.rad((ISLAND_INDEX - 1) * 60)
local dir = Vector3.new(math.cos(a), 0, math.sin(a)) -- من المركز للجزيرة (اتجاه الخلف)
local center = dir * ISLAND_DISTANCE
local right = Vector3.new(0, 1, 0):Cross(dir) -- يمين محلي (قاعدة يمينية مع dir)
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

-- اسم الفندق يختاره اللاعب لاحقاً من داخل اللعبة؛ هذا النص الافتراضي
local hotelName = Instance.new("StringValue")
hotelName.Name = "HotelName"
hotelName.Value = "اسم فندقك"
hotelName.Parent = hotel

----------------------------------------------------------------------
-- لوحة الألوان والخامات
----------------------------------------------------------------------
local C = {
	White = Color3.fromRGB(250, 247, 240),
	Cream = Color3.fromRGB(243, 234, 214),
	Gold = Color3.fromRGB(212, 175, 55),
	GoldLight = Color3.fromRGB(240, 205, 110),
	Navy = Color3.fromRGB(12, 44, 78),
	Glass = Color3.fromRGB(110, 190, 235),
	GlassDark = Color3.fromRGB(40, 110, 170),
	Marble = Color3.fromRGB(238, 234, 224),
	MarbleDark = Color3.fromRGB(70, 72, 82),
	Wood = Color3.fromRGB(150, 100, 58),
	WoodDark = Color3.fromRGB(105, 68, 38),
	Red = Color3.fromRGB(178, 34, 52),
	Teal = Color3.fromRGB(18, 130, 140),
	SofaBlue = Color3.fromRGB(36, 78, 130),
	SofaCream = Color3.fromRGB(238, 226, 205),
	Leaf = Color3.fromRGB(38, 150, 78),
	LeafDark = Color3.fromRGB(26, 110, 58),
	Trunk = Color3.fromRGB(110, 72, 40),
	Water = Color3.fromRGB(60, 180, 235),
	LampGlow = Color3.fromRGB(255, 216, 130),
	BedWhite = Color3.fromRGB(252, 250, 246),
	Blanket = Color3.fromRGB(20, 90, 140),
	Curtain = Color3.fromRGB(190, 160, 105),
	Black = Color3.fromRGB(28, 28, 34),
	Chrome = Color3.fromRGB(200, 205, 212),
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
}

----------------------------------------------------------------------
-- دوال بناء بإحداثيات محلية
----------------------------------------------------------------------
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
	p.Position = cf.Position -- Lune لا يشتق Position من CFrame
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

-- أسطوانة قائمة
local function cyl(name, diameter, height, x, y, z, color, material, opts)
	opts = opts or {}
	opts.shape = Enum.PartType.Cylinder
	opts.angles = { 0, 0, math.rad(90) }
	return part(name, height, diameter, diameter, x, y, z, color, material, opts)
end

local function ball(name, diameter, x, y, z, color, material, opts)
	opts = opts or {}
	opts.shape = Enum.PartType.Ball
	return part(name, diameter, diameter, diameter, x, y, z, color, material, opts)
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
	gui.Face = Enum.NormalId.Front -- -Z محلي = باتجاه الجزيرة المركزية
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
-- نخل ونباتات وإضاءة خارجية
----------------------------------------------------------------------
local function palm(x, z, scale, lean)
	scale = scale or 1
	lean = lean or 0
	local h = 13 * scale
	cyl("PalmTrunk", 1.5 * scale, h, x + lean * h * 0.4, h / 2, z, C.Trunk, M.Wood,
		{ angles = { 0, 0, math.rad(90) + lean } })
	local topX, topY = x + lean * h * 0.85, h + 0.6
	for i = 1, 8 do
		local ang = (i / 8) * math.pi * 2
		local fx, fz = math.cos(ang) * 4.6 * scale, math.sin(ang) * 4.6 * scale
		box("PalmFrond", 8.5 * scale, 0.35, 2.1 * scale, topX + fx, topY - math.abs(fx) * 0.14, z + fz,
			i % 2 == 0 and C.Leaf or C.LeafDark, M.Smooth,
			{ angles = { math.sin(ang) * 0.42, -ang, -math.cos(ang) * 0.42 }, collide = false })
	end
	ball("Coconuts", 1.7 * scale, topX, topY - 1.1, z, C.WoodDark, M.Smooth, { collide = false })
end

local function planter(x, z, big)
	local s = big and 1.5 or 1
	cyl("Planter", 3.4 * s, 2.2 * s, x, 1.1 * s, z, C.MarbleDark, M.Granite)
	cyl("PlanterRim", 3.8 * s, 0.5, x, 2.2 * s, z, C.Gold, M.Metal)
	ball("Shrub", 3.6 * s, x, 3.6 * s, z, C.Leaf, M.Smooth)
	ball("ShrubTop", 2.6 * s, x + 0.7, 4.8 * s, z + 0.4, C.LeafDark, M.Smooth)
	for i = 1, 5 do
		local ang = i * 1.26
		ball("FlowerDot", 0.55, x + math.cos(ang) * 1.6 * s, 4.2 * s, z + math.sin(ang) * 1.6 * s,
			Color3.fromRGB(245, 120, 170), M.Neon, { collide = false })
	end
end

local function lampPost(x, z, withLight)
	cyl("LampBase", 1.6, 1, x, 0.5, z, C.Navy, M.Metal)
	cyl("LampPole", 0.45, 8.5, x, 4.7, z, C.Navy, M.Metal)
	cyl("LampCollar", 0.9, 0.5, x, 8.6, z, C.Gold, M.Metal)
	local bulb = ball("LampBulb", 1.7, x, 9.8, z, C.LampGlow, M.Neon, { collide = false })
	cyl("LampCap", 2.2, 0.5, x, 10.8, z, C.Gold, M.Metal)
	if withLight then
		light(bulb, Color3.fromRGB(255, 205, 130), 1.6, 34)
	end
end

----------------------------------------------------------------------
-- الساحة الأمامية: سجادة حمراء، نافورة، مسبح، أسوار نباتية
----------------------------------------------------------------------
-- منصة ودرج المدخل
box("EntrancePlatform", 40, 1.2, 12, 0, 0.6, -17, C.Marble, M.Marble)
for i = 0, 2 do
	box("EntranceStep", 26 - i * 3, 0.55, 2.2, 0, 0.28 + i * 0.42, -24.4 + i * 1.1, C.Marble, M.Marble)
end
-- السجادة الحمراء حتى مدخل الجسر
box("RedCarpet", 7, 0.22, 30, 0, 0.14, -37, C.Red, M.Fabric, { collide = false })
for _, s in ipairs({ -1, 1 }) do
	box("CarpetTrim", 0.5, 0.26, 30, 3.7 * s, 0.15, -37, C.Gold, M.Metal, { collide = false })
	for i = 0, 4 do
		cyl("RopePost", 0.4, 2.6, 5.4 * s, 1.3, -26 - i * 5.5, C.Gold, M.Metal)
		ball("RopePostTop", 0.75, 5.4 * s, 2.8, -26 - i * 5.5, C.GoldLight, M.Metal)
		if i < 4 then
			box("VelvetRope", 0.35, 0.35, 5.5, 5.4 * s, 2.35, -28.75 - i * 5.5, C.Red, M.Fabric, { collide = false })
		end
	end
end

-- نافورة يسار الساحة
do
	local fx, fz = -27, -32
	cyl("FountainBasin", 17, 2.2, fx, 1.1, fz, C.Marble, M.Marble)
	cyl("FountainRim", 18, 0.7, fx, 2.3, fz, C.Gold, M.Metal)
	cyl("FountainWater", 15.4, 0.5, fx, 2.15, fz, C.Water, M.Glass, { transparency = 0.25, collide = false })
	cyl("FountainStem", 1.8, 5.5, fx, 4.6, fz, C.Marble, M.Marble)
	cyl("FountainBowl", 7, 1, fx, 7.6, fz, C.Marble, M.Marble)
	cyl("FountainBowlWater", 6.2, 0.4, fx, 8.1, fz, C.Water, M.Glass, { transparency = 0.25, collide = false })
	ball("FountainOrb", 2.2, fx, 9.6, fz, C.Gold, M.Metal)
	for i = 1, 8 do
		local ang = (i / 8) * math.pi * 2
		ball("FountainSpray", 0.8, fx + math.cos(ang) * 5.6, 6.4, fz + math.sin(ang) * 5.6,
			C.Water, M.Neon, { collide = false, transparency = 0.3 })
		ball("FountainSpray2", 0.6, fx + math.cos(ang) * 3.2, 8.9, fz + math.sin(ang) * 3.2,
			C.Water, M.Neon, { collide = false, transparency = 0.3 })
	end
end

-- مسبح خارجي يمين الساحة مع كراسي استلقاء ومظلات
do
	local px, pz = 27, -31
	box("PoolDeck", 27, 0.8, 21, px, 0.4, pz, C.Wood, M.WoodPlanks)
	box("PoolBasin", 21, 1.4, 14.5, px, 0.7, pz, C.White, M.Marble)
	box("PoolWater", 19.6, 0.5, 13.1, px, 1.35, pz, C.Water, M.Glass, { transparency = 0.2, collide = false })
	for i = 0, 4 do -- خطوط حارات المسبح
		box("PoolLane", 18.5, 0.12, 0.5, px, 1.62, pz - 5 + i * 2.5, C.Navy, M.Smooth, { collide = false })
	end
	for _, s in ipairs({ -1, 1 }) do -- سلّم المسبح
		cyl("PoolLadder", 0.3, 2.6, px - 10.6, 1.6, pz + 2.2 * s, C.Chrome, M.Metal)
	end
	box("PoolLadderBar", 0.3, 0.3, 4.7, px - 10.6, 2.9, pz, C.Chrome, M.Metal)
	local function lounger(x, z, yaw)
		local o = { angles = { 0, yaw, 0 } }
		box("LoungerBase", 3.2, 0.6, 7, x, 1.15, z, C.White, M.Fabric, o)
		box("LoungerBack", 3.2, 0.6, 3.4, x, 2.1, z + 3.6, C.Teal, M.Fabric,
			{ angles = { math.rad(-38), yaw, 0 } })
		box("LoungerTowel", 2.4, 0.25, 4.5, x, 1.55, z - 0.8, Color3.fromRGB(250, 200, 80), M.Fabric, o)
	end
	lounger(px - 8, pz + 9.2, 0)
	lounger(px - 2, pz + 9.2, 0)
	lounger(px + 6, pz + 9.2, 0)
	local function umbrella(x, z, color)
		cyl("UmbrellaPole", 0.35, 8, x, 4.4, z, C.White, M.Metal)
		cyl("UmbrellaTop", 9, 0.7, x, 8.6, z, color, M.Fabric)
		cyl("UmbrellaTop2", 6, 0.7, x, 9.3, z, C.White, M.Fabric)
		ball("UmbrellaTip", 0.8, x, 10, z, C.Gold, M.Metal)
	end
	umbrella(px - 5, pz + 10.5, C.Red)
	umbrella(px + 4, pz + 10.5, C.Teal)
end

-- أسوار نباتية ونخل ومصابيح حول الساحة
for _, s in ipairs({ -1, 1 }) do
	box("Hedge", 16, 2.6, 2.4, 24 * s, 1.3, -14.5, C.LeafDark, M.Smooth)
	box("HedgeTop", 16.4, 0.7, 2.8, 24 * s, 2.9, -14.5, C.Leaf, M.Smooth)
	lampPost(11 * s, -25, s == 1)
	lampPost(11 * s, -42, false)
	planter(13.5 * s, -19, true)
	palm(38 * s, -18, 1.1, -0.06 * s)
	palm(40 * s, -38, 0.95, 0.05 * s)
end
palm(-38, 16, 1.15, 0.07)
palm(38, 18, 1.05, -0.07)
palm(-36, -6, 0.9, 0.04)
palm(36, -4, 0.9, -0.04)

----------------------------------------------------------------------
-- هيكل المبنى: دور أرضي (لوبي) + دور أول (غرف) + سطح
----------------------------------------------------------------------
local W, FRONT, BACK = 64, -12, 24 -- العرض، الواجهة، الخلف
local F1, F2 = 15, 27 -- سقف الأرضي، سقف الأول

-- أرضية رخامية داخلية بنقشة
box("LobbyFloor", W, 0.7, BACK - FRONT, 0, 0.35, (FRONT + BACK) / 2, C.Marble, M.Marble)
for i = -3, 3 do
	box("FloorInlay", 0.7, 0.78, BACK - FRONT - 2, i * 9, 0.38, (FRONT + BACK) / 2, C.Gold, M.Metal, { collide = false })
end
cyl("LobbyMedallion", 13, 0.85, 0, 0.42, -2, C.Navy, M.Marble)
cyl("LobbyMedallionRing", 14.2, 0.8, 0, 0.4, -2, C.Gold, M.Metal)

-- الجدار الخلفي والجانبيان
box("BackWall", W, F2, 1.6, 0, F2 / 2, BACK, C.White, M.Smooth)
box("BackWallTrim", W + 1, 1.4, 2.2, 0, F1, BACK, C.Gold, M.Metal)
for _, s in ipairs({ -1, 1 }) do
	box("SideWall", 1.6, F2, BACK - FRONT, (W / 2) * s, F2 / 2, (FRONT + BACK) / 2, C.White, M.Smooth)
	box("SideWallTrim", 2.2, 1.4, BACK - FRONT + 1, (W / 2) * s, F1, (FRONT + BACK) / 2, C.Gold, M.Metal)
	-- نوافذ جانبية مضيئة
	for f = 0, 1 do
		for i = 0, 2 do
			box("SideWindow", 0.5, 6.5, 5, (W / 2 + 0.85) * s, 7.5 + f * 12, -4 + i * 11,
				C.LampGlow, M.Glass, { transparency = 0.15, collide = false })
			box("SideWindowFrame", 0.4, 7.3, 5.8, (W / 2 + 0.7) * s, 7.5 + f * 12, -4 + i * 11,
				C.Gold, M.Metal, { collide = false })
		end
	end
end

-- واجهة الدور الأرضي: زجاج أزرق واسع مع أعمدة ومدخل وسطي
for _, s in ipairs({ -1, 1 }) do
	-- جناح زجاجي
	box("FrontGlass", 21, 11.5, 0.6, 20.5 * s, 6.6, FRONT, C.Glass, M.Glass,
		{ transparency = 0.42, collide = false })
	for i = 0, 4 do -- قوائم ذهبية عمودية
		box("GlassMullion", 0.7, 12.4, 0.9, (10.5 + i * 5) * s, 6.6, FRONT, C.Gold, M.Metal)
	end
	box("GlassSill", 22, 1.1, 1.4, 20.5 * s, 0.9, FRONT, C.MarbleDark, M.Granite)
	box("GlassHeader", 22, 1.6, 1.4, 20.5 * s, 13.1, FRONT, C.White, M.Smooth)
	-- ستائر داخلية خلف الزجاج
	for i = 0, 2 do
		box("Curtain", 3.4, 10.5, 0.5, (14.5 + i * 6) * s, 6.4, FRONT + 1.6, C.Curtain, M.Fabric, { collide = false })
	end
end
-- أعمدة المدخل وقوسه
for _, s in ipairs({ -1, 1 }) do
	cyl("EntranceColumn", 2.6, 14, 8.6 * s, 7, FRONT - 1.5, C.Marble, M.Marble)
	cyl("ColumnBase", 3.6, 1.2, 8.6 * s, 0.6, FRONT - 1.5, C.Gold, M.Metal)
	cyl("ColumnCapital", 3.6, 1.2, 8.6 * s, 13.6, FRONT - 1.5, C.Gold, M.Metal)
end
box("EntranceBeam", 21, 2.4, 3, 0, 14.6, FRONT - 1.5, C.White, M.Smooth)
box("EntranceBeamTrim", 21.6, 0.8, 3.4, 0, 13.2, FRONT - 1.5, C.Gold, M.Metal)
-- قوس نصف دائري فوق المدخل (قطع متتابعة)
for i = 0, 10 do
	local ang = math.pi * (i / 10)
	box("EntranceArch", 2.6, 1.5, 1.6, math.cos(ang) * 7.6, 15.6 + math.sin(ang) * 4.4, FRONT - 1.5,
		C.Gold, M.Metal, { angles = { 0, 0, ang - math.pi / 2 } })
end
ball("ArchKeystone", 2.4, 0, 21, FRONT - 1.5, C.GoldLight, M.Neon, { collide = false })
-- أبواب زجاجية منزلقة (مفتوحة جزئياً) وبساط ترحيب
for _, s in ipairs({ -1, 1 }) do
	box("GlassDoor", 4.6, 10.5, 0.4, 5.6 * s, 5.9, FRONT, C.GlassDark, M.Glass, { transparency = 0.35 })
	box("DoorHandle", 0.35, 4.5, 0.35, 3.6 * s, 5.4, FRONT - 0.5, C.Gold, M.Metal)
end
box("WelcomeMat", 11, 0.25, 5, 0, 1.35, FRONT - 4, C.Navy, M.Fabric, { collide = false })

-- مظلة المدخل (كانوبي) بأعمدة رفيعة وإضاءة سفلية
box("Canopy", 24, 0.9, 9, 0, 12.2, FRONT - 5.5, C.Navy, M.Metal)
box("CanopyTrim", 24.6, 0.6, 9.6, 0, 11.7, FRONT - 5.5, C.Gold, M.Metal)
for _, s in ipairs({ -1, 1 }) do
	cyl("CanopyPost", 0.6, 11.7, 11 * s, 5.85, FRONT - 9.4, C.Gold, M.Metal)
end
for i = -2, 2 do
	local b = ball("CanopyLight", 0.9, i * 4.6, 11.2, FRONT - 5.5, C.LampGlow, M.Neon, { collide = false })
	if i == 0 then
		light(b, Color3.fromRGB(255, 210, 140), 1.8, 36)
	end
end

-- واجهة الدور الأول: نوافذ غرف وشرفات
box("Floor2Slab", W + 2, 1.3, BACK - FRONT + 2, 0, F1 + 0.4, (FRONT + BACK) / 2, C.Cream, M.Smooth)
box("Floor2Band", W + 2.6, 0.9, 1.6, 0, F1 + 1.2, FRONT - 0.6, C.Gold, M.Metal)
box("FrontWall2", W, F2 - F1, 1.4, 0, (F1 + F2) / 2 + 0.6, FRONT + 1.2, C.White, M.Smooth)
for i = 0, 5 do
	local x = -26.5 + i * 10.6
	-- نافذة غرفة مضيئة بإطار وستائر
	box("RoomWindowFrame", 6.4, 8, 0.7, x, 21.6, FRONT + 0.35, C.Gold, M.Metal, { collide = false })
	box("RoomWindow", 5.6, 7.2, 0.5, x, 21.6, FRONT + 0.2, C.LampGlow, M.Glass,
		{ transparency = 0.12, collide = false })
	box("RoomWindowBar", 0.45, 7.2, 0.6, x, 21.6, FRONT + 0.15, C.Gold, M.Metal, { collide = false })
	for _, s in ipairs({ -1, 1 }) do
		box("RoomCurtain", 1.5, 7.2, 0.4, x + 2.1 * s, 21.6, FRONT + 0.05, C.Curtain, M.Fabric, { collide = false })
	end
	-- شرفة بدرابزين ذهبي وأصيص
	box("BalconySlab", 8.4, 0.7, 3.6, x, 17.2, FRONT - 1.4, C.Marble, M.Marble)
	box("BalconyRailTop", 8.4, 0.4, 0.4, x, 20, FRONT - 3, C.Gold, M.Metal)
	for j = 0, 6 do
		box("BalconyBar", 0.28, 2.6, 0.28, x - 3.8 + j * 1.27, 18.7, FRONT - 3, C.Gold, M.Metal, { collide = false })
	end
	planter(x + 3.1, FRONT - 2.2, false)
end

-- السطح: حافة، تراس، مسبح علوي صغير، برجولا، لوحة الاسم
box("RoofSlab", W + 3, 1.4, BACK - FRONT + 3, 0, F2 + 0.7, (FRONT + BACK) / 2, C.Cream, M.Smooth)
box("RoofTrim", W + 3.8, 0.8, BACK - FRONT + 3.8, 0, F2 + 1.5, (FRONT + BACK) / 2, C.Gold, M.Metal)
box("RoofDeck", 56, 0.5, 28, 0, F2 + 1.65, 8, C.Wood, M.WoodPlanks)
for _, e in ipairs({
	{ 0, FRONT - 1.2, W + 3, 1.2 }, { 0, BACK + 1.2, W + 3, 1.2 },
	{ -W / 2 - 1.2, 6, 1.2, BACK - FRONT + 3 }, { W / 2 + 1.2, 6, 1.2, BACK - FRONT + 3 },
}) do
	box("Parapet", e[3], 2.6, e[4], e[1], F2 + 3, e[2], C.White, M.Smooth)
end
-- مسبح السطح بحافة زجاجية
box("RoofPoolBasin", 24, 1.8, 11, -14, F2 + 2.6, -4, C.White, M.Marble)
box("RoofPoolWater", 22.6, 0.5, 9.6, -14, F2 + 3.45, -4, C.Water, M.Glass, { transparency = 0.18, collide = false })
box("RoofPoolGlassEdge", 24, 2.2, 0.4, -14, F2 + 3.4, -9.7, C.Glass, M.Glass, { transparency = 0.45, collide = false })
-- برجولا وكراسي سطح
for _, sx in ipairs({ -1, 1 }) do
	for _, sz in ipairs({ -1, 1 }) do
		box("PergolaPost", 0.8, 8, 0.8, 17 + 7 * sx, F2 + 5.8, 2 + 6 * sz, C.WoodDark, M.Wood)
	end
end
for i = 0, 6 do
	box("PergolaBeam", 16, 0.6, 1.1, 17, F2 + 10, -4.5 + i * 2.2, C.Wood, M.Wood)
end
for i = 0, 2 do
	box("RoofLounger", 3, 0.6, 6.5, 12 + i * 5, F2 + 2.2, 3, C.SofaCream, M.Fabric)
	box("RoofLoungerBack", 3, 0.6, 3, 12 + i * 5, F2 + 3.1, 6.2, C.Teal, M.Fabric,
		{ angles = { math.rad(-38), 0, 0 } })
end
planter(-27, 16, true)
planter(27, 16, true)
palm(28, -6, 0.8, -0.05)

-- لوحة اسم الفندق فوق الواجهة (النص يغيّره اللاعب)
for _, s in ipairs({ -1, 1 }) do
	box("SignSupport", 1, 6, 1, 13 * s, F2 + 4.5, FRONT + 1, C.Navy, M.Metal)
end
local nameBoard = box("HotelNameBoard", 34, 6.4, 1.2, 0, F2 + 8.6, FRONT + 1, C.Navy, M.Smooth)
box("HotelNameBoardTrim", 35, 0.7, 1.5, 0, F2 + 12, FRONT + 1, C.Gold, M.Metal)
box("HotelNameBoardTrim2", 35, 0.7, 1.5, 0, F2 + 5.2, FRONT + 1, C.Gold, M.Metal)
for _, s in ipairs({ -1, 1 }) do
	ball("SignStar", 2, 18.6 * s, F2 + 8.6, FRONT + 0.6, C.GoldLight, M.Neon, { collide = false })
end
signText(nameBoard, "✦ " .. hotelName.Value .. " ✦", C.GoldLight, "HotelNameLabel")

----------------------------------------------------------------------
-- اللوبي من الداخل
----------------------------------------------------------------------
-- جدار خلفي مزخرف خلف الاستقبال
box("LobbyBackPanel", 34, 13, 0.8, 0, 7.2, 15.4, C.Navy, M.Smooth)
for i = -4, 4 do
	box("LobbyPanelStrip", 0.55, 12, 0.5, i * 3.8, 7.2, 14.9, C.Gold, M.Metal, { collide = false })
end
local lobbySign = box("LobbySign", 20, 3.4, 0.6, 0, 11.6, 14.8, C.Navy, M.Smooth)
signText(lobbySign, "★ ساحل الأثرياء ★", C.GoldLight, "LobbySignLabel")

-- كاونتر الاستقبال المنحني
for i = -2, 2 do
	local x = i * 5.4
	local z = 10.6 + math.abs(i) * 0.9
	box("ReceptionDesk", 5.6, 4.2, 2.6, x, 2.8, z, C.WoodDark, M.Wood, { angles = { 0, math.rad(-i * 7), 0 } })
	box("ReceptionTop", 6, 0.55, 3.2, x, 5.15, z, C.Marble, M.Marble, { angles = { 0, math.rad(-i * 7), 0 } })
	box("ReceptionGoldLine", 5.7, 0.5, 0.3, x, 4.3, z - 1.45, C.Gold, M.Neon,
		{ angles = { 0, math.rad(-i * 7), 0 }, collide = false })
end
-- شاشات وجرس وورود على الكاونتر
for _, s in ipairs({ -1, 1 }) do
	box("DeskMonitor", 3.4, 2.3, 0.3, 6 * s, 6.8, 11.6, C.Black, M.Smooth, { angles = { 0, math.rad(-18 * s), 0 } })
	box("DeskScreen", 3.1, 2, 0.2, 6 * s, 6.8, 11.45, C.Glass, M.Neon,
		{ angles = { 0, math.rad(-18 * s), 0 }, collide = false })
	box("DeskStand", 0.4, 1.2, 0.4, 6 * s, 5.9, 11.7, C.Chrome, M.Metal)
end
ball("ServiceBell", 0.9, 0, 5.8, 9.8, C.GoldLight, M.Metal)
cyl("FlowerVase", 1.1, 1.8, -11, 6.3, 12.2, C.Teal, M.Glass)
for i = 1, 6 do
	local ang = i * 1.05
	ball("DeskFlower", 0.85, -11 + math.cos(ang) * 0.9, 7.6, 12.2 + math.sin(ang) * 0.9,
		Color3.fromRGB(240, 110, 160), M.Smooth, { collide = false })
end
-- جدار مفاتيح الغرف خلف الاستقبال
box("KeyWall", 16, 6, 0.5, 0, 6.4, 14.7, C.WoodDark, M.Wood)
for r = 0, 2 do
	for i = 0, 7 do
		box("RoomKey", 0.7, 1.1, 0.3, -6.3 + i * 1.8, 4.6 + r * 1.8, 14.35, C.GoldLight, M.Metal, { collide = false })
	end
end

-- ثريا اللوبي الكبيرة
do
	local cx, cz = 0, -2
	cyl("ChandelierRod", 0.35, 4, cx, 13.2, cz, C.Gold, M.Metal)
	for ring = 1, 3 do
		local radius = 6.5 - ring * 1.6
		local y = 9.6 + ring * 1.5
		for i = 1, 14 do
			local ang = (i / 14) * math.pi * 2
			ball("ChandelierCrystal", 0.85, cx + math.cos(ang) * radius, y, cz + math.sin(ang) * radius,
				C.LampGlow, M.Neon, { collide = false })
		end
	end
	local core = ball("ChandelierCore", 2.6, cx, 11.4, cz, C.GoldLight, M.Neon, { collide = false })
	light(core, Color3.fromRGB(255, 214, 150), 2.4, 55)
end

-- منطقة جلوس: كنب وطاولات وسجاد ومصابيح أرضية
local function sofa(x, z, yaw, color)
	local o = { angles = { 0, yaw, 0 } }
	local function localBox(name, sx, sy, sz, lx, ly, lz, col, mat)
		local c, s = math.cos(yaw), math.sin(yaw)
		box(name, sx, sy, sz, x + lx * c + lz * s, ly, z - lx * s + lz * c, col, mat, o)
	end
	localBox("SofaBase", 11, 1.8, 4.4, 0, 1.6, 0, color, M.Fabric)
	localBox("SofaBack", 11, 3.6, 1.3, 0, 3.6, 1.9, color, M.Fabric)
	for _, s in ipairs({ -1, 1 }) do
		localBox("SofaArm", 1.5, 2.6, 4.4, 5.2 * s, 2.6, 0, color, M.Fabric)
		localBox("SofaCushion", 4.4, 0.9, 3.6, 2.4 * s, 2.75, -0.2, C.SofaCream, M.Fabric)
		localBox("SofaPillow", 1.9, 1.9, 0.7, 4.1 * s, 3.9, 1.1, C.Gold, M.Fabric)
	end
end
box("LobbyRug", 30, 0.3, 15, -17, 0.85, -3, C.Red, M.Fabric, { collide = false })
box("LobbyRugInner", 27, 0.34, 12.5, -17, 0.87, -3, C.Cream, M.Fabric, { collide = false })
sofa(-17, 2.5, math.pi, C.SofaBlue)
sofa(-24.5, -4, math.pi / 2, C.Teal)
sofa(-9.5, -4, -math.pi / 2, C.Teal)
box("CoffeeTable", 7, 0.5, 3.6, -17, 1.9, -4, C.MarbleDark, M.Granite)
box("CoffeeTableLeg", 6, 1.2, 2.6, -17, 1.15, -4, C.Gold, M.Metal)
ball("TableBowl", 1.6, -17, 2.6, -4, C.Gold, M.Metal)
for i = 1, 5 do
	ball("Fruit", 0.75, -17 + math.cos(i * 1.3) * 0.7, 3.1, -4 + math.sin(i * 1.3) * 0.7,
		Color3.fromRGB(245, 150, 50), M.Smooth, { collide = false })
end
local function floorLamp(x, z, withLight)
	cyl("FloorLampBase", 1.7, 0.5, x, 0.95, z, C.Gold, M.Metal)
	cyl("FloorLampPole", 0.3, 6.4, x, 4.2, z, C.Gold, M.Metal)
	local shade = cyl("FloorLampShade", 2.7, 2.4, x, 8.2, z, C.LampGlow, M.Fabric, { collide = false })
	if withLight then
		light(shade, Color3.fromRGB(255, 212, 145), 1.5, 30)
	end
end
floorLamp(-27.5, 3.5, true)
floorLamp(-6.5, 3.5, false)
planter(-28.5, -8.5, false)
planter(-5.5, -8.5, false)

-- لوحات فنية وساعة على الجدران
local function painting(x, y, z, yaw, color)
	local o = { angles = { 0, yaw, 0 } }
	box("PaintingFrame", 6.4, 4.6, 0.4, x, y, z, C.Gold, M.Metal, o)
	box("PaintingCanvas", 5.6, 3.8, 0.45, x, y, z, color, M.Smooth, o)
	ball("PaintingSun", 1.5, x, y + 0.7, z, C.LampGlow, M.Neon, { collide = false })
end
painting(-31.1, 8.5, 2, math.pi / 2, C.GlassDark)
painting(31.1, 8.5, -6, math.pi / 2, C.Teal)
do
	local clock = cyl("LobbyClock", 4.6, 0.5, 22, 11, 15.2, C.White, M.Smooth,
		{ angles = { math.rad(90), 0, 0 } })
	box("ClockHandH", 0.3, 1.7, 0.3, 22, 11.6, 14.85, C.Navy, M.Smooth, { collide = false })
	box("ClockHandM", 2.2, 0.3, 0.3, 22.8, 11, 14.85, C.Navy, M.Smooth, { collide = false })
	light(clock, Color3.fromRGB(255, 220, 170), 0.7, 22)
end

-- مصعد زجاجي يمين اللوبي
do
	local ex, ez = 25, 9
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			box("ElevatorPost", 0.8, F2, 0.8, ex + 3.6 * sx, F2 / 2, ez + 3.6 * sz, C.Gold, M.Metal)
		end
	end
	box("ElevatorGlassBack", 7.6, F2, 0.4, ex, F2 / 2, ez + 3.8, C.Glass, M.Glass, { transparency = 0.5, collide = false })
	box("ElevatorGlassSide", 0.4, F2, 7.6, ex + 3.8, F2 / 2, ez, C.Glass, M.Glass, { transparency = 0.5, collide = false })
	box("ElevatorCabin", 6.4, 0.7, 6.4, ex, 1.05, ez, C.MarbleDark, M.Granite)
	box("ElevatorCabinRoof", 6.4, 0.6, 6.4, ex, 9.4, ez, C.Gold, M.Metal)
	box("ElevatorCabinGlass", 6.4, 7.6, 0.35, ex, 5.2, ez - 3.2, C.Glass, M.Glass, { transparency = 0.4, collide = false })
	for _, s in ipairs({ -1, 1 }) do
		box("ElevatorDoor", 2.9, 8, 0.35, ex + 1.5 * s, 5.2, ez - 3.55, C.Chrome, M.Metal)
	end
	local lampB = ball("ElevatorLight", 1, ex, 8.8, ez, C.LampGlow, M.Neon, { collide = false })
	light(lampB, Color3.fromRGB(255, 220, 160), 1.4, 26)
	local eSign = box("ElevatorSign", 6, 1.8, 0.4, ex, 11.4, ez - 3.9, C.Navy, M.Smooth)
	signText(eSign, "مصعد ⬆", C.GoldLight, "ElevatorLabel")
end

-- سلّم رخامي بدرابزين ذهبي (يمين اللوبي)
for i = 0, 11 do
	box("StairStep", 7, 0.9, 1.9, 17.5, 1.1 + i * 1.18, 13.5 - i * 1.75, C.Marble, M.Marble)
end
for i = 0, 5 do
	box("StairRailPost", 0.35, 3.4, 0.35, 13.9, 2.8 + i * 2.36, 13.5 - i * 3.5, C.Gold, M.Metal, { collide = false })
end
box("StairRail", 0.4, 0.4, 22, 13.9, 9.6, 4.8, C.Gold, M.Metal, { angles = { math.rad(34), 0, 0 } })

----------------------------------------------------------------------
-- غرفة الضيوف الأولى (خلف يسار اللوبي) مع حمّام
----------------------------------------------------------------------
-- جدران الغرفة وبابها
box("RoomWallFront", 21, F1, 1.2, -21.5, F1 / 2, 5, C.Cream, M.Smooth)
box("RoomWallSide", 1.2, F1, 19, -11, F1 / 2, 14.5, C.Cream, M.Smooth)
box("RoomDoorFrame", 4.6, 9, 0.7, -14.5, 5.2, 4.3, C.WoodDark, M.Wood)
box("RoomDoor", 3.9, 8.4, 0.45, -14.5, 4.9, 4.25, C.Wood, M.Wood)
ball("RoomDoorKnob", 0.55, -16, 4.6, 3.9, C.GoldLight, M.Metal)
local roomSign = box("RoomSign", 4.4, 1.7, 0.4, -14.5, 10.6, 4.25, C.Navy, M.Smooth)
signText(roomSign, "غرفة 101", C.GoldLight, "Room101Label")
box("RoomFloor", 20.4, 0.5, 18.4, -21.5, 0.95, 14.5, C.Wood, M.WoodPlanks)
box("RoomRug", 13, 0.3, 10, -22, 1.3, 13, C.Teal, M.Fabric, { collide = false })
box("RoomRugInner", 11, 0.34, 8, -22, 1.32, 13, C.Cream, M.Fabric, { collide = false })

-- السرير الكبير
do
	local bx, bz = -24, 16.5
	box("BedFrame", 9.5, 1.6, 13, bx, 1.9, bz, C.WoodDark, M.Wood)
	box("Headboard", 9.5, 6.5, 1.1, bx, 4.6, bz + 6.2, C.WoodDark, M.Wood)
	for i = -1, 1 do
		box("HeadboardPanel", 2.6, 5, 0.5, bx + i * 3, 4.8, bz + 5.6, C.Teal, M.Fabric, { collide = false })
	end
	box("Mattress", 8.8, 1.7, 12.2, bx, 3.4, bz, C.BedWhite, M.Fabric)
	box("Blanket", 9.1, 0.8, 8.6, bx, 4.15, bz - 1.6, C.Blanket, M.Fabric)
	box("BlanketFold", 9.1, 0.9, 1.6, bx, 4.35, bz + 2.6, C.GoldLight, M.Fabric)
	for _, s in ipairs({ -1, 1 }) do
		box("Pillow", 3.7, 1.2, 2.6, bx + 2.3 * s, 4.7, bz + 4.4, C.BedWhite, M.Fabric,
			{ angles = { math.rad(-14), 0, 0 } })
		box("PillowAccent", 2.2, 1.9, 0.8, bx + 2.3 * s, 4.9, bz + 3, C.Red, M.Fabric,
			{ angles = { math.rad(-20), 0, 0 } })
	end
	-- طاولات جانبية ومصابيح وكتب
	for _, s in ipairs({ -1, 1 }) do
		local nx = bx + 6.4 * s
		box("Nightstand", 3, 3, 3, nx, 2.7, bz + 4.6, C.WoodDark, M.Wood)
		box("NightstandDrawer", 2.5, 0.9, 0.3, nx, 3.4, bz + 3.05, C.Wood, M.Wood, { collide = false })
		ball("DrawerKnob", 0.4, nx, 3.4, bz + 2.85, C.GoldLight, M.Metal)
		cyl("BedLampBase", 1, 0.4, nx, 4.4, bz + 4.9, C.Gold, M.Metal)
		cyl("BedLampPole", 0.25, 2, nx, 5.5, bz + 4.9, C.Gold, M.Metal)
		local shade = cyl("BedLampShade", 2, 1.8, nx, 7, bz + 4.9, C.LampGlow, M.Fabric, { collide = false })
		if s == -1 then
			light(shade, Color3.fromRGB(255, 214, 150), 1.3, 26)
		end
		box("Book", 1.5, 0.35, 2.1, nx, 4.4, bz + 3.7, C.Red, M.Smooth, { angles = { 0, math.rad(18 * s), 0 } })
	end
end

-- تلفزيون وخزانة ومكتب وكرسي وميني بار وحقائب
box("TVStand", 11, 2.6, 2.4, -24, 2.5, 7.2, C.WoodDark, M.Wood)
box("TV", 9.5, 5.4, 0.45, -24, 7, 7.1, C.Black, M.Smooth)
box("TVScreen", 9, 4.9, 0.3, -24, 7, 7.4, C.GlassDark, M.Neon, { collide = false })
ball("TVSun", 1.6, -26.5, 8, 7.6, C.LampGlow, M.Neon, { collide = false })
box("Wardrobe", 3.2, 10.5, 9, -13, 6.4, 19, C.WoodDark, M.Wood)
for _, s in ipairs({ -1, 1 }) do
	box("WardrobeDoor", 0.35, 9.6, 4.1, -14.75, 6.4, 19 + 2.2 * s, C.Wood, M.Wood, { collide = false })
	cyl("WardrobeHandle", 0.22, 2.6, -15.05, 6.2, 19 + 0.5 * s, C.Gold, M.Metal)
end
box("Desk", 7.5, 0.6, 3.2, -15.5, 4.3, 8.6, C.WoodDark, M.Wood)
for _, sx in ipairs({ -1, 1 }) do
	box("DeskLeg", 0.6, 3.4, 2.8, -15.5 + 3.3 * sx, 2.5, 8.6, C.WoodDark, M.Wood)
end
box("LaptopBase", 2.6, 0.25, 1.9, -16.5, 4.75, 8.6, C.Chrome, M.Metal)
box("LaptopScreen", 2.6, 1.9, 0.22, -16.5, 5.7, 9.45, C.Black, M.Smooth, { angles = { math.rad(-12), 0, 0 } })
box("DeskChairSeat", 3, 0.6, 3, -15.5, 2.9, 12, C.SofaBlue, M.Fabric)
box("DeskChairBack", 3, 3.6, 0.6, -15.5, 5, 13.4, C.SofaBlue, M.Fabric)
cyl("DeskChairPost", 0.4, 1.8, -15.5, 1.9, 12, C.Chrome, M.Metal)
box("Minibar", 3.4, 4.2, 3, -12.8, 3.3, 9.5, C.MarbleDark, M.Granite)
for i = 1, 4 do
	cyl("MinibarBottle", 0.55, 1.7, -13.8 + i * 0.75, 6.25, 9.5,
		i % 2 == 0 and C.Teal or C.Red, M.Glass, { collide = false })
end
box("LuggageRack", 4.6, 0.4, 2.6, -29.5, 2.4, 8.6, C.WoodDark, M.Wood)
box("Suitcase", 4.2, 1.6, 2.4, -29.5, 3.5, 8.6, C.Red, M.Fabric)
box("SuitcaseStrap", 4.35, 1.7, 0.5, -29.5, 3.5, 8.6, C.Gold, M.Metal, { collide = false })
-- نافذة الغرفة الخلفية بستائر وإطلالة بحر
box("RoomBackWindowFrame", 12, 8.5, 0.7, -24, 8.6, BACK - 0.9, C.Gold, M.Metal, { collide = false })
box("RoomBackWindow", 11.2, 7.7, 0.5, -24, 8.6, BACK - 0.75, C.LampGlow, M.Glass,
	{ transparency = 0.15, collide = false })
for _, s in ipairs({ -1, 1 }) do
	box("RoomBackCurtain", 2.2, 8.5, 0.5, -24 + 5.2 * s, 8.6, BACK - 1.5, C.Curtain, M.Fabric, { collide = false })
end
painting(-11.9, 8.8, 12, math.pi / 2, C.GlassDark)

-- حمّام الغرفة (ركن خلفي أيمن من الغرفة)
box("BathWall", 1, 9, 8, -17.5, 5.7, 19.5, C.White, M.Smooth)
box("BathFloor", 6, 0.4, 8, -14.5, 1.35, 19.5, C.Marble, M.Marble)
box("Bathtub", 5.4, 2.6, 3.4, -14.5, 2.8, 21.8, C.White, M.Marble)
box("BathWater", 4.7, 0.4, 2.7, -14.5, 4, 21.8, C.Water, M.Glass, { transparency = 0.2, collide = false })
cyl("Faucet", 0.3, 1.6, -16.8, 4.8, 21.8, C.Chrome, M.Metal)
box("SinkCounter", 5, 2.8, 2.4, -14.5, 2.9, 16.8, C.MarbleDark, M.Granite)
cyl("SinkBasin", 2, 0.7, -14.5, 4.5, 16.8, C.White, M.Marble)
box("Mirror", 4.4, 4.6, 0.35, -14.5, 8, 15.6, C.Glass, M.Glass, { transparency = 0.25, collide = false })
box("MirrorFrame", 4.9, 5.1, 0.25, -14.5, 8, 15.75, C.Gold, M.Metal, { collide = false })
box("Towel", 2.2, 3.4, 0.35, -17.8, 5.6, 17.5, C.BedWhite, M.Fabric, { collide = false })
box("TowelStripe", 2.2, 0.6, 0.4, -17.8, 4.4, 17.5, C.Teal, M.Fabric, { collide = false })

----------------------------------------------------------------------
-- أعلام واجهة وإضاءة أرضية ذهبية حول المبنى
----------------------------------------------------------------------
for _, s in ipairs({ -1, 1 }) do
	cyl("FlagPole", 0.35, 17, 15 * s, 8.5, -21, C.Chrome, M.Metal)
	ball("FlagPoleTop", 0.8, 15 * s, 17.3, -21, C.GoldLight, M.Metal)
	box("Flag", 5.6, 3.2, 0.25, 15 * s + 2.9 * s, 15.2, -21, s == 1 and C.Teal or C.Red, M.Fabric,
		{ angles = { 0, math.rad(10 * s), 0 }, collide = false })
	box("FlagStripe", 5.6, 0.9, 0.3, 15 * s + 2.9 * s, 15.2, -21, C.GoldLight, M.Fabric,
		{ angles = { 0, math.rad(10 * s), 0 }, collide = false })
	for i = 0, 3 do
		ball("GroundLight", 0.85, (18 + i * 7) * s, 0.5, FRONT - 3.4, C.LampGlow, M.Neon, { collide = false })
	end
end

print("✅ الفندق الأساسي انبنى على جزيرة لاعب " .. ISLAND_INDEX .. " بتفاصيل كاملة")
