--[[ Zendey Reanimate // Fixed & Modernized ]]--
--[[ Original by TimedMarch#3330, nul#3174, Iamverybored#9941 ]]--

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local CoreGui = game:GetService("CoreGui")
local Stats = game:GetService("Stats")

local Player = Players.LocalPlayer
local Ping = Stats.Network.ServerStatsItem["Data Ping"]

-- Executor compatibility layer
local cloneref = cloneref or function(x) return x end
local sethiddenproperty = sethiddenproperty or function(obj, prop, val) pcall(function() obj[prop] = val end) end
local getlocalplayer = getlocalplayer or function() return Player end
local getcharacter = getcharacter or function() return Player.Character or Player.CharacterAdded:Wait() end
local gethui = gethui or gethiddengui or function() return CoreGui end
local firesignal = firesignal or function() end
local printconsole = printconsole or printuiconsole or print
local isnetworkowner = isnetworkowner or function(part) return part.ReceiveAge == 0 end

local Global = getgenv and getgenv() or shared

-- Settings with defaults
local Settings = {
	Velocity = -17.73,
	VelocityVector = Vector3.new(1, 0, 1),
	MovementVelocity = false,
	WhitelistHead = true,
	EnsureClaim = false,
	SimRadius = true,
	AntiSleep = true,
	Fling = "",
	EnableSpin = false,
	R15ToR6 = true,
	R15ToR6M2 = false,
	PartText = true,
	PartGUI = false,
	ShowReal = false,
	DestroyHatWelds = true,
	R15AdjustOffsets = true,
	FakePermaDeath = false,
	Collisions = true,
	TorsoDelayFix = true,
	AntiVoid = false,
	AutoAnimate = true,
	Notifications = true,
	GameOptimize = false,
	MultiThread = true,
	AlignsEnabled = false,
	ArtificialHeartBeat = {"PreRender", "PreAnimation", "PreSimulation", "PostSimulation"},
	PermaDeath = false,
	PermaDelay = 0,
	Headless = false,
	RejectCharacterDeletionsPatch = false,
	R6HatCollision = false,
	Healthless = false,
	CopyAnimations = false,
	AutoReclaim = false,
	TorsoFling = false,
}

for k, v in pairs(Settings) do
	if Global[k] == nil then Global[k] = v end
end

-- Fix derived settings
if Global.Fling == true then Global.Fling = "HumanoidRootPart" end
if Global.TorsoFling then
	Global.Fling = (Global.R15ToR6 and "Torso") or "LowerTorso"
end
if Global.R15ToR6M2 and not Global.R15ToR6 then Global.R15ToR6M2 = false end
if not Global.DestroyHatWelds and not Global.R15ToR6 then Global.DestroyHatWelds = true end
if Global.ArtificialHeartBeat == true then Global.ArtificialHeartBeat = {"PreRender", "PreAnimation", "PreSimulation", "PostSimulation"} end

-- Early exit checks
if workspace:FindFirstChild(" " .. game.PlaceVersion .. "𝚉𝚎𝚗𝚍𝚎𝚢") then return end

if Global.GameOptimize and pcall(loadstring, "") then
	local ok, src = pcall(game.HttpGetAsync, game, "https://raw.githubusercontent.com/L8X/GameOptimizer/main/src.lua", true)
	if ok and src then pcall(loadstring, src)() end
end

-- Wait for game load
if not game:IsLoaded() then game.Loaded:Wait() end

-- Cached services
local CachedServices = {}
local function GetService(name)
	if not CachedServices[name] then
		CachedServices[name] = cloneref(game:GetService(name))
	end
	return CachedServices[name]
end

-- Artificial heartbeat
local Event
if not Global.Event then
	local bind = cloneref(Instance.new("BindableEvent"))
	local last = tick()
	for _, evtName in ipairs(Global.ArtificialHeartBeat) do
		RunService[evtName]:Connect(function()
			local now = tick()
			bind:Fire(now - last)
			last = now
		end)
	end
	Event = bind.Event
	Global.Event = Event
end

local ArtificialSingleEvents = {}
local SteppedSingleEvents = {}

if not Global.MultiThread then
	table.insert(ArtificialSingleEvents, function(dt)
		for _, v in ipairs(ArtificialSingleEvents) do
			if type(v) == "function" then v(dt) end
		end
	end)
	table.insert(SteppedSingleEvents, function()
		for _, v in ipairs(SteppedSingleEvents) do
			if type(v) == "function" then v() end
		end
	end)
	table.insert(Events, Event:Connect(function(dt)
		for _, fn in ipairs(ArtificialSingleEvents) do fn(dt) end
	end))
	table.insert(Events, RunService.PreSimulation:Connect(function()
		for _, fn in ipairs(SteppedSingleEvents) do fn() end
	end))
end

local function waitCustom(time)
	if time and type(time) == "number" and time > 0 then
		local start = tick()
		repeat Event:Wait() until tick() - start >= time
	else
		Event:Wait()
	end
end

-- Physics optimizations
pcall(function()
	settings().Physics.PhysicsEnvironmentalThrottle = Enum.EnviromentalPhysicsThrottle.Disabled
	settings().Physics.AllowSleep = false
	settings().Physics.ForceCSGv2 = false
	settings().Physics.DisableCSGv2 = true
	settings().Physics.UseCSGv2 = false
	settings().Physics.ThrottleAdjustTime = math.huge

	if Global.GameOptimize then
		settings().Rendering.QualityLevel = 1
	end

	sethiddenproperty(workspace, "PhysicsSteppingMethod", Enum.PhysicsSteppingMethod.Fixed)
	sethiddenproperty(workspace, "PhysicsSimulationRateReplicator", Enum.PhysicsSimulationRate.Fixed240Hz)
	sethiddenproperty(workspace, "PhysicsSimulationRate", Enum.PhysicsSimulationRate.Fixed240Hz)
	sethiddenproperty(workspace, "SignalBehavior", "Immediate")

	Player.ReplicationFocus = workspace
	workspace.InterpolationThrottling = Enum.InterpolationThrottlingMode.Disabled
	workspace.Retargeting = "Disabled"
end)

math.randomseed(tick())

-- Simulation radius
local function updateSimRadius()
	local rad = math.random(1e9, 2e9) * math.random(1, 25)
	Player.MaximumSimulationRadius = rad
	sethiddenproperty(Player, "SimulationRadius", rad)
end

if Global.SimRadius then
	updateSimRadius()
	if Global.MultiThread then
		table.insert(Events, RunService.Stepped:Connect(updateSimRadius))
	else
		table.insert(SteppedSingleEvents, updateSimRadius)
	end
end

-- Notification system
local NotificationGui
local function notify(text, duration)
	printconsole("Zendey // " .. tostring(text))
	if not Global.Notifications then return end
	task.defer(function()
		local secure = gethui()
		local screenGui = NotificationGui or secure:FindFirstChild("ZendeyNotify")
		if not screenGui then
			screenGui = cloneref(Instance.new("ScreenGui"))
			screenGui.Name = "ZendeyNotify"
			screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			screenGui.ResetOnSpawn = false
			screenGui.Parent = secure
			NotificationGui = screenGui
		end

		local frame = cloneref(Instance.new("Frame"))
		frame.Name = "Msg"
		frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		frame.BackgroundTransparency = 0.3
		frame.BorderSizePixel = 0
		frame.Position = UDim2.new(-1, 0, 0.1, 0)
		frame.Size = UDim2.new(0.6, 0, 0.2, 0)
		frame.Parent = screenGui

		local ratio = cloneref(Instance.new("UIAspectRatioConstraint"))
		ratio.AspectRatio = 6
		ratio.Parent = frame

		local textLabel = cloneref(Instance.new("TextLabel"))
		textLabel.Name = "Text"
		textLabel.AnchorPoint = Vector2.new(0, 0.5)
		textLabel.BackgroundTransparency = 1
		textLabel.Position = UDim2.new(0.2, -10, 0.5, 0)
		textLabel.Size = UDim2.new(0.8, 0, 1, 0)
		textLabel.Font = Enum.Font.Gotham
		textLabel.Text = text
		textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		textLabel.TextScaled = true
		textLabel.TextWrapped = true
		textLabel.TextXAlignment = Enum.TextXAlignment.Left
		textLabel.Parent = frame

		local icon = cloneref(Instance.new("ImageLabel"))
		icon.Name = "Icon"
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.BackgroundTransparency = 1
		icon.Position = UDim2.new(0, 10, 0.5, 0)
		icon.Size = UDim2.new(0.2, -20, 1, -20)
		icon.Image = "rbxasset://textures/ui/Emotes/ErrorIcon.png"
		icon.Rotation = 180
		icon.Parent = frame

		Debris:AddItem(frame, (duration or 5) + 3)

		-- Animate in
		for _, child in ipairs(screenGui:GetChildren()) do
			if child ~= frame then
				local tween = TweenService:Create(child, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = UDim2.new(child.Position.X.Scale, 0, 0.1, child.AbsolutePosition.Y + frame.AbsoluteSize.Y * 1.2)
				})
				tween:Play()
			end
		end

		local tweenIn = TweenService:Create(frame, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.new(0, 0, 0, frame.AbsolutePosition.Y)
		})
		tweenIn:Play()
		task.wait(0.6)
		local iconTween = TweenService:Create(icon, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Rotation = 0})
		iconTween:Play()
		task.wait(duration or 5)
		local tweenOut = TweenService:Create(frame, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = UDim2.new(-1, 0, 0, frame.AbsolutePosition.Y)
		})
		tweenOut:Play()
	end)
