
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Mobile only
if not UIS.TouchEnabled then return end

-- Remove old GUI
local old = playerGui:FindFirstChild("MobileKeys")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MobileKeys"
gui.ResetOnSpawn = false
gui.Parent = playerGui

-- Events for your game scripts
local CPressed = Instance.new("BindableEvent")
CPressed.Name = "CPressed"
CPressed.Parent = gui

local VPressed = Instance.new("BindableEvent")
VPressed.Name = "VPressed"
VPressed.Parent = gui

local function createKey(letter, x, event)
    local button = Instance.new("TextButton")
    button.Name = letter
    button.Size = UDim2.fromOffset(55, 55)
    button.Position = UDim2.new(1, x, 1, -180)
    button.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    button.BackgroundTransparency = 0.15
    button.Text = letter
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = 25
    button.Font = Enum.Font.GothamBold
    button.Parent = gui
    button.Active = true

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = button

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(100, 100, 100)
    stroke.Thickness = 2
    stroke.Parent = button

    local dragging = false
    local moved = false
    local startTouch
    local startPos
    local activeInput

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            if activeInput then return end

            activeInput = input
            dragging = true
            moved = false
            startTouch = input.Position
            startPos = button.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and input == activeInput then
            local delta = input.Position - startTouch

            if delta.Magnitude > 8 then
                moved = true
            end

            button.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input == activeInput then
            dragging = false
            activeInput = nil

            if not moved then
                event:Fire()
            end
        end
    end)
end

createKey("C", -190, CPressed)
createKey("V", -120, VPressed)
