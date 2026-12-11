
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove old GUI
local old = playerGui:FindFirstChild("MobileKeyboard")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MobileKeyboard"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local function createButton(letter, position, keyCode)
    local button = Instance.new("TextButton")
    button.Name = "Button" .. letter
    button.Size = UDim2.fromOffset(55, 55)
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    button.BackgroundTransparency = 0.15
    button.Text = letter
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = 25
    button.Font = Enum.Font.GothamBold
    button.BorderSizePixel = 0
    button.Active = true
    button.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = button

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(100, 100, 100)
    stroke.Thickness = 2
    stroke.Parent = button

    -- Drag button
    local dragging = false
    local dragStart
    local startPosition
    local moved = false

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            moved = false
            dragStart = input.Position
            startPosition = button.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if not dragging then return end

        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement then

            local delta = input.Position - dragStart

            if delta.Magnitude > 8 then
                moved = true
            end

            button.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then

            if dragging then
                dragging = false

                if not moved then
                    -- Put your C or V ability code here.
                    print("Pressed " .. letter)
                end
            end
        end
    end)

    return button
end

-- Create C and V buttons
createButton(
    "C",
    UDim2.new(1, -190, 1, -180),
    Enum.KeyCode.C
)

createButton(
    "V",
    UDim2.new(1, -120, 1, -180),
    Enum.KeyCode.V
)

print("Mobile C/V keyboard loaded!")
