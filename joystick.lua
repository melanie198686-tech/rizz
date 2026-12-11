
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove old GUI
local old = playerGui:FindFirstChild("MobileJoystick")
if old then old:Destroy() end

-- Disable default controls
local PlayerModule = require(
    player.PlayerScripts:WaitForChild("PlayerModule")
)
local Controls = PlayerModule:GetControls()
Controls:Disable()

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MobileJoystick"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

-- Joystick base
local base = Instance.new("Frame")
base.Size = UDim2.fromOffset(110, 110)
base.Position = UDim2.new(0, 35, 1, -145)
base.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
base.BackgroundTransparency = 0.3
base.BorderSizePixel = 0
base.Active = true
base.Parent = gui

Instance.new("UICorner", base).CornerRadius = UDim.new(1, 0)

-- Joystick knob
local knob = Instance.new("Frame")
knob.Size = UDim2.fromOffset(48, 48)
knob.Position = UDim2.fromScale(0.5, 0.5)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
knob.BorderSizePixel = 0
knob.Parent = base

Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(100, 100, 100)
outline.Thickness = 2
outline.Parent = knob

-- Jump button
local jump = Instance.new("TextButton")
jump.Name = "JumpButton"
jump.Size = UDim2.fromOffset(65, 65)
jump.Position = UDim2.new(1, -100, 1, -125)
jump.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
jump.BackgroundTransparency = 0.2
jump.Text = "JUMP"
jump.TextColor3 = Color3.fromRGB(255, 255, 255)
jump.TextScaled = true
jump.Font = Enum.Font.GothamBold
jump.BorderSizePixel = 0
jump.Parent = gui

Instance.new("UICorner", jump).CornerRadius = UDim.new(1, 0)

-- Movement variables
local activeTouch = nil
local radius = 30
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
    if input == activeTouch then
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

-- Jump
jump.Activated:Connect(function()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid.Jump = true
    end
end)

-- Character movement
RunService.RenderStepped:Connect(function()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid:Move(
            Vector3.new(movement.X, 0, -movement.Y),
            true
        )
    end
end)

print("Small mobile joystick + jump loaded!")

