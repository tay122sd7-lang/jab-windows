--[[
	ساحل الأثرياء | Billionaire Beach Tycoon — الأنيميشنات (Client)
	يُضمَّن داخل ملف اللعبة في StarterGui باسم AnimationsClient.

	كل الحركة بصرية وتعمل عند كل لاعب محلياً (بلا تكرار شبكي وبلا
	تأثير على منطق اللعب): باب دوّار، مصاعد بأبواب منزلقة، مروحة
	الهليكوبتر ومنارتها، أعلام تتمايل، بالونات، لمبات سلاسل تومض،
	نافورات بجسيمات رذاذ، شلال المسبح، فقاعات الجاكوزي وبخاره،
	يخت وجت سكي يتمايلان على الموج، رغوة شاطئ نابضة وعوامات،
	ودورة نهار/غروب/ليل كاملة (8 دقائق) مع إضاءة ليلية دافئة.
]]

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local DAY_LENGTH = 480 -- ثانية لدورة نهار كاملة
local START_CLOCK = 17.65 -- نبدأ من الغروب الذهبي كما بُنيت الخريطة

task.wait(1) -- انتظار اكتمال تحميل الخريطة عند اللاعب

----------------------------------------------------------------------
-- جمع الأجزاء القابلة للأنيميشن بالاسم
----------------------------------------------------------------------
local byName = {}
local pointLights = {}
local yachtParts = {}
local yachtPivot = nil
local yachtFolder = nil
local yachtWasTouring = false

for _, inst in ipairs(Workspace:GetDescendants()) do
	if inst.Name == "Yacht" and inst:IsA("Folder") then
		yachtFolder = inst
	end
	if inst:IsA("BasePart") then
		local list = byName[inst.Name]
		if not list then
			list = {}
			byName[inst.Name] = list
		end
		table.insert(list, inst)
		if inst.Parent and inst.Parent.Name == "Yacht" and inst.Name ~= "Flag" then
			table.insert(yachtParts, { part = inst, cf = inst.CFrame })
			if inst.Name == "YachtHull" then
				yachtPivot = inst.Position
			end
		end
	elseif inst:IsA("PointLight") then
		table.insert(pointLights, { light = inst, brightness = inst.Brightness })
	end
end

local function parts(name)
	return byName[name] or {}
end

local function snapshot(list)
	local out = {}
	for i, p in ipairs(list) do
		out[i] = { part = p, cf = p.CFrame, phase = (p.Position.X * 0.37 + p.Position.Z * 0.53) % (math.pi * 2) }
	end
	return out
end

----------------------------------------------------------------------
-- أبواب دوّارة: تجميع الأجنحة الأربعة لكل فندق حول محور الباب
----------------------------------------------------------------------
local revolvingDoors = {}
do
	local byParent = {}
	for _, wing in ipairs(parts("RevolvingWing")) do
		wing.CanCollide = false
		local key = wing.Parent
		byParent[key] = byParent[key] or {}
		table.insert(byParent[key], wing)
	end
	local index = 0
	for _, wings in pairs(byParent) do
		index += 1
		local sum = Vector3.zero
		for _, w in ipairs(wings) do
			sum += w.Position
		end
		local pivot = sum / #wings
		local group = { pivot = pivot, wings = {}, speed = (index % 2 == 0) and -0.55 or 0.55 }
		for _, w in ipairs(wings) do
			table.insert(group.wings, { part = w, cf = w.CFrame })
		end
		table.insert(revolvingDoors, group)
	end
end

----------------------------------------------------------------------
-- مصاعد: الكابينة وسقفها وأبوابها تتحرك معاً، والأبواب تنزلق عند الوقوف
----------------------------------------------------------------------
local elevators = {}
do
	local cabins = parts("ElevatorCabin")
	local movers = {}
	for _, name in ipairs({ "ElevatorCabinRoof", "ElevatorDoor", "ElevatorDoorGlow" }) do
		for _, p in ipairs(parts(name)) do
			table.insert(movers, p)
		end
	end
	for i, cabin in ipairs(cabins) do
		cabin.CanCollide = false
		local group = {
			phase = i * 1.37,
			items = { { part = cabin, cf = cabin.CFrame, slide = 0 } },
		}
		for _, p in ipairs(movers) do
			local d = p.Position - cabin.Position
			if math.abs(d.X) < 9 and math.abs(d.Z) < 9 and math.abs(d.Y) < 12 then
				p.CanCollide = false
				local slide = 0
				if p.Name ~= "ElevatorCabinRoof" then
					-- اتجاه انزلاق الباب: بعيداً عن منتصف الكابينة
					local right = cabin.CFrame.RightVector
					slide = (d:Dot(right) >= 0) and 1 or -1
				end
				table.insert(group.items, { part = p, cf = p.CFrame, slide = slide })
			end
		end
		table.insert(elevators, group)
	end
