--[[
	ساحل الأثرياء | Billionaire Beach Tycoon — واجهة اللاعب (Client)
	يُضمَّن في StarterGui باسم ShopClient.
	شريط فلوس/نجوم + متجر روبوكس + تسمية الفندق + إشعارات.
	الأسعار المعروضة هنا يجب أن تطابق أسعار Creator Dashboard
	وGAME_PASSES / DEV_PRODUCTS في gameplay.server.lua.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local setHotelNameRemote = ReplicatedStorage:WaitForChild("SetHotelName")
local shopRemote = ReplicatedStorage:WaitForChild("RobuxShop")
local notifyRemote = ReplicatedStorage:WaitForChild("TycoonNotify")

local NAVY = Color3.fromRGB(16, 42, 72)
local GOLD = Color3.fromRGB(212, 175, 85)
local GOLD_LIGHT = Color3.fromRGB(242, 214, 140)
local TEAL = Color3.fromRGB(16, 122, 128)
local WHITE = Color3.fromRGB(255, 255, 255)
local GREEN = Color3.fromRGB(46, 190, 96)

local gui = Instance.new("ScreenGui")
gui.Name = "BillionaireBeachGui"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local function frame(parent, size, position, color, transparency)
	local f = Instance.new("Frame")
	f.Size = size
	f.Position = position
	f.BackgroundColor3 = color
	f.BackgroundTransparency = transparency or 0
	f.BorderSizePixel = 0
	f.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = f
	local stroke = Instance.new("UIStroke")
	stroke.Color = GOLD
	stroke.Thickness = 2
	stroke.Parent = f
	return f
end

local function label(parent, text, size, position, textSize, color)
	local l = Instance.new("TextLabel")
	l.Size = size
	l.Position = position
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = color or WHITE
	l.Font = Enum.Font.GothamBold
	l.TextSize = textSize or 20
	l.Parent = parent
	return l
end

local function button(parent, text, size, position, color)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = position
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Text = text
	b.TextColor3 = WHITE
	b.Font = Enum.Font.GothamBold
	b.TextSize = 19
	b.AutoButtonColor = true
	b.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = b
	return b
end

----------------------------------------------------------------------
-- شريط علوي: فلوس + نجوم + أزرار
----------------------------------------------------------------------
local topBar = frame(gui, UDim2.fromOffset(430, 54), UDim2.new(0.5, -215, 0, 12), NAVY, 0.08)
local cashLabel = label(topBar, "💵 $0", UDim2.fromOffset(180, 54), UDim2.fromOffset(10, 0), 24, GOLD_LIGHT)
cashLabel.TextXAlignment = Enum.TextXAlignment.Left
local starsLabel = label(topBar, "⭐", UDim2.fromOffset(150, 54), UDim2.fromOffset(195, 0), 24, GOLD_LIGHT)
starsLabel.TextXAlignment = Enum.TextXAlignment.Left

local shopButton = button(gui, "🛒 متجر روبوكس", UDim2.fromOffset(190, 54),
	UDim2.new(1, -206, 0, 12), TEAL)
local nameButton = button(gui, "🏨 اسم فندقي", UDim2.fromOffset(170, 54),
	UDim2.new(1, -206, 0, 76), NAVY)

local function bindStats()
	local stats = player:WaitForChild("leaderstats")
	local cash = stats:WaitForChild("Cash")
	local stars = stats:WaitForChild("Stars")
	local function refresh()
		cashLabel.Text = "💵 $" .. cash.Value
		starsLabel.Text = string.rep("⭐", math.max(1, stars.Value))
	end
	cash.Changed:Connect(refresh)
	stars.Changed:Connect(refresh)
	refresh()
end
task.spawn(bindStats)

----------------------------------------------------------------------
-- إشعارات
----------------------------------------------------------------------
local toast = frame(gui, UDim2.fromOffset(560, 56), UDim2.new(0.5, -280, 1, -140), NAVY, 0.05)
toast.Visible = false
local toastLabel = label(toast, "", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), 21, GOLD_LIGHT)
toastLabel.TextWrapped = true
local toastToken = 0
notifyRemote.OnClientEvent:Connect(function(text)
	toastToken += 1
	local token = toastToken
	toastLabel.Text = tostring(text)
	toast.Visible = true
	task.delay(4, function()
		if toastToken == token then
			toast.Visible = false
		end
	end)
end)

----------------------------------------------------------------------
-- متجر الروبوكس
----------------------------------------------------------------------
local ITEMS = {
	{ kind = "BuyPass", key = "VIP",         text = "👑 VIP الأثرياء — فلوس ×2 + سرعة", price = 299 },
	{ kind = "BuyPass", key = "DoubleCash",  text = "💸 فلوس مضاعفة — كل ضيف يدفع الضعف", price = 149 },
	{ kind = "BuyPass", key = "AutoCollect", text = "🤖 جمع تلقائي من الكاشير", price = 199 },
	{ kind = "BuyPass", key = "FastWalk",    text = "⚡ سرعة خارقة", price = 79 },
	{ kind = "BuyProduct", key = "CashSmall",  text = "💵 حزمة فلوس $5,000", price = 49 },
	{ kind = "BuyProduct", key = "CashMedium", text = "💰 حزمة فلوس $20,000", price = 129 },
	{ kind = "BuyProduct", key = "CashHuge",   text = "🏦 خزنة الأثرياء $75,000", price = 349 },
	{ kind = "BuyProduct", key = "StarBoost",  text = "⭐ نجمة فورية — افتح الترقية التالية", price = 99 },
}

local shopPanel = frame(gui, UDim2.fromOffset(520, 560), UDim2.new(0.5, -260, 0.5, -280), NAVY, 0.03)
shopPanel.Visible = false
label(shopPanel, "🛒 متجر الأثرياء", UDim2.fromOffset(520, 56), UDim2.fromOffset(0, 8), 30, GOLD_LIGHT)
local closeShop = button(shopPanel, "✖", UDim2.fromOffset(48, 48), UDim2.fromOffset(458, 10), Color3.fromRGB(160, 30, 48))
closeShop.MouseButton1Click:Connect(function()
	shopPanel.Visible = false
end)
for i, item in ipairs(ITEMS) do
	local y = 74 + (i - 1) * 60
	label(shopPanel, item.text, UDim2.fromOffset(350, 52), UDim2.fromOffset(16, y), 18, WHITE)
		.TextXAlignment = Enum.TextXAlignment.Left
	local buy = button(shopPanel, "R$ " .. item.price, UDim2.fromOffset(128, 50),
		UDim2.fromOffset(376, y), GREEN)
	buy.MouseButton1Click:Connect(function()
		shopRemote:FireServer(item.kind, item.key)
	end)
end
shopButton.MouseButton1Click:Connect(function()
	shopPanel.Visible = not shopPanel.Visible
end)

----------------------------------------------------------------------
-- تسمية الفندق
----------------------------------------------------------------------
local namePanel = frame(gui, UDim2.fromOffset(480, 240), UDim2.new(0.5, -240, 0.5, -120), NAVY, 0.03)
namePanel.Visible = false
label(namePanel, "🏨 سمِّ فندقك يا ثري", UDim2.fromOffset(480, 52), UDim2.fromOffset(0, 12), 28, GOLD_LIGHT)
local nameBox = Instance.new("TextBox")
nameBox.Size = UDim2.fromOffset(420, 56)
nameBox.Position = UDim2.fromOffset(30, 80)
nameBox.BackgroundColor3 = WHITE
nameBox.BorderSizePixel = 0
nameBox.Text = ""
nameBox.PlaceholderText = "مثال: فندق جبو الملكي"
nameBox.TextColor3 = NAVY
nameBox.Font = Enum.Font.GothamBold
nameBox.TextSize = 22
nameBox.ClearTextOnFocus = false
nameBox.Parent = namePanel
local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = UDim.new(0, 12)
boxCorner.Parent = nameBox
local saveName = button(namePanel, "✨ حفظ الاسم", UDim2.fromOffset(200, 54),
	UDim2.fromOffset(140, 156), TEAL)
saveName.MouseButton1Click:Connect(function()
	if nameBox.Text ~= "" then
		setHotelNameRemote:FireServer(nameBox.Text)
		namePanel.Visible = false
	end
end)
local closeName = button(namePanel, "✖", UDim2.fromOffset(48, 48), UDim2.fromOffset(418, 10), Color3.fromRGB(160, 30, 48))
closeName.MouseButton1Click:Connect(function()
	namePanel.Visible = false
end)
nameButton.MouseButton1Click:Connect(function()
	namePanel.Visible = not namePanel.Visible
end)
