-- Enjoy this new script ive made
-- Idk if it works on all execs but oh well
-- TO THE MOON

local players = game:GetService("Players")
local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")
local tweenService = game:GetService("TweenService")
local guiService = game:GetService("GuiService")
local coreGui = game:GetService("CoreGui")

if getgenv and getgenv()._CleanupDisasterOrbit then
	pcall(getgenv()._CleanupDisasterOrbit)
end

local localPlayer = players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local config: any = {
	orbitActive = true,
	uncapped = true,
	wholeMap = true,
	physicsMode = true,
	noCollide = true,
	spinParts = true,
	flashOnPickup = true,

	breatheFX = false,
	gyroTiltFX = false,
	reverseSpin = false,
	auraOutlines = false,
	sizeSort = true,
	autoMorph = false,
	morphInterval = 8,
	hotkeysEnabled = true,

	anchorMode = "Self",
	targetPlayerName = nil,
	mouseDepth = 45,
	pinnedCFrame = nil,

	pattern = "Tesseract",
	maxOrbits = 150,
	orbitRadius = 30,
	orbitSpeed = 2.0,
	orbitOffsetY = 5,
	orbitHeightVariation = 10,
	pickupRadius = 150,
	responsiveness = 55,
	maxMass = 5000,

	scanInterval = 0.85,
	themeHex = "#7AB4FF",
	uiScale = 100,
	hideKey = Enum.KeyCode.RightShift,
}

local patterns = {
	{ id = "Tesseract",   name = "4D Tesseract",  desc = "True 4D hypercube rotating in the XW/ZW planes and turning inside-out in 3D." },
	{ id = "Ophanim",     name = "Ophanim",       desc = "Biblically accurate angel: 4 concentric gyroscope wheels spinning on 3D axes." },
	{ id = "BlackHole",   name = "Black Hole",    desc = "Keplerian accretion disk with twin relativistic polar jets shooting up & down." },
	{ id = "Singularity", name = "Dyson Swarm",   desc = "Counter-rotating concentric sci-fi sphere shells pulsing in opposite phases." },
	{ id = "Wings",       name = "Angel Wings",   desc = "Flapping twin 3D wings locked behind the target's back as they turn." },
	{ id = "SwordHalo",   name = "Blade Halo",    desc = "Dramatic floating arc of debris hovering behind shoulders, aimed forward." },
	{ id = "Portal",      name = "Magic Portal",  desc = "Vertical counter-spinning arcane mandala gate hovering in front of you." },
	{ id = "Torus",       name = "Torus Knot",    desc = "Intertwined 3D (3,5) braided mathematical knot tumbling in midair." },
	{ id = "Mobius",      name = "Mobius Strip",  desc = "Impossible one-sided twisted topological ribbon rolling continuously." },
	{ id = "Lorenz",      name = "Chaos Lorenz",  desc = "Butterfly strange-attractor twin vortex loops racing in figure-8 swirls." },
	{ id = "Tornado",     name = "Tornado",       desc = "Rising cone vortex — tight funnel base spiraling into a massive canopy." },
	{ id = "VortexWall",  name = "Tsunami Wave",  desc = "Towering curling ocean barrel wave cresting and rolling around you." },
	{ id = "Saturn",      name = "Saturn",        desc = "Dense spinning planet core encircled by a razor-thin tilted ring system." },
	{ id = "Clockwork",   name = "Clockwork",     desc = "Three interlocking toothed mechanical gears spinning in alternating motion." },
	{ id = "DNAStorm",    name = "DNA Ladder",    desc = "Double-helix strands connected across the center by rotating base rungs." },
	{ id = "Stairway",    name = "Sky Stairway",  desc = "Giant spiral tower staircase coiling up into the sky (try No-Collide OFF!)." },
	{ id = "Cube",        name = "Hyper Cube",    desc = "Rotating 3D wireframe cube distributed cleanly along all 12 edges." },
	{ id = "Pyramid",     name = "Pyramid Cage",  desc = "Spinning 4-sided wireframe pyramid floating around the anchor." },
	{ id = "Meteor",      name = "Meteor Swarm",  desc = "High-speed chaotic crisscrossing elliptical orbits at wild 3D tilts." },
	{ id = "Shield",      name = "Dome Shield",   desc = "Protective rotating Fibonacci hemisphere vault arching overhead." },
	{ id = "Flower",      name = "Rose Bloom",    desc = "Rippling 5-petal mathematical rose flower blooming in 3D space." },
	{ id = "Chain",       name = "Dragon Tail",   desc = "Live physics-followed serpent chain that coils and slithers behind movement." },
	{ id = "Sphere",      name = "Sphere",        desc = "3D Fibonacci sphere shell rotating smoothly around the anchor." },
	{ id = "Atom",        name = "Atom",          desc = "Three tilted interlocking rings orbiting on separate 3D planes." },
	{ id = "Helix",       name = "Double Helix",  desc = "Twin vertical spiraling ribbons climbing smoothly upward." },
	{ id = "Crown",       name = "Royal Crown",   desc = "Tight bobbing floating halo hovering directly above the head." },
	{ id = "Infinity",    name = "Infinity",      desc = "3D figure-8 lemniscate ribbon weaving smoothly through space." },
	{ id = "Galaxy",      name = "Spiral Galaxy", desc = "Three-arm logarithmic spiral disk sweeping dramatically outward." },
	{ id = "Pulse",       name = "Pulse Wave",    desc = "Harmonic standing-wave ring expanding and contracting rhythmically." },
	{ id = "Ring",        name = "Classic Ring",  desc = "Clean horizontal halo ring with a gentle floating wave." },
}

local uiFont = Enum.Font.Code
local brandFont = Enum.Font.GothamBlack
local defaultHex = "#7AB4FF"

local theme: any = {}
local ui: any = {
	themeProps = {},
	themeGrads = {},
	themeCallbacks = {},
	themedButtons = {},
	tabDefs = {},
	pageFrames = {},
	activeTab = "Control",
	themeStepId = 0,
	uiScale = 1,
	menuOpen = true,
	toggleToken = 0,
	isDraggingWindow = false,
	refs = ({} :: any),
	setters = ({} :: any),
}

local orbitState: any = {
	conns = {},
	isBindingKey = false,
	orbitedObjects = {},
	orbitedList = {},
	orbitedCount = 0,
	orbitTime = 0,
	scanTimer = config.scanInterval,
	uiTimer = 0,
	morphTimer = 0,
	isScanning = false,
	forceScan = true,
	cleanedUp = false,
	frozen = false,
	chainNodes = {},
	ignoreUntil = {},
	specialMode = nil,
	specialEndTime = 0,
	specialTargetPos = Vector3.zero,
}

local function trackConn(conn)
	table.insert(orbitState.conns, conn)
	return conn
end

local function getActiveCap()
	return config.uncapped and math.huge or config.maxOrbits
end

local function parseHexColor(str)
	local clean = string.gsub(string.gsub(str or "", "#", ""), "%s+", "")
	if #clean == 6 then
		local r = tonumber(string.sub(clean, 1, 2), 16)
		local g = tonumber(string.sub(clean, 3, 4), 16)
		local b = tonumber(string.sub(clean, 5, 6), 16)
		if r and g and b then
			return Color3.fromRGB(r, g, b)
		end
	end
	return nil
end

local function colorToHex(col)
	return string.format(
		"#%02X%02X%02X",
		math.floor(math.clamp(col.R, 0, 1) * 255 + 0.5),
		math.floor(math.clamp(col.G, 0, 1) * 255 + 0.5),
		math.floor(math.clamp(col.B, 0, 1) * 255 + 0.5)
	)
end

local function computePalette(accentCol)
	local h, s, v = accentCol:ToHSV()
	local bgSat = math.min(s * 1.05, 0.58)
	local priSat = math.min(s * 1.25, 0.68)

	theme.shellTop   = Color3.fromHSV(h, bgSat, 0.150)
	theme.shellBot   = Color3.fromHSV(h, bgSat, 0.108)
	theme.pageBg     = Color3.fromHSV(h, bgSat, 0.175)
	theme.groupBg    = Color3.fromHSV(h, bgSat, 0.140)
	theme.insetBg    = Color3.fromHSV(h, bgSat, 0.112)
	theme.borderDark = Color3.fromHSV(h, bgSat, 0.068)
	theme.borderSoft = Color3.fromHSV(h, math.min(s * 1.05, 0.62), 0.39)
	theme.borderHi   = Color3.fromHSV(h, math.min(s * 0.92, 0.72), 0.85)
	theme.accent     = accentCol
	theme.accentDim  = Color3.fromHSV(h, math.min(s * 0.95, 0.75), math.clamp(v * 0.74, 0.42, 0.82))
	theme.btnBg      = Color3.fromHSV(h, bgSat, 0.235)
	theme.btnHover   = Color3.fromHSV(h, bgSat, 0.320)
	theme.priBg      = Color3.fromHSV(h, priSat, 0.46)
	theme.priHover   = Color3.fromHSV(h, priSat, 0.58)
	theme.priBorder  = accentCol:Lerp(Color3.new(1, 1, 1), 0.16)
	theme.warnBg     = Color3.fromRGB(54, 32, 46)
	theme.warnHover  = Color3.fromRGB(76, 42, 60)
	theme.warnBorder = Color3.fromRGB(190, 102, 120)
	theme.textMain   = Color3.fromRGB(244, 248, 255)
	theme.textSoft   = Color3.fromHSV(h, math.min(s * 0.36, 0.28), 0.91)
	theme.textTitle  = Color3.fromHSV(h, math.min(s * 0.30, 0.24), 0.98)
	theme.okGreen    = Color3.fromRGB(126, 232, 168)
	theme.warnYellow = Color3.fromRGB(255, 212, 118)
	theme.errRed     = Color3.fromRGB(255, 118, 128)
end

computePalette(parseHexColor(config.themeHex) or parseHexColor(defaultHex))

local shortKeys = {
	RightShift = "RSHIFT", LeftShift = "LSHIFT", RightControl = "RCTRL", LeftControl = "LCTRL",
	RightAlt = "RALT", LeftAlt = "LALT", Insert = "INS", Delete = "DEL",
	PageUp = "PGUP", PageDown = "PGDN", Backquote = "`", Backspace = "BKSP",
}

local function formatKeyName(kc)
	return shortKeys[kc.Name] or string.upper(kc.Name)
end

local function bindProp(obj: any, prop: string, key: string)
	table.insert(ui.themeProps, { obj = obj, prop = prop, key = key })
	obj[prop] = theme[key]
end

local function bindGrad(grad, k1, k2)
	table.insert(ui.themeGrads, { grad = grad, k1 = k1, k2 = k2 })
	grad.Color = ColorSequence.new(theme[k1], theme[k2])
end

local function onThemeUpdate(fn)
	table.insert(ui.themeCallbacks, fn)
end