end

----------------------------------------------------------------------
-- هليكوبتر: مراوح + منارة وامضة + أضواء مهبط متتابعة
----------------------------------------------------------------------
local heliRotors = {}
do
	local hubs = parts("HeliRotorHub")
	for _, name in ipairs({ "HeliRotor1", "HeliRotor2" }) do
		for _, rotor in ipairs(parts(name)) do
			local pivot = rotor.Position
			local best = math.huge
			for _, hub in ipairs(hubs) do
				local d = (hub.Position - rotor.Position).Magnitude
				if d < best then
					best = d
					pivot = hub.Position
				end
			end
			table.insert(heliRotors, { part = rotor, cf = rotor.CFrame, pivot = pivot })
		end
	end
end
local heliTailRotors = snapshot(parts("HeliTailRotor"))
local heliBeacons = snapshot(parts("HeliBeacon"))
local helipadLights = snapshot(parts("HelipadLight"))

----------------------------------------------------------------------
-- عناصر تتمايل/تنبض
----------------------------------------------------------------------
local flags = snapshot(parts("Flag"))
local balloons = snapshot(parts("Balloon"))
local buoys = snapshot(parts("Buoy"))
local foamRings = {}
for _, foam in ipairs(parts("Foam")) do
	table.insert(foamRings, { part = foam, size = foam.Size, cf = foam.CFrame,
		phase = (foam.Position.X + foam.Position.Z) * 0.01 })
end
local stringBulbs = {}
for i, bulb in ipairs(parts("StringBulb")) do
	table.insert(stringBulbs, { part = bulb, color = bulb.Color, phase = i * 0.9 })
end
local poolGlows = snapshot(parts("PoolGlow"))
local fountainSprays = snapshot(parts("FountainSpray"))
local fountainSprays2 = snapshot(parts("FountainSpray2"))
local waterfallStreams = snapshot(parts("WaterfallStream"))
local jacuzziBubbles = snapshot(parts("JacuzziBubble"))
local chandelierCores = snapshot(parts("ChandelierCore"))

-- جت سكي: تجميع الأجزاء في مجموعتين حسب القرب
local jetSkis = {}
do
	local bodies = parts("JetSkiBody")
	local pieces = {}
	for _, name in ipairs({ "JetSkiNose", "JetSkiSeat", "JetSkiBars", "JetSkiPost" }) do
		for _, p in ipairs(parts(name)) do
			table.insert(pieces, p)
		end
	end
	for i, body in ipairs(bodies) do
		local group = { pivot = body.Position, phase = i * 2.1,
			items = { { part = body, cf = body.CFrame } } }
		for _, p in ipairs(pieces) do
			if (p.Position - body.Position).Magnitude < 10 then
				table.insert(group.items, { part = p, cf = p.CFrame })
			end
		end
		table.insert(jetSkis, group)
	end
end

----------------------------------------------------------------------
-- جسيمات: رذاذ نوافير الفنادق + بخار الجاكوزي (محلية عند اللاعب)
----------------------------------------------------------------------
local function addParticles(part, opts)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "AnimParticles"
	emitter.Color = ColorSequence.new(opts.color)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, opts.size),
		NumberSequenceKeypoint.new(1, opts.size * 2.2),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, opts.transparency),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(opts.life * 0.7, opts.life)
	emitter.Rate = opts.rate
	emitter.Speed = NumberRange.new(opts.speed * 0.7, opts.speed)
	emitter.SpreadAngle = Vector2.new(opts.spread, opts.spread)
	emitter.Acceleration = Vector3.new(0, opts.gravity, 0)
	emitter.LightEmission = 0.35
	emitter.Parent = part
	return emitter