end

local SpeedTest = tick()

-- Get rigs
local RealRig = getcharacter()
local Humanoid = RealRig:WaitForChild("Humanoid")
local RigType = Humanoid.RigType
local RealChildren = RealRig:GetChildren()
local RealDescendants = RealRig:GetDescendants()

local Velocity = Global.VelocityVector * Global.Velocity
local PartToReclaim = nil
local TorsoDelay = 0.026
local HealthHide = 0

local Events = {}
local BaseParts = {}
local Accessories = {}
local BodyVel = {}

local FakeRig, FakeChildren

-- EnsureClaim handling
if Global.EnsureClaim then
	local pos = RealRig.HumanoidRootPart.CFrame
	RealRig:MoveTo(pos.Position + Vector3.new(0, 50, 0))
	waitCustom(0.1)
	task.defer(function()
		waitCustom(0.1)
		if FakeRig and FakeRig:FindFirstChild("HumanoidRootPart") then
			FakeRig.HumanoidRootPart.CFrame = pos
		end
	end)
end

-- Create Fake Rig
if RigType == Enum.HumanoidRigType.R15 and Global.R15ToR6 then
	-- Build R6 rig
	local function Create(class, props)
		local inst = cloneref(Instance.new(class))
		for k, v in pairs(props) do inst[k] = v end
		return inst
	end

	local FakeCharacter = Global.R6Rig
	if not FakeCharacter then
		FakeCharacter = Create("Model", {})

		local Head = Create("Part", {Size = Vector3.new(2, 1, 1), Name = "Head", Parent = FakeCharacter})
		Create("SpecialMesh", {Scale = Vector3.new(1.25, 1.25, 1.25), Parent = Head})
		Create("Decal", {Texture = "rbxasset://textures/face.png", Name = "face", Parent = Head})
		FakeCharacter.PrimaryPart = Head

		local Torso = Create("Part", {Size = Vector3.new(2, 2, 1), Name = "Torso", Parent = FakeCharacter})
		local Root = Torso:Clone()
		Root.Transparency = 1
		Root.Name = "HumanoidRootPart"
		Root.Parent = FakeCharacter

		local LeftLeg = Create("Part", {Size = Vector3.new(1, 2, 1), Name = "Left Leg", Parent = FakeCharacter})
		local RightLeg = Create("Part", {Size = Vector3.new(1, 2, 1), Name = "Right Leg", Parent = FakeCharacter})
		local LeftArm = Create("Part", {Size = Vector3.new(1, 2, 1), Name = "Left Arm", Parent = FakeCharacter})
		local RightArm = Create("Part", {Size = Vector3.new(1, 2, 1), Name = "Right Arm", Parent = FakeCharacter})

		local function Motor(name, p0, p1, c0, c1)
			return Create("Motor6D", {Name = name, MaxVelocity = 0.1, C0 = c0, C1 = c1, Part0 = p0, Part1 = p1, Parent = p0})
		end

		Motor("Right Shoulder", Torso, RightArm,
			CFrame.new(1, 0.5, 0) * CFrame.Angles(0, math.rad(90), 0),
			CFrame.new(-0.5, 0.5, 0) * CFrame.Angles(0, math.rad(90), 0))
		Motor("Left Shoulder", Torso, LeftArm,
			CFrame.new(-1, 0.5, 0) * CFrame.Angles(0, -math.rad(90), 0),
			CFrame.new(0.5, 0.5, 0) * CFrame.Angles(0, -math.rad(90), 0))
		Motor("Right Hip", Torso, RightLeg,
			CFrame.new(1, -1, 0) * CFrame.Angles(0, math.rad(90), 0),
			CFrame.new(0.5, 1, 0) * CFrame.Angles(0, math.rad(90), 0))
		Motor("Left Hip", Torso, LeftLeg,
			CFrame.new(-1, -1, 0) * CFrame.Angles(0, -math.rad(90), 0),
			CFrame.new(-0.5, 1, 0) * CFrame.Angles(0, -math.rad(90), 0))
		Motor("Neck", Torso, Head,
			CFrame.new(0, 1, 0) * CFrame.Angles(-math.rad(90), 0, -math.rad(180)),
			CFrame.new(0, -0.5, 0) * CFrame.Angles(-math.rad(90), 0, -math.rad(180)))
		Motor("RootJoint", Root, Torso,
			CFrame.Angles(-math.rad(90), 0, -math.rad(180)),
			CFrame.Angles(-math.rad(90), 0, -math.rad(180)))

		-- Attachments
		local function Attach(name, parent, pos)
			return Create("Attachment", {Name = name, Axis = Vector3.new(1,0,0), SecondaryAxis = Vector3.new(0,1,0), Position = pos, Parent = parent})
		end

		Attach("FaceCenterAttachment", Head, Vector3.new(0,0,0))
		Attach("FaceFrontAttachment", Head, Vector3.new(0,0,-0.6))
		Attach("HairAttachment", Head, Vector3.new(0,0.6,0))
		Attach("HatAttachment", Head, Vector3.new(0,0.6,0))
		Attach("RootAttachment", Root, Vector3.new(0,0,0))
		Attach("RightGripAttachment", RightArm, Vector3.new(0,-1,0))
		Attach("RightShoulderAttachment", RightArm, Vector3.new(0,1,0))
		Attach("LeftGripAttachment", LeftArm, Vector3.new(0,-1,0))
		Attach("LeftShoulderAttachment", LeftArm, Vector3.new(0,1,0))
		Attach("LeftFootAttachment", LeftLeg, Vector3.new(0,-1,0))
		Attach("RightFootAttachment", RightLeg, Vector3.new(0,-1,0))
		Attach("BodyBackAttachment", Torso, Vector3.new(0,0,0.5))
		Attach("BodyFrontAttachment", Torso, Vector3.new(0,0,-0.5))
		Attach("LeftCollarAttachment", Torso, Vector3.new(-1,1,0))
		Attach("NeckAttachment", Torso, Vector3.new(0,1,0))
		Attach("RightCollarAttachment", Torso, Vector3.new(1,1,0))
		Attach("WaistBackAttachment", Torso, Vector3.new(0,-1,0.5))
		Attach("WaistCenterAttachment", Torso, Vector3.new(0,-1,0))
		Attach("WaistFrontAttachment", Torso, Vector3.new(0,-1,-0.5))

		Create("LocalScript", {Name = "Animate", Parent = FakeCharacter})
		Create("BodyColors", {Parent = FakeCharacter})
		Create("Humanoid", {Parent = FakeCharacter})

		Global.R6Rig = FakeCharacter
	end

	FakeRig = FakeCharacter:Clone()
	FakeRig.Parent = workspace

	-- Apply appearance
	local humanoidDesc = RealRig:FindFirstChild("Humanoid"):FindFirstChild("HumanoidDescription")
		or Players:GetHumanoidDescriptionFromUserId(Player.UserId)

	if humanoidDesc.Head == 0 and humanoidDesc.LeftArm == 0 and humanoidDesc.LeftLeg == 0
		and humanoidDesc.RightArm == 0 and humanoidDesc.RightLeg == 0 and humanoidDesc.Torso == 0 then
		-- Classic character
		FakeRig.Head.face.Texture = RealRig.Head.face.Texture
		if RealRig:FindFirstChild("Shirt") then RealRig.Shirt:Clone().Parent = FakeRig end
		if RealRig:FindFirstChild("Pants") then RealRig.Pants:Clone().Parent = FakeRig end
		if RealRig:FindFirstChild("Shirt Graphic") then RealRig["Shirt Graphic"]:Clone().Parent = FakeRig end
		if FakeRig:FindFirstChild("BodyColors") and RealRig:FindFirstChild("BodyColors") then
			FakeRig.BodyColors:Destroy()
			RealRig.BodyColors:Clone().Parent = FakeRig
		end
	else
		-- Remove accessories from description
		humanoidDesc.BackAccessory = ""
		humanoidDesc.FaceAccessory = ""
		humanoidDesc.FrontAccessory = ""
		humanoidDesc.HairAccessory = ""
		humanoidDesc.HatAccessory = ""
		humanoidDesc.NeckAccessory = ""
		humanoidDesc.ShouldersAccessory = ""
		humanoidDesc.WaistAccessory = ""
		humanoidDesc:SetAccessories({}, false)
		FakeRig.Humanoid:ApplyDescription(humanoidDesc)
	end

	FakeRig:PivotTo(RealRig.HumanoidRootPart.CFrame)
