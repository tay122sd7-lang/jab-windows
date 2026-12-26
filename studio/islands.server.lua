--[[
	ساحل الأثرياء | Billionaire Beach Tycoon
	الخطوة 1 (v2): الجزر المنفصلة

	- جزيرة مركزية كبيرة: سباون، ساحة ونافورة، أكشاك أدوات وبروبس ومحلات.
	- 6 جزر منفصلة حولها، كل جزيرة للاعب واحد يبني فندقه عليها ويسمّيه بنفسه.
	- جسر خشبي بمصابيح يوصل كل جزيرة لاعب بالجزيرة المركزية.

	الاستخدام: انسخ السكربت في ServerScriptService أو الصقه في Command Bar
	داخل Roblox Studio. آمن للتكرار: يحذف الخريطة القديمة ويعيد البناء.
]]

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local rng = Random.new(20261226) -- بذرة ثابتة: نفس الجزر كل مرة

----------------------------------------------------------------------
-- إعدادات عامة
----------------------------------------------------------------------
local PLAYER_ISLANDS = 6
local ISLAND_DISTANCE = 310 -- بعد جزيرة اللاعب عن المركز (ستود)
local CENTER_RADIUS = 112
local PLAYER_RADIUS = 78
local GROUND_Y = 6 -- ارتفاع سطح الجزر فوق البحر

local COLORS = {
	Sea = Color3.fromRGB(38, 132, 196),
	Foam = Color3.fromRGB(235, 250, 252),
	Sand = Color3.fromRGB(244, 222, 166),
	Grass = Color3.fromRGB(92, 184, 92),
	GrassLight = Color3.fromRGB(110, 199, 102),
	Marble = Color3.fromRGB(238, 234, 224),
	Gold = Color3.fromRGB(212, 175, 55),
	Wood = Color3.fromRGB(146, 96, 54),
	WoodDark = Color3.fromRGB(110, 70, 38),
	Trunk = Color3.fromRGB(110, 72, 40),
	Leaf = Color3.fromRGB(34, 139, 64),
	Rock = Color3.fromRGB(150, 155, 160),
	Navy = Color3.fromRGB(10, 42, 74),
	White = Color3.fromRGB(255, 252, 244),
	LampGlow = Color3.fromRGB(255, 214, 110),
}

local SHOPS = {
	{ name = "أدوات 🔧", color = Color3.fromRGB(232, 126, 58) },
	{ name = "بروبس 📦", color = Color3.fromRGB(64, 145, 220) },
	{ name = "محلات 🛍️", color = Color3.fromRGB(219, 84, 120) },
	{ name = "أثاث 🪑", color = Color3.fromRGB(120, 92, 200) },
	{ name = "ديكور 🌴", color = Color3.fromRGB(46, 174, 120) },
	{ name = "سيارات 🚗", color = Color3.fromRGB(230, 180, 60) },
}

----------------------------------------------------------------------
-- تجهيز المجلدات
----------------------------------------------------------------------
local old = Workspace:FindFirstChild("Map")
if old then
	old:Destroy()
end

local map = Instance.new("Folder")
map.Name = "Map"
map.Parent = Workspace

local function folder(parent, name)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local centerFolder = folder(map, "CentralIsland")
local bridgesFolder = folder(map, "Bridges")
local islandsFolder = folder(map, "PlayerIslands")

