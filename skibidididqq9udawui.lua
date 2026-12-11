
-- Delta Mobile: C + V buttons only

local gui = Instance.new("ScreenGui")
gui.Name = "CVButtons"
gui.ResetOnSpawn = false
gui.Parent = gethui()

local UIS = game:GetService("UserInputService")

local function makeButton(letter, position)
    local button = Instance.new("TextButton")
    button.Name = letter
    button.Size = UDim2.fromOffset(52, 52)
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Text = letter
    button.TextSize = 23
    button.Font = Enum.Font.GothamBold
    button.Active = true
    button.AutoButtonColor = true
    button.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = button

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(158, 0, 255)
    stroke.Thickness = 1.5
    stroke.Parent = button

    local dragging = false
    local moved = false
    local dragInput
    local startPos
    local startInputPos

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            moved = false
            startPos = button.Position
            startInputPos = input.Position

            if input.UserInputType == Enum.UserInputType.Touch then
                dragInput = input
            end
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if not dragging then return end

        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input == dragInput then
            local delta = input.Position - startInputPos

            if math.abs(delta.X) > 5 or math.abs(delta.Y) > 5 then
                moved = true
            end

            if moved then
                button.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            end
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1
        ) then
            dragging = false
            dragInput = nil

            if not moved then
                keypress(Enum.KeyCode[letter])
                task.wait(0.08)
                keyrelease(Enum.KeyCode[letter])
            end
        end
    end)
end

makeButton("C", UDim2.new(0.72, 0, 0.65, 0))
makeButton("V", UDim2.new(0.82, 0, 0.65, 0))
