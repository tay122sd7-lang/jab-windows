--[[
	ساحل الأثرياء | Billionaire Beach Tycoon — منطق اللعب (Server)
	يُضمَّن داخل ملف اللعبة في ServerScriptService باسم TycoonGameplay.

	يشمل: تخصيص جزيرة لكل لاعب، فلوس ونجوم (leaderstats)، ضيوف يمشون
	للاستقبال ويدفعون في الكاشير، أزرار شراء الترقيات بالترتيب، اسم
	فندق يختاره اللاعب، حفظ تقدم (DataStore)، ومتجر روبوكس كامل
	(MarketplaceService + ProcessReceipt + Game Passes).

	⚠️ معرفات منتجات الروبوكس أدناه = 0 لأن إنشاءها يحتاج حساب جبو في
	Creator Dashboard. بعد إنشائها املأ الأرقام هنا فقط وسيعمل المتجر.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local DataStoreService = game:GetService("DataStoreService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

----------------------------------------------------------------------
-- إعدادات متجر الروبوكس (املأ المعرفات بعد إنشاء المنتجات)
----------------------------------------------------------------------
local GAME_PASSES = {
	VIP =          { id = 0, priceRobux = 299, name = "👑 VIP الأثرياء",    desc = "فلوس ×2 + سرعة + تاج ذهبي" },
	DoubleCash =   { id = 0, priceRobux = 149, name = "💸 فلوس مضاعفة",     desc = "كل ضيف يدفع الضعف" },
	FastWalk =     { id = 0, priceRobux = 79,  name = "⚡ سرعة خارقة",      desc = "امشِ بسرعة 28" },
	AutoCollect =  { id = 0, priceRobux = 199, name = "🤖 جمع تلقائي",      desc = "الكاشير يفرغ نفسه كل 10 ثوانٍ" },
}
local DEV_PRODUCTS = {
	CashSmall =  { id = 0, priceRobux = 49,  name = "💵 حزمة فلوس صغيرة", cash = 5000 },
	CashMedium = { id = 0, priceRobux = 129, name = "💰 حزمة فلوس كبيرة", cash = 20000 },
	CashHuge =   { id = 0, priceRobux = 349, name = "🏦 خزنة الأثرياء",   cash = 75000 },
	StarBoost =  { id = 0, priceRobux = 99,  name = "⭐ نجمة فورية",       stars = 1 },
}
local START_CASH = 100
local GUEST_BASE_PAY = 25
local SAVE_KEY_PREFIX = "BillionaireBeach_v1_"

----------------------------------------------------------------------
-- قنوات التواصل مع واجهة اللاعب
----------------------------------------------------------------------
local function getRemote(name)
	local r = ReplicatedStorage:FindFirstChild(name)
	if not r then
		r = Instance.new("RemoteEvent")
		r.Name = name
		r.Parent = ReplicatedStorage
	end
	return r
end
local setHotelNameRemote = getRemote("SetHotelName")
local shopRemote = getRemote("RobuxShop")
local notifyRemote = getRemote("TycoonNotify")

local function notify(player, text)
	notifyRemote:FireClient(player, text)
end

-- قناة الأحداث المجنونة: ألعاب نارية وكونفيتي تُرسم عند كل لاعب محلياً
local eventsRemote = getRemote("TycoonEvents")

local function notifyAll(text)
	notifyRemote:FireAllClients(text)
end

local function fireFireworks(position, count)
	eventsRemote:FireAllClients("Fireworks", position, count or 6)
end

local function fireConfetti(position)
	eventsRemote:FireAllClients("Confetti", position)
end

----------------------------------------------------------------------
-- حالة كل جزيرة
----------------------------------------------------------------------
local map = Workspace:WaitForChild("Map")
local playerIslands = map:WaitForChild("PlayerIslands")

local playerState = {} -- [player] = state
local islands = {} -- [index] = state
for i = 1, 6 do
	local folder = playerIslands:FindFirstChild("PlayerIsland_" .. i)
	if folder then
		islands[i] = {
			index = i,
			folder = folder,
			owner = nil,
			cashToCollect = 0,
			ownedUpgrades = {}, -- [id] = true
			hotel = folder:FindFirstChild("Hotel"),
		}
	end
end

local function tycoonOf(state)
	if state.hotel then
		return state.hotel:FindFirstChild("Tycoon")
	end
	return nil
end

local function starsFor(state)
	local count = 0
	for _ in pairs(state.ownedUpgrades) do
		count += 1
	end
	return math.min(5, 1 + count)
end

local function incomePerGuest(state)
	local pay = GUEST_BASE_PAY
	local tycoon = tycoonOf(state)
	if tycoon then
		local pads = tycoon:FindFirstChild("BuyPads")
		if pads then
			for _, pad in ipairs(pads:GetChildren()) do
				local id = pad:GetAttribute("UpgradeId")
				if id and state.ownedUpgrades[id] then
					pay += pad:GetAttribute("IncomeBonus") or 0
				end
			end
		end
	end
	return pay
end

----------------------------------------------------------------------
-- إظهار / إخفاء ترقية
----------------------------------------------------------------------
local function setUpgradeVisible(state, upgradeId, visible)
	local tycoon = tycoonOf(state)
	if not tycoon then
		return
	end
	local upgrades = tycoon:FindFirstChild("Upgrades")
	local model = upgrades and upgrades:FindFirstChild(upgradeId)
	if not model then
		return
	end
	for _, inst in ipairs(model:GetDescendants()) do
		if inst:IsA("BasePart") then
			if visible then
				inst.Transparency = inst:GetAttribute("OrigTransparency") or 0
				inst.CanCollide = inst:GetAttribute("OrigCanCollide") == true
				inst.CanQuery = true
				inst.CanTouch = true
			else
				inst.Transparency = 1
				inst.CanCollide = false
				inst.CanQuery = false
				inst.CanTouch = false
			end
		elseif inst:IsA("PointLight") then
			inst.Enabled = visible
		end
	end
end

local function refreshSigns(state)
	local tycoon = tycoonOf(state)
	if not tycoon then
		return
	end
	local pads = tycoon:FindFirstChild("BuyPads")
	if pads then
		local collector = pads:FindFirstChild("CollectorSign")
		local label = collector and collector:FindFirstChildOfClass("SurfaceGui")
		label = label and label:FindFirstChild("CollectorLabel")
		if label then
			label.Text = "💰 الكاشير\n$" .. state.cashToCollect
		end
		for _, pad in ipairs(pads:GetChildren()) do
			local id = pad:GetAttribute("UpgradeId")
			if id then
				local owned = state.ownedUpgrades[id] == true
				pad.Color = owned and Color3.fromRGB(212, 175, 85) or Color3.fromRGB(46, 190, 96)
			end
		end
	end
	local starsBoard = pads and pads:FindFirstChild("StarsBoard")
	local gui = starsBoard and starsBoard:FindFirstChildOfClass("SurfaceGui")
	local starsLabel = gui and gui:FindFirstChild("StarsLabel")
	if starsLabel then
		local hotelName = state.hotel and state.hotel:FindFirstChild("HotelName")
		starsLabel.Text = string.rep("⭐", starsFor(state)) .. " " .. (hotelName and hotelName.Value or "فندقك")
	end
end

local function setHotelName(state, name)
	name = string.sub(string.gsub(tostring(name or ""), "[%c]", ""), 1, 28)
	if name == "" then
		return false
	end
	if state.hotel then
		local value = state.hotel:FindFirstChild("HotelName")
		if value then
			value.Value = name
		end
		local board = state.hotel:FindFirstChild("HotelNameBoard", true)
		local gui = board and board:FindFirstChildOfClass("SurfaceGui")
		local label = gui and gui:FindFirstChild("HotelNameLabel")
		if label then
			label.Text = "✦ " .. name .. " ✦"
		end
	end
	refreshSigns(state)
	return true
end

----------------------------------------------------------------------
-- فلوس اللاعب والامتيازات
----------------------------------------------------------------------
local function leaderstats(player)
	return player:FindFirstChild("leaderstats")
end

local function addCash(player, amount)
	local stats = leaderstats(player)
	local cash = stats and stats:FindFirstChild("Cash")
	if cash then
		cash.Value = math.max(0, cash.Value + amount)
	end
end

local function syncStars(player, state)
	local stats = leaderstats(player)
	local stars = stats and stats:FindFirstChild("Stars")
	if stars then
		stars.Value = starsFor(state)
	end
end

-- كاش ملكية الـGame Passes: UserOwnsGamePassAsync استدعاء شبكي يعلّق،
-- فلا يُستدعى مع كل ضيف يدفع أو كل فحص جمع تلقائي.
local passCache = {} -- [player] = { [key] = boolean }
local function ownsPass(player, key)
	local pass = GAME_PASSES[key]
	if not pass or pass.id == 0 then
		return false
	end
	local mine = passCache[player]
	if mine and mine[key] ~= nil then
		return mine[key]
	end
	local ok, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.id)
	end)
	if not ok then
		return false -- لا نكاش الفشل؛ يُعاد المحاولة لاحقاً
	end
	mine = mine or {}
	passCache[player] = mine
	mine[key] = owns == true
	return mine[key]
end

local function cashMultiplier(player)
	local mult = 1
	if ownsPass(player, "DoubleCash") then
		mult *= 2
	end
	if ownsPass(player, "VIP") then
		mult *= 2
	end
	return mult
end

local function applyPerks(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		if ownsPass(player, "VIP") or ownsPass(player, "FastWalk") then
			humanoid.WalkSpeed = 28
		else
			humanoid.WalkSpeed = 16
		end
	end
end

----------------------------------------------------------------------
-- الحفظ
----------------------------------------------------------------------
local store = nil
pcall(function()
	store = DataStoreService:GetDataStore("BillionaireBeachTycoon")
end)

local ownedCars = {} -- [player] = { [carId] = true } سيارات المعرض المشتراة
local raceBest = {} -- [player] = أفضل زمن لفة بالثواني (سباق الأثرياء)
local loadFailed = {} -- [player] = true إذا فشل تحميل الحفظ (لا نكتب فوق تقدمه القديم)

local function savePlayer(player, state)
	if not store or not state or loadFailed[player] then
		return
	end
	local stats = leaderstats(player)
	local cash = stats and stats:FindFirstChild("Cash")
	local owned = {}
	for id in pairs(state.ownedUpgrades) do
		table.insert(owned, id)
	end
	local hotelName = state.hotel and state.hotel:FindFirstChild("HotelName")
	local cars = {}
	for id in pairs(ownedCars[player] or {}) do
		table.insert(cars, id)
	end
	pcall(function()
		store:SetAsync(SAVE_KEY_PREFIX .. player.UserId, {
			cash = cash and cash.Value or START_CASH,
			owned = owned,
			hotelName = hotelName and hotelName.Value or nil,
			cars = cars,
			raceBest = raceBest[player],
		})
	end)
end

-- يرجع (البيانات أو nil, نجح التحميل؟) — فشل GetAsync يختلف عن لاعب جديد
-- بلا حفظ: الأول لازم يمنع الحفظ حتى لا يُمسح تقدمه القديم ببيانات فارغة.
local function loadPlayer(player, state)
	if not store then
		return nil, true
	end
	local ok, data = pcall(function()
		return store:GetAsync(SAVE_KEY_PREFIX .. player.UserId)
	end)
	if not ok then
		return nil, false
	end
	if type(data) == "table" then
		return data, true
	end
	return nil, true
end

----------------------------------------------------------------------
-- الضيوف الأحياء: أنماط ملابس، أوضاع، أنشطة بعد الدفع، سيّاح المركز
----------------------------------------------------------------------
local GUEST_COLORS = {
	Color3.fromRGB(230, 90, 90), Color3.fromRGB(90, 160, 230),
	Color3.fromRGB(120, 210, 130), Color3.fromRGB(240, 190, 80),
	Color3.fromRGB(190, 120, 230), Color3.fromRGB(240, 140, 180),
	Color3.fromRGB(40, 190, 180), Color3.fromRGB(245, 245, 240),
}
local SKIN = { Color3.fromRGB(255, 205, 160), Color3.fromRGB(210, 160, 115), Color3.fromRGB(160, 110, 75) }
local GOLD = Color3.fromRGB(212, 175, 85)
local NAVY = Color3.fromRGB(16, 42, 72)
local ARRIVE_PHRASES = {
	"🏖️ جاي أستجم!", "🏨 سمعت إن الفندق فخم!", "🌊 إجازة أخيراً!",
	"📸 أبغى صور حلوة!", "🍹 وين المسبح؟", "⭐ خمس نجوم بإذن الله!",
}

-- يبني ضيفاً بنمط عشوائي: شاطئي/رجل أعمال/سائح/أنيقة/طفل/موظف/‏VIP ذهبي
local function buildGuest(forceStyle)
	local roll = math.random()
	local style = forceStyle or (roll < 0.10 and "vip" or roll < 0.32 and "beach"
		or roll < 0.52 and "tourist" or roll < 0.70 and "business"
		or roll < 0.86 and "elegant" or "kid")
	local scale = style == "kid" and 0.72 or 1
	local model = Instance.new("Model")
	model.Name = style == "staff" and "Receptionist" or "Guest"
	model:SetAttribute("Style", style)
	local shirt = GUEST_COLORS[math.random(1, #GUEST_COLORS)]
	local pants = Color3.fromRGB(45, 55, 85)
	if style == "vip" then
		shirt, pants = GOLD, NAVY
	elseif style == "business" then
		shirt, pants = NAVY, Color3.fromRGB(35, 35, 45)
	elseif style == "staff" then
		shirt, pants = Color3.fromRGB(16, 150, 150), NAVY
	elseif style == "beach" then
		pants = GUEST_COLORS[math.random(1, #GUEST_COLORS)]
	end
	local skin = SKIN[math.random(1, #SKIN)]
	local function limb(name, size, offset, color, material, shape)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size * scale
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		if shape then
			p.Shape = shape
		end
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p:SetAttribute("Offset", offset * scale)
		p.Parent = model
		return p
	end
	limb("Torso", Vector3.new(2, 2.2, 1), Vector3.new(0, 3.1, 0), shirt,
		style == "vip" and Enum.Material.Metal or nil)
	limb("Head", Vector3.new(1.3, 1.3, 1.3), Vector3.new(0, 4.95, 0), skin)
	limb("Hair", Vector3.new(1.45, 0.55, 1.45), Vector3.new(0, 5.75, 0),
		Color3.fromRGB(math.random(30, 120), math.random(20, 80), math.random(15, 60)))
	limb("ArmL", Vector3.new(0.65, 2.1, 0.65), Vector3.new(-1.35, 3.1, 0),
		(style == "beach" or style == "elegant") and skin or shirt)
	limb("ArmR", Vector3.new(0.65, 2.1, 0.65), Vector3.new(1.35, 3.1, 0),
		(style == "beach" or style == "elegant") and skin or shirt)
	limb("LegL", Vector3.new(0.8, 2, 0.8), Vector3.new(-0.5, 1, 0),
		style == "beach" and skin or pants)
	limb("LegR", Vector3.new(0.8, 2, 0.8), Vector3.new(0.5, 1, 0),
		style == "beach" and skin or pants)
	if style == "beach" then -- شورت + قبعة شمس + نظارة
		limb("Shorts", Vector3.new(1.9, 0.9, 1.05), Vector3.new(0, 1.85, 0), pants)
		limb("HatBrim", Vector3.new(2.6, 0.18, 2.6), Vector3.new(0, 5.95, 0),
			Color3.fromRGB(240, 220, 170), nil, Enum.PartType.Cylinder)
		limb("HatTop", Vector3.new(1.5, 0.7, 1.5), Vector3.new(0, 6.25, 0),
			Color3.fromRGB(240, 220, 170), nil, Enum.PartType.Cylinder)
		limb("Sunglasses", Vector3.new(1.35, 0.4, 0.25), Vector3.new(0, 5.05, 0.7),
			Color3.fromRGB(20, 20, 25), Enum.Material.Neon)
	elseif style == "business" then -- ربطة + حقيبة يد
		limb("Tie", Vector3.new(0.45, 1.5, 0.15), Vector3.new(0, 3.35, 0.55),
			Color3.fromRGB(196, 40, 52))
		limb("Briefcase", Vector3.new(1.7, 1.25, 0.55), Vector3.new(-2.1, 1.15, 0.2),
			Color3.fromRGB(110, 72, 40), Enum.Material.Wood)
	elseif style == "tourist" then -- كاب + شنطة ظهر + كاميرا
		limb("Cap", Vector3.new(1.55, 0.5, 1.55), Vector3.new(0, 5.9, 0),
			Color3.fromRGB(196, 40, 52))
		limb("CapBrim", Vector3.new(1.4, 0.15, 0.9), Vector3.new(0, 5.72, 1.05),
			Color3.fromRGB(196, 40, 52))
		limb("Backpack", Vector3.new(1.6, 2, 0.8), Vector3.new(0, 3.2, -0.95),
			GUEST_COLORS[math.random(1, #GUEST_COLORS)])
		limb("Camera", Vector3.new(0.95, 0.65, 0.5), Vector3.new(0, 3.55, 0.75),
			Color3.fromRGB(30, 30, 38), Enum.Material.Metal)
	elseif style == "elegant" then -- فستان + حزام ذهبي + قبعة أنيقة
		local skirt = Instance.new("WedgePart")
		skirt.Name = "Dress"
		skirt.Size = Vector3.new(2.5, 2.1, 1.9) * scale
		skirt.Color = shirt
		skirt.Material = Enum.Material.Fabric
		skirt.Anchored, skirt.CanCollide, skirt.CanQuery = true, false, false
		skirt:SetAttribute("Offset", Vector3.new(0, 1.55, 0) * scale)
		skirt.Parent = model
		limb("Belt", Vector3.new(2.1, 0.4, 1.1), Vector3.new(0, 2.35, 0), GOLD, Enum.Material.Metal)
		limb("HatBrim", Vector3.new(2.9, 0.16, 2.9), Vector3.new(0, 6.0, 0), shirt,
			Enum.Material.Fabric, Enum.PartType.Cylinder)
	elseif style == "kid" then -- بالون
		limb("BalloonString", Vector3.new(0.08, 2.6, 0.08), Vector3.new(-1.9, 4.6, 0),
			Color3.fromRGB(240, 240, 240))
		limb("KidBalloon", Vector3.new(1.7, 2.1, 1.7), Vector3.new(-1.9, 6.9, 0),
			GUEST_COLORS[math.random(1, #GUEST_COLORS)], nil, Enum.PartType.Ball)
	elseif style == "vip" then -- تاج + نظارة ذهبية
		limb("Crown", Vector3.new(1.6, 0.75, 1.6), Vector3.new(0, 6.25, 0), GOLD, Enum.Material.Metal)
		limb("CrownGem", Vector3.new(0.5, 0.5, 0.3), Vector3.new(0, 6.25, 0.85),
			Color3.fromRGB(220, 40, 70), Enum.Material.Neon)
		limb("Sunglasses", Vector3.new(1.35, 0.4, 0.25), Vector3.new(0, 5.05, 0.7),
			GOLD, Enum.Material.Neon)
	elseif style == "staff" then -- وشاح ذهبي
		limb("Scarf", Vector3.new(1.5, 0.45, 1.15), Vector3.new(0, 4.25, 0), GOLD, Enum.Material.Fabric)
	end
	if style ~= "business" and style ~= "staff" then
		limb("Suitcase", Vector3.new(1.5, 2, 0.8), Vector3.new(2.2, 1.1, 0.9),
			style == "vip" and GOLD or GUEST_COLORS[math.random(1, #GUEST_COLORS)],
			style == "vip" and Enum.Material.Metal or nil)
		limb("SuitcaseHandle", Vector3.new(0.16, 1.1, 0.16), Vector3.new(2.2, 2.55, 0.9),
			Color3.fromRGB(40, 40, 48), Enum.Material.Metal)
	end
	-- جوال السيلفي (يظهر في وضع السيلفي فقط)
	local phone = limb("Phone", Vector3.new(0.55, 1, 0.14), Vector3.new(1.25, 5.9, 2.1),
		Color3.fromRGB(25, 25, 32), Enum.Material.Neon)
	phone.Transparency = 1
	-- فقاعة كلام
	local head = model:FindFirstChild("Head")
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(150, 42)
	billboard.StudsOffset = Vector3.new(0, 2.7, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = head
	local label = Instance.new("TextLabel")
	label.Name = "Bubble"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 0.25
	label.BackgroundColor3 = style == "vip" and Color3.fromRGB(120, 88, 10) or NAVY
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Text = style == "vip" and "👑 أنا ثري جداً!"
		or style == "staff" and "🛎️ أهلاً بكم!"
		or ARRIVE_PHRASES[math.random(1, #ARRIVE_PHRASES)]
	label.Parent = billboard
	return model, style
end

local function setBubble(model, text)
	local head = model:FindFirstChild("Head")
	local gui = head and head:FindFirstChildOfClass("BillboardGui")
	local label = gui and gui:FindFirstChild("Bubble")
	if label then
		label.Text = text
	end
end

local HEAD_PARTS = { Head = true, Hair = true, HatBrim = true, HatTop = true, Cap = true,
	CapBrim = true, Sunglasses = true, Crown = true, CrownGem = true }
local BODY_PARTS = { Torso = true, Tie = true, Backpack = true, Camera = true, Belt = true,
	Scarf = true, Dress = true, Shorts = true }

-- أوضاع: walk / idle / sit / swim / soak / selfie / wave / eat
local function placeGuest(model, position, facing, phase, pose)
	pose = pose or "walk"
	local look = CFrame.lookAt(position, position + facing)
	for _, part in ipairs(model:GetChildren()) do
		if part:IsA("BasePart") then
			local offset = part:GetAttribute("Offset") or Vector3.zero
			local angleX, angleZ = 0, 0
			local name = part.Name
			if pose == "walk" then
				local swing = 0
				if name == "ArmL" or name == "LegR" then
					swing = math.sin(phase) * 0.45
				elseif name == "ArmR" or name == "LegL" then
					swing = -math.sin(phase) * 0.45
				end
				offset += Vector3.new(0, math.abs(math.sin(phase)) * 0.22, swing * 0.6)
				angleX = swing
			elseif pose == "idle" then
				offset += Vector3.new(0, math.sin(phase * 0.35) * 0.06, 0)
				if name == "ArmL" or name == "ArmR" then
					angleX = math.sin(phase * 0.35) * 0.08
				end
			elseif pose == "sit" or pose == "eat" then
				if HEAD_PARTS[name] or BODY_PARTS[name] then
					offset += Vector3.new(0, -0.95, 0)
				elseif name == "ArmL" or name == "ArmR" then
					local eatBob = pose == "eat"
						and math.sin(phase * 0.9 + (name == "ArmL" and 0 or math.pi)) * 0.35 or 0
					offset += Vector3.new(0, -0.85, 0.45)
					angleX = -0.85 + eatBob
				elseif name == "LegL" or name == "LegR" then
					offset += Vector3.new(0, 0.15, 0.95)
					angleX = 1.35
				end
			elseif pose == "swim" or pose == "soak" then
				local drop = pose == "swim" and -2.05 or -2.35
				if HEAD_PARTS[name] or BODY_PARTS[name] then
					offset += Vector3.new(0, drop, 0)
				elseif name == "ArmL" or name == "ArmR" then
					offset += Vector3.new(0, drop + 0.25, 0.4)
					angleX = -1.5 + math.sin(phase * 0.8
						+ (name == "ArmL" and 0 or math.pi)) * 0.65
				elseif name == "LegL" or name == "LegR" then
					offset += Vector3.new(0, drop + 0.4, -0.9)
					angleX = 1.25 + math.sin(phase * 0.8) * 0.2
				end
				offset += Vector3.new(0, math.sin(phase * 0.45) * 0.16, 0)
			elseif pose == "selfie" then
				if name == "ArmR" then
					offset = Vector3.new(1.25, 4.95, 1.55)
					angleX = -2.35
				elseif name == "ArmL" then
					angleZ = 0.5
					offset += Vector3.new(-0.35, 0.55, 0)
				end
				offset += Vector3.new(0, math.abs(math.sin(phase * 0.5)) * 0.1, 0)
			elseif pose == "wave" then
				if name == "ArmR" then
					offset = Vector3.new(1.75, 4.9, 0)
					angleZ = -2.7 + math.sin(phase * 1.4) * 0.45
				end
				offset += Vector3.new(0, math.abs(math.sin(phase * 0.7)) * 0.12, 0)
			end
			part.CFrame = look * CFrame.new(offset) * CFrame.Angles(angleX, 0, angleZ)
		end
	end
	local phone = model:FindFirstChild("Phone")
	if phone then
		phone.Transparency = pose == "selfie" and 0 or 1
	end
end

local function walkGuest(model, fromPos, toPos, speed)
	local distance = (toPos - fromPos).Magnitude
	if distance < 0.5 then
		return
	end
	local duration = math.max(0.1, distance / speed)
	local facing = Vector3.new(toPos.X - fromPos.X, 0, toPos.Z - fromPos.Z)
	facing = facing.Magnitude < 0.01 and Vector3.new(0, 0, 1) or facing.Unit
	local start = os.clock()
	while true do
		local t = math.min(1, (os.clock() - start) / duration)
		placeGuest(model, fromPos:Lerp(toPos, t), facing, os.clock() * 9, "walk")
		if t >= 1 then
			break
		end
		task.wait()
	end
end

local function walkPath(model, points, speed)
	for i = 2, #points do
		walkGuest(model, points[i - 1], points[i], speed)
	end
end

-- يؤدي وضعاً ثابتاً لمدة، مع فقاعة كلام اختيارية
local function actGuest(model, position, facing, pose, seconds, bubble)
	if bubble then
		setBubble(model, bubble)
	end
	local start = os.clock()
	while os.clock() - start < seconds do
		placeGuest(model, position, facing, os.clock() * 9, pose)
		task.wait()
	end
end

local function hideLuggage(model, hidden)
	for _, name in ipairs({ "Suitcase", "SuitcaseHandle", "Briefcase" }) do
		local part = model:FindFirstChild(name)
		if part then
			part.Transparency = hidden and 1 or 0
		end
	end
end

-- إطار جزيرة الفندق المحلي من نقاط الضيوف (x يمين، z للخارج من المركز)
local function islandFrame(state)
	local tycoon = tycoonOf(state)
	local markers = tycoon and tycoon:FindFirstChild("Markers")
	if not markers then
		return nil
	end
	local spawn, mid, reception = markers:FindFirstChild("GuestSpawn"),
		markers:FindFirstChild("GuestMid"), markers:FindFirstChild("ReceptionPoint")
	if not (spawn and mid and reception) then
		return nil
	end
	local dirZ = Vector3.new(reception.Position.X - mid.Position.X, 0,
		reception.Position.Z - mid.Position.Z).Unit
	local right = Vector3.new(0, 1, 0):Cross(dirZ)
	local groundY = spawn.Position.Y - 2
	local origin = Vector3.new(mid.Position.X, groundY, mid.Position.Z) + dirZ * 30
	local function toWorld(x, z, y)
		return origin + right * x + dirZ * z + Vector3.new(0, y or 0, 0)
	end
	return { spawn = spawn, mid = mid, reception = reception, dirZ = dirZ,
		right = right, groundY = groundY, toWorld = toWorld }
end

-- نشاط بعد الدفع: مسبح/كرسي استلقاء/سيلفي/مقعد/مطعم/سبا حسب المفتوح
local function guestActivity(state, guest, frame)
	local activities = { "swim", "lounge", "selfie", "bench" }
	if state.ownedUpgrades.Restaurant then
		table.insert(activities, "restaurant")
	end
	if state.ownedUpgrades.SpaJacuzzi then
		table.insert(activities, "spa")
	end
	local kind = activities[math.random(1, #activities)]
	local W = frame.toWorld
	local plaza = W(0, -18)
	hideLuggage(guest, true)
	if kind == "swim" then
		local edge = W(-27, -40)
		local spot = W(-27 + math.random(-5, 5), -27 + math.random(-4, 4), 2.0)
		walkPath(guest, { W(0, 13), plaza, edge }, 11)
		setBubble(guest, "🏊 المسبح يجنن!")
		local start = os.clock()
		while os.clock() - start < 14 do -- سباحة ذهاباً وإياباً
			local t = (math.sin((os.clock() - start) * 0.35) + 1) / 2
			local pos = spot:Lerp(W(-22, -27, 2.0), t)
			local facing = math.cos((os.clock() - start) * 0.35) >= 0
				and frame.right or -frame.right
			placeGuest(guest, pos, facing, os.clock() * 9, "swim")
			task.wait()
		end
		walkGuest(guest, W(-27, -40), plaza, 11)
	elseif kind == "lounge" then
		local lx = ({ -37, -31, -23 })[math.random(1, 3)]
		walkPath(guest, { W(0, 13), plaza, W(lx, -43) }, 11)
		actGuest(guest, W(lx, -40.5, 1.1), frame.dirZ, "sit", 12, "😎 استرخاء تام")
		walkGuest(guest, W(lx, -43), plaza, 11)
	elseif kind == "selfie" then
		walkPath(guest, { W(0, 13), W(0, -30) }, 11)
		actGuest(guest, W(0, -30), -frame.dirZ, "selfie", 6, "📸 سيلفي مع الفندق!")
		actGuest(guest, W(0, -30), -frame.dirZ, "wave", 3, "👋 يا هلا!")
		plaza = W(0, -30)
	elseif kind == "bench" then
		walkPath(guest, { W(0, 13), plaza, W(14, -33) }, 11)
		actGuest(guest, W(14, -36, 0.9), -frame.right, "sit", 10, "🌴 الجو رائع")
		walkGuest(guest, W(14, -33), plaza, 11)
	elseif kind == "restaurant" then
		walkPath(guest, { W(0, 13), W(-24, -2), W(-48, -2), W(-56, 4.2, 1.2) }, 11)
		actGuest(guest, W(-56, 4.2, 1.2), frame.dirZ, "eat", 14, "🍽️ ألذ أكل بحري!")
		walkPath(guest, { W(-56, 4.2, 1.2), W(-48, -2), plaza }, 11)
	elseif kind == "spa" then
		walkPath(guest, { W(0, 13), W(-24, -2), W(-47, 22), W(-40, 46), W(-30, 54, 2.6) }, 11)
		actGuest(guest, W(-30, 54, 2.6), -frame.dirZ, "soak", 14, "🧖 يا سلام على السبا")
		walkPath(guest, { W(-30, 54, 2.6), W(-40, 46), W(-47, 22), plaza }, 11)
	end
	hideLuggage(guest, false)
	return plaza
end

local function runGuest(state, frame)
	state.activeGuests = (state.activeGuests or 0) + 1
	local guest, style = buildGuest()
	guest.Parent = Workspace
	local W = frame.toWorld
	local p0, p1, p2 = W(0, -60), W(0, -30), W(0, 13)
	placeGuest(guest, p0, frame.dirZ, 0, "idle")
	walkGuest(guest, p0, p1, 11)
	walkGuest(guest, p1, p2, 11)
	actGuest(guest, p2, frame.dirZ, "idle", 1.2)
	local owner = state.owner
	if owner and owner.Parent == Players then
		local partyBonus = (state.partyUntil and os.clock() < state.partyUntil) and 2 or 1
		local pay = math.floor(incomePerGuest(state) * cashMultiplier(owner)
			* (style == "vip" and 5 or 1) * partyBonus)
		state.cashToCollect += pay
		refreshSigns(state)
		setBubble(guest, style == "vip" and ("👑 دفع $" .. pay .. "!")
			or ("💵 دفع $" .. pay))
		if style == "vip" then
			notify(owner, "👑 ضيف VIP ذهبي دفع $" .. pay .. " في الكاشير!")
		end
	end
	task.wait(1)
	local from = p2
	if math.random() < 0.65 and state.owner then
		from = guestActivity(state, guest, frame)
	end
	setBubble(guest, "👋 برجع قريب!")
	walkPath(guest, { from, p1, p0 }, 12)
	guest:Destroy()
	state.activeGuests -= 1
end

local function guestLoop(state)
	while state.owner and state.owner.Parent == Players do
		local frame = islandFrame(state)
		if not frame then
			break
		end
		if (state.activeGuests or 0) < 6 then
			task.spawn(function()
				local before = state.activeGuests or 0
				local ok, err = pcall(runGuest, state, frame)
				if not ok then
					-- لا يعلّق العدّاد ولا يبقى ضيف عالق لو صار خطأ بنص الجولة
					warn("Guest failed: " .. tostring(err))
					if (state.activeGuests or 0) > before then
						state.activeGuests -= 1
					end
				end
			end)
		end
		-- ضيوف أكثر كل ما زادت النجوم (إيقاع أسرع من النسخة الأولى)
		task.wait(math.max(4, 10 - starsFor(state)))
	end
end

-- موظف استقبال يلوّح في كل فندق (حتى قبل وصول المالك)
for _, state in pairs(islands) do
	local frame = islandFrame(state)
	if frame then
		task.spawn(function()
			local staff = buildGuest("staff")
			staff.Parent = Workspace
			local pos = frame.toWorld(4.5, 17.5, 1.2)
			while staff.Parent do
				actGuest(staff, pos, -frame.dirZ, "wave", 3.5)
				actGuest(staff, pos, -frame.dirZ, "idle", 4)
			end
		end)
	end
end

----------------------------------------------------------------------
-- سيّاح الجزيرة المركزية: يتجولون بين السوق والعملة والمعرض والمرسى
----------------------------------------------------------------------
local function polar(angleDeg, radius, y)
	local a = math.rad(angleDeg)
	return Vector3.new(math.cos(a) * radius, y or 6.4, math.sin(a) * radius)
end
local TOURIST_SPOTS = {
	{ pos = polar(45, 37), face = polar(45, 60), pose = "selfie", bubble = "📸 مع العملة الذهبية!", secs = 6 },
	{ pos = polar(90, 20), face = polar(90, 0), pose = "sit", bubble = "⛲ النافورة حلوة", secs = 10, y = 1.0 },
	{ pos = polar(210, 20), face = polar(210, 0), pose = "sit", bubble = "🌴 استراحة", secs = 10, y = 1.0 },
	{ pos = polar(15, 45), face = polar(15, 60), pose = "eat", bubble = "🍦 آيس كريم!", secs = 8 },
	{ pos = polar(195, 45), face = polar(195, 60), pose = "eat", bubble = "☕ قهوة الأثرياء", secs = 8 },
	{ pos = polar(330, 36), face = polar(330, 60), pose = "selfie", bubble = "🚗 السيارة الذهبية!", secs = 6 },
	{ pos = polar(150, 52), face = polar(150, 70), pose = "idle", bubble = "🛍️ أتسوّق شوي", secs = 7 },
	{ pos = polar(270, 52), face = polar(270, 70), pose = "idle", bubble = "🪑 الأثاث فخم", secs = 7 },
	{ pos = polar(210, 118, 5.1), face = polar(210, 160, 5.1), pose = "wave", bubble = "🛥️ يخت جبو!", secs = 6 },
	{ pos = polar(0, 32), face = polar(0, 0), pose = "wave", bubble = "👋 أهلاً بالجميع!", secs = 4 },
}
for _ = 1, 8 do
	task.spawn(function()
		local tourist = buildGuest()
		tourist.Name = "Tourist"
		tourist.Parent = Workspace
		local current = polar(math.random(0, 359), 32)
		placeGuest(tourist, current, Vector3.new(0, 0, 1), 0, "idle")
		while tourist.Parent do
			local spot = TOURIST_SPOTS[math.random(1, #TOURIST_SPOTS)]
			-- مرّر حول النافورة بدل اختراقها
			local midAngle = math.deg(math.atan2(
				(current.Z + spot.pos.Z) / 2, (current.X + spot.pos.X) / 2))
			local waypoint = polar(midAngle, 34, current.Y)
			walkPath(tourist, { current, waypoint, spot.pos }, 10)
			local facing = Vector3.new(spot.face.X - spot.pos.X, 0,
				spot.face.Z - spot.pos.Z)
			facing = facing.Magnitude < 0.01 and Vector3.new(0, 0, 1) or facing.Unit
			actGuest(tourist, spot.pos + Vector3.new(0, spot.y or 0, 0),
				facing, spot.pose, spot.secs, spot.bubble)
			current = spot.pos
			setBubble(tourist, "🚶 وين أروح الحين؟")
		end
	end)
end


----------------------------------------------------------------------
-- أزرار الشراء والكاشير
----------------------------------------------------------------------
local function nextOrder(state)
	local n = 1
	for _ in pairs(state.ownedUpgrades) do
		n += 1
	end
	return n
end

local touchDebounce = {}
local function onPadTouched(state, pad, hit)
	local player = Players:GetPlayerFromCharacter(hit.Parent)
	if not player or player ~= state.owner then
		return
	end
	local key = player.UserId .. "_" .. pad.Name
	if touchDebounce[key] and os.clock() - touchDebounce[key] < 1 then
		return
	end
	touchDebounce[key] = os.clock()

	if pad:GetAttribute("IsCollector") then
		if state.cashToCollect > 0 then
			local amount = state.cashToCollect
			state.cashToCollect = 0
			addCash(player, amount)
			refreshSigns(state)
			notify(player, "💰 جمعت $" .. amount .. " من الكاشير!")
		end
		return
	end

	local upgradeId = pad:GetAttribute("UpgradeId")
	if not upgradeId or state.ownedUpgrades[upgradeId] then
		return
	end
	local order = pad:GetAttribute("Order") or 99
	if order ~= nextOrder(state) then
		notify(player, "🔒 اشترِ الترقية اللي قبلها أولاً!")
		return
	end
	local price = pad:GetAttribute("Price") or 0
	local stats = leaderstats(player)
	local cash = stats and stats:FindFirstChild("Cash")
	if not cash or cash.Value < price then
		notify(player, "💸 تحتاج $" .. price .. " — اجمع من الكاشير أولاً")
		return
	end
	cash.Value -= price
	state.ownedUpgrades[upgradeId] = true
	setUpgradeVisible(state, upgradeId, true)
	syncStars(player, state)
	refreshSigns(state)
	notify(player, "🎉 مبروك! فتحت: " .. (pad:GetAttribute("DisplayName") or upgradeId)
		.. " — فندقك صار " .. string.rep("⭐", starsFor(state)))
	-- احتفال: كونفيتي عند الزر وألعاب نارية فوق الفندق
	fireConfetti(pad.Position + Vector3.new(0, 4, 0))
	fireFireworks(pad.Position + Vector3.new(0, 55, 0), 4 + starsFor(state) * 2)
	if starsFor(state) >= 5 then
		notifyAll("👑 " .. player.DisplayName .. " وصل بفندقه إلى 5 نجوم! 🏨⭐⭐⭐⭐⭐")
	end
	savePlayer(player, state)
end

local function hookPads(state)
	local tycoon = tycoonOf(state)
	local pads = tycoon and tycoon:FindFirstChild("BuyPads")
	if not pads then
		return
	end
	for _, pad in ipairs(pads:GetChildren()) do
		if pad:IsA("BasePart") and (pad:GetAttribute("UpgradeId") or pad:GetAttribute("IsCollector")) then
			pad.Touched:Connect(function(hit)
				onPadTouched(state, pad, hit)
			end)
		end
	end
end
for _, state in pairs(islands) do
	hookPads(state)
	refreshSigns(state)
end

-- جمع تلقائي لمن عنده الامتياز
task.spawn(function()
	while true do
		task.wait(10)
		for _, state in pairs(islands) do
			local owner = state.owner
			if owner and state.cashToCollect > 0
				and (ownsPass(owner, "AutoCollect") or ownsPass(owner, "VIP")) then
				local amount = state.cashToCollect
				state.cashToCollect = 0
				addCash(owner, amount)
				refreshSigns(state)
			end
		end
	end
end)

----------------------------------------------------------------------
-- سيارات المعرض: شراء بالفلوس وقيادة حقيقية 🚗
-- قف على زر الشراء أمام السيارة: أول مرة تشتريها (وتُحفظ)، وبعدها
-- الزر نفسه يستدعيها لموقف الأثرياء مجاناً لو ضاعت أو غرقت.
-- قيادة أركيد ثابتة: LinearVelocity + AlignOrientation على الهيكل،
-- عجلات تدور وتوجّه بمحركات Motor6D، أنوار أمامية وإضاءة سفلية.
----------------------------------------------------------------------
local CAR_DEFS = {
	Red = { name = "رياضية حمراء", price = 9999, speed = 56,
		color = Color3.fromRGB(196, 40, 52) },
	Teal = { name = "فيروزية", price = 12999, speed = 68,
		color = Color3.fromRGB(16, 150, 150) },
	Gold = { name = "ذهبية ملكية", price = 24999, speed = 86,
		color = Color3.fromRGB(212, 175, 85) },
}
local activeCars = {} -- [player] = { model, seat, chassis, def, speed, spin, stuckFor }
local carFolder = Workspace:FindFirstChild("PlayerCars")
if not carFolder then
	carFolder = Instance.new("Folder")
	carFolder.Name = "PlayerCars"
	carFolder.Parent = Workspace
end

local function carSpawnCFrame(carId)
	local central = map:FindFirstChild("CentralIsland")
	local details = central and central:FindFirstChild("CentralDetails")
	if details then
		for _, inst in ipairs(details:GetChildren()) do
			if inst.Name == "CarSpawn" and inst:GetAttribute("CarId") == carId then
				-- الموقف مرسوم باتجاه القيادة، والهيكل يولد فوقه بقليل
				return inst.CFrame + Vector3.new(0, 2.6, 0)
			end
		end
	end
	return CFrame.new(0, 12, 30)
end

local function buildCar(player, carId)
	local def = CAR_DEFS[carId]
	local model = Instance.new("Model")
	model.Name = "Car_" .. carId .. "_" .. player.UserId
	local spawnCF = carSpawnCFrame(carId)
	local function part(name, size, offset, color, material, opts)
		opts = opts or {}
		local p = Instance.new(opts.class or "Part")
		p.Name = name
		p.Size = size
		p.CFrame = spawnCF * offset
		p.Color = color
		p.Material = material or Enum.Material.Metal
		p.Anchored = false
		p.CanCollide = opts.collide == true
		p.CanQuery = opts.collide == true
		p.Massless = opts.massless ~= false
		p.Transparency = opts.transparency or 0
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if opts.shape then
			p.Shape = opts.shape
		end
		p.Parent = model
		return p
	end
	local chassis = part("Chassis", Vector3.new(6.4, 1.7, 13.5),
		CFrame.new(0, 0, 0), def.color, Enum.Material.Metal,
		{ collide = true, massless = false })
	chassis.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.1)
	model.PrimaryPart = chassis
	local function weld(p)
		local w = Instance.new("WeldConstraint")
		w.Part0 = chassis
		w.Part1 = p
		w.Parent = p
		return p
	end
	-- مقدمة إسفينية وخط أبيض ومقصورة وجناح (نفس هوية سيارة العرض)
	weld(part("CarNose", Vector3.new(6.2, 1.9, 4.6),
		CFrame.new(0, -0.1, -8.6) * CFrame.Angles(0, math.pi, 0),
		def.color, Enum.Material.Metal, { class = "WedgePart" }))
	weld(part("CarHoodStripe", Vector3.new(1.7, 0.35, 11),
		CFrame.new(0, 1, -2.6), Color3.fromRGB(255, 252, 244)))
	weld(part("CarCabin", Vector3.new(5.2, 1.9, 6.4),
		CFrame.new(0, 1.7, 0.9), Color3.fromRGB(26, 26, 32),
		Enum.Material.Glass, { transparency = 0.25 }))
	weld(part("CarRoof", Vector3.new(4.6, 0.55, 4.6),
		CFrame.new(0, 2.85, 1.3), def.color))
	weld(part("CarWindshield", Vector3.new(5, 2, 2.6),
		CFrame.new(0, 1.8, -2.9) * CFrame.Angles(0, math.pi, 0),
		Color3.fromRGB(90, 180, 215), Enum.Material.Glass,
		{ class = "WedgePart" }))
	for _, s in ipairs({ -1, 1 }) do
		weld(part("SpoilerPost", Vector3.new(0.55, 2.2, 0.9),
			CFrame.new(s * 2.5, 1.8, 6.4), Color3.fromRGB(26, 26, 32)))
		weld(part("CarMirror", Vector3.new(1.3, 0.8, 0.6),
			CFrame.new(s * 3.6, 2, -2.2), def.color))
		weld(part("CarSideLine", Vector3.new(0.3, 0.5, 10.5),
			CFrame.new(s * 3.3, 0.4, 0), Color3.fromRGB(242, 214, 140),
			Enum.Material.Neon))
		local head = weld(part("Headlight", Vector3.new(1.9, 0.75, 0.6),
			CFrame.new(s * 2, 0.4, -10.6), Color3.fromRGB(255, 214, 138),
			Enum.Material.Neon))
		local spot = Instance.new("SpotLight")
		spot.Color = Color3.fromRGB(255, 226, 170)
		spot.Brightness = 2.2
		spot.Range = 46
		spot.Angle = 55
		spot.Face = Enum.NormalId.Front
		spot.Parent = head
		weld(part("Taillight", Vector3.new(2.1, 0.7, 0.6),
			CFrame.new(s * 2, 0.6, 6.9), Color3.fromRGB(196, 40, 52),
			Enum.Material.Neon))
		weld(part("Exhaust", Vector3.new(1.4, 0.75, 0.75),
			CFrame.new(s * 2.2, -0.9, 7.1), Color3.fromRGB(205, 210, 216),
			Enum.Material.Metal, { shape = Enum.PartType.Cylinder }))
	end
	weld(part("Spoiler", Vector3.new(7.4, 0.5, 2.1),
		CFrame.new(0, 3.05, 6.7) * CFrame.Angles(0.16, 0, 0),
		Color3.fromRGB(26, 26, 32)))
	-- إضاءة سفلية نيون + لوحة باسم المالك
	local glow = weld(part("Underglow", Vector3.new(7.6, 0.25, 14.6),
		CFrame.new(0, -1.15, 0), def.color, Enum.Material.Neon,
		{ transparency = 0.35 }))
	local glowLight = Instance.new("PointLight")
	glowLight.Color = def.color
	glowLight.Brightness = 1.4
	glowLight.Range = 17
	glowLight.Parent = glow
	local plate = weld(part("CarPlate", Vector3.new(3.2, 1, 0.3),
		CFrame.new(0, -0.4, 7), Color3.fromRGB(255, 252, 244),
		Enum.Material.SmoothPlastic))
	local plateGui = Instance.new("SurfaceGui")
	plateGui.Face = Enum.NormalId.Back
	plateGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	plateGui.PixelsPerStud = 40
	plateGui.Parent = plate
	local plateLabel = Instance.new("TextLabel")
	plateLabel.Size = UDim2.fromScale(1, 1)
	plateLabel.BackgroundTransparency = 1
	plateLabel.Text = "👑 " .. player.DisplayName
	plateLabel.TextColor3 = Color3.fromRGB(16, 42, 72)
	plateLabel.TextScaled = true
	plateLabel.Parent = plateGui
	-- مقعد قيادة + مقعد راكب
	local seat = part("DriverSeat", Vector3.new(2.2, 0.6, 2.2),
		CFrame.new(-1.3, 1.15, 1.2), Color3.fromRGB(26, 26, 32),
		Enum.Material.Fabric, { class = "VehicleSeat" })
	seat.MaxSpeed = def.speed
	seat.Torque = 10
	seat.TurnSpeed = 2
	weld(seat)
	local passenger = part("PassengerSeat", Vector3.new(2.2, 0.6, 2.2),
		CFrame.new(1.3, 1.15, 1.2), Color3.fromRGB(26, 26, 32),
		Enum.Material.Fabric, { class = "Seat" })
	weld(passenger)
	-- عجلات بمحركات: تدور مع السرعة والأمامية توجّه مع المقود
	local wheels = {}
	for _, sx in ipairs({ -1, 1 }) do
		for _, zz in ipairs({ -5.6, 4.9 }) do
			local wheel = part("CarWheel", Vector3.new(1.5, 3.1, 3.1),
				CFrame.new(sx * 3.1, -0.55, zz),
				Color3.fromRGB(26, 26, 32), Enum.Material.SmoothPlastic,
				{ shape = Enum.PartType.Cylinder })
			local rim = part("CarRim", Vector3.new(1.65, 1.9, 1.9),
				CFrame.new(sx * 3.1, -0.55, zz),
				Color3.fromRGB(212, 175, 85), Enum.Material.Metal,
				{ shape = Enum.PartType.Cylinder })
			local motor = Instance.new("Motor6D")
			motor.Part0 = chassis
			motor.Part1 = wheel
			motor.C0 = CFrame.new(sx * 3.1, -0.55, zz)
			motor.Parent = chassis
			local rimWeld = Instance.new("WeldConstraint")
			rimWeld.Part0 = wheel
			rimWeld.Part1 = rim
			rimWeld.Parent = rim
			table.insert(wheels, { motor = motor, front = zz < 0 })
		end
	end
	-- قوى القيادة الأركيد
	local attach = Instance.new("Attachment")
	attach.Name = "DriveAttachment"
	attach.Parent = chassis
	local linear = Instance.new("LinearVelocity")
	linear.Attachment0 = attach
	linear.RelativeTo = Enum.ActuatorRelativeTo.World
	linear.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	linear.MaxForce = 120000
	linear.VectorVelocity = Vector3.zero
	linear.Parent = chassis
	local align = Instance.new("AlignOrientation")
	align.Attachment0 = attach
	align.Mode = Enum.OrientationAlignmentMode.OneAttachment
	align.RigidityEnabled = false
	align.MaxTorque = 60000
	align.Responsiveness = 14
	align.CFrame = spawnCF - spawnCF.Position
	align.Parent = chassis
	model.Parent = carFolder
	return {
		model = model, seat = seat, chassis = chassis, def = def,
		carId = carId, linear = linear, align = align, wheels = wheels,
		speed = 0, spin = 0, stuckFor = 0, yaw = math.atan2(-spawnCF.LookVector.X, -spawnCF.LookVector.Z),
	}
end

local function spawnCar(player, carId)
	if activeCars[player] then
		activeCars[player].model:Destroy()
	end
	local car = buildCar(player, carId)
	activeCars[player] = car
	-- بس المالك يسوق سيارته
	car.seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local occupant = car.seat.Occupant
		if occupant then
			local driver = Players:GetPlayerFromCharacter(occupant.Parent)
			if driver ~= player then
				occupant.Sit = false
				if driver then
					notify(driver, "🚗 هذه سيارة " .. player.DisplayName .. " — اشترِ سيارتك من المعرض!")
				end
			else
				notify(player, "🚗 دعس! W للأمام وS للخلف وA/D للتوجيه — والمسافة للفرامل")
			end
		end
	end)
	return car
end

local carTouchDebounce = {}
local function onCarPadTouched(pad, hit)
	local player = Players:GetPlayerFromCharacter(hit.Parent)
	if not player then
		return
	end
	local key = player.UserId .. "_" .. pad:GetAttribute("CarId")
	if carTouchDebounce[key] and os.clock() - carTouchDebounce[key] < 3 then
		return
	end
	carTouchDebounce[key] = os.clock()
	local carId = pad:GetAttribute("CarId")
	local def = CAR_DEFS[carId]
	if not def then
		return
	end
	ownedCars[player] = ownedCars[player] or {}
	if ownedCars[player][carId] then
		spawnCar(player, carId)
		notify(player, "🅿️ سيارتك " .. def.name .. " جاهزة في مواقف الأثرياء!")
		return
	end
	local stats = leaderstats(player)
	local cash = stats and stats:FindFirstChild("Cash")
	if not cash or cash.Value < def.price then
		notify(player, "💸 " .. def.name .. " بـ$" .. def.price
			.. " — طوّر فندقك واجمع من الكاشير أولاً")
		return
	end
	cash.Value -= def.price
	ownedCars[player][carId] = true
	local car = spawnCar(player, carId)
	notifyAll("🚗💨 " .. player.DisplayName .. " اشترى " .. def.name .. " بـ$" .. def.price .. "!")
	fireConfetti(car.chassis.Position + Vector3.new(0, 5, 0))
	fireFireworks(car.chassis.Position + Vector3.new(0, 48, 0), 6)
	local state = playerState[player]
	if state then
		savePlayer(player, state)
	end
end

local centralFolder = map:FindFirstChild("CentralIsland")
local centralDetails = centralFolder and centralFolder:FindFirstChild("CentralDetails")
if centralDetails then
	for _, inst in ipairs(centralDetails:GetChildren()) do
		if inst.Name == "CarBuyPad" then
			inst.Touched:Connect(function(hit)
				onCarPadTouched(inst, hit)
			end)
		end
	end
end

-- حلقة القيادة: تسارع ناعم، توجيه حسب السرعة، إنقاذ من الغرق والانقلاب
RunService.Heartbeat:Connect(function(dt)
	for player, car in pairs(activeCars) do
		if not car.model.Parent then
			activeCars[player] = nil
		else
			local throttle = car.seat.Occupant and car.seat.Throttle or 0
			local steer = car.seat.Occupant and car.seat.Steer or 0
			local target = throttle > 0 and car.def.speed
				or throttle < 0 and -car.def.speed * 0.45 or 0
			local accel = throttle ~= 0 and 34 or 46
			if car.speed < target then
				car.speed = math.min(target, car.speed + accel * dt)
			else
				car.speed = math.max(target, car.speed - accel * dt)
			end
			if math.abs(car.speed) > 1 then
				local turn = steer * dt * 1.55
					* math.min(1, math.abs(car.speed) / 26)
					* (car.speed < 0 and -1 or 1)
				car.yaw -= turn
			end
			car.align.CFrame = CFrame.Angles(0, car.yaw, 0)
			local look = car.align.CFrame.LookVector
			local vel = car.chassis.AssemblyLinearVelocity
			car.linear.VectorVelocity = Vector3.new(
				look.X * car.speed, vel.Y, look.Z * car.speed)
			car.spin += car.speed * dt / 1.55
			for _, w in ipairs(car.wheels) do
				local steerAngle = w.front and -steer * 0.42 or 0
				w.motor.Transform = CFrame.Angles(0, steerAngle, 0)
					* CFrame.Angles(car.spin, 0, 0)
			end
			-- غرقت أو انقلبت؟ ترجع للموقف بعد 3 ثوانٍ
			local pos = car.chassis.Position
			local up = car.chassis.CFrame.UpVector
			if pos.Y < 2.5 or up.Y < 0.25 then
				car.stuckFor += dt
				if car.stuckFor > 3 then
					local cf = carSpawnCFrame(car.carId)
					car.chassis.CFrame = cf
					car.chassis.AssemblyLinearVelocity = Vector3.zero
					car.chassis.AssemblyAngularVelocity = Vector3.zero
					car.speed = 0
					car.stuckFor = 0
					car.yaw = math.atan2(-cf.LookVector.X, -cf.LookVector.Z)
					notify(player, "🛟 رجّعنا سيارتك لمواقف الأثرياء")
				end
			else
				car.stuckFor = 0
			end
		end
	end
end)

----------------------------------------------------------------------
-- جولة يخت جبو 🛥️👑
-- قف على الزر الأخضر في المرسى ($250): تجلس على مقعد اليخت، وبعد
-- عدّ تنازلي يبحر اليخت لفة كاملة حول الجزر الست (نصف قطر 430 حتى
-- لا يصدم الجزر) مع أثر رغوة وألعاب نارية وإعلانات عند كل جزيرة،
-- ثم يرجع للمرسى ويكافئ الركاب بـ$400. الحركة من الخادم بتحويل
-- كل أجزاء اليخت حول محوره؛ أنيميشن التمايل المحلي يُعلَّق أثناءها
-- عبر خاصية TourActive على مجلد Yacht.
----------------------------------------------------------------------
do
	local TICKET = 250
	local REWARD = 400
	local central = map:FindFirstChild("CentralIsland")
	local details = central and central:FindFirstChild("CentralDetails")
	local yacht = details and details:FindFirstChild("Yacht")
	local tourPad = details and details:FindFirstChild("YachtTourPad")
	if yacht and tourPad then
		local parts, seats, hull = {}, {}, nil
		for _, inst in ipairs(yacht:GetDescendants()) do
			if inst:IsA("BasePart") then
				table.insert(parts, { part = inst, cf = inst.CFrame })
				if inst.Name == "YachtHull" then
					hull = inst
				elseif inst.Name == "YachtSeat" and inst:IsA("Seat") then
					table.insert(seats, inst)
				end
			end
		end
		local homePivot = hull.Position
		local homeAngle = math.atan2(homePivot.Z, homePivot.X)
		local homeRadius = math.sqrt(homePivot.X ^ 2 + homePivot.Z ^ 2)
		local bowHome = math.rad(210) - math.pi * 2 -- اتجاه مقدمة اليخت عند الرسو (إطار المرسى 210°)
		local state = "docked" -- docked | boarding | sailing
		local passengers = {} -- [player] = seat
		local touchDebounce = {}

		local function smooth(k)
			k = math.clamp(k, 0, 1)
			return k * k * (3 - 2 * k)
		end
		-- وضع اليخت: نصف قطر وزاوية حول المركز + اتجاه مقدمة (راديان، atan2)
		local function placeYacht(radius, angle, heading, bob)
			local pos = Vector3.new(math.cos(angle) * radius, homePivot.Y + (bob or 0),
				math.sin(angle) * radius)
			local deltaYaw = bowHome - heading
			local delta = CFrame.new(pos) * CFrame.Angles(0, deltaYaw, 0)
				* CFrame.new(-homePivot)
			for _, item in ipairs(parts) do
				item.part.CFrame = delta * item.cf
			end
			return pos
		end
		local function spawnWake(pos, heading)
			local stern = pos - Vector3.new(math.cos(heading), 0, math.sin(heading)) * 30
			local foam = Instance.new("Part")
			foam.Name = "YachtWake"
			foam.Size = Vector3.new(13, 0.5, 9)
			foam.CFrame = CFrame.new(stern.X, 0.45, stern.Z)
				* CFrame.Angles(0, -heading, 0)
			foam.Color = Color3.fromRGB(235, 250, 252)
			foam.Material = Enum.Material.SmoothPlastic
			foam.Anchored = true
			foam.CanCollide = false
			foam.CanQuery = false
			foam.Transparency = 0.25
			foam.Parent = Workspace
			task.spawn(function()
				for step = 1, 12 do
					task.wait(0.25)
					if not foam.Parent then
						return
					end
					foam.Size += Vector3.new(1.6, 0, 1.1)
					foam.Transparency = 0.25 + step * 0.06
				end
				foam:Destroy()
			end)
		end

		local function sail()
			state = "sailing"
			yacht:SetAttribute("TourActive", true)
			notifyAll("🛥️💨 يخت جبو أبحر في جولة حول ساحل الأثرياء!")
			local cruiseRadius = 430
			local t0 = os.clock()
			local wakeTimer = 0
			local announced = {}
			-- 1) خروج من المرسى للبحر المفتوح (8 ثوانٍ)
			while os.clock() - t0 < 8 do
				local k = smooth((os.clock() - t0) / 8)
				local r = homeRadius + (cruiseRadius - homeRadius) * k
				-- المقدمة تدور تدريجياً من وضع الرسو لاتجاه الإبحار المماسي
				local heading = bowHome + (homeAngle + math.pi / 2 - bowHome) * k
				local pos = placeYacht(r, homeAngle, heading,
					math.sin(os.clock() * 0.8) * 0.3)
				if os.clock() - wakeTimer > 0.45 then
					wakeTimer = os.clock()
					spawnWake(pos, heading)
				end
				task.wait()
			end
			-- 2) لفة كاملة حول الجزر الست (55 ثانية)
			local startAngle = homeAngle
			local t1 = os.clock()
			while os.clock() - t1 < 55 do
				local k = (os.clock() - t1) / 55
				local angle = startAngle + k * math.pi * 2
				local heading = angle + math.pi / 2
				local pos = placeYacht(cruiseRadius, angle, heading,
					math.sin(os.clock() * 0.8) * 0.35)
				if os.clock() - wakeTimer > 0.45 then
					wakeTimer = os.clock()
					spawnWake(pos, heading)
				end
				-- إعلان عند المرور بكل جزيرة لاعب (كل 60 درجة)
				local deg = math.deg(angle) % 360
				for i = 0, 5 do
					if not announced[i] and math.abs(deg - i * 60) < 4 then
						announced[i] = true
						for player in pairs(passengers) do
							notify(player, "🏝️ نمر الآن بجزيرة لاعب " .. (i + 1)
								.. " — لوّح لفندقها! 👋")
						end
						fireFireworks(pos + Vector3.new(0, 55, 0), 5)
					end
				end
				task.wait()
			end
			-- 3) رجوع للمرسى والرسو (9 ثوانٍ، يدور ببطء لوضع الرسو)
			local t2 = os.clock()
			while os.clock() - t2 < 9 do
				local k = smooth((os.clock() - t2) / 9)
				local r = cruiseRadius + (homeRadius - cruiseRadius) * k
				-- يرجع بالمؤخرة للمرسى (رسو عكسي) والمقدمة تدور لوضعها الأصلي
				local heading = (homeAngle + math.pi * 2.5)
					+ ((bowHome + math.pi * 2) - (homeAngle + math.pi * 2.5)) * k
				local pos = placeYacht(r, homeAngle, heading,
					math.sin(os.clock() * 0.8) * 0.3 * (1 - k))
				if os.clock() - wakeTimer > 0.45 then
					wakeTimer = os.clock()
					spawnWake(pos, heading)
				end
				task.wait()
			end
			placeYacht(homeRadius, homeAngle, bowHome, 0)
			yacht:SetAttribute("TourActive", false)
			-- مكافأة الركاب وإنزالهم على الرصيف
			for player, seat in pairs(passengers) do
				if player.Parent then
					addCash(player, REWARD)
					notify(player, "🛥️👑 خلصت الجولة! مكافأة الأثرياء +$" .. REWARD)
					local char = player.Character
					local hum = char and char:FindFirstChildOfClass("Humanoid")
					if hum then
						hum.Sit = false
					end
					task.delay(0.3, function()
						if char and char.Parent then
							char:PivotTo(CFrame.new(tourPad.Position
								+ Vector3.new(0, 4, 0)))
						end
					end)
				end
				passengers[player] = nil
				seat:SetAttribute("ReservedFor", nil)
			end
			fireConfetti(tourPad.Position + Vector3.new(0, 8, 0))
			fireFireworks(homePivot + Vector3.new(0, 60, 0), 8)
			notifyAll("⚓ يخت جبو رجع للمرسى — الجولة الجاية تنتظركم!")
			state = "docked"
		end

		tourPad.Touched:Connect(function(hit)
			local player = Players:GetPlayerFromCharacter(hit.Parent)
			if not player or passengers[player] then
				return
			end
			if touchDebounce[player] and os.clock() - touchDebounce[player] < 3 then
				return
			end
			touchDebounce[player] = os.clock()
			if state == "sailing" then
				notify(player, "🛥️ اليخت في جولة الحين — ارجع بعد ما يرسو ⚓")
				return
			end
			local freeSeat = nil
			for _, seat in ipairs(seats) do
				if not seat.Occupant and not seat:GetAttribute("ReservedFor") then
					freeSeat = seat
					break
				end
			end
			if not freeSeat then
				notify(player, "🛥️ مقاعد اليخت مليانة! الجولة الجاية أقرب ⚓")
				return
			end
			local stats = leaderstats(player)
			local cash = stats and stats:FindFirstChild("Cash")
			if not cash or cash.Value < TICKET then
				notify(player, "🎟️ تذكرة جولة يخت جبو $" .. TICKET
					.. " — اجمع من كاشير فندقك أولاً")
				return
			end
			cash.Value -= TICKET
			freeSeat:SetAttribute("ReservedFor", player.UserId)
			passengers[player] = freeSeat
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				freeSeat:Sit(hum)
			end
			notify(player, "🎟️🛥️ أهلاً بك على يخت جبو! بنبحر بعد ثوانٍ...")
			if state == "docked" then
				state = "boarding"
				task.spawn(function()
					for count = 10, 1, -1 do
						if count == 10 or count <= 3 then
							for p in pairs(passengers) do
								notify(p, "⏳ إبحار يخت جبو بعد " .. count .. "...")
							end
						end
						task.wait(1)
					end
					-- من نزل قبل الإبحار يخسر مقعده (بلا استرجاع)
					for p, seat in pairs(passengers) do
						if not seat.Occupant then
							passengers[p] = nil
							seat:SetAttribute("ReservedFor", nil)
						end
					end
					if next(passengers) then
						sail()
					else
						state = "docked"
					end
				end)
			end
		end)
		Players.PlayerRemoving:Connect(function(player)
			local seat = passengers[player]
			if seat then
				seat:SetAttribute("ReservedFor", nil)
				passengers[player] = nil
			end
		end)
	end
end


----------------------------------------------------------------------
-- سباق الأثرياء 🏁 لفة حول ساحة المركز بسيارتك
-- ادعس بسيارتك المشتراة عبر بوابة البداية (زاوية 330 قرب المواقف)
-- فيبدأ التوقيت: 7 بوابات ملوّنة بالترتيب حول الممشى (+$75 لكل
-- بوابة) ثم الرجوع لخط النهاية (مكافأة + بونص سرعة). سهم ذهبي
-- عائم يدلّك على بوابتك التالية، وأفضل زمنك يُحفظ في DataStore.
-- كشف المرور بقرب هيكل السيارة من البوابة (لا Touched) حتى لا
-- تُحتسب بوابة مررت بجانبها بعيداً أو وأنت ماشٍ على رجليك.
----------------------------------------------------------------------
do
	local CHECKPOINT_PAY = 75
	local FINISH_PAY = 800
	local TIMEOUT = 90
	local COOLDOWN = 45
	local central = map:FindFirstChild("CentralIsland")
	local details = central and central:FindFirstChild("CentralDetails")
	local gates = {} -- [order 0..7] = عارضة البوابة
	if details then
		for _, inst in ipairs(details:GetChildren()) do
			if inst.Name == "RaceGate" then
				gates[inst:GetAttribute("Order")] = inst
			end
		end
	end
	if gates[0] and gates[7] then
		local racing = {} -- [player] = { nextGate, startedAt, marker }
		local cooldownUntil = {} -- [player] = os.clock()

		local function flatDist(a, b)
			local dx, dz = a.X - b.X, a.Z - b.Z
			return math.sqrt(dx * dx + dz * dz)
		end
		local function clearRace(player)
			local race = racing[player]
			if race and race.marker then
				race.marker:Destroy()
			end
			racing[player] = nil
		end
		local function moveMarker(race, gate)
			if not race.marker then
				local marker = Instance.new("Part")
				marker.Name = "RaceMarker"
				marker.Shape = Enum.PartType.Ball
				marker.Size = Vector3.new(3.2, 3.2, 3.2)
				marker.Color = Color3.fromRGB(255, 201, 40)
				marker.Material = Enum.Material.Neon
				marker.Anchored = true
				marker.CanCollide = false
				marker.CanQuery = false
				local light = Instance.new("PointLight")
				light.Color = Color3.fromRGB(255, 201, 40)
				light.Brightness = 1.6
				light.Range = 26
				light.Parent = marker
				marker.Parent = Workspace
				race.marker = marker
			end
			race.marker.Position = gate.Position + Vector3.new(0, 9, 0)
		end

		local accumulator = 0
		RunService.Heartbeat:Connect(function(dt)
			accumulator += dt
			if accumulator < 0.15 then
				return
			end
			accumulator = 0
			for player, car in pairs(activeCars) do
				local driving = car.seat.Occupant ~= nil and car.model.Parent ~= nil
				local race = racing[player]
				if race and (not car.model.Parent) then
					clearRace(player)
				elseif race and os.clock() - race.startedAt > TIMEOUT then
					clearRace(player)
					cooldownUntil[player] = os.clock() + 10
					notify(player, "🏁 انتهى وقت اللفة — ارجع لبوابة البداية وحاول أسرع!")
				elseif driving then
					local pos = car.chassis.Position
					if not race then
						if math.abs(car.speed) > 8
							and os.clock() >= (cooldownUntil[player] or 0)
							and flatDist(pos, gates[0].Position) < 15 then
							race = { nextGate = 1, startedAt = os.clock() }
							racing[player] = race
							moveMarker(race, gates[1])
							notify(player, "🏁 بدأ سباق الأثرياء! اتبع الكرة الذهبية عبر البوابات 1-7 ثم ارجع لخط النهاية")
							fireConfetti(gates[0].Position + Vector3.new(0, 6, 0))
						end
					else
						local target = race.nextGate <= 7 and gates[race.nextGate] or gates[0]
						if race.marker then
							race.marker.Position = target.Position
								+ Vector3.new(0, 9 + math.sin(os.clock() * 4) * 1.2, 0)
						end
						if flatDist(pos, target.Position) < 16 then
							if race.nextGate <= 7 then
								addCash(player, CHECKPOINT_PAY)
								notify(player, string.format(
									"🏎️ بوابة %d/7 +$%d — زمنك %.1f ثانية",
									race.nextGate, CHECKPOINT_PAY,
									os.clock() - race.startedAt))
								fireConfetti(target.Position + Vector3.new(0, 6, 0))
								race.nextGate += 1
								moveMarker(race, race.nextGate <= 7
									and gates[race.nextGate] or gates[0])
							else
								local elapsed = os.clock() - race.startedAt
								local bonus = math.max(0, math.floor((25 - elapsed) * 60))
								local reward = FINISH_PAY + bonus
								addCash(player, reward)
								clearRace(player)
								cooldownUntil[player] = os.clock() + COOLDOWN
								local best = raceBest[player]
								if not best or elapsed < best then
									raceBest[player] = math.floor(elapsed * 10) / 10
									notifyAll(string.format(
										"🏆 %s حطّم رقمه في سباق الأثرياء: %.1f ثانية!",
										player.DisplayName, elapsed))
									local state = playerState[player]
									if state then
										savePlayer(player, state)
									end
								end
								notify(player, string.format(
									"🏁👑 خلصت اللفة في %.1f ثانية! مكافأة $%d (منها بونص سرعة $%d)",
									elapsed, reward, bonus))
								fireConfetti(gates[0].Position + Vector3.new(0, 8, 0))
								fireFireworks(gates[0].Position + Vector3.new(0, 52, 0), 8)
							end
						end
					end
				end
			end
			-- لاعب خرج أو سيارته اختفت أثناء السباق: نظّف علامته
			for player in pairs(racing) do
				if not activeCars[player] or not player.Parent then
					clearRace(player)
					cooldownUntil[player] = nil
				end
			end
		end)
	end
end

----------------------------------------------------------------------
-- متجر الروبوكس
----------------------------------------------------------------------
shopRemote.OnServerEvent:Connect(function(player, action, key)
	if action == "BuyPass" and GAME_PASSES[key] then
		local pass = GAME_PASSES[key]
		if pass.id == 0 then
			notify(player, "🛠️ " .. pass.name .. " — المنتج لسه ما أُنشئ في Creator Dashboard")
			return
		end
		MarketplaceService:PromptGamePassPurchase(player, pass.id)
	elseif action == "BuyProduct" and DEV_PRODUCTS[key] then
		local product = DEV_PRODUCTS[key]
		if product.id == 0 then
			notify(player, "🛠️ " .. product.name .. " — المنتج لسه ما أُنشئ في Creator Dashboard")
			return
		end
		MarketplaceService:PromptProductPurchase(player, product.id)
	end
end)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
	if purchased then
		-- أبطل الكاش لهذا الـPass حتى يُقرأ الشراء الجديد فوراً
		if passCache[player] then
			for key, pass in pairs(GAME_PASSES) do
				if pass.id == passId then
					passCache[player][key] = true
				end
			end
		end
		applyPerks(player)
		notify(player, "👑 تم تفعيل امتيازك! استمتع يا ثري")
	end
end)

local productById = {}
for key, product in pairs(DEV_PRODUCTS) do
	if product.id ~= 0 then
		productById[product.id] = { key = key, product = product }
	end
end

-- معالجة إيصالات Developer Products (لازم ترجع PurchaseGranted بعد المنح)
local processedReceipts = {} -- PurchaseId الممنوحة في هالسيرفر (منع المنح المكرر)
MarketplaceService.ProcessReceipt = function(receipt)
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local entry = productById[receipt.ProductId]
	if not entry then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if receipt.PurchaseId and processedReceipts[receipt.PurchaseId] then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	local product = entry.product
	if product.cash then
		addCash(player, product.cash)
		notify(player, "💰 وصلتك $" .. product.cash .. "!")
		-- احفظ فوراً: فلوس مدفوعة بالروبوكس ما تنتظر الحفظ الدوري
		local state = playerState[player]
		if state then
			savePlayer(player, state)
		end
	end
	if product.stars then
		-- نجمة فورية: تفتح الترقية التالية مجاناً إن وجدت، وإلا تعويض فلوس
		-- حتى لا يدفع اللاعب روبوكس مقابل لا شيء (فندق مكتمل/بلا جزيرة).
		local grantedUpgrade = false
		for _, state in pairs(islands) do
			if state.owner == player then
				local tycoon = tycoonOf(state)
				local pads = tycoon and tycoon:FindFirstChild("BuyPads")
				if pads then
					for _, pad in ipairs(pads:GetChildren()) do
						if pad:GetAttribute("Order") == nextOrder(state) then
							local id = pad:GetAttribute("UpgradeId")
							state.ownedUpgrades[id] = true
							setUpgradeVisible(state, id, true)
							syncStars(player, state)
							refreshSigns(state)
							grantedUpgrade = true
							notify(player, "⭐ نجمة فورية! فتحت: " .. (pad:GetAttribute("DisplayName") or id))
							savePlayer(player, state)
							break
						end
					end
				end
				break
			end
		end
		if not grantedUpgrade then
			addCash(player, 15000)
			notify(player, "⭐ فندقك مكتمل! حوّلنا النجمة الفورية إلى $15,000")
			local state = playerState[player]
			if state then
				savePlayer(player, state)
			end
		end
	end
	if receipt.PurchaseId then
		processedReceipts[receipt.PurchaseId] = true
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

----------------------------------------------------------------------
-- دخول / خروج اللاعبين
----------------------------------------------------------------------
-- playerState معرّفة أعلى عند حالة الجزر

local function assignIsland(player)
	for i = 1, 6 do
		local state = islands[i]
		if state and not state.owner then
			state.owner = player
			playerState[player] = state
			return state
		end
	end
	return nil
end

local function teleportToIsland(player, state)
	local tycoon = tycoonOf(state)
	local markers = tycoon and tycoon:FindFirstChild("Markers")
	local spawn = markers and markers:FindFirstChild("OwnerSpawn")
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if spawn and root then
		root.CFrame = CFrame.new(spawn.Position + Vector3.new(0, 3, 0))
	end
end

Players.PlayerAdded:Connect(function(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local cash = Instance.new("IntValue")
	cash.Name = "Cash"
	cash.Value = START_CASH
	cash.Parent = stats
	local stars = Instance.new("IntValue")
	stars.Name = "Stars"
	stars.Value = 1
	stars.Parent = stats
	stats.Parent = player

	local state = assignIsland(player)
	if not state then
		notify(player, "🏝️ كل الجزر مشغولة! انتظر لاعب يطلع")
		return
	end

	local data, loadOk = loadPlayer(player, state)
	if not loadOk then
		loadFailed[player] = true
		notify(player, "⚠️ تعذّر تحميل تقدمك المحفوظ هالمرة — العب عادي وبيبقى حفظك القديم محفوظاً")
	end
	if data then
		if type(data.cash) == "number" then
			cash.Value = math.max(0, math.floor(data.cash))
		end
		if type(data.owned) == "table" then
			-- بس معرفات ترقيات حقيقية، حتى لا تعلّق ترتيب الشراء بيانات تالفة
			local validIds = {}
			local tycoon = tycoonOf(state)
			local pads = tycoon and tycoon:FindFirstChild("BuyPads")
			if pads then
				for _, pad in ipairs(pads:GetChildren()) do
					local id = pad:GetAttribute("UpgradeId")
					if id then
						validIds[id] = true
					end
				end
			end
			for _, id in ipairs(data.owned) do
				if validIds[id] then
					state.ownedUpgrades[id] = true
					setUpgradeVisible(state, id, true)
				end
			end
		end
		if type(data.hotelName) == "string" then
			setHotelName(state, data.hotelName)
		end
		if type(data.raceBest) == "number" then
			raceBest[player] = data.raceBest
		end
		if type(data.cars) == "table" then
			ownedCars[player] = {}
			for _, id in ipairs(data.cars) do
				ownedCars[player][id] = true
			end
		end
	end
	syncStars(player, state)
	refreshSigns(state)

	player.CharacterAdded:Connect(function()
		task.wait(0.2)
		teleportToIsland(player, state)
		applyPerks(player)
	end)
	if player.Character then
		teleportToIsland(player, state)
	end
	notify(player, "🏖️ أهلاً بك في ساحل الأثرياء! جزيرتك رقم " .. state.index
		.. " — سمِّ فندقك واجمع الفلوس من الكاشير")
	task.spawn(guestLoop, state)
end)

Players.PlayerRemoving:Connect(function(player)
	passCache[player] = nil
	local state = playerState[player]
	if state then
		savePlayer(player, state)
		loadFailed[player] = nil
		if activeCars[player] then
			activeCars[player].model:Destroy()
			activeCars[player] = nil
		end
		ownedCars[player] = nil
		raceBest[player] = nil
		-- تصفير الجزيرة للاعب التالي: إخفاء الترقيات ومسح التقدم والاسم
		for id in pairs(state.ownedUpgrades) do
			setUpgradeVisible(state, id, false)
		end
		state.ownedUpgrades = {}
		state.owner = nil
		state.cashToCollect = 0
		setHotelName(state, "اسم فندقك")
		refreshSigns(state)
		playerState[player] = nil
	end
end)

setHotelNameRemote.OnServerEvent:Connect(function(player, name)
	local state = playerState[player]
	if not state or type(name) ~= "string" then
		return
	end
	-- اسم الفندق يظهر لكل اللاعبين، فلازم يمر بفلترة نصوص Roblox
	local filtered = nil
	local ok = pcall(function()
		local result = TextService:FilterStringAsync(name, player.UserId)
		filtered = result:GetNonChatStringForBroadcastAsync()
	end)
	if not ok or not filtered or filtered == "" then
		notify(player, "⚠️ ما قدرنا نعتمد الاسم، جرّب اسماً ثانياً")
		return
	end
	if setHotelName(state, filtered) then
		notify(player, "🏨 صار اسم فندقك: " .. filtered)
		savePlayer(player, state)
	end
end)

----------------------------------------------------------------------
-- الأحداث المجنونة 🎆🌧️🪩
-- كل بضع دقائق حدث عشوائي: مطر ذهبي في الساحة المركزية (عملات
-- تُجمع باللمس)، عرض ألعاب نارية فوق الأرخبيل، أو حفلة مسبح
-- بديسكو ودخل مضاعف ×2 لمدة دقيقة في فنادق اللاعبين.
----------------------------------------------------------------------
local GOLD = Color3.fromRGB(255, 201, 40)
local coinFolder = Instance.new("Folder")
coinFolder.Name = "GoldenRain"
coinFolder.Parent = Workspace

local function spawnCoin()
	local roll = math.random()
	local value = roll < 0.6 and 10 or (roll < 0.9 and 25 or (roll < 0.98 and 50 or 150))
	local angle = math.random() * math.pi * 2
	local radius = 14 + math.random() * 46
	local x, z = math.cos(angle) * radius, math.sin(angle) * radius
	local coin = Instance.new("Part")
	coin.Name = "GoldCoin"
	coin.Shape = Enum.PartType.Cylinder
	local size = value >= 150 and 3.4 or (value >= 50 and 2.6 or 2)
	coin.Size = Vector3.new(0.35, size, size)
	coin.Color = value >= 150 and Color3.fromRGB(255, 140, 0) or GOLD
	coin.Material = Enum.Material.Neon
	coin.Anchored = true
	coin.CanCollide = false
	coin.CanQuery = false
	coin.CFrame = CFrame.new(x, 78, z) * CFrame.Angles(0, 0, math.rad(90))
	coin:SetAttribute("Value", value)
	coin.Parent = coinFolder
	if value >= 50 then
		local light = Instance.new("PointLight")
		light.Color = GOLD
		light.Brightness = 1.2
		light.Range = 12
		light.Parent = coin
	end
	local sparkles = Instance.new("ParticleEmitter")
	sparkles.Rate = 6
	sparkles.Lifetime = NumberRange.new(0.4, 0.8)
	sparkles.Speed = NumberRange.new(1, 3)
	sparkles.SpreadAngle = Vector2.new(180, 180)
	sparkles.Size = NumberSequence.new(0.35)
	sparkles.Color = ColorSequence.new(GOLD)
	sparkles.LightEmission = 1
	sparkles.Parent = coin
	-- سقوط دوّار حتى الأرض ثم نبض خفيف
	local fall = TweenService:Create(coin,
		TweenInfo.new(2.6 + math.random() * 1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ CFrame = CFrame.new(x, 7.8, z) * CFrame.Angles(0, math.rad(720), math.rad(90)) })
	fall:Play()
	fall.Completed:Connect(function()
		if coin.Parent then
			local bob = TweenService:Create(coin,
				TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ CFrame = coin.CFrame + Vector3.new(0, 0.7, 0) })
			bob:Play()
		end
	end)
	local collected = false
	coin.Touched:Connect(function(hit)
		if collected then
			return
		end
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if not player then
			return
		end
		collected = true
		addCash(player, value)
		fireConfetti(coin.Position)
		if value >= 50 then
			notify(player, "🪙 عملة ذهبية نادرة! +$" .. value)
		end
		coin:Destroy()
	end)
	-- تختفي بعد 45 ثانية إن لم تُجمع
	task.delay(45, function()
		if coin.Parent and not collected then
			coin:Destroy()
		end
	end)
end

local function goldenRain()
	notifyAll("🌧️🪙 مطر ذهبي في الساحة المركزية! اجمع العملات قبل ما تختفي!")
	for _ = 1, 45 do
		task.spawn(spawnCoin)
		task.wait(0.14)
	end
end

local function fireworksShow()
	notifyAll("🎆 عرض ألعاب نارية فوق ساحل الأثرياء! ارفع راسك للسماء!")
	fireFireworks(Vector3.new(0, 95, 0), 16)
	for _, state in pairs(islands) do
		if state.owner then
			local frame = islandFrame(state)
			if frame then
				fireFireworks(frame.toWorld(0, 0, 85), 6)
			end
		end
	end
end

local DISCO_COLORS = {
	Color3.fromRGB(255, 60, 160), Color3.fromRGB(60, 200, 255),
	Color3.fromRGB(255, 201, 40), Color3.fromRGB(140, 80, 255),
	Color3.fromRGB(60, 255, 150),
}
local function poolParty()
	local anyOwner = false
	for _, state in pairs(islands) do
		if state.owner then
			anyOwner = true
		end
	end
	if not anyOwner then
		fireworksShow()
		return
	end
	notifyAll("🪩 حفلة مسبح! دخل الضيوف ×2 لمدة دقيقة كاملة!")
	for _, state in pairs(islands) do
		if state.owner then
			state.partyUntil = os.clock() + 60
			local frame = islandFrame(state)
			if frame then
				task.spawn(function()
					local center = frame.toWorld(-27, -27, 26)
					local ball = Instance.new("Part")
					ball.Name = "DiscoBall"
					ball.Shape = Enum.PartType.Ball
					ball.Size = Vector3.new(5, 5, 5)
					ball.Color = Color3.fromRGB(220, 230, 255)
					ball.Material = Enum.Material.Neon
					ball.Anchored = true
					ball.CanCollide = false
					ball.CanQuery = false
					ball.Position = center
					ball.Parent = Workspace
					local lights = {}
					for k = 1, 4 do
						local holder = Instance.new("Part")
						holder.Name = "DiscoLight"
						holder.Size = Vector3.new(0.5, 0.5, 0.5)
						holder.Transparency = 1
						holder.Anchored = true
						holder.CanCollide = false
						holder.CanQuery = false
						local a = (k - 1) * math.pi / 2
						holder.Position = center + Vector3.new(math.cos(a) * 16, -4, math.sin(a) * 16)
						holder.Parent = Workspace
						local light = Instance.new("PointLight")
						light.Brightness = 2.4
						light.Range = 55
						light.Parent = holder
						table.insert(lights, { holder = holder, light = light })
					end
					local started = os.clock()
					local step = 0
					while os.clock() - started < 60 and ball.Parent do
						step += 1
						ball.CFrame = CFrame.new(center + Vector3.new(0, math.sin(step * 0.5) * 1.2, 0))
							* CFrame.Angles(0, step * 0.45, 0)
						ball.Color = DISCO_COLORS[(step % #DISCO_COLORS) + 1]
						for k, item in ipairs(lights) do
							item.light.Color = DISCO_COLORS[((step + k) % #DISCO_COLORS) + 1]
						end
						task.wait(0.35)
					end
					ball:Destroy()
					for _, item in ipairs(lights) do
						item.holder:Destroy()
					end
				end)
			end
		end
	end
end

-- مجدول الأحداث: أول حدث بعد 90 ثانية ثم كل 4-6 دقائق بالتناوب العشوائي
task.spawn(function()
	local events = { goldenRain, fireworksShow, poolParty }
	local last = 0
	task.wait(90)
	while true do
		local pick = math.random(1, #events)
		if pick == last then
			pick = (pick % #events) + 1
		end
		last = pick
		local ok, err = pcall(events[pick])
		if not ok then
			warn("Crazy event failed: " .. tostring(err))
		end
		task.wait(math.random(240, 360))
	end
end)

-- حفظ دوري + عند إغلاق السيرفر
task.spawn(function()
	while true do
		task.wait(120)
		for player, state in pairs(playerState) do
			savePlayer(player, state)
		end
	end
end)
game:BindToClose(function()
	for player, state in pairs(playerState) do
		savePlayer(player, state)
	end
end)

print("Billionaire Beach Tycoon gameplay ready 🏖️")