else
	Player.Character.Archivable = true
	FakeRig = Player.Character:Clone()
	Player.Character.Archivable = false

	for _, v in ipairs(FakeRig:GetChildren()) do
		if v:IsA("Accessory") or v:IsA("Tool") then v:Destroy() end
	end
	FakeRig.Parent = workspace
end

FakeRig.Name = " " .. game.PlaceVersion .. "𝚉𝚎𝚗𝚍𝚎𝚢"
FakeChildren = FakeRig:GetChildren()

local OriginCameraCFrame = workspace.CurrentCamera.CFrame

RealRig.Parent = FakeRig
Player.Character = FakeRig

Global.RealRig = RealRig
Global.CloneRig = FakeRig

-- Character states
RealRig.Humanoid:ChangeState(Enum.HumanoidStateType.Physics)
FakeRig.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
workspace.CurrentCamera.CameraSubject = FakeRig.Humanoid
task.defer(function()
	RunService.RenderStepped:Wait()
	workspace.CurrentCamera.CFrame = OriginCameraCFrame
end)

if Global.R15ToR6M2 and not Global.RejectCharacterDeletionsPatch then
	RealRig.Humanoid.BreakJointsOnDeath = false
end
if RealRig:FindFirstChild("FaceCenterAttachment", true) and not Global.RejectCharacterDeletionsPatch then
	local fca = RealRig:FindFirstChild("FaceCenterAttachment", true)
	if fca then fca:Destroy() end
