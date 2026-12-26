-- Build BillionaireBeach place file from the islands builder script.
-- Run: lune run build-place.luau [output.rbxl]
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local outPath = process.args[1] or "BillionaireBeach.rbxl"

local game = roblox.Instance.new("DataModel")
game.Name = "BillionaireBeach"

-- Services Studio expects in a place file
for _, name in { "Workspace", "Lighting", "ReplicatedStorage", "ServerScriptService", "StarterGui", "StarterPack", "Players" } do
	game:GetService(name)
end

local env = {
	game = game,
	Instance = roblox.Instance,
	Vector3 = roblox.Vector3,
	Vector2 = roblox.Vector2,
	CFrame = roblox.CFrame,
	Color3 = roblox.Color3,
	BrickColor = roblox.BrickColor,
	Enum = roblox.Enum,
	Font = roblox.Font,
	-- Lune does not export Roblox's Random datatype; small seeded shim
	Random = {
		new = function(seed)
			local state = (seed or 0) % 2147483647
			if state <= 0 then
				state += 2147483646
			end
			local function nextFloat()
				state = (state * 48271) % 2147483647
				return state / 2147483647
			end
			return {
				NextNumber = function(_, min, max)
					if min == nil then
						return nextFloat()
					end
					return min + nextFloat() * (max - min)
				end,
				NextInteger = function(_, min, max)
					return math.floor(min + nextFloat() * (max - min + 1))
				end,
			}
		end,
	},
	UDim = roblox.UDim,
	UDim2 = roblox.UDim2,
	NumberRange = roblox.NumberRange,
	NumberSequence = roblox.NumberSequence,
	ColorSequence = roblox.ColorSequence,
}
setmetatable(env, { __index = _G })

for _, file in { "islands.server.lua", "central.server.lua", "hotel.server.lua", "upgrades.server.lua" } do
	local source = fs.readFile(file)
	local chunk = luau.load(source, { environment = env, debugName = file })
	chunk()
end


-- Embed runtime scripts so the place is playable as-is in Studio/Roblox.
local function embedScript(className, name, file, parent)
	local script = roblox.Instance.new(className)
	script.Name = name
	script.Source = fs.readFile(file)
	script.Parent = parent
	print("Embedded " .. file .. " as " .. className .. " " .. name)
end
embedScript("Script", "TycoonGameplay", "gameplay.server.lua", game:GetService("ServerScriptService"))
embedScript("LocalScript", "ShopClient", "shop.client.lua", game:GetService("StarterGui"))
embedScript("LocalScript", "AnimationsClient", "animations.client.lua", game:GetService("StarterGui"))

-- Preview mode: reveal hidden upgrades so sample renders show the full resort.
-- Usage: lune run build-place.luau Preview.rbxlx preview
if process.args[2] == "preview" then
	for _, tycoon in ipairs(game:GetService("Workspace"):GetDescendants()) do
	 local upgrades = tycoon.Name == "Tycoon" and tycoon:FindFirstChild("Upgrades") or nil
	 if upgrades then
		for _, inst in ipairs(upgrades:GetDescendants()) do
			if inst:IsA("BasePart") then
				inst.Transparency = inst:GetAttribute("OrigTransparency") or 0
			end
		end
	 end
	end
	print("Preview: upgrades revealed on all islands")
end

-- Frame the whole archipelago for the first Studio viewport
local workspace = game:GetService("Workspace")
local camera = roblox.Instance.new("Camera")
camera.Name = "Camera"
camera.CFrame = roblox.CFrame.new(roblox.Vector3.new(168, 78, -118), roblox.Vector3.new(310, 20, 0))
camera.FieldOfView = 50
camera.Parent = workspace
pcall(function()
	workspace.CurrentCamera = camera
end)

local descendants = workspace:GetDescendants()
print(string.format("Workspace descendants: %d", #descendants))

local xml = string.sub(outPath, -6) == ".rbxlx"
fs.writeFile(outPath, roblox.serializePlace(game, xml))
print("Wrote " .. outPath)
