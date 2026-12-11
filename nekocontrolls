
-- Delta Mobile: Compact movable keyboard

local gui = Instance.new("ScreenGui")
gui.Name = "MiniKeyboard"
gui.ResetOnSpawn = false
gui.Parent = gethui()

local UIS = game:GetService("UserInputService")

local keys = {
    "Q", "E", "Y", "B", "R",
    "F", "K", "Z", "X", "C",
    "V", "T", "U", "J", "G",
    "H", "P", "M", "N"
}

local panel = Instance.new("Frame")
panel.Name = "KeyboardPanel"
panel.Size = UDim2.fromOffset(190, 166)
panel.Position = UDim2.new(0.5, -95, 0.65, 0)
panel.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
panel.BackgroundTransparency = 0.08
panel.Active = true
panel.Parent = gui

Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 9)

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(150, 60, 220)
outline.Thickness = 1.5
outline.Parent = panel

-- Drag the entire panel using its top bar
local top = Instance.new("TextButton")
top.Size = UDim2.new(1, 0, 0, 20)
top.BackgroundColor3 = Color3.fromRGB(42, 30, 55)
top.Text = "MOVE"
top.TextColor3 = Color3.new(1, 1, 1)
top.TextSize = 10
top.Font = Enum.Font.GothamBold
top.Parent = panel
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 7)

local dragging = false
local dragStart
local panelStart

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        panelStart = panel.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            panelStart.X.Scale,
            panelStart.X.Offset + delta.X,
            panelStart.Y.Scale,
            panelStart.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Button grid
local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.fromOffset(32, 27)
grid.CellPadding = UDim2.fromOffset(3, 3)
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = panel

for i, letter in ipairs(keys) do
    local button = Instance.new("TextButton")
    button.Name = letter
    button.LayoutOrder = i
    button.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = letter
    button.TextSize = 14
    button.Font = Enum.Font.GothamBold
    button.Parent = panel

    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 5)

    button.MouseButton1Down:Connect(function()
        keypress(Enum.KeyCode[letter])
    end)

    button.MouseButton1Up:Connect(function()
        keyrelease(Enum.KeyCode[letter])
    end)

    button.TouchLongPress:Connect(function(_, state)
        if state == Enum.UserInputState.End then
            keyrelease(Enum.KeyCode[letter])
        end
    end)
end