end
if RealRig:FindFirstChild("Animate") then RealRig.Animate.Disabled = true end
for _, track in ipairs(RealRig.Humanoid:GetPlayingAnimationTracks()) do track:Stop() end

-- Joint cleanup
if not Global.RejectCharacterDeletionsPatch then
	task.defer(function()
		for _, v in ipairs(RealDescendants) do
			task.defer(function()
				if v:IsA("Weld") and v.Name ~= "AccessoryWeld" then
					v:Destroy()
				elseif v:IsA("BallSocketConstraint") or v:IsA("HingeConstraint") then
					v:Destroy()
				elseif Global.R15ToR6M2 and v:IsA("Motor6D") and RigType == Enum.HumanoidRigType.R15 then
					if v.Name == "RightHip" or v.Name == "LeftHip"
						or v.Name == "RightShoulder" or v.Name == "LeftShoulder" or v.Name == "Root" then
						v:Destroy()
					end
				elseif v:IsA("Motor6D") and v.Name ~= "Neck" then
					v:Destroy()
				end
			end)
		end
	end)
end

task.defer(function()
	waitCustom()
	if RigType == Enum.HumanoidRigType.R15 and Global.R15ToR6 then
		table.insert(Events, FakeRig.DescendantRemoving:Connect(function(p)
			if p.Name == "AccessoryWeld" then p:Clone().Parent = p.Parent end
		end))
	end
end)

-- Build part mappings
local function getOffset(realPart, fakePart, offset)
	if Global.R15AdjustOffsets and realPart and fakePart then
		return offset * CFrame.new(
			(1 - realPart.Size.X) / fakePart.Size.X * 2,
			offset.Y * (realPart.Size.Y / (offset.Y == 0 and 1 or offset.Y)),
			0
		)
	end
	return offset
end

for _, v in ipairs(RealChildren) do
	task.spawn(function()
		if v:IsA("BasePart") then
			if RigType == Enum.HumanoidRigType.R15 and Global.R15ToR6 then
				local map = {
					["LeftUpperArm"] = {"Left Arm", CFrame.new(0, 0.369, 0)},
					["LeftLowerArm"] = {"Left Arm", CFrame.new(0, -0.224, 0)},
					["LeftHand"] = {"Left Arm", CFrame.new(0, -0.85, 0)},
					["RightUpperArm"] = {"Right Arm", CFrame.new(0, 0.369, 0)},
					["RightLowerArm"] = {"Right Arm", CFrame.new(0, -0.224, 0)},
					["RightHand"] = {"Right Arm", CFrame.new(0, -0.85, 0)},
					["LeftUpperLeg"] = {"Left Leg", CFrame.new(0, 0.579, 0)},
					["LeftLowerLeg"] = {"Left Leg", CFrame.new(0, -0.201, 0)},
					["LeftFoot"] = {"Left Leg", CFrame.new(0, -0.85, 0)},
					["RightUpperLeg"] = {"Right Leg", CFrame.new(0, 0.579, 0)},
					["RightLowerLeg"] = {"Right Leg", CFrame.new(0, -0.201, 0)},
					["RightFoot"] = {"Right Leg", CFrame.new(0, -0.85, 0)},
					["UpperTorso"] = {"Torso", CFrame.new(0, 0.2, 0)},
					["LowerTorso"] = {"Torso", CFrame.new(0, -0.8, 0)},
					["HumanoidRootPart"] = {"HumanoidRootPart", CFrame.new()},
					["Head"] = {"Head", CFrame.new()},
				}
				local entry = map[v.Name]
				if entry then
					local fakePart = FakeRig:FindFirstChild(entry[1])
					BaseParts[v] = {fakePart, entry[2]}
				end
			else
				BaseParts[v] = {FakeRig:FindFirstChild(v.Name), CFrame.new()}
			end
		elseif v:IsA("Accessory") and v:FindFirstChild("Handle") then
			if v.Handle:FindFirstChildOfClass("WrapLayer") then
				v:Destroy()
			else
				local clone = v:Clone()
				Accessories[v.Handle] = {clone.Handle, CFrame.new()}
				local weld = clone.Handle:FindFirstChild("AccessoryWeld")
				if weld then
					local part1Name = weld.Part1.Name
					local target = nil
					if Global.R15ToR6 then
						if part1Name == "UpperTorso" or part1Name == "LowerTorso" then target = FakeRig.Torso
						elseif part1Name == "Head" then target = FakeRig.Head
						elseif part1Name == "RightUpperArm" then target = FakeRig["Right Arm"]
						elseif part1Name == "LeftUpperArm" then target = FakeRig["Left Arm"]
						else target = FakeRig:FindFirstChild(part1Name) end
					else
						target = FakeRig:FindFirstChild(part1Name)
					end
					if target then weld.Part1 = target end
				end
				if v.Handle:FindFirstChild("AccessoryWeld") and Global.DestroyHatWelds and not Global.RejectCharacterDeletionsPatch then
					v.Handle.AccessoryWeld:Destroy()
				end
				clone.Parent = FakeRig
			end
		elseif v:IsA("Tool") and v:FindFirstChild("Handle") then
			local clone = v:Clone()
			Accessories[v.Handle] = {clone.Handle, CFrame.new()}
			clone.Parent = Player:WaitForChild("Backpack")
		end
	end)