end

for _, orb in ipairs(parts("FountainOrb")) do
	addParticles(orb, {
		color = Color3.fromRGB(190, 230, 255), size = 0.55, transparency = 0.35,
		life = 1.1, rate = 26, speed = 13, spread = 38, gravity = -22,
	})
end
for _, water in ipairs(parts("JacuzziWater")) do
	addParticles(water, {
		color = Color3.fromRGB(240, 248, 255), size = 1.6, transparency = 0.72,
		life = 2.4, rate = 7, speed = 2.2, spread = 24, gravity = 1.6,
	})
end

----------------------------------------------------------------------
-- دورة النهار والليل
----------------------------------------------------------------------
local function lerpColor(a, b, t)
	return a:Lerp(b, t)
end

local DAY = {
	brightness = 2.6, ambient = Color3.fromRGB(140, 140, 145),
	outdoor = Color3.fromRGB(170, 175, 185), fog = Color3.fromRGB(200, 225, 245),
}
local SUNSET = {
	brightness = 2.4, ambient = Color3.fromRGB(120, 105, 95),
	outdoor = Color3.fromRGB(150, 130, 115), fog = Color3.fromRGB(250, 205, 160),
}
local NIGHT = {
	brightness = 1.15, ambient = Color3.fromRGB(38, 44, 72),
	outdoor = Color3.fromRGB(45, 55, 92), fog = Color3.fromRGB(18, 26, 52),
}

local function applyLighting(clockTime)
	-- ارتفاع الشمس التقريبي: ذروة عند الظهر، تحت الأفق ليلاً
	local sun = math.sin((clockTime - 6) / 12 * math.pi)
	local from, to, t
	if sun > 0.45 then
		from, to, t = SUNSET, DAY, math.min((sun - 0.45) / 0.4, 1)
	elseif sun > 0 then
		from, to, t = NIGHT, SUNSET, math.min(sun / 0.45 + 0.35, 1)
	else
		from, to, t = SUNSET, NIGHT, math.min(-sun / 0.35 + 0.3, 1)
	end
	Lighting.ClockTime = clockTime
	Lighting.Brightness = from.brightness + (to.brightness - from.brightness) * t
	Lighting.Ambient = lerpColor(from.ambient, to.ambient, t)
	Lighting.OutdoorAmbient = lerpColor(from.outdoor, to.outdoor, t)
	Lighting.FogColor = lerpColor(from.fog, to.fog, t)
	-- ظلام الليل يقوّي إضاءة المصابيح والثريات
	local darkness = math.clamp(0.55 - sun, 0, 1)
	return darkness
end

----------------------------------------------------------------------
-- حلقة الأنيميشن
----------------------------------------------------------------------
local startTime = os.clock()
local slowTimer = 0
local frameCount = 0 -- الزينة البطيئة تُحدَّث كل إطار ثانٍ تخفيفاً على الجوال
local darkness = 0.5