local function applyTheme(newCol, instant)
	config.themeHex = colorToHex(newCol)
	computePalette(newCol)

	local ti = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for _, e in ipairs(ui.themeProps) do
		if e.obj and e.obj.Parent then
			if instant then
				e.obj[e.prop] = theme[e.key]
			else
				tweenService:Create(e.obj, ti, { [e.prop] = theme[e.key] }):Play()
			end
		end
	end

	ui.themeStepId += 1
	local myStep = ui.themeStepId
	if instant then
		for _, g in ipairs(ui.themeGrads) do
			if g.grad and g.grad.Parent then
				g.grad.Color = ColorSequence.new(theme[g.k1], theme[g.k2])
			end
		end
	else
		local starts = {}
		for i, g in ipairs(ui.themeGrads) do
			if g.grad and g.grad.Parent then
				local kps = g.grad.Color.Keypoints
				starts[i] = { kps[1].Value, kps[#kps].Value }
			end
		end
		task.spawn(function()
			local elapsed, dur = 0, 0.22
			while elapsed < dur and myStep == ui.themeStepId do
				elapsed += runService.RenderStepped:Wait()
				local a = math.clamp(elapsed / dur, 0, 1)
				a = 1 - (1 - a) * (1 - a)
				for i, g in ipairs(ui.themeGrads) do
					if g.grad and g.grad.Parent and starts[i] then
						g.grad.Color = ColorSequence.new(
							starts[i][1]:Lerp(theme[g.k1], a),
							starts[i][2]:Lerp(theme[g.k2], a)
						)
					end
				end
			end
		end)
	end

	for _, fn in ipairs(ui.themeCallbacks) do
		pcall(fn, instant)
	end
end

local function getMouseWorldPos(depthFallback)
	local cam = workspace.CurrentCamera
	if not cam then
		return nil
	end
	local mp = userInputService:GetMouseLocation()
	local ray = cam:ViewportPointToRay(mp.X, mp.Y)

	local exclude = {}
	if localPlayer.Character then
		table.insert(exclude, localPlayer.Character)
	end
	local lim = math.min(#orbitState.orbitedList, 60)
	for i = 1, lim do
		local p = orbitState.orbitedList[i]
		if p and p.Parent then
			table.insert(exclude, p)
		end
	end

	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = exclude

	local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, rp)
	if hit then
		return hit.Position
	end
	return ray.Origin + ray.Direction * (depthFallback or config.mouseDepth)
end

local function getAnchorCFrame(selfHRP)
	if config.anchorMode == "Player" and config.targetPlayerName then
		local targetPlr = players:FindFirstChild(config.targetPlayerName)
		if targetPlr and targetPlr.Character then
			local thrp = targetPlr.Character:FindFirstChild("HumanoidRootPart")
			if thrp and thrp:IsA("BasePart") then
				return thrp.CFrame, targetPlr.Name
			end
		end
		return selfHRP.CFrame, "Self (Missing)"
	elseif config.anchorMode == "Mouse" then
		local cam = workspace.CurrentCamera
		if cam then
			local mp = userInputService:GetMouseLocation()
			local ray = cam:ViewportPointToRay(mp.X, mp.Y)
			local pos = ray.Origin + ray.Direction * config.mouseDepth
			local _, yaw, _ = cam.CFrame:ToEulerAnglesYXZ()
			return CFrame.new(pos) * CFrame.Angles(0, yaw, 0), "Mouse (" .. tostring(config.mouseDepth) .. " st)"
		end
	elseif config.anchorMode == "Pinned" and config.pinnedCFrame then
		return config.pinnedCFrame, "Pinned Spot"
	end
	return selfHRP.CFrame, "Self"
end

local engine: any = {}
local maxAuraOutlines = 120

function engine.syncAuraOutlines()
	local activeCount = 0
	for _, part in ipairs(orbitState.orbitedList) do
		local data = orbitState.orbitedObjects[part]
		if data and part.Parent then
			if config.auraOutlines and activeCount < maxAuraOutlines then
				activeCount += 1
				if not data.aura or not data.aura.Parent then
					local sb = Instance.new("SelectionBox")
					sb.Name = "_OrbitAura"
					sb.Adornee = part
					sb.LineThickness = 0.04
					sb.SurfaceTransparency = 0.88
					sb.Parent = part
					data.aura = sb
				end
				data.aura.Color3 = theme.accent
				data.aura.SurfaceColor3 = theme.accent
			else
				if data.aura then
					pcall(function() data.aura:Destroy() end)
					data.aura = nil
				end
			end
		end
	end
end

onThemeUpdate(function()
	if config.auraOutlines then
		for _, data in pairs(orbitState.orbitedObjects) do
			if data.aura and data.aura.Parent then
				data.aura.Color3 = theme.accent
				data.aura.SurfaceColor3 = theme.accent
			end
		end
	end
end)

function engine.rebuildOrbitList()
	table.clear(orbitState.orbitedList)
	for part in pairs(orbitState.orbitedObjects) do
		table.insert(orbitState.orbitedList, part)
	end
	if config.sizeSort and #orbitState.orbitedList > 1 then
		table.sort(orbitState.orbitedList, function(a, b)
			local sa = a.Parent and a.Size.Magnitude or 0
			local sb = b.Parent and b.Size.Magnitude or 0
			return sa > sb
		end)
	end
	orbitState.orbitedCount = #orbitState.orbitedList
	engine.syncAuraOutlines()
end

function engine.setAssemblyCollision(connected, disableCollide)
	for _, entry in ipairs(connected) do
		if entry.part and entry.part.Parent then
			pcall(function()
				entry.part.CanCollide = if disableCollide then false else entry.canCollide
			end)
		end
	end
end

function engine.releasePart(part, launchVel, ignoreDuration)
	local data = orbitState.orbitedObjects[part]
	if not data then
		return
	end

	orbitState.orbitedObjects[part] = nil
	if data.ap then pcall(function() data.ap:Destroy() end) end
	if data.ao then pcall(function() data.ao:Destroy() end) end
	if data.att then pcall(function() data.att:Destroy() end) end
	if data.aura then pcall(function() data.aura:Destroy() end) end

	if ignoreDuration and ignoreDuration > 0 then
		orbitState.ignoreUntil[part] = os.clock() + ignoreDuration
	end

	if part.Parent then
		pcall(function()
			if data.anchoredByScript then
				part.Anchored = false
			end
			engine.setAssemblyCollision(data.connected, false)
			if not part.Anchored then
				if launchVel then
					part.AssemblyLinearVelocity = launchVel
				else
					part.AssemblyLinearVelocity = Vector3.zero
					part.AssemblyAngularVelocity = Vector3.zero
				end
			end
		end)
	end
end

function engine.releaseAll(launchOutward, customSpeed, ignoreSec)
	local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	local anchorCF = (hrp and hrp:IsA("BasePart")) and getAnchorCFrame(hrp) or nil
	local origin = anchorCF and anchorCF.Position or nil

	local toRelease = {}
	for part in pairs(orbitState.orbitedObjects) do
		table.insert(toRelease, part)
	end

	local spd = customSpeed or 145
	local cd = ignoreSec or (launchOutward and 3.8 or 0)

	for _, part in ipairs(toRelease) do
		local vel = nil
		if launchOutward and origin and part.Parent then
			local dir = part.Position - origin
			if dir.Magnitude > 0.1 then
				vel = dir.Unit * spd + Vector3.new(0, 45, 0)
			else
				vel = Vector3.new(math.random(-1, 1), 1, math.random(-1, 1)).Unit * spd
			end
		end
		engine.releasePart(part, vel, cd)
	end
	orbitState.specialMode = nil
	orbitState.frozen = false
	engine.rebuildOrbitList()
end

function engine.trimExcessOrbits()
	if config.uncapped then return end
	if orbitState.orbitedCount <= config.maxOrbits then return end
	local excess = orbitState.orbitedCount - config.maxOrbits
	local removed = 0
	for i = #orbitState.orbitedList, 1, -1 do
		if removed >= excess then break end
		engine.releasePart(orbitState.orbitedList[i], nil, 0)
		removed += 1
	end
	engine.rebuildOrbitList()
end

function engine.trimOutOfRadius()
	if config.wholeMap then return end
	local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then return end
	local hrpPos = hrp.Position
	local maxDistSq = config.pickupRadius * config.pickupRadius
	local toDrop = {}
	for part in pairs(orbitState.orbitedObjects) do
		if part.Parent then
			local off = part.Position - hrpPos
			if off:Dot(off) > maxDistSq then
				table.insert(toDrop, part)
			end
		end
	end
	if #toDrop > 0 then
		for _, part in ipairs(toDrop) do
			engine.releasePart(part, nil, 0)
		end
		engine.rebuildOrbitList()
	end
end

function engine.syncSettingsLive()
	for part, data in pairs(orbitState.orbitedObjects) do
		if part.Parent then
			engine.setAssemblyCollision(data.connected, config.noCollide)

			if config.physicsMode then
				if data.anchoredByScript then
					part.Anchored = false
					data.anchoredByScript = false
				end
				pcall(function()
					part.AssemblyLinearVelocity = part.AssemblyLinearVelocity + Vector3.new(0, 0.05, 0)
					if not config.spinParts then
						part.AssemblyAngularVelocity = Vector3.zero
					end
				end)
				if data.ap then
					data.ap.Position = part.Position
					data.ap.Responsiveness = config.responsiveness
					data.ap.Enabled = true
				end
				if data.ao then
					data.ao.Enabled = config.spinParts or orbitState.frozen
				end
			else
				if data.ap then data.ap.Enabled = false end
				if data.ao then data.ao.Enabled = false end
				pcall(function()
					part.AssemblyLinearVelocity = Vector3.zero
					part.AssemblyAngularVelocity = Vector3.zero
					part.Anchored = true
				end)
				data.anchoredByScript = true
			end
		end
	end
	engine.syncAuraOutlines()
end

function engine.isValidObject(part, char)
	if not part.Parent or part:IsA("Terrain") then
		return false
	end

	local ignoreExp = orbitState.ignoreUntil[part]
	if ignoreExp then
		if os.clock() < ignoreExp then
			return false
		else
			orbitState.ignoreUntil[part] = nil
		end
	end

	if part.Anchored or part:IsGrounded() then
		return false
	end

	if part.AssemblyRootPart ~= part then
		return false
	end

	if part:IsDescendantOf(char) then
		return false
	end

	local ancestorModel = part:FindFirstAncestorOfClass("Model")
	if ancestorModel then
		if players:GetPlayerFromCharacter(ancestorModel) or ancestorModel:FindFirstChildOfClass("Humanoid") then
			return false
		end
	end

	if not config.uncapped then
		local mass = part.AssemblyMass
		if mass > config.maxMass or mass < 0.05 then
			return false
		end
	end

	if part:GetAttribute("NoOrbit") == true or string.find(part.Name, "Critical", 1, true) ~= nil then
		return false
	end

	return true
end

function engine.addOrbitPart(part)
	if orbitState.orbitedObjects[part] then
		return false
	end

	for _, oldName in ipairs({ "_OrbitAP", "_OrbitAO", "_OrbitAtt", "_OrbitFlash", "_OrbitAura" }) do
		local old = part:FindFirstChild(oldName)
		if old then old:Destroy() end
	end

	local connected = {}
	local seen = {}
	local function recordPart(p)
		if p:IsA("BasePart") and not seen[p] then
			seen[p] = true
			table.insert(connected, { part = p, canCollide = p.CanCollide })
		end
	end
	recordPart(part)
	local okConn, connList = pcall(function()
		return part:GetConnectedParts(true)
	end)
	if okConn and type(connList) == "table" then
		for _, p in ipairs(connList) do
			recordPart(p)
		end
	end

	engine.setAssemblyCollision(connected, config.noCollide)

	local att = Instance.new("Attachment")
	att.Name = "_OrbitAtt"
	att.Parent = part

	local ap = Instance.new("AlignPosition")
	ap.Name = "_OrbitAP"
	ap.Mode = Enum.PositionAlignmentMode.OneAttachment
	ap.Attachment0 = att
	ap.MaxForce = math.huge
	ap.MaxVelocity = math.huge
	ap.ReactionForceEnabled = false
	ap.Responsiveness = config.responsiveness
	ap.Position = part.Position
	ap.Enabled = config.physicsMode
	ap.Parent = part

	local ao = Instance.new("AlignOrientation")
	ao.Name = "_OrbitAO"
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = att
	ao.MaxTorque = math.huge
	ao.ReactionTorqueEnabled = false
	ao.Responsiveness = 35
	ao.CFrame = part.CFrame
	ao.Enabled = config.physicsMode and config.spinParts
	ao.Parent = part

	local anchoredByScript = false
	if config.physicsMode then
		pcall(function()
			part.AssemblyLinearVelocity = part.AssemblyLinearVelocity + Vector3.new(0, 0.05, 0)
		end)
	else
		pcall(function()
			part.AssemblyLinearVelocity = Vector3.zero
			part.AssemblyAngularVelocity = Vector3.zero
			part.Anchored = true
		end)
		anchoredByScript = true
	end

	orbitState.orbitedObjects[part] = {
		angle = math.random() * math.pi * 2,
		u = math.random(),
		phase = math.random() * math.pi * 2,
		radiusJitter = (math.random() - 0.5) * 6,
		spin = math.random() * math.pi * 2,
		spinAxis = Vector3.new(math.random() - 0.5, 0.8, math.random() - 0.5).Unit,
		connected = connected,
		anchoredByScript = anchoredByScript,
		frozenPos = part.Position,
		frozenRot = part.CFrame.Rotation,
		att = att,
		ap = ap,
		ao = ao,
		aura = nil,
	}

	if config.flashOnPickup then
		local sb = Instance.new("SelectionBox")
		sb.Name = "_OrbitFlash"
		sb.Adornee = part
		sb.Color3 = theme.accent
		sb.SurfaceColor3 = theme.accent
		sb.SurfaceTransparency = 0.65
		sb.LineThickness = 0.06
		sb.Parent = part
		task.delay(0.22, function()
			if sb and sb.Parent then sb:Destroy() end
		end)
	end

	return true
end

local powerMoves: any = {}

function powerMoves.supernova()
	if orbitState.orbitedCount == 0 then
		if ui.notify then ui.notify("No Parts", "Orbit some parts first!", "warn") end
		return
	end
	local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then return end

	orbitState.frozen = false
	orbitState.specialMode = "Implode"
	orbitState.specialEndTime = os.clock() + 1.45
	if ui.notify then
		ui.notify("SUPERNOVA!", "Collapsing " .. tostring(orbitState.orbitedCount) .. " parts into singularity...", "warn")
	end
end

function powerMoves.meteorStrike()
	if orbitState.orbitedCount == 0 then
		if ui.notify then ui.notify("No Parts", "Orbit some parts first!", "warn") end
		return
	end
	local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then return end

	local strikePos
	if config.anchorMode == "Player" then
		local acf = getAnchorCFrame(hrp)
		strikePos = acf.Position
	else
		strikePos = getMouseWorldPos(85) or (hrp.Position + hrp.CFrame.LookVector * 40)
	end

	orbitState.frozen = false
	orbitState.specialMode = "MeteorLift"
	orbitState.specialTargetPos = strikePos
	orbitState.specialEndTime = os.clock() + 1.25
	if ui.notify then
		ui.notify("ORBITAL STRIKE!", "Lifting " .. tostring(orbitState.orbitedCount) .. " parts for impact...", "warn")
	end
end

function powerMoves.railgun(count)
	local shots = count or 1
	if orbitState.orbitedCount == 0 then
		if ui.notify then ui.notify("Railgun Empty", "No orbited parts to fire!", "warn") end
		return
	end
	local aimPos = getMouseWorldPos(180)
	if not aimPos then return end

	local fired = 0
	for _ = 1, shots do
		local part = orbitState.orbitedList[#orbitState.orbitedList]
		if not part then break end
		local dir = aimPos - part.Position
		if dir.Magnitude < 0.1 then
			dir = Vector3.new(0, 0, -1)
		end
		engine.releasePart(part, dir.Unit * 280, 4.0)
		table.remove(orbitState.orbitedList)
		fired += 1
	end
	orbitState.orbitedCount = #orbitState.orbitedList
	if shots > 1 and ui.notify then
		ui.notify("RAILGUN VOLLEY!", "Launched " .. tostring(fired) .. " projectiles!", "ok")
	end
end

function powerMoves.toggleFreeze()
	orbitState.frozen = not orbitState.frozen
	if orbitState.frozen then
		orbitState.specialMode = nil
		for part, data in pairs(orbitState.orbitedObjects) do
			if part.Parent then
				data.frozenPos = part.Position
				data.frozenRot = part.CFrame.Rotation
			end
		end
		if ui.notify then ui.notify("ZA WARUDO!", "Time frozen — all parts locked in midair.", "info") end
	else
		engine.syncSettingsLive()
		if ui.notify then ui.notify("Time Resumed", "Orbit motion restored.", "ok") end
	end
end

local math3d: any = {}
do
	local goldenAngle = math.pi * (3 - math.sqrt(5))

	local tessVerts = {}
	for i = 0, 15 do
		table.insert(tessVerts, {
			(bit32.band(i, 1) ~= 0) and 1 or -1,
			(bit32.band(i, 2) ~= 0) and 1 or -1,
			(bit32.band(i, 4) ~= 0) and 1 or -1,
			(bit32.band(i, 8) ~= 0) and 1 or -1,
		})
	end
	local tessEdges = {}
	for i = 1, 16 do
		for j = i + 1, 16 do
			local a, b = tessVerts[i], tessVerts[j]
			local diff = 0
			for k = 1, 4 do
				if a[k] ~= b[k] then diff += 1 end
			end
			if diff == 1 then
				table.insert(tessEdges, { i, j })
			end
		end
	end
	local tessProj = table.create(16, Vector3.zero)

	local lorenzPts = {}
	local lx, ly, lz = 0.1, 0.0, 0.0
	local sigma, rho, beta, lstep = 10, 28, 8 / 3, 0.009
	for _ = 1, 400 do
		local dx = sigma * (ly - lx)
		local dy = lx * (rho - lz) - ly
		local dz = lx * ly - beta * lz
		lx += dx * lstep; ly += dy * lstep; lz += dz * lstep
	end
	for i = 1, 420 do
		local dx = sigma * (ly - lx)
		local dy = lx * (rho - lz) - ly
		local dz = lx * ly - beta * lz
		lx += dx * lstep; ly += dy * lstep; lz += dz * lstep
		lorenzPts[i] = Vector3.new(lx / 22, (lz - 25) / 22, ly / 22)
	end

	local cubeVerts = {
		Vector3.new(-1, -1, -1), Vector3.new( 1, -1, -1),
		Vector3.new( 1,  1, -1), Vector3.new(-1,  1, -1),
		Vector3.new(-1, -1,  1), Vector3.new( 1, -1,  1),
		Vector3.new( 1,  1,  1), Vector3.new(-1,  1,  1),
	}
	local cubeEdges = {
		{ cubeVerts[1], cubeVerts[2] }, { cubeVerts[2], cubeVerts[3] },
		{ cubeVerts[3], cubeVerts[4] }, { cubeVerts[4], cubeVerts[1] },
		{ cubeVerts[5], cubeVerts[6] }, { cubeVerts[6], cubeVerts[7] },
		{ cubeVerts[7], cubeVerts[8] }, { cubeVerts[8], cubeVerts[5] },
		{ cubeVerts[1], cubeVerts[5] }, { cubeVerts[2], cubeVerts[6] },
		{ cubeVerts[3], cubeVerts[7] }, { cubeVerts[4], cubeVerts[8] },
	}

	local pyrBase = {
		Vector3.new(-1, -0.6, -1), Vector3.new( 1, -0.6, -1),
		Vector3.new( 1, -0.6,  1), Vector3.new(-1, -0.6,  1),
	}
	local pyrApex = Vector3.new(0, 1.35, 0)
	local pyrEdges = {
		{ pyrBase[1], pyrBase[2] }, { pyrBase[2], pyrBase[3] },
		{ pyrBase[3], pyrBase[4] }, { pyrBase[4], pyrBase[1] },
		{ pyrBase[1], pyrApex },    { pyrBase[2], pyrApex },
		{ pyrBase[3], pyrApex },    { pyrBase[4], pyrApex },
	}

	local chainNodeCount = 52

	function math3d.updateTesseract(t, R)
		local a1 = t * 0.65
		local a2 = t * 0.42
		local c1, s1 = math.cos(a1), math.sin(a1)
		local c2, s2 = math.cos(a2), math.sin(a2)
		local rot3D = CFrame.Angles(t * 0.18, t * 0.30, 0)
		local scaleBase = R * 1.15

		for i = 1, 16 do
			local v = tessVerts[i]
			local x, y, z, w = v[1], v[2], v[3], v[4]
			local nx = x * c1 - w * s1
			local nw = x * s1 + w * c1
			x, w = nx, nw
			local nz = z * c2 - w * s2
			nw = z * s2 + w * c2
			z, w = nz, nw
			local persp = 1 / (2.75 - w)
			tessProj[i] = rot3D:VectorToWorldSpace(Vector3.new(x * persp, y * persp, z * persp) * scaleBase)
		end
	end

	function math3d.updateChainNodes(anchorCF)
		local headPos = anchorCF.Position + Vector3.new(0, config.orbitOffsetY, 0)
		local backDir = -anchorCF.LookVector
		local spacing = math.max(1.0, (config.orbitRadius * 2.5) / chainNodeCount)

		if #orbitState.chainNodes ~= chainNodeCount then
			table.clear(orbitState.chainNodes)
			for k = 1, chainNodeCount do
				orbitState.chainNodes[k] = headPos + backDir * ((k - 1) * spacing)
			end
			return
		end

		orbitState.chainNodes[1] = headPos
		for k = 2, chainNodeCount do
			local prev = orbitState.chainNodes[k - 1]
			local diff = orbitState.chainNodes[k] - prev
			if diff.Magnitude < 0.001 then
				diff = backDir
			end
			orbitState.chainNodes[k] = prev + diff.Unit * spacing
		end
	end

	function math3d.computeOffset(patternId, index, total, data, t, anchorCF, yawCF)
		local R = config.orbitRadius
		local H = config.orbitOffsetY
		local V = config.orbitHeightVariation
		local frac = (index - 1) / math.max(total, 1)

		if patternId == "Tesseract" then
			local edgeIdx = ((index - 1) % 32) + 1
			local slot = math.floor((index - 1) / 32)
			local perEdge = math.max(1, math.ceil(total / 32))
			local alpha = (slot + 0.5) / perEdge
			local e = tessEdges[edgeIdx]
			return Vector3.new(0, H, 0) + tessProj[e[1]]:Lerp(tessProj[e[2]], alpha)

		elseif patternId == "Ophanim" then
			local ringIdx = (index - 1) % 4
			local slot = math.floor((index - 1) / 4)
			local perRing = math.max(1, math.ceil(total / 4))
			local ang = t * (1.2 + ringIdx * 0.32) * ((ringIdx % 2 == 0) and 1 or -1) + (slot / perRing) * math.pi * 2
			local rad = R * (0.42 + ringIdx * 0.24)
			local flat = Vector3.new(math.cos(ang) * rad, 0, math.sin(ang) * rad)
			local wheelCF
			if ringIdx == 0 then
				wheelCF = CFrame.Angles(t * 0.9, t * 0.5, 0)
			elseif ringIdx == 1 then
				wheelCF = CFrame.Angles(math.pi * 0.5 + t * 0.6, 0, t * 0.8)
			elseif ringIdx == 2 then
				wheelCF = CFrame.Angles(t * 0.4, t * 0.7, math.pi * 0.5 - t * 0.55)
			else
				wheelCF = CFrame.Angles(math.rad(45) - t * 0.5, t * 0.65, math.rad(45) + t * 0.4)
			end
			return Vector3.new(0, H + 4, 0) + wheelCF:VectorToWorldSpace(flat)

		elseif patternId == "BlackHole" then
			if index % 5 == 0 then
				local dir = (index % 10 == 0) and 1 or -1
				local jetU = (data.u + math.abs(t) * 0.55) % 1
				local jetR = 1.4 + jetU * (R * 0.16)
				local ang = t * 5.0 + data.angle
				local y = H + dir * (3 + jetU * (R * 1.35 + V))
				return Vector3.new(math.cos(ang) * jetR, y, math.sin(ang) * jetR)
			else
				local diskU = data.u
				local rad = math.max(4, R * (0.28 + diskU * 1.2))
				local speedMul = 2.6 - diskU * 1.5
				local ang = t * speedMul + data.angle
				local thickness = (1 - diskU * 0.65) * (V * 0.22 + 1.5)
				local y = H + math.sin(ang * 2 + data.phase) * thickness
				return Vector3.new(math.cos(ang) * rad, y, math.sin(ang) * rad)
			end

		elseif patternId == "Singularity" then
			local shell = (index - 1) % 3
			local slot = math.floor((index - 1) / 3)
			local perShell = math.max(1, math.ceil(total / 3))
			local yUnit = 1 - 2 * ((slot + 0.5) / perShell)
			local ringR = math.sqrt(math.max(0, 1 - yUnit * yUnit))
			local theta = goldenAngle * (slot + 1)
			local pulse = 1 + 0.18 * math.sin(t * 2.2 + shell * (math.pi * 2 / 3))
			local rad = R * (0.45 + shell * 0.34) * pulse
			local dir = (shell % 2 == 0) and 1 or -1
			local localPt = Vector3.new(math.cos(theta) * ringR, yUnit, math.sin(theta) * ringR) * rad
			local rotCF = CFrame.Angles(t * 0.3 * dir, t * 0.85 * dir, t * 0.2 * dir)
			return Vector3.new(0, H, 0) + rotCF:VectorToWorldSpace(localPt)

		elseif patternId == "Wings" then
			local side = (index % 2 == 0) and -1 or 1
			local halfIdx = math.floor((index - 1) / 2)
			local halfTotal = math.max(1, math.ceil(total / 2))
			local row = halfIdx % 3
			local cols = math.max(1, math.ceil(halfTotal / 3))
			local u = (math.floor(halfIdx / 3) + 0.5) / cols
			local span = math.max(9, R * 0.95)
			local flap = math.sin(t * 2.3 - u * 1.15) * 0.48
			local arch = math.sin(u * math.pi * 0.88) * (span * 0.55)
			local wx = side * (2.6 + u * span) * math.cos(flap)
			local wy = (H * 0.35) + 1.5 + arch - row * (span * 0.13) + math.sin(flap) * u * span * 0.42
			local wz = 2.6 + u * (span * 0.26) + math.abs(math.sin(flap)) * u * 3.2 + row * 0.9
			return yawCF:VectorToWorldSpace(Vector3.new(wx, wy, wz))

		elseif patternId == "SwordHalo" then
			local arcU = frac - 0.5
			local theta = arcU * math.pi * 1.18
			local rad = math.max(8, R * 0.72)
			local wave = math.sin(t * 2.6 + frac * 10) * 1.1
			local sx = math.sin(theta) * rad
			local sy = H + 4 + math.cos(theta) * (rad * 0.78) + wave
			local sz = 5.5 + math.abs(arcU) * 6 + math.cos(t * 2.6 + frac * 10) * 0.8
			return yawCF:VectorToWorldSpace(Vector3.new(sx, sy, sz))

		elseif patternId == "Portal" then
			local isInner = (index % 3 == 0)
			local ang = frac * math.pi * 2 + (isInner and -t * 1.8 or t * 1.1)
			local rad = isInner and (R * 0.52) or (R * 0.88)
			local wobble = math.sin(ang * 6 + t * 2) * (isInner and 0.6 or 1.4)
			local px = math.cos(ang) * (rad + wobble)
			local py = H + 5 + math.sin(ang) * (rad + wobble)
			local pz = -math.max(10, R * 0.55) + (isInner and 1.2 or 0)
			return yawCF:VectorToWorldSpace(Vector3.new(px, py, pz))

		elseif patternId == "Torus" then
			local phi = t * 0.55 + frac * math.pi * 2
			local majorR = R * 0.85
			local minorR = math.max(3, R * 0.36)
			local r = majorR + minorR * math.cos(5 * phi)
			local localPt = Vector3.new(r * math.cos(3 * phi), minorR * math.sin(5 * phi), r * math.sin(3 * phi))
			local rotCF = CFrame.Angles(t * 0.22, t * 0.38, 0)
			return Vector3.new(0, H, 0) + rotCF:VectorToWorldSpace(localPt)

		elseif patternId == "Mobius" then
			local u = t * 0.65 + frac * math.pi * 2
			local vBand = ((index % 3) - 1) * (R * 0.24)
			local halfU = u * 0.5
			local r = R * 0.88 + vBand * math.cos(halfU)
			local localPt = Vector3.new(r * math.cos(u), vBand * math.sin(halfU), r * math.sin(u))
			local rotCF = CFrame.Angles(math.rad(32), t * 0.35, math.rad(18))
			return Vector3.new(0, H + 2, 0) + rotCF:VectorToWorldSpace(localPt)

		elseif patternId == "Lorenz" then
			local n = #lorenzPts
			local f = ((frac + (t * 0.08)) % 1) * (n - 1) + 1
			local i0 = math.clamp(math.floor(f), 1, n - 1)
			local pt = lorenzPts[i0]:Lerp(lorenzPts[i0 + 1], f - i0) * (R * 1.15)
			local rotCF = CFrame.Angles(0, t * 0.25, 0)
			return Vector3.new(0, H + 4, 0) + rotCF:VectorToWorldSpace(pt)

		elseif patternId == "Tornado" then
			local u = (data.u + math.abs(t) * 0.14) % 1
			local rMin = math.max(3.5, R * 0.22)
			local rMax = math.max(rMin + 4, R * 1.35)
			local rad = rMin + (rMax - rMin) * (u ^ 1.25)
			local ang = t * (2.4 - u * 1.15) + data.angle
			local y = H - 3 + u * (V * 2.2 + 22)
			return Vector3.new(math.cos(ang) * rad, y, math.sin(ang) * rad)

		elseif patternId == "VortexWall" then
			local ang = frac * math.pi * 2 + t * 0.55
			local curl = (data.u + math.abs(t) * 0.45) % 1
			local curlAng = curl * math.pi * 1.35
			local wallR = R * 0.95 - math.sin(curlAng) * (R * 0.32)
			local y = H - 2 + (1 - math.cos(curlAng)) * (V * 1.1 + 10)
			return Vector3.new(math.cos(ang) * wallR, y, math.sin(ang) * wallR)

		elseif patternId == "Saturn" then
			local tilt = CFrame.Angles(math.rad(26), t * 0.15, math.rad(14))
			if index % 3 == 0 then
				local slot = math.floor(index / 3)
				local coreN = math.max(1, math.floor(total / 3))
				local yUnit = 1 - 2 * ((slot - 0.5) / coreN)
				local rr = math.sqrt(math.max(0, 1 - yUnit * yUnit))
				local theta = goldenAngle * slot + t * 1.1
				local pt = Vector3.new(math.cos(theta) * rr, yUnit, math.sin(theta) * rr) * (R * 0.42)
				return Vector3.new(0, H + 4, 0) + tilt:VectorToWorldSpace(pt)
			else
				local band = 0.72 + (data.u * 0.68)
				local ang = t * (1.45 - data.u * 0.5) + data.angle
				local pt = Vector3.new(math.cos(ang) * R * band, 0, math.sin(ang) * R * band)
				return Vector3.new(0, H + 4, 0) + tilt:VectorToWorldSpace(pt)
			end

		elseif patternId == "Clockwork" then
			local gear = (index - 1) % 3
			local slot = math.floor((index - 1) / 3)
			local perGear = math.max(1, math.ceil(total / 3))
			local baseAng = (slot / perGear) * math.pi * 2
			local spinDir = (gear == 1) and -1 or 1
			local ang = baseAng + t * 1.1 * spinDir
			local gearR = R * 0.58
			local teeth = (slot % 2 == 0) and (gearR * 1.16) or (gearR * 0.92)
			local offsetX = (gear - 1) * (gearR * 1.85)
			local offsetY = H + 5 + ((gear == 1) and (gearR * 0.55) or 0)
			return yawCF:VectorToWorldSpace(Vector3.new(offsetX + math.cos(ang) * teeth, offsetY + math.sin(ang) * teeth, 8))

		elseif patternId == "DNAStorm" then
			local mod = index % 5
			local rad = math.max(6, R * 0.56)
			local hSpan = V * 1.9 + 20
			local y = H - (hSpan * 0.35) + frac * hSpan
			local twist = t * 1.15 + frac * math.pi * 4
			if mod == 0 or mod == 1 then
				return Vector3.new(math.cos(twist) * rad, y, math.sin(twist) * rad)
			elseif mod == 2 or mod == 3 then
				return Vector3.new(math.cos(twist + math.pi) * rad, y, math.sin(twist + math.pi) * rad)
			else
				local rungT = (data.u * 2) - 1
				return Vector3.new(math.cos(twist) * rad * rungT, y, math.sin(twist) * rad * rungT)
			end

		elseif patternId == "Stairway" then
			local ang = frac * math.pi * 9 + t * 0.25
			local rad = math.max(8, R * 0.65)
			local y = H - 2 + frac * (V * 2.6 + 34)
			return Vector3.new(math.cos(ang) * rad, y, math.sin(ang) * rad)

		elseif patternId == "Cube" then
			local edgeIdx = ((index - 1) % 12) + 1
			local slot = math.floor((index - 1) / 12)
			local perEdge = math.max(1, math.ceil(total / 12))
			local alpha = (slot + 0.5) / perEdge
			local edge = cubeEdges[edgeIdx]
			local localPt = edge[1]:Lerp(edge[2], alpha) * (R * 0.72)
			local rotCF = CFrame.Angles(t * 0.45, t * 0.75, t * 0.3)
			return Vector3.new(0, H, 0) + rotCF:VectorToWorldSpace(localPt)

		elseif patternId == "Pyramid" then
			local edgeIdx = ((index - 1) % 8) + 1
			local slot = math.floor((index - 1) / 8)
			local perEdge = math.max(1, math.ceil(total / 8))
			local alpha = (slot + 0.5) / perEdge
			local edge = pyrEdges[edgeIdx]
			local localPt = edge[1]:Lerp(edge[2], alpha) * (R * 0.85)
			local rotCF = CFrame.Angles(0, t * 0.8, 0)
			return Vector3.new(0, H + 2, 0) + rotCF:VectorToWorldSpace(localPt)

		elseif patternId == "Meteor" then
			local ang = t * (1.35 + data.u * 1.45) + data.angle
			local rx = R * (0.65 + data.u * 0.75)
			local rz = R * (0.45 + (1 - data.u) * 0.65)
			local flat = Vector3.new(math.cos(ang) * rx, 0, math.sin(ang) * rz)
			local tilt = CFrame.Angles(data.phase, data.angle, data.u * math.pi)
			return Vector3.new(0, H, 0) + tilt:VectorToWorldSpace(flat)

		elseif patternId == "Shield" then
			local yUnit = (index - 0.5) / math.max(total, 1)
			local ringR = math.sqrt(math.max(0, 1 - yUnit * yUnit))
			local theta = goldenAngle * index + t * 0.75
			return Vector3.new(math.cos(theta) * ringR * R, H - 2 + yUnit * R, math.sin(theta) * ringR * R)

		elseif patternId == "Flower" then
			local baseAng = frac * math.pi * 2
			local ang = baseAng + t * 0.45
			local rad = math.max(3, R * (0.52 + 0.58 * math.cos(5 * baseAng + t * 0.55)))
			local y = H + math.sin(5 * baseAng + t * 1.5) * (V * 0.45 + 3)
			return Vector3.new(math.cos(ang) * rad, y, math.sin(ang) * rad)

		elseif patternId == "Chain" then
			local nodes = orbitState.chainNodes
			local n = #nodes
			if n >= 2 then
				local f = frac * (n - 1) + 1
				local i0 = math.clamp(math.floor(f), 1, n - 1)
				local basePos = nodes[i0]:Lerp(nodes[i0 + 1], f - i0)
				local waveAmp = math.min(5, 1.2 + frac * 3.5)
				local wave = Vector3.new(
					math.sin(t * 3.2 - frac * 12) * waveAmp,
					math.cos(t * 2.6 - frac * 9) * (waveAmp * 0.65),
					math.cos(t * 3.2 - frac * 12) * waveAmp
				)
				return (basePos + wave) - anchorCF.Position
			end
			return Vector3.new(0, H, 0)

		elseif patternId == "Sphere" then
			local yUnit = 1 - 2 * ((index - 0.5) / math.max(total, 1))
			local ringR = math.sqrt(math.max(0, 1 - yUnit * yUnit))
			local theta = goldenAngle * index
			local localPt = Vector3.new(math.cos(theta) * ringR, yUnit, math.sin(theta) * ringR) * R
			local rotCF = CFrame.Angles(t * 0.35, t * 0.75, 0)
			return Vector3.new(0, H, 0) + rotCF:VectorToWorldSpace(localPt)

		elseif patternId == "Atom" then
			local ringIdx = (index - 1) % 3
			local perRing = math.max(1, math.ceil(total / 3))
			local slot = math.floor((index - 1) / 3)
			local ang = t * (1.15 + ringIdx * 0.18) + (slot / perRing) * math.pi * 2
			local flatPt = Vector3.new(math.cos(ang) * R, 0, math.sin(ang) * R)
			local tiltCF = CFrame.Angles(0, ringIdx * (math.pi * 2 / 3), math.rad(58))
			return Vector3.new(0, H, 0) + tiltCF:VectorToWorldSpace(flatPt)

		elseif patternId == "Helix" then
			local strandOffset = (index % 2 == 0) and 0 or math.pi
			local rad = math.max(5, R * 0.65)
			local ang = t * 1.25 + frac * math.pi * 4 + strandOffset
			local y = H - (V * 0.8) + frac * (V * 1.8 + 18)
			return Vector3.new(math.cos(ang) * rad, y, math.sin(ang) * rad)

		elseif patternId == "Crown" then
			local rad = math.max(4, R * 0.42)
			local ang = t * 1.35 + frac * math.pi * 2
			local bob = math.sin(t * 2.5 + frac * math.pi * 4) * math.min(2.5, V * 0.18 + 0.6)
			return Vector3.new(math.cos(ang) * rad, H + 7 + bob, math.sin(ang) * rad)

		elseif patternId == "Infinity" then
			local ang = t + frac * math.pi * 2
			local span = R * 1.3
			local x = math.sin(ang) * span
			local z = math.sin(ang) * math.cos(ang) * span
			local y = H + math.cos(ang * 2) * (V * 0.45)
			return Vector3.new(x, y, z)

		elseif patternId == "Galaxy" then
			local arm = (index - 1) % 3
			local rad = math.max(4, R * (0.22 + frac * 1.25))
			local ang = t + arm * (math.pi * 2 / 3) + frac * 3.8
			local y = H + math.sin(frac * math.pi) * (V * 0.3)
			return Vector3.new(math.cos(ang) * rad, y, math.sin(ang) * rad)

		elseif patternId == "Pulse" then
			local ang = t + frac * math.pi * 2
			local wave = 0.65 + 0.42 * math.sin(t * 2.2 + frac * math.pi * 6)
			local rad = math.max(4, R * wave)
			local y = H + math.cos(t * 2.2 + frac * math.pi * 6) * (V * 0.45)
			return Vector3.new(math.cos(ang) * rad, y, math.sin(ang) * rad)

		else
			local ang = t + frac * math.pi * 2
			local rad = math.max(3, R + data.radiusJitter * 0.4)
			local y = H + math.sin(ang * 2 + data.phase) * (V * 0.35)
			return Vector3.new(math.cos(ang) * rad, y, math.sin(ang) * rad)
		end
	end
end

local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Exclude

function engine.runPickupScan(hrp, char)
	if orbitState.isScanning or orbitState.orbitedCount >= getActiveCap() then
		return
	end
	orbitState.isScanning = true

	task.spawn(function()
		if not hrp.Parent or not char.Parent then
			orbitState.isScanning = false
			return
		end

		local hrpPos = hrp.Position
		local candidates: any = {}

		if config.wholeMap then
			local descs = workspace:GetDescendants()
			for i, inst in ipairs(descs) do
				if orbitState.cleanedUp or not config.orbitActive or not char.Parent then
					orbitState.isScanning = false
					return
				end
				if inst:IsA("BasePart") and not orbitState.orbitedObjects[inst] and engine.isValidObject(inst, char) then
					local offset = inst.Position - hrpPos
					table.insert(candidates, { part = inst, distSq = offset:Dot(offset) })
				end
				if i % 500 == 0 then
					task.wait()
				end
			end

			table.sort(candidates, function(a, b)
				return a.distSq < b.distSq
			end)

			local addedAny = false
			for _, entry in ipairs(candidates) do
				if orbitState.orbitedCount >= getActiveCap() or not config.orbitActive then
					break
				end
				if entry.part.Parent and engine.isValidObject(entry.part, char) then
					if engine.addOrbitPart(entry.part) then
						orbitState.orbitedCount += 1
						addedAny = true
					end
				end
			end
			if addedAny then
				engine.rebuildOrbitList()
			end
		else
			overlapParams.FilterDescendantsInstances = { char }
			local nearby = workspace:GetPartBoundsInRadius(hrpPos, config.pickupRadius, overlapParams)
			local addedAny = false
			for _, inst in ipairs(nearby) do
				if orbitState.orbitedCount >= getActiveCap() or not config.orbitActive then
					break
				end
				if inst:IsA("BasePart") and not orbitState.orbitedObjects[inst] and engine.isValidObject(inst, char) then
					if engine.addOrbitPart(inst) then
						orbitState.orbitedCount += 1
						addedAny = true
					end
				end
			end
			if addedAny then
				engine.rebuildOrbitList()
			end
		end

		orbitState.isScanning = false
	end)
end

local builder: any = {}

function builder.mountGui(gui, name)
	local candidates: any = {}
	if gethui then
		local ok, hui = pcall(gethui)
		if ok and typeof(hui) == "Instance" then
			table.insert(candidates, hui)
		end
	end
	table.insert(candidates, coreGui)
	table.insert(candidates, playerGui)

	for _, parent in ipairs(candidates) do
		local okClean = pcall(function()
			local old = parent:FindFirstChild(name)
			if old then old:Destroy() end
		end)
		if okClean then
			local okMount = pcall(function() gui.Parent = parent end)
			if okMount and gui.Parent == parent then
				return parent
			end
		end
	end
	gui.Parent = playerGui
	return playerGui
end

function builder.addStroke(obj, colorOrKey, thickness)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
	if type(colorOrKey) == "string" then
		bindProp(s, "Color", colorOrKey)
	else
		s.Color = colorOrKey
	end
	return s
end

function builder.addFrameGrad(obj, k1, k2, rot)
	obj.BackgroundColor3 = Color3.new(1, 1, 1)
	local g = Instance.new("UIGradient")
	g.Rotation = rot or 90
	g.Parent = obj
	bindGrad(g, k1, k2)
	return g
end

function builder.makeDraggable(handle, target)
	local dragging, dragStart, startPos, desiredPos
	trackConn(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			ui.isDraggingWindow = true
			dragStart = input.Position
			startPos = target.Position
			desiredPos = target.Position
		end
	end))
	trackConn(userInputService.InputEnded:Connect(function(input)
		if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and dragging then
			dragging = false
			task.defer(function() ui.isDraggingWindow = false end)
		end
	end))
	trackConn(userInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			desiredPos = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	trackConn(runService.RenderStepped:Connect(function(dt)
		if not desiredPos then return end
		target.Position = target.Position:Lerp(desiredPos, 1 - math.exp(-dt * 26))
		if not dragging and math.abs(target.Position.X.Offset - desiredPos.X.Offset) < 0.35 and math.abs(target.Position.Y.Offset - desiredPos.Y.Offset) < 0.35 then
			target.Position = desiredPos
			desiredPos = nil
		end
	end))
end

local function getBtnColors(mode)
	if mode == "primary" then
		return theme.priBg, theme.priHover, theme.priBorder, theme.accent:Lerp(Color3.new(1, 1, 1), 0.35)
	elseif mode == "danger" then
		return theme.warnBg, theme.warnHover, theme.warnBorder, Color3.fromRGB(238, 138, 158)
	end
	return theme.btnBg, theme.btnHover, theme.borderSoft, theme.accent
end

function builder.makeBtn(parent, name, text, x, y, w, h, mode, onClick, textSize)
	mode = mode or "normal"
	local bg, _, strokeCol = getBtnColors(mode)
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = text
	b.Size = UDim2.fromOffset(w, h)
	b.Position = UDim2.fromOffset(x, y)
	b.BackgroundColor3 = bg
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.TextColor3 = theme.textMain
	b.Font = uiFont
	b.TextSize = textSize or 14
	b.ZIndex = 3
	b.Parent = parent

	local st = builder.addStroke(b, strokeCol, 1)
	local ti = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	b.MouseEnter:Connect(function()
		if b:GetAttribute("Selected") then return end
		local _, hovBg, _, hovSt = getBtnColors(mode)
		tweenService:Create(b, ti, { BackgroundColor3 = hovBg }):Play()
		if not b:GetAttribute("CustomStroke") then
			tweenService:Create(st, ti, { Color = hovSt }):Play()
		end
	end)
	b.MouseLeave:Connect(function()
		if b:GetAttribute("Selected") then return end
		local restBg, _, restSt = getBtnColors(mode)
		tweenService:Create(b, ti, { BackgroundColor3 = restBg }):Play()
		if not b:GetAttribute("CustomStroke") then
			tweenService:Create(st, ti, { Color = restSt }):Play()
		end
	end)
	if onClick then
		b.MouseButton1Click:Connect(onClick)
	end

	table.insert(ui.themedButtons, { btn = b, stroke = st, mode = mode })
	return b, st
end

onThemeUpdate(function(instant)
	local ti = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for i = #ui.themedButtons, 1, -1 do
		local item = ui.themedButtons[i]
		if not item.btn or not item.btn.Parent then
			table.remove(ui.themedButtons, i)
		else
			local isSel = item.btn:GetAttribute("Selected")
			local bg, _, stCol = getBtnColors(isSel and "primary" or item.mode)
			if isSel then stCol = theme.accent end
			if instant then
				item.btn.BackgroundColor3 = bg
				if not item.btn:GetAttribute("CustomStroke") then item.stroke.Color = stCol end
			else
				tweenService:Create(item.btn, ti, { BackgroundColor3 = bg }):Play()
				if not item.btn:GetAttribute("CustomStroke") then
					tweenService:Create(item.stroke, ti, { Color = stCol }):Play()
				end
			end
		end
	end
end)

function builder.makeToggleBtn(parent, name, labelText, x, y, w, h, initial, onToggle)
	local state = initial
	local b, st = builder.makeBtn(parent, name, labelText .. (state and ": ON" or ": OFF"), x, y, w, h, "normal", nil, 13)
	b.TextXAlignment = Enum.TextXAlignment.Left

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 32)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = b

	local sq = Instance.new("Frame")
	sq.Name = "CheckBox"
	sq.AnchorPoint = Vector2.new(0, 0.5)
	sq.Size = UDim2.fromOffset(13, 13)
	sq.Position = UDim2.new(0, -22, 0.5, 0)
	sq.BorderSizePixel = 0
	sq.ZIndex = 5
	sq.BackgroundColor3 = state and theme.accent or theme.insetBg
	sq.Parent = b
	builder.addStroke(sq, "accent", 1)

	local function setVisual(val, instant)
		state = val
		b.Text = labelText .. (state and ": ON" or ": OFF")
		local target = state and theme.accent or theme.insetBg
		if instant then
			sq.BackgroundColor3 = target
		else
			tweenService:Create(sq, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = target }):Play()
		end
	end

	b.MouseButton1Click:Connect(function()
		setVisual(not state, false)
		if onToggle then onToggle(state) end
	end)

	onThemeUpdate(function(instant)
		setVisual(state, instant)
	end)

	return b, setVisual, st
end

function builder.makeLabel(parent, name, text, x, y, w, h, colorOrKey, size)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.Text = text
	l.Size = UDim2.fromOffset(w, h)
	l.Position = UDim2.fromOffset(x, y)
	l.BackgroundTransparency = 1
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Font = uiFont
	l.TextSize = size or 13
	l.ZIndex = 3
	l.Parent = parent
	if type(colorOrKey) == "string" then
		bindProp(l, "TextColor3", colorOrKey)
	else
		l.TextColor3 = colorOrKey or theme.textSoft
	end
	return l
end

function builder.makeBox(parent, name, defaultText, placeholder, x, y, w, h, textSize)
	local tb = Instance.new("TextBox")
	tb.Name = name
	tb.Text = defaultText
	tb.PlaceholderText = placeholder
	tb.ClearTextOnFocus = false
	tb.Size = UDim2.fromOffset(w, h)
	tb.Position = UDim2.fromOffset(x, y)
	tb.TextColor3 = theme.textMain
	tb.PlaceholderColor3 = Color3.fromRGB(108, 124, 148)
	tb.TextXAlignment = Enum.TextXAlignment.Left
	tb.BorderSizePixel = 0
	tb.Font = uiFont
	tb.TextSize = textSize or 13
	tb.ZIndex = 3
	tb.Parent = parent
	bindProp(tb, "BackgroundColor3", "insetBg")
	local st = builder.addStroke(tb, "borderSoft", 1)

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = tb

	local ti = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	tb.Focused:Connect(function() tweenService:Create(st, ti, { Color = theme.accent }):Play() end)
	tb.FocusLost:Connect(function() tweenService:Create(st, ti, { Color = theme.borderSoft }):Play() end)
	return tb
end

function builder.makeGroup(parent, title, x, y, w, h)
	local box = Instance.new("Frame")
	box.Name = title .. "Group"
	box.Size = UDim2.fromOffset(w, h)
	box.Position = UDim2.fromOffset(x, y)
	box.BorderSizePixel = 0
	box.ZIndex = 2
	box.Parent = parent
	bindProp(box, "BackgroundColor3", "groupBg")
	builder.addStroke(box, "borderSoft", 1)

	local notch = Instance.new("TextLabel")
	notch.Text = title
	notch.Size = UDim2.fromOffset(0, 18)
	notch.AutomaticSize = Enum.AutomaticSize.X
	notch.Position = UDim2.fromOffset(10, -9)
	notch.BorderSizePixel = 0
	notch.Font = uiFont
	notch.TextSize = 13
	notch.ZIndex = 5
	notch.Parent = box
	bindProp(notch, "BackgroundColor3", "pageBg")
	bindProp(notch, "TextColor3", "textTitle")

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	pad.Parent = notch
	return box
end

function builder.makeSlider(parent, labelText, x, y, w, minVal, maxVal, step, initial, suffix, onChange)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromOffset(w, 42)
	wrap.Position = UDim2.fromOffset(x, y)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = 3
	wrap.Parent = parent

	builder.makeLabel(wrap, "Lbl", labelText, 0, 0, math.floor(w * 0.66), 16, "textSoft", 12)
	local valLbl = builder.makeLabel(wrap, "Val", "", math.floor(w * 0.66), 0, w - math.floor(w * 0.66), 16, "accent", 12)
	valLbl.TextXAlignment = Enum.TextXAlignment.Right

	local hit = Instance.new("TextButton")
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.Size = UDim2.fromOffset(w, 20)
	hit.Position = UDim2.fromOffset(0, 18)
	hit.BackgroundTransparency = 1
	hit.ZIndex = 4
	hit.Parent = wrap

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, 0, 0, 11)
	track.Position = UDim2.new(0, 0, 0.5, -5)
	track.BorderSizePixel = 0
	track.ZIndex = 3
	track.Parent = hit
	bindProp(track, "BackgroundColor3", "insetBg")
	builder.addStroke(track, "borderSoft", 1)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BorderSizePixel = 0
	fill.ZIndex = 4
	fill.Parent = track
	builder.addFrameGrad(fill, "accentDim", "accent", 0)

	local isInt = (step >= 1)

	local function applyVal(raw, fire)
		local snapped = math.floor((raw - minVal) / step + 0.5) * step + minVal
		local clamped = math.clamp(snapped, minVal, maxVal)
		local frac = (clamped - minVal) / (maxVal - minVal)
		fill.Size = UDim2.fromScale(frac, 1)
		valLbl.Text = (isInt and tostring(math.floor(clamped + 0.5)) or string.format("%.1f", clamped)) .. (suffix or "")
		if fire and onChange then
			onChange(clamped)
		end
	end

	local sliding = false
	local function updateFromMouse()
		local sg = track:FindFirstAncestorOfClass("ScreenGui")
		local inset = (sg and sg.IgnoreGuiInset) and Vector2.zero or guiService:GetGuiInset()
		local mx = userInputService:GetMouseLocation().X - inset.X
		local frac = math.clamp((mx - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		applyVal(minVal + frac * (maxVal - minVal), true)
	end

	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			ui.isDraggingWindow = true
			updateFromMouse()
		end
	end)
	trackConn(userInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromMouse()
		end
	end))
	trackConn(userInputService.InputEnded:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			sliding = false
			task.defer(function() ui.isDraggingWindow = false end)
		end
	end))

	applyVal(initial, false)
	return applyVal, valLbl
