local UIS = game:GetService("UserInputService")

local gui = Instance.new("ScreenGui")
gui.Name = "SmallKeyboard"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 150, 0, 116)
panel.Position = UDim2.new(0.5, -75, 0.5, -58)
panel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
panel.BorderSizePixel = 0
panel.Active = true
panel.Parent = gui

local dragBar = Instance.new("TextButton")
dragBar.Size = UDim2.new(1, 0, 0, 20)
dragBar.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
dragBar.Text = "DRAG"
dragBar.TextColor3 = Color3.fromRGB(255, 255, 255)
dragBar.TextSize = 11
dragBar.BorderSizePixel = 0
dragBar.Parent = panel

-- Drag the GUI using the DRAG bar
local dragging = false
local dragInput
local dragStart
local startPosition

dragBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = panel.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

local keysFrame = Instance.new("Frame")
keysFrame.Position = UDim2.new(0, 5, 0, 24)
keysFrame.Size = UDim2.new(1, -10, 1, -29)
keysFrame.BackgroundTransparency = 1
keysFrame.Parent = panel

local layout = Instance.new("UIGridLayout")
layout.CellSize = UDim2.new(0, 26, 0, 24)
layout.CellPadding = UDim2.new(0, 2, 0, 2)
layout.FillDirectionMaxCells = 5
layout.Parent = keysFrame

local keys = {
    "Q", "E", "Y", "R", "F",
    "K", "Z", "C", "V", "T",
    "U", "J"
}

for _, letter in ipairs(keys) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 26, 0, 24)
    button.BackgroundColor3 = Color3.fromRGB(75, 75, 75)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Text = letter
    button.TextSize = 12
    button.BorderSizePixel = 0
    button.Parent = keysFrame

    local keyCode = Enum.KeyCode[letter]
    local held = false

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            if not held then
                held = true
                keypress(keyCode)
            end
        end
    end)

    button.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            if held then
                held = false
                keyrelease(keyCode)
            end
        end
    end)
end
