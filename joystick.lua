
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove old GUI
local old = playerGui:FindFirstChild("MobileJoystick")
if old then old:Destroy() end

-- Disable Roblox default controls
local PlayerModule = require(
    player.PlayerScripts:WaitForChild("PlayerModule")
)
local Controls = PlayerModule:GetControls()
Controls:Disable()

-- Hide default mobile controls
local function hideDefault()
    local touchGui = playerGui:FindFirstChild("TouchGui")
    if touchGui then
        touchGui.Enabled = false
    end
end

hideDefault()

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MobileJoystick"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

-- Joystick background
local base = Instance.new("Frame")
base.Name = "JoystickBase"
base.Size = UDim2.fromOffset(150, 150)
base.Position = UDim2.new(0, 45, 1, -190)
base.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
base.BackgroundTransparency = 0.3
base.BorderSizePixel = 0
base.Active = true
base.Parent = gui

local baseCorner = Instance.new("UICorner")
baseCorner.CornerRadius = UDim.new(1, 0)
baseCorner.Parent = base

-- Inner moving circle
local knob = Instance.new("Frame")
knob.Name = "JoystickKnob"
knob.Size = UDim2.fromOffset(65, 65)
knob.Position = UDim2.fromScale(0.5, 0.5)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
knob.BorderSizePixel = 0
knob.Parent = base

local knobCorner = Instance.new("UICorner")
knobCorner.CornerRadius = UDim.new(1, 0)
knobCorner.Parent = knob

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(65, 65, 65)
stroke.Thickness = 2
stroke.Parent = knob

-- Movement
local activeTouch = nil
local radius = 42
local movement = Vector2.zero

local function updateJoystick(position)
    local center = base.AbsolutePosition + base.AbsoluteSize / 2
    local offset = Vector2.new(position.X, position.Y) - center

    if offset.Magnitude > radius then
        offset = offset.Unit * radius
    end

    movement = Vector2.new(
        offset.X / radius,
        -offset.Y / radius
    )

    knob.Position = UDim2.new(
        0.5, offset.X,
        0.5, offset.Y
    )
end

base.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        if activeTouch then return end
        activeTouch = input
        updateJoystick(input.Position)
    end
end)

UIS.InputChanged:Connect(function(input)
    if activeTouch and input == activeTouch then
        updateJoystick(input.Position)
    end
end)

UIS.InputEnded:Connect(function(input)
    if input == activeTouch then
        activeTouch = nil
        movement = Vector2.zero
        knob.Position = UDim2.fromScale(0.5, 0.5)
    end
end)

-- Apply movement every frame
local RunService = game:GetService("RunService")

RunService.RenderStepped:Connect(function()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid:Move(
            Vector3.new(movement.X, 0, movement.Y),
            true
        )
    end
end)

print("Custom mobile joystick loaded!")