end

local function cleanupAll()
	if orbitState.cleanedUp then return end
	orbitState.cleanedUp = true
	config.orbitActive = false
	engine.releaseAll(false, nil, 0)
	table.clear(orbitState.ignoreUntil)
	for _, conn in ipairs(orbitState.conns) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(orbitState.conns)
	if ui.screenGui and ui.screenGui.Parent then ui.screenGui:Destroy() end
	if ui.toastGui and ui.toastGui.Parent then ui.toastGui:Destroy() end
end

if getgenv then
	getgenv()._CleanupDisasterOrbit = cleanupAll
end

local function initToasts()
	local toastGui = Instance.new("ScreenGui")
	toastGui.Name = "DisasterOrbitWhamoToasts"
	toastGui.ResetOnSpawn = false
	toastGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	toastGui.DisplayOrder = 50
	builder.mountGui(toastGui, "DisasterOrbitWhamoToasts")
	ui.toastGui = toastGui

	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(1, 0)
	holder.Position = UDim2.new(1, -14, 0, 48)
	holder.Size = UDim2.fromOffset(264, 300)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 60
	holder.Parent = toastGui

	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 6)
	lay.HorizontalAlignment = Enum.HorizontalAlignment.Right
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = holder

	local order, active = 0, {}

	ui.notify = function(titleStr, bodyStr, kind)
		if not holder or not holder.Parent then return end
		order += 1
		while #active >= 4 do
			local oldest = table.remove(active, 1)
			if oldest and oldest.Parent then oldest:Destroy() end
		end

		local stripeCol = theme.accent
		if kind == "ok" then stripeCol = theme.okGreen
		elseif kind == "warn" then stripeCol = theme.warnYellow
		elseif kind == "error" then stripeCol = theme.errRed end

		local wrap = Instance.new("Frame")
		wrap.LayoutOrder = order
		wrap.Size = UDim2.fromOffset(260, 52)
		wrap.BackgroundTransparency = 1
		wrap.ClipsDescendants = true
		wrap.ZIndex = 61
		wrap.Parent = holder

		local card = Instance.new("TextButton")
		card.Text = ""
		card.AutoButtonColor = false
		card.Size = UDim2.fromOffset(260, 52)
		card.Position = UDim2.fromOffset(275, 0)
		card.BorderSizePixel = 0
		card.BackgroundColor3 = theme.shellTop
		card.ZIndex = 62
		card.Parent = wrap
		builder.addStroke(card, theme.borderSoft, 1)

		local stripe = Instance.new("Frame")
		stripe.Size = UDim2.new(0, 3, 1, 0)
		stripe.BorderSizePixel = 0
		stripe.BackgroundColor3 = stripeCol
		stripe.ZIndex = 63
		stripe.Parent = card

		local tLbl = builder.makeLabel(card, "T", titleStr, 10, 5, 242, 16, stripeCol, 12)
		tLbl.ZIndex = 63
		local bLbl = builder.makeLabel(card, "B", bodyStr, 10, 23, 242, 24, theme.textMain, 11)
		bLbl.TextWrapped = true
		bLbl.TextYAlignment = Enum.TextYAlignment.Top
		bLbl.ZIndex = 63

		table.insert(active, wrap)
		tweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, 0) }):Play()

		local dismissed = false
		local function dismiss()
			if dismissed then return end
			dismissed = true
			for i, w in ipairs(active) do
				if w == wrap then table.remove(active, i); break end
			end
			if card and card.Parent then
				local tw = tweenService:Create(card, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(275, 0) })
				tw:Play()
				tw.Completed:Connect(function()
					if wrap and wrap.Parent then wrap:Destroy() end
				end)
			elseif wrap and wrap.Parent then
				wrap:Destroy()
			end
		end

		card.MouseButton1Click:Connect(dismiss)
		task.delay(3.2, dismiss)
	end