end

-- Part manipulation
local function setupPart(realPart, data)
	local fakePart, offset = data[1], data[2]
	if not fakePart or not fakePart.Parent then return end

	local isOwner = true
	local netlessConn, collisionConn, ownerConn
	local bodyVel, bodyAngVel
	local alignPos, alignOri
	local attach0, attach1
	local selectionBox, billboard

	-- Visuals
	selectionBox = cloneref(Instance.new("SelectionBox"))
	selectionBox.Adornee = realPart
	selectionBox.Transparency = 1
	selectionBox.Parent = realPart

	if Global.PartText then
		billboard = cloneref(Instance.new("BillboardGui"))
		billboard.StudsOffset = Vector3.new(0, realPart.Size.Y, 0)
		billboard.Size = UDim2.new(3, 0, 1, 0)
		local label = cloneref(Instance.new("TextLabel"))
		label.BackgroundTransparency = 1
		label.Text = realPart.Name
		label.TextScaled = true
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0
		label.Size = UDim2.new(1, 0, 1, 0)
		label.Font = Enum.Font.IndieFlower
		label.Parent = billboard
		billboard.Parent = realPart
	end

	-- Physics properties
	realPart.Massless = true
	realPart.CustomPhysicalProperties = PhysicalProperties.new(0, 0, 0, 0, 0)
	realPart.RootPriority = 127
	if Global.GameOptimize then realPart.Size = Vector3.new(0, 0, 0) end

	if Global.AlignsEnabled then
		attach0 = cloneref(Instance.new("Attachment"))
		attach0.Parent = realPart
		attach1 = cloneref(Instance.new("Attachment"))
		attach1.CFrame = offset
		attach1.Parent = fakePart

		alignPos = cloneref(Instance.new("AlignPosition"))
		alignPos.Attachment0 = attach0
		alignPos.Attachment1 = attach1
		alignPos.MaxForce = math.huge
		alignPos.Responsiveness = 200
		alignPos.Parent = realPart

		alignOri = cloneref(Instance.new("AlignOrientation"))
		alignOri.Attachment0 = attach0
		alignOri.Attachment1 = attach1
		alignOri.MaxTorque = math.huge
		alignOri.Responsiveness = 200
		alignOri.Parent = realPart
	else
		bodyVel = cloneref(Instance.new("BodyVelocity"))
		bodyVel.MaxForce = Vector3.new(1, 1, 1) * math.huge
		bodyVel.P = math.huge
		bodyVel.Velocity = (realPart.Name == "Head" and Global.WhitelistHead and RigType == Enum.HumanoidRigType.R6) and Vector3.new() or Velocity
		bodyVel.Parent = realPart
		table.insert(BodyVel, bodyVel)

		bodyAngVel = cloneref(Instance.new("BodyAngularVelocity"))
		bodyAngVel.MaxTorque = Vector3.new(1, 1, 1) * math.huge
		bodyAngVel.P = math.huge
		bodyAngVel.AngularVelocity = (realPart.Name == Global.Fling and Global.EnableSpin)
			and Vector3.new(2147483646, 2147483646, 2147483646)
			or Vector3.new(0, 0, 0)
		bodyAngVel.Parent = realPart
	end

	local function netlessStep()
		if not (realPart and realPart.Parent and fakePart and fakePart.Parent) then
			if netlessConn then netlessConn:Disconnect() end
			return
		end

		if realPart.Name == "Head" and Global.WhitelistHead and RigType == Enum.HumanoidRigType.R6 then
			-- skip
		else
			realPart.Velocity = Velocity
		end

		if isOwner and not Global.AlignsEnabled then
			if realPart.Name == Global.Fling then
				-- fling part: don't sync
			elseif PartToReclaim then
				realPart.CFrame = PartToReclaim.CFrame
			elseif realPart.Name == "HumanoidRootPart" and Global.TorsoDelayFix then
				realPart.CFrame = fakePart.CFrame * offset * CFrame.new(0, TorsoDelay, 0)
				TorsoDelay *= -1
			elseif realPart.Name == "Torso" and Global.FakePermaDeath then
				realPart.CFrame = fakePart.CFrame * offset * CFrame.Angles(0, 0, math.rad(180))
			elseif realPart.Parent:IsA("Tool") and fakePart.Parent.Parent ~= FakeRig then
				realPart.CFrame = FakeRig.HumanoidRootPart.CFrame + Vector3.new(0, -4, 0)
			else
				realPart.CFrame = fakePart.CFrame * offset
			end
		end

		if bodyAngVel then
			realPart.AssemblyAngularVelocity = bodyAngVel.AngularVelocity
		end

		-- Visual feedback
		local showVisual = not (isOwner or realPart:FindFirstChildOfClass("Motor6D")
			or realPart.Name == "Head"
			or (realPart.Name == "LowerTorso" and RealRig:FindFirstChild("Waist", true)))
		selectionBox.SurfaceTransparency = showVisual and 0 or 1
		if billboard then billboard.Enabled = showVisual end

		if Global.AllowSleep then
			sethiddenproperty(realPart, "NetworkIsSleeping", false)
		end
	end

	local function collisionStep()
		if realPart and realPart.Parent then
			realPart.CanCollide = false
			if not Global.Collisions and fakePart and fakePart.Parent then
				fakePart.CanCollide = false
			end
		else
			if collisionConn then collisionConn:Disconnect() end
		end
	end

	local function ownerStep()
		if realPart and realPart.Parent then
			isOwner = isnetworkowner(realPart)
			if Global.AutoReclaim and not isOwner and not PartToReclaim and realPart.Name ~= "Head" then
				PartToReclaim = realPart
				repeat waitCustom() until isnetworkowner(realPart) or not realPart or not realPart.Parent
				PartToReclaim = nil
			end
		else
			if ownerConn then ownerConn:Disconnect() end
		end
	end

	if Global.MultiThread then
		netlessConn = Event:Connect(netlessStep)
		collisionConn = RunService.Stepped:Connect(collisionStep)
		ownerConn = RunService.Stepped:Connect(ownerStep)
	else
		table.insert(ArtificialSingleEvents, netlessStep)
		table.insert(SteppedSingleEvents, collisionStep)
		table.insert(SteppedSingleEvents, ownerStep)
	end

	if netlessConn then table.insert(Events, netlessConn) end
	if collisionConn then table.insert(Events, collisionConn) end
	if ownerConn then table.insert(Events, ownerConn) end