RunService.RenderStepped:Connect(function(dt)
	local t = os.clock() - startTime
	frameCount += 1

	-- أبواب دوّارة
	for _, door in ipairs(revolvingDoors) do
		local angle = t * door.speed
		local spin = CFrame.new(door.pivot) * CFrame.Angles(0, angle, 0) * CFrame.new(-door.pivot)
		for _, wing in ipairs(door.wings) do
			wing.part.CFrame = spin * wing.cf
		end
	end

	-- مصاعد: صعود وهبوط ناعم مع وقوف، وأبواب تنفتح عند الأسفل
	for _, elevator in ipairs(elevators) do
		local cycle = (t * 0.11 + elevator.phase) % 1
		local lift
		if cycle < 0.35 then
			lift = 0 -- وقوف والأبواب مفتوحة
		elseif cycle < 0.55 then
			local k = (cycle - 0.35) / 0.2
			lift = 2.2 * (k * k * (3 - 2 * k))
		elseif cycle < 0.8 then
			lift = 2.2 -- وقوف في الأعلى
		else
			local k = (cycle - 0.8) / 0.2
			lift = 2.2 * (1 - k * k * (3 - 2 * k))
		end
		local open = (cycle < 0.3) and math.min(cycle / 0.06, 1) * math.min((0.3 - cycle) / 0.06, 1) or 0
		for _, item in ipairs(elevator.items) do
			local offset = Vector3.new(0, lift, 0)
			if item.slide ~= 0 then
				offset += item.cf.RightVector * (item.slide * open * 1.35)
			end
			item.part.CFrame = item.cf + offset
		end
	end

	-- مراوح الهليكوبتر (فقط بعد فتح الترقية) + منارة وامضة
	for _, rotor in ipairs(heliRotors) do
		if rotor.part.Transparency < 1 then
			local spin = CFrame.new(rotor.pivot) * CFrame.Angles(0, t * 14, 0) * CFrame.new(-rotor.pivot)
			rotor.part.CFrame = spin * rotor.cf
		end
	end
	for _, tail in ipairs(heliTailRotors) do
		if tail.part.Transparency < 1 then
			tail.part.CFrame = tail.cf * CFrame.Angles(t * 22, 0, 0)
		end
	end
	for _, beacon in ipairs(heliBeacons) do
		if beacon.part.Transparency < 1 then
			local on = (math.sin(t * 4.5) > 0.25)
			beacon.part.Color = on and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(90, 20, 20)
		end
	end
	for i, lamp in ipairs(helipadLights) do
		if lamp.part.Transparency < 1 then
			local chase = (math.floor(t * 6) + i) % 3 == 0
			lamp.part.Color = chase and Color3.fromRGB(255, 240, 180) or Color3.fromRGB(255, 190, 90)
		end
	end

	-- من هنا زينة بطيئة الحركة: تحديثها كل إطار ثانٍ (~30fps) يكفي بصرياً
	if frameCount % 2 == 0 then
	-- أعلام تتمايل مع نسيم البحر
	for _, flag in ipairs(flags) do
		local sway = math.sin(t * 2.2 + flag.phase) * 0.16
		local lift = math.sin(t * 3.1 + flag.phase * 1.7) * 0.07
		flag.part.CFrame = flag.cf * CFrame.Angles(lift, sway, sway * 0.6)
	end

	-- بالونات وعوامات
	for _, balloon in ipairs(balloons) do
		local bob = math.sin(t * 1.4 + balloon.phase) * 0.45
		balloon.part.CFrame = balloon.cf + Vector3.new(math.sin(t * 0.9 + balloon.phase) * 0.3, bob, 0)
	end
	for _, buoy in ipairs(buoys) do
		local bob = math.sin(t * 1.1 + buoy.phase) * 0.55
		buoy.part.CFrame = (buoy.cf + Vector3.new(0, bob, 0))
			* CFrame.Angles(math.sin(t * 0.8 + buoy.phase) * 0.12, 0, math.cos(t * 0.7 + buoy.phase) * 0.12)
	end

	-- رغوة الشاطئ تنبض مع الموج
	for _, foam in ipairs(foamRings) do
		local k = (math.sin(t * 0.55 + foam.phase) + 1) / 2
		local grow = 1 + k * 0.022
		foam.part.Size = Vector3.new(foam.size.X, foam.size.Y * grow, foam.size.Z * grow)
		foam.part.Transparency = 0.42 - k * 0.2
	end

	-- يخت يتمايل على الموج (يُعلَّق أثناء جولة اليخت؛ الخادم يقوده)
	local yachtTouring = yachtFolder and yachtFolder:GetAttribute("TourActive") == true
	if yachtWasTouring and not yachtTouring then
		for _, item in ipairs(yachtParts) do
			item.cf = item.part.CFrame
			if item.part.Name == "YachtHull" then
				yachtPivot = item.part.Position
			end
		end
	end
	yachtWasTouring = yachtTouring
	if yachtPivot and #yachtParts > 0 and not yachtTouring then
		local bob = math.sin(t * 0.6) * 0.32
		local roll = math.sin(t * 0.5) * 0.018
		local pitch = math.sin(t * 0.42 + 1.2) * 0.012
		local move = CFrame.new(yachtPivot + Vector3.new(0, bob, 0))
			* CFrame.Angles(pitch, 0, roll) * CFrame.new(-yachtPivot)
		for _, item in ipairs(yachtParts) do
			item.part.CFrame = move * item.cf
		end
	end
	for _, jet in ipairs(jetSkis) do
		local bob = math.sin(t * 1.3 + jet.phase) * 0.28
		local move = CFrame.new(jet.pivot + Vector3.new(0, bob, 0))
			* CFrame.Angles(math.sin(t * 1.1 + jet.phase) * 0.05, 0, math.cos(t * 0.9 + jet.phase) * 0.06)
			* CFrame.new(-jet.pivot)
		for _, item in ipairs(jet.items) do
			item.part.CFrame = move * item.cf
		end
	end

	-- رذاذ النوافير وشلال المسبح وفقاعات الجاكوزي
	for _, spray in ipairs(fountainSprays) do
		spray.part.CFrame = spray.cf + Vector3.new(0, math.sin(t * 3.4 + spray.phase) * 0.5, 0)
	end
	for _, spray in ipairs(fountainSprays2) do
		spray.part.CFrame = spray.cf + Vector3.new(0, math.cos(t * 4.1 + spray.phase) * 0.4, 0)
	end
	for _, stream in ipairs(waterfallStreams) do
		stream.part.Transparency = 0.12 + (math.sin(t * 5 + stream.phase) + 1) * 0.14
	end
	for _, bubble in ipairs(jacuzziBubbles) do
		if bubble.part.Transparency < 1 then
			bubble.part.CFrame = bubble.cf + Vector3.new(0, math.sin(t * 2.6 + bubble.phase) * 0.35, 0)
		end
	end
	for _, glow in ipairs(poolGlows) do
		local pulse = 0.75 + darkness * 0.45 + math.sin(t * 2 + glow.phase) * 0.12
		glow.part.Color = Color3.fromRGB(120, 220, 255):Lerp(Color3.fromRGB(255, 255, 255), math.clamp(pulse - 0.6, 0, 0.6))
	end
	for _, core in ipairs(chandelierCores) do
		core.part.Color = Color3.fromRGB(242, 214, 140)
			:Lerp(Color3.fromRGB(255, 244, 200), 0.3 + darkness * 0.5 + math.sin(t * 1.8 + core.phase) * 0.12)
	end

	end -- نهاية الزينة كل إطار ثانٍ

	-- تحديثات بطيئة: اللمبات، الإضاءة، دورة النهار (كل ~0.25 ثانية)
	slowTimer += dt
	if slowTimer >= 0.25 then
		slowTimer = 0
		for _, bulb in ipairs(stringBulbs) do
			local twinkle = 0.55 + darkness * 0.45 + math.sin(t * 3 + bulb.phase) * 0.18
			bulb.part.Color = bulb.color:Lerp(Color3.fromRGB(255, 255, 255), math.clamp(twinkle - 0.55, 0, 0.55))
		end
		local clockTime = (START_CLOCK + t / DAY_LENGTH * 24) % 24
		darkness = applyLighting(clockTime)
		local lightScale = 0.45 + darkness * 0.95
		for _, entry in ipairs(pointLights) do
			if entry.light.Parent then
				entry.light.Brightness = entry.brightness * lightScale
			end
		end
	end
end)