end

local function initMainWindow()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "DisasterOrbitWhamoUI"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	builder.mountGui(screenGui, "DisasterOrbitWhamoUI")
	ui.screenGui = screenGui

	local fullSize = UDim2.fromOffset(640, 396)
	local miniSize = UDim2.fromOffset(640, 46)

	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	mainFrame.Active = true
	mainFrame.Size = fullSize
	mainFrame.Position = UDim2.fromScale(0.5, 0.5)
	mainFrame.BorderSizePixel = 0
	mainFrame.ClipsDescendants = true
	mainFrame.Parent = screenGui
	builder.addFrameGrad(mainFrame, "shellTop", "shellBot")
	builder.addStroke(mainFrame, "borderDark", 2)
	ui.mainFrame = mainFrame

	local menuScale = Instance.new("UIScale")
	menuScale.Scale = 0.94
	menuScale.Parent = mainFrame
	tweenService:Create(menuScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = ui.uiScale }):Play()
	ui.menuScale = menuScale

	local rim = Instance.new("Frame")
	rim.Size = UDim2.new(1, -2, 1, -2)
	rim.Position = UDim2.fromOffset(1, 1)
	rim.BackgroundTransparency = 1
	rim.Parent = mainFrame
	builder.addStroke(rim, "borderSoft", 1)

	local topAcc = Instance.new("Frame")
	topAcc.Size = UDim2.new(1, -2, 0, 2)
	topAcc.Position = UDim2.fromOffset(1, 1)
	topAcc.BorderSizePixel = 0
	topAcc.ZIndex = 6
	topAcc.Parent = mainFrame
	builder.addFrameGrad(topAcc, "accentDim", "accent", 0)

	local headerBar = Instance.new("Frame")
	headerBar.Size = UDim2.new(1, 0, 0, 46)
	headerBar.BackgroundTransparency = 1
	headerBar.Active = true
	headerBar.ZIndex = 3
	headerBar.Parent = mainFrame
	builder.makeDraggable(headerBar, mainFrame)

	local headerGlow = Instance.new("Frame")
	headerGlow.Size = UDim2.fromOffset(300, 44)
	headerGlow.Position = UDim2.fromOffset(0, 2)
	headerGlow.BorderSizePixel = 0
	headerGlow.ZIndex = 1
	headerGlow.Parent = headerBar
	bindProp(headerGlow, "BackgroundColor3", "accent")
	local hgGrad = Instance.new("UIGradient")
	hgGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.80),
		NumberSequenceKeypoint.new(0.45, 0.88),
		NumberSequenceKeypoint.new(1, 1),
	})
	hgGrad.Parent = headerGlow

	local brandGroup = Instance.new("Frame")
	brandGroup.Size = UDim2.new(1, -90, 1, 0)
	brandGroup.Position = UDim2.fromOffset(14, 0)
	brandGroup.BackgroundTransparency = 1
	brandGroup.ZIndex = 3
	brandGroup.Parent = headerBar
	local bLay = Instance.new("UIListLayout")
	bLay.FillDirection = Enum.FillDirection.Horizontal
	bLay.VerticalAlignment = Enum.VerticalAlignment.Center
	bLay.SortOrder = Enum.SortOrder.LayoutOrder
	bLay.Padding = UDim.new(0, 10)
	bLay.Parent = brandGroup

	local bBar = Instance.new("Frame")
	bBar.LayoutOrder = 1
	bBar.Size = UDim2.fromOffset(4, 20)
	bBar.BorderSizePixel = 0
	bBar.ZIndex = 3
	bBar.Parent = brandGroup
	builder.addFrameGrad(bBar, "textMain", "accent", 90)

	local titleWrap = Instance.new("Frame")
	titleWrap.LayoutOrder = 2
	titleWrap.Size = UDim2.fromOffset(0, 28)
	titleWrap.AutomaticSize = Enum.AutomaticSize.X
	titleWrap.BackgroundTransparency = 1
	titleWrap.Parent = brandGroup

	local titleGlow = Instance.new("TextLabel")
	titleGlow.Text = "SHALL'SPLOIT"
	titleGlow.Size = UDim2.fromOffset(0, 28)
	titleGlow.AutomaticSize = Enum.AutomaticSize.X
	titleGlow.Position = UDim2.fromOffset(0, 1)
	titleGlow.BackgroundTransparency = 1
	titleGlow.Font = brandFont
	titleGlow.TextSize = 21
	titleGlow.TextTransparency = 0.56
	titleGlow.ZIndex = 1
	titleGlow.Parent = titleWrap
	bindProp(titleGlow, "TextColor3", "accent")
	local tgStroke = Instance.new("UIStroke")
	tgStroke.Thickness = 2.8
	tgStroke.Transparency = 0.60
	tgStroke.Parent = titleGlow
	bindProp(tgStroke, "Color", "accent")

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Text = "SHALL'SPLOIT"
	titleLbl.Size = UDim2.fromOffset(0, 28)
	titleLbl.AutomaticSize = Enum.AutomaticSize.X
	titleLbl.BackgroundTransparency = 1
	titleLbl.Font = brandFont
	titleLbl.TextSize = 21
	titleLbl.TextColor3 = Color3.new(1, 1, 1)
	titleLbl.ZIndex = 3
	titleLbl.Parent = titleWrap

	local tGrad = Instance.new("UIGradient")
	tGrad.Rotation = 18
	tGrad.Parent = titleLbl
	local function syncTitleGrad()
		local bright = theme.accent:Lerp(Color3.new(1, 1, 1), 0.72)
		tGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, theme.accent),
			ColorSequenceKeypoint.new(0.35, bright),
			ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(0.65, bright),
			ColorSequenceKeypoint.new(1, theme.accent),
		})
	end
	syncTitleGrad()
	onThemeUpdate(syncTitleGrad)

	local tStroke = Instance.new("UIStroke")
	tStroke.Color = Color3.fromRGB(6, 10, 20)
	tStroke.Thickness = 1.4
	tStroke.Transparency = 0.16
	tStroke.Parent = titleLbl

	local lastShim = 0
	trackConn(runService.RenderStepped:Connect(function()
		if not mainFrame.Visible then return end
		local t = os.clock()
		if (t - lastShim) < 0.033 then return end
		lastShim = t
		tGrad.Offset = Vector2.new(math.sin(t * 1.9) * 0.68, 0)
		tgStroke.Transparency = 0.56 + math.sin(t * 2.6) * 0.14
	end))

	local suitePill = Instance.new("Frame")
	suitePill.LayoutOrder = 3
	suitePill.Size = UDim2.fromOffset(0, 20)
	suitePill.AutomaticSize = Enum.AutomaticSize.X
	suitePill.BorderSizePixel = 0
	suitePill.ZIndex = 3
	suitePill.Parent = brandGroup
	bindProp(suitePill, "BackgroundColor3", "insetBg")
	builder.addStroke(suitePill, "borderSoft", 1)
	local spPad = Instance.new("UIPadding")
	spPad.PaddingLeft = UDim.new(0, 7)
	spPad.PaddingRight = UDim.new(0, 7)
	spPad.Parent = suitePill
	local spLbl = Instance.new("TextLabel")
	spLbl.Text = "GRAVITY | SUITE"
	spLbl.Size = UDim2.fromOffset(0, 20)
	spLbl.AutomaticSize = Enum.AutomaticSize.X
	spLbl.BackgroundTransparency = 1
	spLbl.Font = uiFont
	spLbl.TextSize = 11
	spLbl.Parent = suitePill
	bindProp(spLbl, "TextColor3", "accent")
	ui.refs.spLbl = spLbl

	local minimized = false
	local minBtn
	minBtn = builder.makeBtn(headerBar, "MinBtn", "-", 572, 11, 26, 24, "normal", function()
		minimized = not minimized
		minBtn.Text = minimized and "+" or "-"
		tweenService:Create(mainFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = minimized and miniSize or fullSize,
		}):Play()
	end, 15)

	builder.makeBtn(headerBar, "CloseBtn", "x", 604, 11, 26, 24, "danger", cleanupAll, 14)

	local hdrDiv = Instance.new("Frame")
	hdrDiv.Size = UDim2.new(1, -20, 0, 1)
	hdrDiv.Position = UDim2.fromOffset(10, 46)
	hdrDiv.BackgroundTransparency = 0.35
	hdrDiv.BorderSizePixel = 0
	hdrDiv.ZIndex = 3
	hdrDiv.Parent = mainFrame
	bindProp(hdrDiv, "BackgroundColor3", "borderSoft")

	local sideNav = Instance.new("Frame")
	sideNav.Size = UDim2.fromOffset(118, 332)
	sideNav.Position = UDim2.fromOffset(10, 54)
	sideNav.BorderSizePixel = 0
	sideNav.ZIndex = 3
	sideNav.Parent = mainFrame
	bindProp(sideNav, "BackgroundColor3", "insetBg")
	builder.addStroke(sideNav, "borderSoft", 1)

	local navHdr = builder.makeLabel(sideNav, "NavHdr", "MENU", 10, 6, 98, 16, "accent", 12)
	navHdr.ZIndex = 4

	local pagesFrame = Instance.new("Frame")
	pagesFrame.Size = UDim2.fromOffset(494, 332)
	pagesFrame.Position = UDim2.fromOffset(136, 54)
	pagesFrame.BorderSizePixel = 0
	pagesFrame.ZIndex = 2
	pagesFrame.Parent = mainFrame
	bindProp(pagesFrame, "BackgroundColor3", "pageBg")
	builder.addStroke(pagesFrame, "borderSoft", 1)

	local sheetLine = Instance.new("Frame")
	sheetLine.Size = UDim2.new(1, 0, 0, 1)
	sheetLine.BackgroundTransparency = 0.25
	sheetLine.BorderSizePixel = 0
	sheetLine.ZIndex = 3
	sheetLine.Parent = pagesFrame
	bindProp(sheetLine, "BackgroundColor3", "accent")

	ui.switchTab = function(targetName, instant)
		ui.activeTab = targetName
		if targetName == "Target" and ui.refreshPlayerList then
			ui.refreshPlayerList()
		end
		local ti = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		for name, t in pairs(ui.tabDefs) do
			local active = (name == targetName)
			local bgCol = active and theme.pageBg or theme.groupBg
			local txtCol = active and theme.textMain or theme.textSoft
			local stCol = active and theme.accent or theme.borderSoft
			t.btn:SetAttribute("ActiveTab", active)
			t.bar.Visible = active
			if instant then
				t.btn.BackgroundColor3 = bgCol
				t.btn.TextColor3 = txtCol
				t.stroke.Color = stCol
			else
				tweenService:Create(t.btn, ti, { BackgroundColor3 = bgCol, TextColor3 = txtCol }):Play()
				tweenService:Create(t.stroke, ti, { Color = stCol }):Play()
			end
			if ui.pageFrames[name] then
				ui.pageFrames[name].Visible = active
			end
		end
	end
	onThemeUpdate(function(instant) ui.switchTab(ui.activeTab, instant) end)

	local tabNames = { "Control", "Patterns", "Target", "Tuning", "Settings" }
	local hovTi = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	for i, name in ipairs(tabNames) do
		local t = Instance.new("TextButton")
		t.Name = name .. "Tab"
		t.Text = name
		t.Size = UDim2.fromOffset(106, 36)
		t.Position = UDim2.fromOffset(6, 26 + (i - 1) * 42)
		t.BackgroundColor3 = theme.groupBg
		t.AutoButtonColor = false
		t.TextColor3 = theme.textSoft
		t.BorderSizePixel = 0
		t.Font = uiFont
		t.TextSize = 14
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.ZIndex = 4
		t.Parent = sideNav

		local tPad = Instance.new("UIPadding")
		tPad.PaddingLeft = UDim.new(0, 12)
		tPad.Parent = t
		local st = builder.addStroke(t, theme.borderSoft, 1)

		local bar = Instance.new("Frame")
		bar.Size = UDim2.new(0, 3, 1, 0)
		bar.Position = UDim2.fromOffset(-12, 0)
		bar.BorderSizePixel = 0
		bar.Visible = false
		bar.ZIndex = 5
		bar.Parent = t
		bindProp(bar, "BackgroundColor3", "accent")

		t.MouseEnter:Connect(function()
			if t:GetAttribute("ActiveTab") then return end
			tweenService:Create(t, hovTi, { BackgroundColor3 = theme.btnHover, TextColor3 = theme.textMain }):Play()
			tweenService:Create(st, hovTi, { Color = theme.accent }):Play()
		end)
		t.MouseLeave:Connect(function()
			if t:GetAttribute("ActiveTab") then return end
			tweenService:Create(t, hovTi, { BackgroundColor3 = theme.groupBg, TextColor3 = theme.textSoft }):Play()
			tweenService:Create(st, hovTi, { Color = theme.borderSoft }):Play()
		end)

		local page = Instance.new("Frame")
		page.Name = name .. "Page"
		page.Size = UDim2.fromScale(1, 1)
		page.BackgroundTransparency = 1
		page.Visible = false
		page.ZIndex = 2
		page.Parent = pagesFrame

		ui.tabDefs[name] = { btn = t, stroke = st, bar = bar }
		ui.pageFrames[name] = page
		t.MouseButton1Click:Connect(function() ui.switchTab(name, false) end)
	end

	local sideStats = Instance.new("Frame")
	sideStats.Size = UDim2.fromOffset(106, 82)
	sideStats.Position = UDim2.fromOffset(6, 244)
	sideStats.BorderSizePixel = 0
	sideStats.ZIndex = 4
	sideStats.Parent = sideNav
	bindProp(sideStats, "BackgroundColor3", "groupBg")
	builder.addStroke(sideStats, "borderSoft", 1)

	local sT = builder.makeLabel(sideStats, "ST", "LIVE STATS", 6, 4, 94, 15, "accent", 11)
	sT.ZIndex = 5
	ui.refs.sideCountLbl = builder.makeLabel(sideStats, "SC", "Parts: 0/INF", 6, 22, 94, 15, theme.textMain, 11)
	ui.refs.sideCountLbl.ZIndex = 5
	ui.refs.sideMassLbl = builder.makeLabel(sideStats, "SM", "Mass: 0", 6, 40, 94, 15, "okGreen", 11)
	ui.refs.sideMassLbl.ZIndex = 5
	ui.refs.sideAnchorLbl = builder.makeLabel(sideStats, "SA", "At: Self", 6, 58, 94, 15, "textSoft", 11)
	ui.refs.sideAnchorLbl.TextTruncate = Enum.TextTruncate.AtEnd
	ui.refs.sideAnchorLbl.ZIndex = 5