----------------------------------------------------------------------
-- دوال مساعدة
----------------------------------------------------------------------
local function part(parent, name, size, cframe, color, material, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cframe
	p.Position = cframe.Position -- Lune does not derive Position from CFrame
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.Parent = parent
	return p
end

local function box(parent, name, size, pos, color, material, yaw)
	local cf = CFrame.new(pos)
	if yaw then
		cf = cf * CFrame.Angles(0, yaw, 0)
	end
	return part(parent, name, size, cf, color, material)
end

-- أسطوانة قائمة (قرص): المحور العمودي هو الارتفاع
local function disc(parent, name, radius, height, pos, color, material)
	local cf = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
	return part(parent, name, Vector3.new(height, radius * 2, radius * 2), cf, color, material, Enum.PartType.Cylinder)
end

local function ball(parent, name, diameter, pos, color, material)
	return part(parent, name, Vector3.new(diameter, diameter, diameter), CFrame.new(pos), color, material, Enum.PartType.Ball)
end

local function sign(parent, size, pos, yaw, text, bg, fg)
	local board = box(parent, "Sign", size, pos, bg or COLORS.Navy, Enum.Material.SmoothPlastic, yaw)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = fg or Color3.fromRGB(255, 255, 255)
	if Font and Font.fromEnum then
		label.FontFace = Font.fromEnum(Enum.Font.GothamBold) -- Lune/Studio FontFace
	else
		label.Font = Enum.Font.GothamBold
	end
	label.TextScaled = true
	label.Parent = gui
	return board
end

local function lamp(parent, pos, withLight)
	box(parent, "LampPost", Vector3.new(0.6, 7, 0.6), pos + Vector3.new(0, 3.5, 0), COLORS.WoodDark, Enum.Material.Wood)
	local bulb = ball(parent, "LampBulb", 1.8, pos + Vector3.new(0, 7.6, 0), COLORS.LampGlow, Enum.Material.Neon)
	if withLight then
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 190, 110)
		light.Brightness = 1.2
		light.Range = 26
		light.Parent = bulb
	end
end

local function palm(parent, pos, scale)
	scale = scale or 1
	local lean = rng:NextNumber(-0.12, 0.12)
	local trunkH = 13 * scale
	local trunk = part(parent, "PalmTrunk", Vector3.new(trunkH, 1.4 * scale, 1.4 * scale),
		CFrame.new(pos + Vector3.new(0, trunkH / 2, 0)) * CFrame.Angles(lean, rng:NextNumber(0, 6.28), math.rad(90) + lean),
		COLORS.Trunk, Enum.Material.Wood, Enum.PartType.Cylinder)
	local top = pos + Vector3.new(lean * trunkH, trunkH + 0.5, lean * trunkH)
	for i = 1, 7 do
		local a = (i / 7) * math.pi * 2 + rng:NextNumber(-0.2, 0.2)
		local frondPos = top + Vector3.new(math.cos(a) * 4.4 * scale, 0.8 * scale, math.sin(a) * 4.4 * scale)
		local cf = CFrame.new(frondPos) * CFrame.Angles(0, -a, math.rad(-24))
		part(parent, "PalmFrond", Vector3.new(9 * scale, 0.35, 2.2 * scale), cf, COLORS.Leaf, Enum.Material.Grass)
	end
	ball(parent, "Coconut", 1.1 * scale, top + Vector3.new(0.8, -0.6, 0), COLORS.Trunk, Enum.Material.Wood)
	return trunk
end