end

for _, dict in ipairs({BaseParts, Accessories}) do
	for part, data in pairs(dict) do
		task.defer(function() setupPart(part, data) end)
	end
end

-- Hide other character
local hiddenParts = Global.ShowReal and FakeChildren or RealChildren
for _, v in ipairs(hiddenParts) do
	task.defer(function()
		if v:IsA("BasePart") then
			v.Transparency = 1
			if v:FindFirstChild("face") then v.face.Transparency = 1 end
		elseif v:IsA("Accessory") or v:IsA("Tool") then
			if v:FindFirstChild("Handle") then v.Handle.Transparency = 1 end
		end
	end)
end

-- Animation
if Global.AutoAnimate then
	task.defer(function()
		if RigType == Enum.HumanoidRigType.R15 and Global.R15ToR6 then
			pcall(function()
				local Figure = FakeRig
				local Animate = Figure:WaitForChild("Animate")
				local Torso = Figure:WaitForChild("Torso")
				local RightShoulder = Torso:WaitForChild("Right Shoulder")
				local LeftShoulder = Torso:WaitForChild("Left Shoulder")
				local RightHip = Torso:WaitForChild("Right Hip")
				local LeftHip = Torso:WaitForChild("Left Hip")
				local Neck = Torso:WaitForChild("Neck")
				local Humanoid = Figure:WaitForChild("Humanoid")

				local animNames = {
					idle = {{id = "rbxassetid://180435571", weight = 9}, {id = "rbxassetid://180435792", weight = 1}},
					walk = {{id = "rbxassetid://180426354", weight = 10}},
					run = {{id = "rbxassetid://180426354", weight = 10}},
					jump = {{id = "rbxassetid://125750702", weight = 10}},
					fall = {{id = "rbxassetid://180436148", weight = 10}},
					climb = {{id = "rbxassetid://180436334", weight = 10}},
					sit = {{id = "rbxassetid://178130996", weight = 10}},
					toolnone = {{id = "rbxassetid://182393478", weight = 10}},
					toolslash = {{id = "rbxassetid://129967390", weight = 10}},
					toollunge = {{id = "rbxassetid://129967478", weight = 10}},
					wave = {{id = "rbxassetid://128777973", weight = 10}},
					point = {{id = "rbxassetid://128853357", weight = 10}},
					dance1 = {{id = "rbxassetid://182435998", weight = 10}, {id = "rbxassetid://182491037", weight = 10}, {id = "rbxassetid://182491065", weight = 10}},
					dance2 = {{id = "rbxassetid://182436842", weight = 10}, {id = "rbxassetid://182491248", weight = 10}, {id = "rbxassetid://182491277", weight = 10}},
					dance3 = {{id = "rbxassetid://182436935", weight = 10}, {id = "rbxassetid://182491368", weight = 10}, {id = "rbxassetid://182491423", weight = 10}},
					laugh = {{id = "rbxassetid://129423131", weight = 10}},
					cheer = {{id = "rbxassetid://129423030", weight = 10}},
				}
				local dances = {"dance1", "dance2", "dance3"}
				local emoteNames = {wave = false, point = false, dance1 = true, dance2 = true, dance3 = true, laugh = false, cheer = false}

				local animTable = {}
				local function configure(name, list)
					animTable[name] = {count = 0, totalWeight = 0, connections = {}}
					for i, a in ipairs(list) do
						local anim = Instance.new("Animation")
						anim.Name = name
						anim.AnimationId = a.id
						animTable[name][i] = {anim = anim, weight = a.weight}
						animTable[name].count += 1
						animTable[name].totalWeight += a.weight
					end
				end

				for name, list in pairs(animNames) do configure(name, list) end

				local currentAnim = ""
				local currentAnimInstance = nil
				local currentAnimTrack = nil
				local currentAnimKeyframeHandler = nil
				local currentAnimSpeed = 1.0

				local toolAnim = "None"
				local toolAnimTime = 0
				local toolAnimTrack = nil
				local toolAnimInstance = nil
				local currentToolAnimKeyframeHandler = nil

				local jumpAnimTime = 0
				local jumpAnimDuration = 0.3
				local toolTransitionTime = 0.1
				local fallTransitionTime = 0.3

				local function stopAllAnimations()
					local old = currentAnim
					if emoteNames[old] == false then old = "idle" end
					currentAnim = ""
					currentAnimInstance = nil
					if currentAnimKeyframeHandler then currentAnimKeyframeHandler:Disconnect() end
					if currentAnimTrack then currentAnimTrack:Stop() currentAnimTrack:Destroy() currentAnimTrack = nil end
					return old
				end

				local function setAnimSpeed(speed)
					if speed ~= currentAnimSpeed and currentAnimTrack then
						currentAnimSpeed = speed
						currentAnimTrack:AdjustSpeed(speed)
					end
				end

				local function playAnim(name, trans, hum)
					if Animate.Disabled then return end
					local roll = math.random(1, animTable[name].totalWeight)
					local idx = 1
					while roll > animTable[name][idx].weight do
						roll -= animTable[name][idx].weight
						idx += 1
					end
					local anim = animTable[name][idx].anim
					if anim ~= currentAnimInstance then
						if currentAnimTrack then currentAnimTrack:Stop(trans) currentAnimTrack:Destroy() end
						currentAnimSpeed = 1.0
						currentAnimTrack = hum:LoadAnimation(anim)
						currentAnimTrack.Priority = Enum.AnimationPriority.Core
						currentAnimTrack:Play(trans)
						currentAnim = name
						currentAnimInstance = anim
						if currentAnimKeyframeHandler then currentAnimKeyframeHandler:Disconnect() end
						currentAnimKeyframeHandler = currentAnimTrack.KeyframeReached:Connect(function(fn)
							if fn == "End" then
								local repeatAnim = currentAnim
								if emoteNames[repeatAnim] == false then repeatAnim = "idle" end
								local spd = currentAnimSpeed
								playAnim(repeatAnim, 0, hum)
								setAnimSpeed(spd)
							end
						end)
						table.insert(Events, currentAnimKeyframeHandler)
					end
				end

				local function playToolAnim(name, trans, hum, prio)
					local roll = math.random(1, animTable[name].totalWeight)
					local idx = 1
					while roll > animTable[name][idx].weight do roll -= animTable[name][idx].weight idx += 1 end
					local anim = animTable[name][idx].anim
					if anim ~= toolAnimInstance then
						if toolAnimTrack then toolAnimTrack:Stop() toolAnimTrack:Destroy() trans = 0 end
						toolAnimTrack = hum:LoadAnimation(anim)
						if prio then toolAnimTrack.Priority = prio end
						toolAnimTrack:Play(trans)
						toolAnimName = name
						toolAnimInstance = anim
						if currentToolAnimKeyframeHandler then currentToolAnimKeyframeHandler:Disconnect() end
						currentToolAnimKeyframeHandler = toolAnimTrack.KeyframeReached:Connect(function(fn)
							if fn == "End" then playToolAnim(toolAnimName, 0, hum) end
						end)
						table.insert(Events, currentToolAnimKeyframeHandler)
					end
				end

				local function stopToolAnims()
					if currentToolAnimKeyframeHandler then currentToolAnimKeyframeHandler:Disconnect() end
					toolAnimName = ""
					toolAnimInstance = nil
					if toolAnimTrack then toolAnimTrack:Stop() toolAnimTrack:Destroy() toolAnimTrack = nil end
				end

				local function getTool()
					for _, k in ipairs(Figure:GetChildren()) do if k:IsA("Tool") then return k end end
					return nil
				end

				local function getToolAnim(tool)
					for _, c in ipairs(tool:GetChildren()) do
						if c.Name == "toolanim" and c:IsA("StringValue") then return c end
					end
					return nil
				end

				local function animateTool()
					if toolAnim == "None" then playToolAnim("toolnone", toolTransitionTime, Humanoid, Enum.AnimationPriority.Idle); return end
					if toolAnim == "Slash" then playToolAnim("toolslash", 0, Humanoid, Enum.AnimationPriority.Action); return end
					if toolAnim == "Lunge" then playToolAnim("toollunge", 0, Humanoid, Enum.AnimationPriority.Action); return end
				end

				local function moveSit()
					RightShoulder.MaxVelocity = 0.15
					LeftShoulder.MaxVelocity = 0.15
					RightShoulder:SetDesiredAngle(math.pi/2)
					LeftShoulder:SetDesiredAngle(-math.pi/2)
					RightHip:SetDesiredAngle(math.pi/2)
					LeftHip:SetDesiredAngle(-math.pi/2)
				end

				local lastTick = 0
				local pose = "Standing"

				local function onRunning(speed)
					if speed > 0.01 then
						playAnim("walk", 0.1, Humanoid)
						if currentAnimInstance and currentAnimInstance.AnimationId == "rbxassetid://180426354" then
							setAnimSpeed(speed / 14.5)
						end
						pose = "Running"
					else
						if not emoteNames[currentAnim] then playAnim("idle", 0.1, Humanoid) pose = "Standing" end
					end
				end

				local function onDied() pose = "Dead" end
				local function onJumping() playAnim("jump", 0.1, Humanoid); jumpAnimTime = jumpAnimDuration; pose = "Jumping" end
				local function onClimbing(speed) playAnim("climb", 0.1, Humanoid); setAnimSpeed(speed/12); pose = "Climbing" end
				local function onGettingUp() pose = "GettingUp" end
				local function onFreeFall() if jumpAnimTime <= 0 then playAnim("fall", fallTransitionTime, Humanoid) end; pose = "FreeFall" end
				local function onFallingDown() pose = "FallingDown" end
				local function onSeated() pose = "Seated" end
				local function onPlatformStanding() pose = "PlatformStanding" end
				local function onSwimming(speed) pose = speed > 0 and "Running" or "Standing" end

				table.insert(Events, Humanoid.Died:Connect(onDied))
				table.insert(Events, Humanoid.Running:Connect(onRunning))
				table.insert(Events, Humanoid.Jumping:Connect(onJumping))
				table.insert(Events, Humanoid.Climbing:Connect(onClimbing))
				table.insert(Events, Humanoid.GettingUp:Connect(onGettingUp))
				table.insert(Events, Humanoid.FreeFalling:Connect(onFreeFall))
				table.insert(Events, Humanoid.FallingDown:Connect(onFallingDown))
				table.insert(Events, Humanoid.Seated:Connect(onSeated))
				table.insert(Events, Humanoid.PlatformStanding:Connect(onPlatformStanding))
				table.insert(Events, Humanoid.Swimming:Connect(onSwimming))

				table.insert(Events, Player.Chatted:Connect(function(msg)
					local emote = ""
					if msg == "/e dance" then emote = dances[math.random(1, #dances)]
					elseif msg:sub(1,3) == "/e " then emote = msg:sub(4)
					elseif msg:sub(1,7) == "/emote " then emote = msg:sub(8) end
					if pose == "Standing" and emoteNames[emote] then playAnim(emote, 0.1, Humanoid) end
				end))

				playAnim("idle", 0.1, Humanoid)
				pose = "Standing"

				while Figure.Parent and Animate do
					if not Animate.Disabled then
						local _, t = waitCustom(0.1)
						local now = t
						local dt = now - lastTick
						lastTick = now

						if jumpAnimTime > 0 then jumpAnimTime -= dt end
						if pose == "FreeFall" and jumpAnimTime <= 0 then playAnim("fall", fallTransitionTime, Humanoid) end
						if pose == "Seated" then playAnim("sit", 0.5, Humanoid); moveSit(); return end
						if pose == "Running" then playAnim("walk", 0.1, Humanoid) end
						if pose == "Dead" or pose == "GettingUp" or pose == "FallingDown" or pose == "Seated" or pose == "PlatformStanding" then
							stopAllAnimations()
						end

						local tool = getTool()
						if tool and tool:FindFirstChild("Handle") then
							local tAnim = getToolAnim(tool)
							if tAnim then toolAnim = tAnim.Value; tAnim.Parent = nil; toolAnimTime = now + 0.3 end
							if now > toolAnimTime then toolAnimTime = 0; toolAnim = "None" end
							animateTool()
						else
							stopToolAnims(); toolAnim = "None"; toolAnimTime = 0
						end
					end
				end
			end)
		else
			FakeRig.Animate.Disabled = true
			FakeRig.Animate.Disabled = false
		end
	end)
end

-- Movement velocity
if Global.MovementVelocity then
	local function mag(v) return math.sqrt(v.X*v.X + v.Y*v.Y + v.Z*v.Z) end
	local function updateVel()
		local dir = FakeRig.HumanoidRootPart.Velocity * Global.Velocity
		if dir == Vector3.new() then
			Velocity = Global.VelocityVector * Global.Velocity
		else
			Velocity = dir * (mag(Global.Velocity * Global.VelocityVector) / mag(dir))
		end
		for _, bv in ipairs(BodyVel) do bv.Velocity = Velocity end
	end
	if Global.MultiThread then
		table.insert(Events, RunService.Stepped:Connect(updateVel))
	else
		table.insert(SteppedSingleEvents, updateVel)
	end
end

-- Respawn handling
local function cleanup()
	if FakeRig then FakeRig:Destroy() end
	for _, e in ipairs(Events) do pcall(function() e:Disconnect() end) end
	Events = {}
	FakeRig = nil
end

local function onDeath()
	Player.Character = RealRig
	RealRig.Parent = workspace
	cleanup()
end

table.insert(Events, FakeRig.Humanoid.Died:Connect(onDeath))
table.insert(Events, RealRig.Humanoid.Died:Connect(onDeath))
table.insert(Events, Player.CharacterAdded:Connect(cleanup))

if Global.MultiThread then
	table.insert(Events, RunService.Heartbeat:Connect(function()
		if FakeRig and FakeRig:FindFirstChild("HumanoidRootPart") then
			if FakeRig.HumanoidRootPart.Position.Y <= workspace.FallenPartsDestroyHeight + 3 then
				if Global.AntiVoid then
					local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
					FakeRig:MoveTo(spawn and spawn.Position or Vector3.new(0, 20, 0))
				else
					onDeath()
				end
			end
		end
	end))
else
	table.insert(SteppedSingleEvents, function()
		if FakeRig and FakeRig:FindFirstChild("HumanoidRootPart") then
			if FakeRig.HumanoidRootPart.Position.Y <= workspace.FallenPartsDestroyHeight + 3 then
				if Global.AntiVoid then
					local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
					FakeRig:MoveTo(spawn and spawn.Position or Vector3.new(0, 20, 0))
				else
					onDeath()
				end
			end
		end
	end)
end

notify("Netted in " .. string.format("%.5f", tick() - SpeedTest), 3)
notify(Ping:GetValue() < 50 and ("Ping is " .. math.round(Ping:GetValue()) .. "ms, most likely stable")
	or Ping:GetValue() < 100 and ("Ping is " .. math.round(Ping:GetValue()) .. "ms, might jitter but stable")
	or ("Ping is " .. math.round(Ping:GetValue()) .. "ms, possibly unstable/delayed"))