end

ui.syncHeaderAndSliderLabels = function()
	if ui.refs.spLbl then
		ui.refs.spLbl.Text = config.uncapped and "GRAVITY | SUITE" or ("CAP: " .. tostring(config.maxOrbits))
	end
	if ui.refs.maxOrbitsValLbl then
		ui.refs.maxOrbitsValLbl.Text = config.uncapped and "INF" or tostring(config.maxOrbits)
	end
	if ui.refs.pickupRadValLbl then
		ui.refs.pickupRadValLbl.Text = config.wholeMap and "MAP" or (tostring(config.pickupRadius) .. " st")
	end
end

local function initControlTab()
	local page = ui.pageFrames.Control
	local modeGroup = builder.makeGroup(page, "Engine & Toggles", 10, 16, 232, 306)
	local actGroup = builder.makeGroup(page, "Status & Whamo Powers", 252, 16, 232, 306)

	local _, setActive = builder.makeToggleBtn(modeGroup, "TActive", "Orbit", 10, 16, 212, 32, config.orbitActive, function(v)
		config.orbitActive = v
		if not v then
			engine.releaseAll(false, nil, 0)
			ui.notify("Orbit Paused", "All parts released cleanly.", "warn")
		else
			table.clear(orbitState.ignoreUntil)
			orbitState.forceScan = true
			ui.notify("Orbit Active", "Collecting loose parts...", "ok")
		end
	end)
	ui.setters.active = setActive

	local _, setUncap = builder.makeToggleBtn(modeGroup, "TUncap", "Uncapped", 10, 54, 212, 32, config.uncapped, function(v)
		config.uncapped = v
		ui.syncHeaderAndSliderLabels()
		if v then
			orbitState.forceScan = true
			ui.notify("Limit Uncapped", "Collecting ALL loose parts.", "ok")
		else
			engine.trimExcessOrbits()
			ui.notify("Cap Enabled", "Limited to " .. tostring(config.maxOrbits) .. " parts.", "info")
		end
	end)
	ui.setters.uncap = setUncap

	local _, setMap = builder.makeToggleBtn(modeGroup, "TMap", "Whole Map", 10, 92, 212, 32, config.wholeMap, function(v)
		config.wholeMap = v
		ui.syncHeaderAndSliderLabels()
		if not v then
			engine.trimOutOfRadius()
			ui.notify("Radius Mode", "Only orbiting within " .. tostring(config.pickupRadius) .. " st.", "info")
		else
			orbitState.forceScan = true
			ui.notify("Whole Map ON", "Scanning entire workspace.", "ok")
		end
	end)
	ui.setters.map = setMap

	local _, setPhys = builder.makeToggleBtn(modeGroup, "TPhys", "Physics (FE)", 10, 130, 212, 32, config.physicsMode, function(v)
		config.physicsMode = v
		engine.syncSettingsLive()
		ui.notify(
			"Engine Switched",
			v and "Physics (FE Sync) ON — replicates on owned parts." or "Local CFrame ON — smooth client-only visuals.",
			"info"
		)
	end)
	ui.setters.phys = setPhys

	local _, setColl = builder.makeToggleBtn(modeGroup, "TColl", "No-Collide", 10, 168, 212, 32, config.noCollide, function(v)
		config.noCollide = v
		engine.syncSettingsLive()
	end)
	ui.setters.coll = setColl

	local _, setSpin = builder.makeToggleBtn(modeGroup, "TSpin", "Spin Parts", 10, 206, 212, 32, config.spinParts, function(v)
		config.spinParts = v
		engine.syncSettingsLive()
	end)
	ui.setters.spin = setSpin

	local _, setFlash = builder.makeToggleBtn(modeGroup, "TFlash", "Pickup Flash", 10, 244, 212, 32, config.flashOnPickup, function(v)
		config.flashOnPickup = v
	end)
	ui.setters.flash = setFlash

	local statusCard = Instance.new("Frame")
	statusCard.Size = UDim2.fromOffset(212, 82)
	statusCard.Position = UDim2.fromOffset(10, 16)
	statusCard.BorderSizePixel = 0
	statusCard.ZIndex = 3
	statusCard.Parent = actGroup
	bindProp(statusCard, "BackgroundColor3", "insetBg")
	builder.addStroke(statusCard, "borderSoft", 1)

	ui.refs.statusPatternLbl = builder.makeLabel(statusCard, "SP", "Form: 4D Tesseract", 8, 6, 196, 16, "accent", 12)
	ui.refs.statusPatternLbl.ZIndex = 4
	ui.refs.statusEngineLbl = builder.makeLabel(statusCard, "SE", "Engine: Physics (FE)", 8, 24, 196, 16, theme.textMain, 12)
	ui.refs.statusEngineLbl.ZIndex = 4
	ui.refs.statusCountLbl = builder.makeLabel(statusCard, "SC", "Orbiting: 0 / INF", 8, 42, 196, 16, "textSoft", 12)
	ui.refs.statusCountLbl.ZIndex = 4
	ui.refs.statusStateLbl = builder.makeLabel(statusCard, "SS", "State: Running", 8, 60, 196, 16, "okGreen", 12)
	ui.refs.statusStateLbl.ZIndex = 4

	builder.makeBtn(actGroup, "SupernovaBtn", "Supernova [G]", 10, 108, 212, 36, "primary", powerMoves.supernova, 13)
	builder.makeBtn(actGroup, "MeteorBtn", "Meteor Strike [B]", 10, 150, 212, 34, "normal", powerMoves.meteorStrike, 13)

	builder.makeBtn(actGroup, "RailgunBtn", "Railgun [F]", 10, 190, 103, 34, "normal", function()
		powerMoves.railgun(1)
	end, 12)
	builder.makeBtn(actGroup, "VolleyBtn", "Volley x10", 119, 190, 103, 34, "normal", function()
		powerMoves.railgun(10)
	end, 12)

	builder.makeBtn(actGroup, "FreezeBtn", "Freeze [H]", 10, 230, 103, 34, "normal", powerMoves.toggleFreeze, 12)
	builder.makeBtn(actGroup, "RescanBtn", "Rescan Map", 119, 230, 103, 34, "normal", function()
		table.clear(orbitState.ignoreUntil)
		if not config.orbitActive then
			config.orbitActive = true
			ui.setters.active(true, false)
		end
		orbitState.forceScan = true
		ui.notify("Map Scan", "Scanning for loose parts...", "info")
	end, 12)

	builder.makeBtn(actGroup, "ReleaseBtn", "Release All & Pause", 10, 270, 212, 28, "danger", function()
		config.orbitActive = false
		ui.setters.active(false, false)
		engine.releaseAll(false, nil, 0)
		ui.notify("Released & Paused", "Dropped all parts cleanly.", "warn")
	end, 12)