local function tree(parent, pos, scale)
	scale = scale or 1
	part(parent, "TreeTrunk", Vector3.new(7 * scale, 1.6 * scale, 1.6 * scale),
		CFrame.new(pos + Vector3.new(0, 3.5 * scale, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		COLORS.Trunk, Enum.Material.Wood, Enum.PartType.Cylinder)
	ball(parent, "TreeTop", 9 * scale, pos + Vector3.new(0, 10 * scale, 0), COLORS.Grass, Enum.Material.Grass)
	ball(parent, "TreeTop", 6.5 * scale, pos + Vector3.new(2.4 * scale, 13 * scale, 1.2 * scale), COLORS.GrassLight, Enum.Material.Grass)
end

local function rock(parent, pos, scale)
	local r = ball(parent, "Rock", 5 * (scale or 1), pos + Vector3.new(0, 1.2, 0), COLORS.Rock, Enum.Material.Slate)
	r.Size = Vector3.new(5 * (scale or 1), 3 * (scale or 1), 4.2 * (scale or 1))
	r.CFrame = CFrame.new(r.Position) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
end

local function crate(parent, pos, yaw)
	box(parent, "Crate", Vector3.new(4, 4, 4), pos + Vector3.new(0, 2, 0), COLORS.Wood, Enum.Material.WoodPlanks, yaw)
	box(parent, "CrateTrim", Vector3.new(4.3, 0.7, 4.3), pos + Vector3.new(0, 3.8, 0), COLORS.WoodDark, Enum.Material.Wood, yaw)
end

local function barrel(parent, pos, color)
	part(parent, "Barrel", Vector3.new(4.4, 3.4, 3.4),
		CFrame.new(pos + Vector3.new(0, 2.2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		color or COLORS.Wood, Enum.Material.Wood, Enum.PartType.Cylinder)
end

-- قاعدة جزيرة دائرية: رغوة + رمل + عشب
local function islandBase(parent, center, radius)
	local foam = disc(parent, "Foam", radius + 7, 0.8, center + Vector3.new(0, 0.4, 0), COLORS.Foam, Enum.Material.SmoothPlastic)
	foam.Transparency = 0.25
	disc(parent, "Sand", radius, GROUND_Y + 4, center + Vector3.new(0, (GROUND_Y - 4) / 2, 0), COLORS.Sand, Enum.Material.Sand)
	disc(parent, "Grass", radius * 0.84, 1.6, center + Vector3.new(0, GROUND_Y - 0.4, 0), COLORS.Grass, Enum.Material.Grass)
end

----------------------------------------------------------------------
-- البحر
----------------------------------------------------------------------
local sea = box(map, "Sea", Vector3.new(1700, 2, 1700), Vector3.new(0, -1, 0), COLORS.Sea, Enum.Material.Glass)
sea.Transparency = 0.18
sea.CanCollide = false

-- عوامات ملونة في البحر
local buoyColors = {
	Color3.fromRGB(232, 76, 60), Color3.fromRGB(245, 183, 49),
	Color3.fromRGB(64, 145, 220), Color3.fromRGB(46, 204, 150),
}
for i = 1, 14 do
	local a = rng:NextNumber(0, math.pi * 2)
	local dist = rng:NextNumber(430, 640)
	local pos = Vector3.new(math.cos(a) * dist, 0.6, math.sin(a) * dist)
	ball(map, "Buoy", 3.2, pos, buoyColors[(i % #buoyColors) + 1], Enum.Material.SmoothPlastic)
end

----------------------------------------------------------------------
-- الجزيرة المركزية: الأدوات والبروبس والمحلات
----------------------------------------------------------------------
islandBase(centerFolder, Vector3.zero, CENTER_RADIUS)

-- ساحة رخامية بحلقة ذهبية
disc(centerFolder, "PlazaGold", 46, 1, Vector3.new(0, GROUND_Y + 0.5, 0), COLORS.Gold, Enum.Material.Metal)
disc(centerFolder, "Plaza", 43, 1.2, Vector3.new(0, GROUND_Y + 0.7, 0), COLORS.Marble, Enum.Material.Marble)

-- نافورة
disc(centerFolder, "FountainBasin", 11, 2.4, Vector3.new(0, GROUND_Y + 2, 0), COLORS.Marble, Enum.Material.Marble)
local fountainWater = disc(centerFolder, "FountainWater", 9.4, 0.6, Vector3.new(0, GROUND_Y + 3.1, 0),
	Color3.fromRGB(120, 200, 235), Enum.Material.Glass)
fountainWater.Transparency = 0.3
part(centerFolder, "FountainPillar", Vector3.new(5, 2.2, 2.2),
	CFrame.new(0, GROUND_Y + 5.4, 0) * CFrame.Angles(0, 0, math.rad(90)),
	COLORS.Marble, Enum.Material.Marble, Enum.PartType.Cylinder)
disc(centerFolder, "FountainBowl", 5.5, 1, Vector3.new(0, GROUND_Y + 8, 0), COLORS.Marble, Enum.Material.Marble)
ball(centerFolder, "FountainOrb", 2.4, Vector3.new(0, GROUND_Y + 9.6, 0), COLORS.Gold, Enum.Material.Metal)

-- نقطة البداية
local spawn = Instance.new("SpawnLocation")
spawn.Name = "Spawn"
spawn.Size = Vector3.new(14, 1, 14)
spawn.Position = Vector3.new(0, GROUND_Y + 1.6, 30)
spawn.Color = COLORS.Navy
spawn.Material = Enum.Material.Marble
spawn.Anchored = true
spawn.Neutral = true
spawn.Parent = centerFolder
sign(centerFolder, Vector3.new(20, 5, 1), Vector3.new(0, GROUND_Y + 6, 39), 0,
	"⭐ البداية", COLORS.Navy, COLORS.LampGlow)

-- لافتة كبيرة شمال الساحة
for _, x in ipairs({ -17, 17 }) do
	box(centerFolder, "SignPost", Vector3.new(1.6, 16, 1.6),
		Vector3.new(x, GROUND_Y + 8, -52), COLORS.WoodDark, Enum.Material.Wood)
end
sign(centerFolder, Vector3.new(42, 9, 1.4), Vector3.new(0, GROUND_Y + 15, -52), math.pi,
	"ساحل الأثرياء 🏖️", COLORS.Navy, COLORS.LampGlow)

-- أكشاك المحلات حول الساحة
for i, shop in ipairs(SHOPS) do
	local a = math.rad((i - 1) * 60 + 30)
	local pos = Vector3.new(math.cos(a) * 66, GROUND_Y + 0.4, math.sin(a) * 66)
	local yaw = -a - math.pi / 2 -- واجهة الكشك نحو الساحة
	local stall = folder(centerFolder, "Stall_" .. i)
	local function localBox(name, size, offset, color, material)
		local world = pos + CFrame.Angles(0, yaw, 0) * offset
		return box(stall, name, size, world, color, material, yaw)
	end
	localBox("Counter", Vector3.new(16, 4.4, 6), Vector3.new(0, 2.2, 0), COLORS.White, Enum.Material.WoodPlanks)
	localBox("CounterTop", Vector3.new(17, 0.8, 7), Vector3.new(0, 4.8, 0), COLORS.Wood, Enum.Material.Wood)
	for _, sx in ipairs({ -7.4, 7.4 }) do
		for _, sz in ipairs({ -3.4, 3.4 }) do
			localBox("Post", Vector3.new(0.8, 11, 0.8), Vector3.new(sx, 5.5, sz), COLORS.WoodDark, Enum.Material.Wood)
		end
	end
	-- مظلة مخططة مائلة
	for k = 0, 3 do
		local stripeColor = if k % 2 == 0 then shop.color else COLORS.White
		local offset = Vector3.new(-6.75 + k * 4.5, 11.4, 0)
		local world = pos + CFrame.Angles(0, yaw, 0) * offset
		local stripe = box(stall, "Awning", Vector3.new(4.5, 0.5, 11), world, stripeColor, Enum.Material.Fabric, yaw)
		stripe.CFrame = stripe.CFrame * CFrame.Angles(math.rad(14), 0, 0)
	end
	local signPos = pos + CFrame.Angles(0, yaw, 0) * Vector3.new(0, 8.6, 4.2)
	sign(stall, Vector3.new(15, 3.6, 0.7), signPos, yaw + math.pi, shop.name, COLORS.White, COLORS.Navy)
	-- بروبس معروضة عند الكشك
	local side = CFrame.Angles(0, yaw, 0)
	crate(stall, pos + side * Vector3.new(-11, 0, 2), yaw)
	barrel(stall, pos + side * Vector3.new(11, 0, 2), shop.color)
end

-- منصات عرض بروبس + صناديق وبراميل متناثرة
for i = 1, 6 do
	local a = math.rad((i - 1) * 60)
	local pos = Vector3.new(math.cos(a) * 88, GROUND_Y + 0.4, math.sin(a) * 88)
	disc(centerFolder, "DisplayPlatform", 7, 1.2, pos + Vector3.new(0, 0.6, 0), COLORS.Marble, Enum.Material.Marble)
	if i % 3 == 1 then
		palm(centerFolder, pos + Vector3.new(0, 1.2, 0), 0.8)
	elseif i % 3 == 2 then
		crate(centerFolder, pos + Vector3.new(-2, 1.2, 0), a)
		crate(centerFolder, pos + Vector3.new(2.6, 1.2, 1), a + 0.5)
	else
		barrel(centerFolder, pos + Vector3.new(-2.4, 1.2, 0), COLORS.Gold)
		barrel(centerFolder, pos + Vector3.new(2.4, 1.2, 0), Color3.fromRGB(64, 145, 220))
	end
end

-- نخل وأشجار وصخور على أطراف الجزيرة المركزية
for i = 1, 16 do
	local a = (i / 16) * math.pi * 2 + 0.18
	local pos = Vector3.new(math.cos(a) * 100, GROUND_Y + 0.4, math.sin(a) * 100)
	if i % 2 == 0 then
		palm(centerFolder, pos, rng:NextNumber(0.95, 1.2))
	else
		tree(centerFolder, pos, rng:NextNumber(0.9, 1.15))
	end
end
for i = 1, 8 do
	local a = rng:NextNumber(0, math.pi * 2)
	local dist = rng:NextNumber(96, 106)
	rock(centerFolder, Vector3.new(math.cos(a) * dist, GROUND_Y + 0.2, math.sin(a) * dist), rng:NextNumber(0.7, 1.3))
end
-- مصابيح حول الساحة
for i = 1, 6 do
	local a = math.rad((i - 1) * 60)
	lamp(centerFolder, Vector3.new(math.cos(a) * 50, GROUND_Y + 1, math.sin(a) * 50), i % 2 == 1)
end

----------------------------------------------------------------------
-- الجسور + جزر اللاعبين
----------------------------------------------------------------------
local function buildBridge(index, dir)
	local bridge = folder(bridgesFolder, "Bridge_" .. index)
	local startDist = CENTER_RADIUS - 14
	local endDist = ISLAND_DISTANCE - PLAYER_RADIUS + 16
	local length = endDist - startDist
	local midDist = (startDist + endDist) / 2
	local yaw = -math.atan2(dir.Z, dir.X)
	local deckY = GROUND_Y + 0.6

	-- ألواح السطح
	local plankCount = math.floor(length / 5)
	for i = 0, plankCount do
		local dist = startDist + (i / plankCount) * length
		local pos = dir * dist + Vector3.new(0, deckY, 0)
		local shade = if i % 2 == 0 then COLORS.Wood else Color3.fromRGB(164, 110, 64)
		box(bridge, "Plank", Vector3.new(4.6, 1, 15), pos, shade, Enum.Material.WoodPlanks, yaw)
	end
	-- عوارض جانبية + درابزين
	local side = Vector3.new(-dir.Z, 0, dir.X)
	for _, s in ipairs({ -1, 1 }) do
		local railPos = dir * midDist + side * (7.2 * s) + Vector3.new(0, deckY + 3.4, 0)
		box(bridge, "Rail", Vector3.new(length, 0.7, 0.7), railPos, COLORS.WoodDark, Enum.Material.Wood, yaw)
		local beamPos = dir * midDist + side * (7.2 * s) + Vector3.new(0, deckY - 0.9, 0)
		box(bridge, "Beam", Vector3.new(length, 1.4, 1.2), beamPos, COLORS.WoodDark, Enum.Material.Wood, yaw)
		for i = 0, 8 do
			local dist = startDist + (i / 8) * length
			local postPos = dir * dist + side * (7.2 * s) + Vector3.new(0, deckY + 1.7, 0)
			box(bridge, "RailPost", Vector3.new(0.7, 3.4, 0.7), postPos, COLORS.WoodDark, Enum.Material.Wood, yaw)
		end
	end
	-- أعمدة دعم في البحر
	for i = 1, 4 do
		local dist = startDist + (i / 5) * length
		for _, s in ipairs({ -1, 1 }) do
			local pos = dir * dist + side * (5.6 * s)
			part(bridge, "Pillar", Vector3.new(deckY + 4, 2.4, 2.4),
				CFrame.new(pos + Vector3.new(0, (deckY - 4) / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
				COLORS.WoodDark, Enum.Material.Wood, Enum.PartType.Cylinder)
		end
	end
	-- مصابيح الجسر
	for i = 1, 3 do
		local dist = startDist + (i / 4) * length
		local s = if i % 2 == 1 then 1 else -1
		lamp(bridge, dir * dist + side * (8.6 * s) + Vector3.new(0, deckY + 0.5, 0), i == 2)
	end
	-- بوابة صغيرة عند بداية الجسر
	local gatePos = dir * (startDist + 4)
	for _, s in ipairs({ -1, 1 }) do
		box(bridge, "GatePost", Vector3.new(1.4, 13, 1.4),
			gatePos + side * (8.4 * s) + Vector3.new(0, deckY + 6, 0), COLORS.WoodDark, Enum.Material.Wood, yaw)
		ball(bridge, "GateOrb", 2.2, gatePos + side * (8.4 * s) + Vector3.new(0, deckY + 13.4, 0), COLORS.Gold, Enum.Material.Metal)
	end
end

local function buildPlayerIsland(index, dir)
	local center = dir * ISLAND_DISTANCE
	local island = folder(islandsFolder, "PlayerIsland_" .. index)
	islandBase(island, center, PLAYER_RADIUS)

	-- بلاطة أساس الفندق بحدود ذهبية
	local slabY = GROUND_Y + 1.1
	box(island, "HotelSlab", Vector3.new(88, 1.6, 88), center + Vector3.new(0, slabY, 0),
		Color3.fromRGB(250, 244, 226), Enum.Material.Marble)
	for _, edge in ipairs({
		{ Vector3.new(0, 0, -44.6), Vector3.new(90, 2, 1.6) },
		{ Vector3.new(0, 0, 44.6), Vector3.new(90, 2, 1.6) },
		{ Vector3.new(-44.6, 0, 0), Vector3.new(1.6, 2, 90) },
		{ Vector3.new(44.6, 0, 0), Vector3.new(1.6, 2, 90) },
	}) do
		box(island, "GoldBorder", edge[2], center + edge[1] + Vector3.new(0, slabY, 0), COLORS.Gold, Enum.Material.Metal)
	end
	for _, sx in ipairs({ -44.6, 44.6 }) do
		for _, sz in ipairs({ -44.6, 44.6 }) do
			box(island, "CornerPost", Vector3.new(1.6, 6, 1.6),
				center + Vector3.new(sx, slabY + 3, sz), COLORS.Navy, Enum.Material.Metal)
			ball(island, "CornerOrb", 2.6, center + Vector3.new(sx, slabY + 7, sz), COLORS.Gold, Enum.Material.Metal)
		end
	end

	-- لافتة عند مدخل الجسر (تواجه الجزيرة المركزية)
	local yaw = -math.atan2(dir.Z, dir.X)
	local signPos = center - dir * (PLAYER_RADIUS - 12) + Vector3.new(0, GROUND_Y + 8, 0)
	for _, s in ipairs({ -1, 1 }) do
		local side = Vector3.new(-dir.Z, 0, dir.X)
		box(island, "SignPost", Vector3.new(1.2, 12, 1.2),
			signPos + side * (11 * s) - Vector3.new(0, 3, 0), COLORS.WoodDark, Enum.Material.Wood, yaw)
	end
	local angle = math.atan2(dir.Z, dir.X)
	sign(island, Vector3.new(26, 7, 1.2), signPos, math.pi / 2 - angle,
		"🏨 فندقك هنا " .. index, COLORS.Navy, COLORS.LampGlow)

	-- نخل وصخور وزهور حول الجزيرة (بعيداً عن مدخل الجسر)
	for i = 1, 9 do
		local a = (i / 9) * math.pi * 2 + index * 0.7
		local localDir = Vector3.new(math.cos(a), 0, math.sin(a))
		if localDir:Dot(-dir) < 0.75 then -- لا تسد مدخل الجسر
			local pos = center + localDir * (PLAYER_RADIUS - 13) + Vector3.new(0, GROUND_Y + 0.2, 0)
			if i % 3 == 0 then
				rock(island, pos, rng:NextNumber(0.8, 1.2))
			else
				palm(island, pos, rng:NextNumber(0.9, 1.15))
			end
		end
	end
	local flowerColors = {
		Color3.fromRGB(240, 110, 160), Color3.fromRGB(245, 183, 49),
		Color3.fromRGB(170, 120, 240), Color3.fromRGB(255, 255, 255),
	}
	for i = 1, 16 do
		local a = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(52, 64)
		local pos = center + Vector3.new(math.cos(a) * dist, GROUND_Y + 1.1, math.sin(a) * dist)
		ball(island, "Flower", 1.1, pos, flowerColors[(i % #flowerColors) + 1], Enum.Material.Neon)
	end
	-- مصباحان عند المدخل
	local side = Vector3.new(-dir.Z, 0, dir.X)
	for _, s in ipairs({ -1, 1 }) do
		lamp(island, center - dir * (PLAYER_RADIUS - 20) + side * (10 * s) + Vector3.new(0, GROUND_Y + 0.4, 0), false)
	end
end

for i = 1, PLAYER_ISLANDS do
	local a = math.rad((i - 1) * 60)
	local dir = Vector3.new(math.cos(a), 0, math.sin(a))
	buildBridge(i, dir)
	buildPlayerIsland(i, dir)
end

----------------------------------------------------------------------
-- إضاءة غروب ذهبية
----------------------------------------------------------------------
Lighting.ClockTime = 17.65
Lighting.Brightness = 2.4
Lighting.Ambient = Color3.fromRGB(120, 105, 95)
Lighting.OutdoorAmbient = Color3.fromRGB(150, 130, 115)
Lighting.FogColor = Color3.fromRGB(250, 205, 160)
Lighting.FogStart = 500
Lighting.FogEnd = 1600
Lighting.GlobalShadows = true
pcall(function()
	Lighting.Technology = Enum.Technology.ShadowMap
end)

local function ensureEffect(className, name)
	local existing = Lighting:FindFirstChild(name)
	if existing then
		existing:Destroy()
	end
	local effect = Instance.new(className)
	effect.Name = name
	effect.Parent = Lighting
	return effect
end

local atmosphere = ensureEffect("Atmosphere", "SunsetAtmosphere")
atmosphere.Density = 0.32
atmosphere.Offset = 0.25
atmosphere.Color = Color3.fromRGB(255, 214, 170)
atmosphere.Decay = Color3.fromRGB(240, 150, 100)
atmosphere.Glare = 0.35
atmosphere.Haze = 1.6

local bloom = ensureEffect("BloomEffect", "SunsetBloom")
bloom.Intensity = 0.55
bloom.Size = 28
bloom.Threshold = 0.85

local sunRays = ensureEffect("SunRaysEffect", "SunsetSunRays")
sunRays.Intensity = 0.12
sunRays.Spread = 0.7

local correction = ensureEffect("ColorCorrectionEffect", "SunsetCorrection")
correction.Brightness = 0.03
correction.Contrast = 0.08
correction.Saturation = 0.14
correction.TintColor = Color3.fromRGB(255, 238, 220)

print("✅ ساحل الأثرياء: انبنت الجزيرة المركزية و" .. PLAYER_ISLANDS .. " جزر لاعبين والجسور بينها")