print("✅ أنيميشنات ساحل الأثرياء تعمل: أبواب، مصاعد، هليكوبتر، يخت، موج، دورة نهار وليل")

----------------------------------------------------------------------
-- ألعاب نارية وكونفيتي 🎆 (أحداث السيرفر المجنونة، رسم محلي)
----------------------------------------------------------------------
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FIREWORK_COLORS = {
	Color3.fromRGB(255, 70, 90), Color3.fromRGB(255, 201, 40),
	Color3.fromRGB(80, 220, 255), Color3.fromRGB(170, 90, 255),
	Color3.fromRGB(90, 255, 160), Color3.fromRGB(255, 140, 40),
	Color3.fromRGB(255, 255, 255),
}

local function burstEmitter(parent, color, speedMin, speedMax, lifetime, size, gravity)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Rate = 0
	emitter.Lifetime = NumberRange.new(lifetime * 0.6, lifetime)
	emitter.Speed = NumberRange.new(speedMin, speedMax)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Acceleration = Vector3.new(0, gravity, 0)
	emitter.Drag = 1.2
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, size),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Color = ColorSequence.new(color)
	emitter.LightEmission = 1
	emitter.LightInfluence = 0
	emitter.Parent = parent
	return emitter
end

local function explodeFirework(position)
	local color = FIREWORK_COLORS[math.random(1, #FIREWORK_COLORS)]
	local anchor = Instance.new("Part")
	anchor.Name = "FireworkBurst"
	anchor.Size = Vector3.new(0.5, 0.5, 0.5)
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.Position = position
	anchor.Parent = Workspace
	local flash = Instance.new("PointLight")
	flash.Color = color
	flash.Brightness = 6
	flash.Range = 120
	flash.Parent = anchor
	-- انفجار كروي رئيسي + قلب أبيض + طقطقة متأخرة
	burstEmitter(anchor, color, 26, 42, 1.8, 1.1, -14):Emit(110)
	burstEmitter(anchor, Color3.fromRGB(255, 255, 255), 8, 16, 1.1, 0.8, -10):Emit(35)
	local crackle = burstEmitter(anchor, Color3.fromRGB(255, 230, 150), 14, 24, 1.4, 0.5, -18)
	task.delay(0.45, function()
		if anchor.Parent then
			crackle:Emit(45)
		end
	end)
	task.spawn(function()
		for k = 1, 10 do
			flash.Brightness = 6 * (1 - k / 10)
			task.wait(0.05)
		end
		flash:Destroy()
	end)
	task.delay(3.2, function()
		anchor:Destroy()
	end)
end

local function launchRocket(target)
	local start = Vector3.new(
		target.X + math.random(-25, 25), 8, target.Z + math.random(-25, 25))
	local rocket = Instance.new("Part")
	rocket.Name = "FireworkRocket"
	rocket.Shape = Enum.PartType.Ball
	rocket.Size = Vector3.new(0.9, 0.9, 0.9)
	rocket.Color = Color3.fromRGB(255, 220, 140)
	rocket.Material = Enum.Material.Neon
	rocket.Anchored = true
	rocket.CanCollide = false
	rocket.CanQuery = false
	rocket.Position = start
	rocket.Parent = Workspace
	local trail = Instance.new("ParticleEmitter")
	trail.Rate = 70
	trail.Lifetime = NumberRange.new(0.35, 0.7)
	trail.Speed = NumberRange.new(1, 4)
	trail.SpreadAngle = Vector2.new(40, 40)
	trail.Acceleration = Vector3.new(0, -6, 0)
	trail.Size = NumberSequence.new(0.55)
	trail.Color = ColorSequence.new(Color3.fromRGB(255, 190, 90))
	trail.LightEmission = 1
	trail.Parent = rocket
	local burstAt = target + Vector3.new(math.random(-18, 18), math.random(-8, 14), math.random(-18, 18))
	local duration = 1.1 + math.random() * 0.5
	local started = os.clock()
	while true do
		local k = (os.clock() - started) / duration
		if k >= 1 then
			break
		end
		local eased = 1 - (1 - k) * (1 - k)
		rocket.Position = start:Lerp(burstAt, eased)
		task.wait()
	end
	rocket:Destroy()
	explodeFirework(burstAt)
end

local function confettiBurst(position)
	local anchor = Instance.new("Part")
	anchor.Name = "Confetti"
	anchor.Size = Vector3.new(0.5, 0.5, 0.5)
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.Position = position
	anchor.Parent = Workspace
	for _, color in ipairs(FIREWORK_COLORS) do
		burstEmitter(anchor, color, 10, 20, 2.2, 0.65, -26):Emit(14)
	end
	task.delay(3, function()
		anchor:Destroy()
	end)
end

task.spawn(function()
	local eventsRemote = ReplicatedStorage:WaitForChild("TycoonEvents", 30)
	if not eventsRemote then
		return
	end
	eventsRemote.OnClientEvent:Connect(function(kind, position, count)
		if kind == "Fireworks" and typeof(position) == "Vector3" then
			for _ = 1, math.clamp(count or 6, 1, 24) do
				task.spawn(function()
					task.wait(math.random() * 2.2)
					launchRocket(position)
				end)
			end
		elseif kind == "Confetti" and typeof(position) == "Vector3" then
			confettiBurst(position)
		end
	end)
end)