end

local function initPatternsTab()
	local page = ui.pageFrames.Patterns
	local patGroup = builder.makeGroup(page, "Orbit Formations (30)", 10, 16, 474, 306)

	local patScroll = Instance.new("ScrollingFrame")
	patScroll.Size = UDim2.fromOffset(454, 174)
	patScroll.Position = UDim2.fromOffset(10, 16)
	patScroll.BorderSizePixel = 0
	patScroll.ScrollBarThickness = 4
	patScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	patScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	patScroll.ZIndex = 3
	patScroll.Parent = patGroup
	bindProp(patScroll, "BackgroundColor3", "insetBg")
	bindProp(patScroll, "ScrollBarImageColor3", "accent")
	builder.addStroke(patScroll, "borderSoft", 1)

	local patPad = Instance.new("UIPadding")
	patPad.PaddingTop = UDim.new(0, 6)
	patPad.PaddingBottom = UDim.new(0, 6)
	patPad.PaddingLeft = UDim.new(0, 6)
	patPad.PaddingRight = UDim.new(0, 8)
	patPad.Parent = patScroll

	local patGrid = Instance.new("UIGridLayout")
	patGrid.CellSize = UDim2.fromOffset(141, 32)
	patGrid.CellPadding = UDim2.fromOffset(6, 6)
	patGrid.SortOrder = Enum.SortOrder.LayoutOrder
	patGrid.Parent = patScroll

	local _, setMorph = builder.makeToggleBtn(patGroup, "TAutoMorph", "Auto-Morph", 10, 198, 152, 30, config.autoMorph, function(v)
		config.autoMorph = v
		orbitState.morphTimer = 0
		ui.notify("Auto-Morph", v and ("Cycling every " .. tostring(config.morphInterval) .. "s.") or "Auto-Morph paused.", "info")
	end)
	ui.setters.morph = setMorph

	local _, setSort = builder.makeToggleBtn(patGroup, "TSizeSort", "Size Sort", 168, 198, 146, 30, config.sizeSort, function(v)
		config.sizeSort = v
		engine.rebuildOrbitList()
	end)
	ui.setters.sort = setSort

	local patDescCard = Instance.new("Frame")
	patDescCard.Size = UDim2.fromOffset(454, 62)
	patDescCard.Position = UDim2.fromOffset(10, 236)
	patDescCard.BorderSizePixel = 0
	patDescCard.ZIndex = 3
	patDescCard.Parent = patGroup
	bindProp(patDescCard, "BackgroundColor3", "insetBg")
	builder.addStroke(patDescCard, "borderSoft", 1)

	local descTitle = builder.makeLabel(patDescCard, "PDT", "ACTIVE: 4D TESSERACT", 10, 6, 434, 16, "accent", 12)
	descTitle.ZIndex = 4
	local descBody = builder.makeLabel(patDescCard, "PDB", patterns[1].desc, 10, 24, 434, 34, "textSoft", 12)
	descBody.TextWrapped = true
	descBody.TextYAlignment = Enum.TextYAlignment.Top
	descBody.ZIndex = 4

	local patternBtns: any = {}

	ui.selectPattern = function(patId, silent)
		config.pattern = patId
		if patId == "Chain" then
			table.clear(orbitState.chainNodes)
		end
		local ti = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		for _, info in ipairs(patterns) do
			local entry = patternBtns[info.id]
			local sel = (info.id == patId)
			entry.btn:SetAttribute("Selected", sel)
			tweenService:Create(entry.btn, ti, { BackgroundColor3 = sel and theme.priBg or theme.btnBg }):Play()
			tweenService:Create(entry.stroke, ti, { Color = sel and theme.accent or theme.borderSoft }):Play()
			if sel then
				descTitle.Text = "ACTIVE: " .. string.upper(info.name)
				descBody.Text = info.desc
				if ui.refs.statusPatternLbl then
					ui.refs.statusPatternLbl.Text = "Form: " .. info.name
				end
				if not silent then
					ui.notify("Formation Changed", info.name .. " active.", "info")
				end
			end
		end
	end

	ui.cycleNextPattern = function()
		for i, info in ipairs(patterns) do
			if info.id == config.pattern then
				local nxt = patterns[(i % #patterns) + 1]
				ui.selectPattern(nxt.id, false)
				return
			end
		end
		ui.selectPattern(patterns[1].id, false)
	end

	builder.makeBtn(patGroup, "NextPatBtn", "Next Pattern [N]", 320, 198, 144, 30, "primary", ui.cycleNextPattern, 12)

	for i, info in ipairs(patterns) do
		local b, st = builder.makeBtn(patScroll, "Pat_" .. info.id, info.name, 0, 0, 141, 32, "normal", function()
			ui.selectPattern(info.id, false)
		end, 12)
		b.LayoutOrder = i
		b.ZIndex = 4
		patternBtns[info.id] = { btn = b, stroke = st }
	end
	ui.selectPattern(config.pattern, true)
end

local function initTargetTab()
	local page = ui.pageFrames.Target
	local anchorGroup = builder.makeGroup(page, "Anchor Mode", 10, 16, 232, 306)
	local plrGroup = builder.makeGroup(page, "Server Players", 252, 16, 232, 306)

	local anchorBtns: any = {}
	local anchorInfoLbl = builder.makeLabel(anchorGroup, "AnchorInfo", "Anchor: Self", 10, 184, 212, 38, "accent", 12)
	anchorInfoLbl.TextWrapped = true
	anchorInfoLbl.TextYAlignment = Enum.TextYAlignment.Top

	ui.setAnchorMode = function(mode, silent)
		config.anchorMode = mode
		local ti = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		for m, entry in pairs(anchorBtns) do
			local sel = (m == mode)
			entry.btn:SetAttribute("Selected", sel)
			tweenService:Create(entry.btn, ti, { BackgroundColor3 = sel and theme.priBg or theme.btnBg }):Play()
			tweenService:Create(entry.stroke, ti, { Color = sel and theme.accent or theme.borderSoft }):Play()
		end
		if mode == "Self" then
			anchorInfoLbl.Text = "Anchor: Self\nStorm follows your character."
		elseif mode == "Player" then
			anchorInfoLbl.Text = "Anchor: Player\nTarget: " .. (config.targetPlayerName or "Pick on right ->")
		elseif mode == "Mouse" then
			anchorInfoLbl.Text = "Anchor: Mouse 3D Telekinesis\nAim anywhere to move storm!"
		elseif mode == "Pinned" then
			anchorInfoLbl.Text = "Anchor: Pinned World Spot\nStorm stays locked at pin."
		end
		if not silent then
			ui.notify("Anchor Switched", "Orbit anchor set to " .. mode .. ".", "info")
		end
	end

	local anchorDefs = {
		{ id = "Self",   label = "Anchor: Self (You)" },
		{ id = "Player", label = "Anchor: Target Player" },
		{ id = "Mouse",  label = "Anchor: Mouse 3D Cursor" },
		{ id = "Pinned", label = "Anchor: Pinned World Spot" },
	}

	for i, def in ipairs(anchorDefs) do
		local b, st = builder.makeBtn(anchorGroup, "Anc_" .. def.id, def.label, 10, 18 + (i - 1) * 40, 212, 34, "normal", function()
			if def.id == "Pinned" then
				local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
				if hrp and hrp:IsA("BasePart") then
					config.pinnedCFrame = hrp.CFrame
				end
			end
			ui.setAnchorMode(def.id, false)
		end, 12)
		anchorBtns[def.id] = { btn = b, stroke = st }
	end

	local setMouseDepth = builder.makeSlider(anchorGroup, "Cursor Depth", 10, 224, 212, 12, 180, 2, config.mouseDepth, " st", function(v)
		config.mouseDepth = v
	end)
	ui.setters.mouseDepth = setMouseDepth

	builder.makeBtn(anchorGroup, "PinHereBtn", "Pin Current Position", 10, 270, 212, 28, "primary", function()
		local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:IsA("BasePart") then
			config.pinnedCFrame = hrp.CFrame
			ui.setAnchorMode("Pinned", true)
			ui.notify("Spot Pinned!", "Formation locked to your current position.", "ok")
		end
	end, 12)

	local plrScroll = Instance.new("ScrollingFrame")
	plrScroll.Size = UDim2.fromOffset(212, 240)
	plrScroll.Position = UDim2.fromOffset(10, 18)
	plrScroll.BorderSizePixel = 0
	plrScroll.ScrollBarThickness = 4
	plrScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	plrScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	plrScroll.ZIndex = 3
	plrScroll.Parent = plrGroup
	bindProp(plrScroll, "BackgroundColor3", "insetBg")
	bindProp(plrScroll, "ScrollBarImageColor3", "accent")
	builder.addStroke(plrScroll, "borderSoft", 1)

	local plrLay = Instance.new("UIListLayout")
	plrLay.Padding = UDim.new(0, 4)
	plrLay.SortOrder = Enum.SortOrder.LayoutOrder
	plrLay.Parent = plrScroll

	local plrPad = Instance.new("UIPadding")
	plrPad.PaddingTop = UDim.new(0, 5)
	plrPad.PaddingBottom = UDim.new(0, 5)
	plrPad.PaddingLeft = UDim.new(0, 5)
	plrPad.PaddingRight = UDim.new(0, 6)
	plrPad.Parent = plrScroll

	local plrRows: any = {}

	ui.refreshPlayerList = function()
		for _, r in ipairs(plrRows) do
			if r.btn then r.btn:Destroy() end
		end
		table.clear(plrRows)

		local others = {}
		for _, p in ipairs(players:GetPlayers()) do
			if p ~= localPlayer then
				table.insert(others, p)
			end
		end
		table.sort(others, function(a, b) return string.lower(a.Name) < string.lower(b.Name) end)

		if #others == 0 then
			local emptyLbl = builder.makeLabel(plrScroll, "Empty", "No other players in server.", 4, 6, 196, 22, "textSoft", 12)
			table.insert(plrRows, { btn = emptyLbl })
			return
		end

		for i, plr in ipairs(others) do
			local isSel = (config.targetPlayerName == plr.Name and config.anchorMode == "Player")
			local label = plr.DisplayName ~= plr.Name and (plr.DisplayName .. " (@" .. plr.Name .. ")") or plr.Name
			local b, st = builder.makeBtn(plrScroll, "Plr_" .. i, label, 0, 0, 196, 30, isSel and "primary" or "normal", function()
				config.targetPlayerName = plr.Name
				ui.setAnchorMode("Player", true)
				ui.refreshPlayerList()
				ui.notify("Target Locked", "Storm sent to " .. plr.Name .. "!", "ok")
			end, 12)
			b.LayoutOrder = i
			b.Size = UDim2.new(1, -2, 0, 30)
			b.TextXAlignment = Enum.TextXAlignment.Left
			b.TextTruncate = Enum.TextTruncate.AtEnd
			b.ZIndex = 4
			local pd = Instance.new("UIPadding")
			pd.PaddingLeft = UDim.new(0, 8)
			pd.Parent = b
			if isSel then
				b:SetAttribute("Selected", true)
				st.Color = theme.accent
			end
			table.insert(plrRows, { btn = b, stroke = st })
		end
	end

	builder.makeBtn(plrGroup, "RefPlrBtn", "Refresh Players", 10, 266, 212, 30, "normal", ui.refreshPlayerList, 13)
	ui.setAnchorMode("Self", true)
end

local function initTuningTab()
	local page = ui.pageFrames.Tuning
	local geoGroup = builder.makeGroup(page, "Geometry & Speed", 10, 16, 232, 306)
	local modGroup = builder.makeGroup(page, "Live Modifiers & FX", 252, 16, 232, 306)

	local setMaxOrbits, maxLbl = builder.makeSlider(geoGroup, "Max Orbits", 10, 14, 212, 1, 500, 1, config.maxOrbits, "", function(v)
		config.maxOrbits = v
		if config.uncapped then
			config.uncapped = false
			ui.setters.uncap(false, false)
		end
		ui.syncHeaderAndSliderLabels()
		engine.trimExcessOrbits()
		orbitState.forceScan = true
	end)
	ui.refs.maxOrbitsValLbl = maxLbl

	local setRadius = builder.makeSlider(geoGroup, "Orbit Radius", 10, 62, 212, 5, 160, 1, config.orbitRadius, " st", function(v)
		config.orbitRadius = v
	end)

	local setSpeed = builder.makeSlider(geoGroup, "Orbit Speed", 10, 110, 212, 0.2, 14.0, 0.2, config.orbitSpeed, " rad", function(v)
		config.orbitSpeed = v
	end)

	local setOffsetY = builder.makeSlider(geoGroup, "Height Offset", 10, 158, 212, -20, 70, 1, config.orbitOffsetY, " st", function(v)
		config.orbitOffsetY = v
	end)

	local setSpread = builder.makeSlider(geoGroup, "Height Spread", 10, 206, 212, 0, 60, 1, config.orbitHeightVariation, " st", function(v)
		config.orbitHeightVariation = v
	end)

	local setPickupRad, pickLbl = builder.makeSlider(geoGroup, "Pickup Radius", 10, 254, 212, 20, 600, 10, config.pickupRadius, " st", function(v)
		config.pickupRadius = v
		if config.wholeMap then
			config.wholeMap = false
			ui.setters.map(false, false)
		end
		ui.syncHeaderAndSliderLabels()
		engine.trimOutOfRadius()
		orbitState.forceScan = true
	end)
	ui.refs.pickupRadValLbl = pickLbl

	ui.syncHeaderAndSliderLabels()

	local _, setBreathe = builder.makeToggleBtn(modGroup, "TBreathe", "Breathe Pulse", 10, 16, 212, 30, config.breatheFX, function(v)
		config.breatheFX = v
	end)
	ui.setters.breathe = setBreathe

	local _, setGyro = builder.makeToggleBtn(modGroup, "TGyro", "3D Gyro Tumble", 10, 52, 212, 30, config.gyroTiltFX, function(v)
		config.gyroTiltFX = v
	end)
	ui.setters.gyro = setGyro

	local _, setRev = builder.makeToggleBtn(modGroup, "TRev", "Reverse Orbit", 10, 88, 212, 30, config.reverseSpin, function(v)
		config.reverseSpin = v
	end)
	ui.setters.rev = setRev

	local _, setAura = builder.makeToggleBtn(modGroup, "TAura", "Neon Aura FX", 10, 124, 212, 30, config.auraOutlines, function(v)
		config.auraOutlines = v
		engine.syncAuraOutlines()
	end)
	ui.setters.aura = setAura

	local setResp = builder.makeSlider(modGroup, "Physics Snappiness", 10, 164, 212, 10, 180, 5, config.responsiveness, "", function(v)
		config.responsiveness = v
		engine.syncSettingsLive()
	end)

	local setMorphInt = builder.makeSlider(modGroup, "Auto-Morph Speed", 10, 212, 212, 3, 25, 1, config.morphInterval, "s", function(v)
		config.morphInterval = v
	end)

	builder.makeBtn(modGroup, "ResetTuningBtn", "Reset Tuning", 10, 264, 212, 32, "normal", function()
		setMaxOrbits(150, false)
		config.maxOrbits = 150
		config.uncapped = true
		ui.setters.uncap(true, false)
		setPickupRad(150, false)
		config.pickupRadius = 150
		config.wholeMap = true
		ui.setters.map(true, false)
		ui.syncHeaderAndSliderLabels()
		setRadius(30, true)
		setSpeed(2.0, true)
		setOffsetY(5, true)
		setSpread(10, true)
		setResp(55, true)
		setMorphInt(8, true)
		setBreathe(false, false); config.breatheFX = false
		setGyro(false, false); config.gyroTiltFX = false
		setRev(false, false); config.reverseSpin = false
		setAura(false, false); config.auraOutlines = false
		engine.syncSettingsLive()
		orbitState.forceScan = true
		ui.notify("Tuning Reset", "Restored default orbit values.", "info")
	end, 13)
end

local function initSettingsTab()
	local page = ui.pageFrames.Settings
	local genGroup = builder.makeGroup(page, "Keybinds & Scale", 10, 16, 232, 306)
	local thmGroup = builder.makeGroup(page, "Cozy Midnight Theme", 252, 16, 232, 306)

	local rebindBtn
	ui.refreshBindLabel = function()
		if rebindBtn then
			rebindBtn.Text = orbitState.isBindingKey and "Press key... (ESC)" or ("Hide Key: [" .. formatKeyName(config.hideKey) .. "]")
		end
	end

	rebindBtn = builder.makeBtn(genGroup, "RebindBtn", "", 10, 16, 212, 34, "primary", function()
		orbitState.isBindingKey = true
		ui.refreshBindLabel()
	end, 13)
	ui.refreshBindLabel()

	local _, setHotkeys = builder.makeToggleBtn(genGroup, "THotkeys", "Power Hotkeys", 10, 56, 212, 30, config.hotkeysEnabled, function(v)
		config.hotkeysEnabled = v
	end)

	local keyCard = Instance.new("Frame")
	keyCard.Size = UDim2.fromOffset(212, 92)
	keyCard.Position = UDim2.fromOffset(10, 94)
	keyCard.BorderSizePixel = 0
	keyCard.ZIndex = 3
	keyCard.Parent = genGroup
	bindProp(keyCard, "BackgroundColor3", "insetBg")
	builder.addStroke(keyCard, "borderSoft", 1)

	local keyTxt = builder.makeLabel(
		keyCard, "KeyTxt",
		"[G] Supernova Implode/Boom\n[F] Railgun Shot at Cursor\n[B] Orbital Meteor Strike\n[H] Freeze / Unfreeze Time\n[N] Cycle Next Formation",
		8, 6, 196, 80, "textSoft", 11
	)
	keyTxt.TextYAlignment = Enum.TextYAlignment.Top
	keyTxt.ZIndex = 4

	local setScaleSlider = builder.makeSlider(genGroup, "UI Scale", 10, 196, 212, 100, 150, 5, config.uiScale, "%", function(pct)
		config.uiScale = pct
		ui.uiScale = pct / 100
		if ui.menuOpen and ui.menuScale then
			ui.menuScale.Scale = ui.uiScale
		end
	end)

	local presets = {
		{ name = "Ice",     col = Color3.fromRGB(122, 180, 255) },
		{ name = "Mint",    col = Color3.fromRGB(126, 232, 168) },
		{ name = "Gold",    col = Color3.fromRGB(255, 212, 118) },
		{ name = "Rose",    col = Color3.fromRGB(255, 126, 168) },
		{ name = "Violet",  col = Color3.fromRGB(186, 146, 255) },
		{ name = "Cyan",    col = Color3.fromRGB(92, 228, 238) },
		{ name = "White",   col = Color3.fromRGB(236, 244, 255) },
		{ name = "Vanilla", col = Color3.fromRGB(240, 224, 184) },
	}

	builder.makeLabel(thmGroup, "PreLbl", "Theme Presets", 10, 14, 212, 18, "textSoft", 12)
	local hexBox

	for i, p in ipairs(presets) do
		local col = (i - 1) % 2
		local row = math.floor((i - 1) / 2)
		local bx = 10 + col * 109
		local by = 36 + row * 38
		local pb, pst = builder.makeBtn(thmGroup, "Pre_" .. p.name, p.name, bx, by, 103, 32, "normal", function()
			applyTheme(p.col, false)
			if hexBox then hexBox.Text = colorToHex(p.col) end
		end, 12)
		pb.TextColor3 = p.col
		pb:SetAttribute("CustomStroke", true)
		pst.Color = p.col:Lerp(theme.borderSoft, 0.45)
	end

	builder.makeLabel(thmGroup, "HexLbl", "Custom Hex Color", 10, 196, 212, 18, "textSoft", 12)
	hexBox = builder.makeBox(thmGroup, "HexBox", config.themeHex, defaultHex, 10, 218, 134, 34, 13)
	builder.makeBtn(thmGroup, "ApplyHexBtn", "Apply", 150, 218, 72, 34, "primary", function()
		local parsed = parseHexColor(hexBox.Text)
		if parsed then
			applyTheme(parsed, false)
			hexBox.Text = colorToHex(parsed)
		else
			hexBox.Text = config.themeHex
		end
	end, 13)

	local noteLbl = builder.makeLabel(thmGroup, "NoteLbl", "Physics (FE) replicates on\nclient-owned loose debris.", 10, 260, 212, 36, "textSoft", 11)
	noteLbl.TextWrapped = true
	noteLbl.TextYAlignment = Enum.TextYAlignment.Top

	builder.makeBtn(genGroup, "ResetAllBtn", "Reset All Defaults", 10, 256, 212, 36, "normal", function()
		config.hideKey = Enum.KeyCode.RightShift
		ui.refreshBindLabel()
		setScaleSlider(100, true)
		applyTheme(parseHexColor(defaultHex), false)
		hexBox.Text = defaultHex
		ui.setters.active(true, false); config.orbitActive = true
		ui.setters.uncap(true, false); config.uncapped = true
		ui.setters.map(true, false); config.wholeMap = true
		ui.setters.phys(true, false); config.physicsMode = true
		ui.setters.coll(true, false); config.noCollide = true
		ui.setters.spin(true, false); config.spinParts = true
		ui.setters.flash(true, false); config.flashOnPickup = true
		ui.setters.morph(false, false); config.autoMorph = false
		ui.setters.sort(true, false); config.sizeSort = true
		setHotkeys(true, false); config.hotkeysEnabled = true
		ui.setters.breathe(false, false); config.breatheFX = false
		ui.setters.gyro(false, false); config.gyroTiltFX = false
		ui.setters.rev(false, false); config.reverseSpin = false
		ui.setters.aura(false, false); config.auraOutlines = false
		ui.setters.mouseDepth(45, true)
		ui.setAnchorMode("Self", true)
		ui.syncHeaderAndSliderLabels()
		ui.selectPattern("Tesseract", true)
		engine.syncSettingsLive()
		table.clear(orbitState.ignoreUntil)
		orbitState.frozen = false
		orbitState.specialMode = nil
		orbitState.forceScan = true
		ui.notify("Defaults Restored", "All settings, powers & theme reset.", "ok")
	end, 13)
end

initToasts()
initMainWindow()
initControlTab()
initPatternsTab()
initTargetTab()
initTuningTab()
initSettingsTab()

trackConn(userInputService.InputBegan:Connect(function(input, gp)
	if input.UserInputType ~= Enum.UserInputType.Keyboard or input.KeyCode == Enum.KeyCode.Unknown then
		return
	end
	if orbitState.isBindingKey then
		if input.KeyCode ~= Enum.KeyCode.Escape then
			config.hideKey = input.KeyCode
		end
		orbitState.isBindingKey = false
		if ui.refreshBindLabel then ui.refreshBindLabel() end
		return
	end
	if userInputService:GetFocusedTextBox() then
		return
	end
	if input.KeyCode == config.hideKey then
		ui.menuOpen = not ui.menuOpen
		ui.toggleToken += 1
		local tok = ui.toggleToken
		if ui.menuOpen then
			ui.mainFrame.Visible = true
			ui.menuScale.Scale = ui.uiScale * 0.92
			tweenService:Create(ui.menuScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = ui.uiScale }):Play()
		else
			local tw = tweenService:Create(ui.menuScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = ui.uiScale * 0.92 })
			tw:Play()
			tw.Completed:Connect(function()
				if tok == ui.toggleToken and not ui.menuOpen then
					ui.mainFrame.Visible = false
				end
			end)
		end
		return
	end

	if gp or not config.hotkeysEnabled then
		return
	end

	if input.KeyCode == Enum.KeyCode.G then
		powerMoves.supernova()
	elseif input.KeyCode == Enum.KeyCode.F then
		powerMoves.railgun(1)
	elseif input.KeyCode == Enum.KeyCode.B then
		powerMoves.meteorStrike()
	elseif input.KeyCode == Enum.KeyCode.H then
		powerMoves.toggleFreeze()
	elseif input.KeyCode == Enum.KeyCode.N then
		ui.cycleNextPattern()
	end
end))

trackConn(runService.Heartbeat:Connect(function(dt)
	local clampedDt = math.min(dt, 0.1)
	local now = os.clock()

	orbitState.uiTimer += dt
	if orbitState.uiTimer >= 0.1 then
		orbitState.uiTimer = 0
		local totalMass = 0
		for part in pairs(orbitState.orbitedObjects) do
			if part.Parent then
				totalMass += part.AssemblyMass
			end
		end
		local massInt = math.floor(totalMass)
		local capStr = config.uncapped and "INF" or tostring(config.maxOrbits)
		ui.refs.sideCountLbl.Text = "Parts: " .. tostring(orbitState.orbitedCount) .. "/" .. capStr
		ui.refs.sideMassLbl.Text = "Mass: " .. tostring(massInt)
		ui.refs.statusCountLbl.Text = "Orbiting: " .. tostring(orbitState.orbitedCount) .. " / " .. capStr
		ui.refs.statusEngineLbl.Text = "Engine: " .. (config.physicsMode and "Physics (FE)" or "CFrame (Local)")

		if orbitState.specialMode == "Implode" then
			ui.refs.statusStateLbl.Text = "State: IMPLODING!"
			ui.refs.statusStateLbl.TextColor3 = theme.warnYellow
		elseif orbitState.specialMode == "MeteorLift" then
			ui.refs.statusStateLbl.Text = "State: METEOR LIFT!"
			ui.refs.statusStateLbl.TextColor3 = theme.warnYellow
		elseif orbitState.frozen then
			ui.refs.statusStateLbl.Text = "State: FROZEN"
			ui.refs.statusStateLbl.TextColor3 = theme.accent
		elseif not config.orbitActive then
			ui.refs.statusStateLbl.Text = "State: Paused"
			ui.refs.statusStateLbl.TextColor3 = theme.errRed
		else
			ui.refs.statusStateLbl.Text = "State: Running"
			ui.refs.statusStateLbl.TextColor3 = theme.okGreen
		end
	end

	if not config.orbitActive then
		return
	end

	local char = localPlayer.Character
	if not char or not char:IsA("Model") then
		return
	end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then
		return
	end

	orbitState.scanTimer += dt
	if not orbitState.specialMode and (orbitState.forceScan or (orbitState.orbitedCount < getActiveCap() and orbitState.scanTimer >= config.scanInterval)) then
		orbitState.scanTimer = 0
		orbitState.forceScan = false
		engine.runPickupScan(hrp, char)
	end

	if config.autoMorph and not orbitState.frozen and not orbitState.specialMode then
		orbitState.morphTimer += clampedDt
		if orbitState.morphTimer >= config.morphInterval then
			orbitState.morphTimer = 0
			ui.cycleNextPattern()
		end
	end

	local anchorCF, anchorLabel = getAnchorCFrame(hrp)
	ui.refs.sideAnchorLbl.Text = "At: " .. anchorLabel

	if orbitState.specialMode == "Implode" and now >= orbitState.specialEndTime then
		local n = orbitState.orbitedCount
		engine.releaseAll(true, 230, 4.2)
		ui.notify("BOOM!", "Supernova blasted " .. tostring(n) .. " parts!", "ok")
		return
	elseif orbitState.specialMode == "MeteorLift" and now >= orbitState.specialEndTime then
		local toSlam = {}
		for part in pairs(orbitState.orbitedObjects) do
			table.insert(toSlam, part)
		end
		for _, part in ipairs(toSlam) do
			if part.Parent then
				local dir = orbitState.specialTargetPos - part.Position
				local vel = (dir.Magnitude > 1) and (dir.Unit * 290) or Vector3.new(0, -290, 0)
				engine.releasePart(part, vel, 4.2)
			end
		end
		orbitState.specialMode = nil
		engine.rebuildOrbitList()
		ui.notify("IMPACT!", "Meteor strike slammed " .. tostring(#toSlam) .. " parts!", "ok")
		return
	end

	if not orbitState.frozen then
		local dirMul = config.reverseSpin and -1 or 1
		orbitState.orbitTime += config.orbitSpeed * clampedDt * dirMul
	end

	local _, yaw, _ = anchorCF:ToEulerAnglesYXZ()
	local yawCF = CFrame.new(anchorCF.Position) * CFrame.Angles(0, yaw, 0)

	if config.pattern == "Tesseract" then
		math3d.updateTesseract(orbitState.orbitTime, config.orbitRadius)
	elseif config.pattern == "Chain" then
		math3d.updateChainNodes(anchorCF)
	end

	local breatheScale = config.breatheFX and (1 + 0.28 * math.sin(orbitState.orbitTime * 2.2)) or 1
	local gyroCF = config.gyroTiltFX and CFrame.Angles(orbitState.orbitTime * 0.45, orbitState.orbitTime * 0.25, orbitState.orbitTime * 0.35) or nil

	local lerpAlpha = math.min(1, clampedDt * 15)
	local total = #orbitState.orbitedList
	local needsRebuild = false

	for index, part in ipairs(orbitState.orbitedList) do
		local data = orbitState.orbitedObjects[part]
		local invalid = (not data) or (not part.Parent)
		if not invalid and config.physicsMode then
			if part.Anchored or part:IsGrounded() then
				invalid = true
			end
		end

		if invalid then
			if data then engine.releasePart(part, nil, 0) end
			needsRebuild = true
		else
			local targetPos
			if orbitState.frozen then
				targetPos = data.frozenPos
			elseif orbitState.specialMode == "Implode" then
				local jitter = Vector3.new(
					math.sin(now * 28 + index),
					math.cos(now * 31 + index * 1.7),
					math.sin(now * 25 + index * 2.3)
				) * 2.2
				targetPos = anchorCF.Position + Vector3.new(0, config.orbitOffsetY + 4, 0) + jitter
			elseif orbitState.specialMode == "MeteorLift" then
				local ang = (index / math.max(total, 1)) * math.pi * 2 + now * 3
				local spread = math.min(16, 4 + total * 0.08)
				targetPos = orbitState.specialTargetPos + Vector3.new(
					math.cos(ang) * spread * data.u,
					155 + (data.phase * 4),
					math.sin(ang) * spread * data.u
				)
			else
				local relOffset = math3d.computeOffset(config.pattern, index, total, data, orbitState.orbitTime, anchorCF, yawCF)
				if config.breatheFX then
					relOffset = relOffset * breatheScale
				end
				if gyroCF then
					relOffset = gyroCF:VectorToWorldSpace(relOffset)
				end
				targetPos = anchorCF.Position + relOffset
			end

			if config.spinParts and not orbitState.frozen then
				data.spin += 2.4 * clampedDt
			end

			if config.physicsMode and data.ap then
				data.ap.Position = targetPos
				if orbitState.frozen and data.ao then
					data.ao.Enabled = true
					data.ao.CFrame = data.frozenRot
				elseif data.ao and config.spinParts then
					data.ao.CFrame = CFrame.fromAxisAngle(data.spinAxis, data.spin)
				elseif not config.spinParts then
					part.AssemblyAngularVelocity = part.AssemblyAngularVelocity * 0.85
				end
			else
				local nextPos = part.Position:Lerp(targetPos, lerpAlpha)
				if orbitState.frozen then
					part.CFrame = CFrame.new(targetPos) * data.frozenRot
				elseif config.spinParts then
					part.CFrame = CFrame.new(nextPos) * CFrame.fromAxisAngle(data.spinAxis, data.spin)
				else
					part.CFrame = CFrame.new(nextPos) * part.CFrame.Rotation
				end
			end
		end
	end

	if needsRebuild then
		engine.rebuildOrbitList()
	end
end))

trackConn(players.PlayerAdded:Connect(function()
	if ui.activeTab == "Target" and ui.refreshPlayerList then ui.refreshPlayerList() end
end))
trackConn(players.PlayerRemoving:Connect(function(plr)
	if config.targetPlayerName == plr.Name then
		config.targetPlayerName = nil
		if config.anchorMode == "Player" and ui.setAnchorMode then
			ui.setAnchorMode("Self", true)
		end
	end
	if ui.activeTab == "Target" and ui.refreshPlayerList then ui.refreshPlayerList() end
end))

trackConn(localPlayer.CharacterAdded:Connect(function()
	engine.releaseAll(false, nil, 0)
	table.clear(orbitState.chainNodes)
	table.clear(orbitState.ignoreUntil)
	if config.orbitActive then
		orbitState.forceScan = true
	end
end))

ui.switchTab("Control", true)
ui.notify("WHAMO EDITION LOADED", "30 formations | Powers [G/F/B/H/N] | [" .. formatKeyName(config.hideKey) .. "]", "ok")