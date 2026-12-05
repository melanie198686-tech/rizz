-- Pandoris Admin [BETA]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local parent = (gethui and gethui()) or (pcall(function() return game.CoreGui end) and game.CoreGui) or LP:WaitForChild("PlayerGui")
pcall(function() if parent:FindFirstChild("PandorisAdmin") then parent.PandorisAdmin:Destroy() end end)

local function new(class, props, kids)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    for _, c in ipairs(kids or {}) do c.Parent = o end
    return o
end
local function tw(o, t, props, style, dir)
    local tween = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    tween:Play()
    return tween
end

------------------------------------------------------------------ GUI (brighter text, clearer greys)
local BAR = Color3.fromRGB(75, 75, 85)      -- Lighter grey top bar
local BTN = Color3.fromRGB(60, 60, 70)      -- Lighter grey buttons
local BTN_ON = Color3.fromRGB(95, 95, 110)  -- Highlighted button
local WHITE = Color3.fromRGB(255, 255, 255) -- Pure white for text
local DIM = Color3.fromRGB(200, 200, 200)   -- Bright light-grey for labels
local LINE = Color3.fromRGB(120, 120, 130)  -- Clearer separator lines
local ACC2 = Color3.fromRGB(0, 170, 255)
local GREEN, RED = Color3.fromRGB(110, 255, 160), Color3.fromRGB(255, 100, 110)

local gui = new("ScreenGui", {Name = "PandorisAdmin", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
gui.Parent = parent

local main = new("CanvasGroup", {Size = UDim2.fromOffset(520, 320), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, -160),
    BackgroundColor3 = Color3.fromRGB(45, 45, 50), BorderSizePixel = 0, GroupTransparency = 1, Parent = gui})
new("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(55, 55, 65), Color3.fromRGB(35, 35, 40)), Rotation = 90, Parent = main})
local uiScale = new("UIScale", {Scale = 0.94, Parent = main})

local bar = new("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = BAR, BorderSizePixel = 0, Parent = main})
new("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "Pandoris Admin [BETA]", Font = Enum.Font.SourceSansBold, TextSize = 15, TextColor3 = WHITE, Parent = bar})

local function squareBtn(x, color, hover)
    local b = new("TextButton", {Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, x, 0, 5), BackgroundColor3 = color, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Parent = bar})
    b.MouseEnter:Connect(function() tw(b, 0.15, {BackgroundColor3 = hover}) end)
    b.MouseLeave:Connect(function() tw(b, 0.2, {BackgroundColor3 = color}) end)
    return b
end
local minBtn = squareBtn(-44, Color3.fromRGB(150, 150, 150), Color3.fromRGB(190, 190, 190))
local closeBtn = squareBtn(-22, Color3.fromRGB(210, 50, 50), Color3.fromRGB(250, 80, 80))

local body = new("Frame", {Size = UDim2.new(1, 0, 1, -28), Position = UDim2.fromOffset(0, 28), BackgroundTransparency = 1, Parent = main})

-- open animation
tw(main, 0.3, {GroupTransparency = 0})
tw(uiScale, 0.4, {Scale = 1}, Enum.EasingStyle.Back)

-- dragging
do
    local dragging, start, startPos
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, start, startPos = true, i.Position, main.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - start
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

-- pages (left) + tab buttons (right)
local pagesHolder = new("Frame", {Size = UDim2.new(1, -150, 1, 0), BackgroundTransparency = 1, Parent = body})
local pages, tabButtons = {}, {}
local function makePage(name)
    local p = new("CanvasGroup", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, GroupTransparency = 1, Parent = pagesHolder})
    pages[name] = p
    return p
end
local cmdPage, setPage = makePage("Commands"), makePage("Settings")

local currentTab
local function setTab(name, instant)
    if currentTab == name then return end
    local old = currentTab and pages[currentTab]
    currentTab = name
    for n, b in pairs(tabButtons) do tw(b, 0.2, {BackgroundColor3 = (n == name) and BTN_ON or BTN}) end
    if old then
        tw(old, 0.12, {GroupTransparency = 1})
        task.delay(0.13, function() if pages[currentTab] ~= old then old.Visible = false end end)
    end
    local p = pages[name]
    p.Visible = true
    if instant then
        p.GroupTransparency = 0
    else
        p.GroupTransparency = 1
        task.delay(0.12, function() tw(p, 0.2, {GroupTransparency = 0}) end)
    end
end
for i, name in ipairs({"Commands", "Settings"}) do
    local b = new("TextButton", {Size = UDim2.fromOffset(124, 24), Position = UDim2.new(1, -132, 0, 8 + (i - 1) * 30), BackgroundColor3 = BTN, BorderSizePixel = 0, Text = name,
        Font = Enum.Font.SourceSans, TextSize = 16, TextColor3 = WHITE, AutoButtonColor = false, Parent = body})
    b.MouseEnter:Connect(function() if currentTab ~= name then tw(b, 0.15, {BackgroundColor3 = Color3.fromRGB(80, 80, 90)}) end end)
    b.MouseLeave:Connect(function() if currentTab ~= name then tw(b, 0.2, {BackgroundColor3 = BTN}) end end)
    b.MouseButton1Click:Connect(function() setTab(name) end)
    tabButtons[name] = b
end

-- Commands page: search row + list
new("Frame", {Size = UDim2.fromOffset(12, 12), Position = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, Parent = cmdPage},
    {new("UIStroke", {Color = WHITE, Thickness = 1.5})})
new("Frame", {Size = UDim2.fromOffset(7, 2), Position = UDim2.fromOffset(21, 27), Rotation = 45, BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = cmdPage})
local search = new("TextBox", {Size = UDim2.new(1, -40, 0, 26), Position = UDim2.fromOffset(34, 6), BackgroundTransparency = 1, ClearTextOnFocus = false, Text = "", PlaceholderText = "Search",
    PlaceholderColor3 = Color3.fromRGB(180, 180, 180), Font = Enum.Font.SourceSans, TextSize = 17, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, Parent = cmdPage})
local underline = new("Frame", {Size = UDim2.new(1, -16, 0, 1), Position = UDim2.fromOffset(8, 34), BackgroundColor3 = LINE, BorderSizePixel = 0, Parent = cmdPage})
search.Focused:Connect(function() tw(underline, 0.25, {BackgroundColor3 = ACC2}) end)
search.FocusLost:Connect(function() tw(underline, 0.3, {BackgroundColor3 = LINE}) end)

local list = new("ScrollingFrame", {Size = UDim2.new(1, -8, 1, -42), Position = UDim2.fromOffset(8, 38), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = cmdPage}, {new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder})})

-- feedback without a text log: the underline flashes (green ok / red error)
local sayTimer = 0
local function say(_, color)
    color = color or ACC2
    sayTimer = tick()
    local thisTimer = sayTimer
    underline.BackgroundColor3 = color
    task.delay(0.8, function()
        if sayTimer == thisTimer then
            tw(underline, 0.3, {BackgroundColor3 = search:IsFocused() and ACC2 or LINE})
        end
    end)
end

-- Settings page
local avatar = new("ImageLabel", {Size = UDim2.fromOffset(84, 84), Position = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.fromRGB(60, 60, 65), BorderSizePixel = 0, Image = "", Parent = setPage},
    {new("UIStroke", {Color = Color3.fromRGB(120, 120, 130), Thickness = 2})})
task.spawn(function()
    local ok, img = pcall(function()
        return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
    end)
    if ok then avatar.Image = img end
end)
local function field(labelText, y)
    new("TextLabel", {Size = UDim2.fromOffset(200, 14), Position = UDim2.fromOffset(112, y), BackgroundTransparency = 1, Text = labelText, Font = Enum.Font.SourceSans, TextSize = 13, TextColor3 = DIM,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = setPage})
    return new("TextLabel", {Size = UDim2.new(1, -120, 0, 22), Position = UDim2.fromOffset(112, y + 14), BackgroundTransparency = 1, Text = "", Font = Enum.Font.SourceSans, TextSize = 18, TextColor3 = WHITE,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = setPage})
end
local nameVal = field("Username", 12)
local dispVal = field("Display name", 54)
local joinVal = field("Joined Roblox", 96)

local censor = {name = false, display = false}
local function mask(s) return string.rep("*", #s) end
local function refreshSettings()
    nameVal.Text = censor.name and mask(LP.Name) or LP.Name
    dispVal.Text = censor.display and mask(LP.DisplayName) or LP.DisplayName
end
joinVal.Text = os.date("%B %d, %Y", os.time() - LP.AccountAge * 86400) .. "  -  " .. LP.AccountAge .. " days"
refreshSettings()

local function toggleButton(textOff, textOn, xScale, xOff, key)
    local b = new("TextButton", {Size = UDim2.new(0.5, -12, 0, 32), Position = UDim2.new(xScale, xOff, 0, 146), BackgroundColor3 = BTN, BorderSizePixel = 0, Text = textOff,
        Font = Enum.Font.SourceSans, TextSize = 16, TextColor3 = WHITE, AutoButtonColor = false, Parent = setPage})
    b.MouseEnter:Connect(function() if not censor[key] then tw(b, 0.15, {BackgroundColor3 = Color3.fromRGB(80, 80, 90)}) end end)
    b.MouseLeave:Connect(function() if not censor[key] then tw(b, 0.2, {BackgroundColor3 = BTN}) end end)
    b.MouseButton1Click:Connect(function()
        censor[key] = not censor[key]
        refreshSettings()
        b.Text = censor[key] and textOn or textOff
        tw(b, 0.2, {BackgroundColor3 = censor[key] and BTN_ON or BTN})
    end)
end
toggleButton("Censor name", "Show name", 0, 8, "name")
toggleButton("Censor display name", "Show display name", 0.5, 4, "display")

-- minimize / hide
local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        tw(main, 0.3, {Size = UDim2.fromOffset(520, 28)})
        task.delay(0.18, function() if minimized then body.Visible = false end end)
    else
        body.Visible = true
        tw(main, 0.35, {Size = UDim2.fromOffset(520, 320)}, Enum.EasingStyle.Back)
    end
end)
local shown = true
local function setShown(v)
    shown = v
    if v then
        gui.Enabled = true
        tw(main, 0.25, {GroupTransparency = 0})
        tw(uiScale, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
    else
        tw(main, 0.18, {GroupTransparency = 1})
        tw(uiScale, 0.18, {Scale = 0.95})
        task.delay(0.2, function() if not shown then gui.Enabled = false end end)
    end
end
UIS.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightShift then setShown(not shown) end
end)

------------------------------------------------------------------ helpers
local function getChar() return LP.Character end
local function getHum() local c = getChar() return c and c:FindFirstChildOfClass("Humanoid") end
local function getHRP() local c = getChar() return c and c:FindFirstChild("HumanoidRootPart") end

local function findPlayer(name)
    if not name then return nil end
    name = name:lower()
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower() == name or p.DisplayName:lower() == name then return p end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower():sub(1, #name) == name or p.DisplayName:lower():sub(1, #name) == name then return p end
    end
end

------------------------------------------------------------------ kick / ban (client-side model removal)
local banned = {}
local hooked = {}

-- NEW: Freezes character, stops anims, waits 3 seconds, then deletes
local function removeModel(p)
    task.spawn(function()
        local c = p.Character
        if c then
            local hum = c:FindFirstChildOfClass("Humanoid")
            local hrp = c:FindFirstChild("HumanoidRootPart")
            
            -- Freeze the player instantly
            if hum then
                hum.WalkSpeed = 0
                hum.JumpPower = 0
                hum.JumpHeight = 0
                hum.PlatformStand = true
            end
            
            -- Stop all animations
            if hum then
                local animator = hum:FindFirstChildOfClass("Animator")
                if animator then
                    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                        track:Stop(0)
                    end
                end
            end
            
            -- Stop movement physics
            if hrp then
                hrp.Anchored = true
                hrp.CanCollide = false
            end
            
            -- Wait exactly 3 seconds while frozen
            task.wait(3)
            
            -- Delete from your screen
            if c and c.Parent then
                pcall(function() c:Destroy() end)
            end
        end
    end)
end

local function hookPlayer(p)
    if hooked[p] or p == LP then return end
    hooked[p] = true
    p.CharacterAdded:Connect(function(c)
        if banned[p.UserId] then 
            task.spawn(function()
                task.wait(3)
                pcall(function() c:Destroy() end) 
            end)
        end
    end)
end
for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
Players.PlayerAdded:Connect(hookPlayer)

------------------------------------------------------------------ fly
local flyConn, flyBV, flyBG
local function stopFly()
    if flyConn then flyConn:Disconnect() flyConn = nil end
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
    local hum = getHum()
    if hum then hum.PlatformStand = false pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
end
local function startFly(speed)
    stopFly()
    local hum, hrp = getHum(), getHRP()
    if not (hum and hrp) then say("", RED) return end
    speed = speed or 50
    flyBV = new("BodyVelocity", {MaxForce = Vector3.new(1e9, 1e9, 1e9), Velocity = Vector3.zero, Parent = hrp})
    flyBG = new("BodyGyro", {MaxTorque = Vector3.new(1e9, 1e9, 1e9), P = 12000, D = 700, CFrame = hrp.CFrame, Parent = hrp})
    hum.PlatformStand = true
    local vel = Vector3.zero
    flyConn = RunService.RenderStepped:Connect(function(dt)
        if not (hrp and hrp.Parent) then stopFly() return end
        local cam = workspace.CurrentCamera
        local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
        local dir = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir += look end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= look end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir += right end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= right end
        if UIS:IsKeyDown(Enum.KeyCode.E) or UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.Q) or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
        if dir.Magnitude == 0 and hum.MoveDirection.Magnitude > 0 then
            local md = hum.MoveDirection
            local flatLook = Vector3.new(look.X, 0, look.Z)
            local fwd = flatLook.Magnitude > 0.01 and md:Dot(flatLook.Unit) or 0
            dir = md + Vector3.yAxis * (look.Y * math.max(fwd, 0))
        end
        if dir.Magnitude > 0 then dir = dir.Unit end
        local boost = UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 2 or 1
        vel = vel:Lerp(dir * speed * boost, math.clamp(dt * 8, 0, 1))
        flyBV.Velocity = vel
        local flat = Vector3.new(look.X, 0, look.Z)
        if flat.Magnitude > 0.01 then
            local lean = math.clamp(vel:Dot(look) / (speed * boost), -1, 1) * 28
            flyBG.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat) * CFrame.Angles(-math.rad(lean), 0, 0)
        end
    end)
end

------------------------------------------------------------------ noclip
local noclipConn
local noclipTouched = {}
local function stopNoclip()
    if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    for part in pairs(noclipTouched) do
        if part.Parent then part.CanCollide = true end
    end
    noclipTouched = {}
end
local function startNoclip()
    stopNoclip()
    noclipConn = RunService.Stepped:Connect(function()
        local c = getChar()
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then
                noclipTouched[p] = true
                p.CanCollide = false
            end
        end
    end)
end
LP.CharacterAdded:Connect(function() stopFly() stopNoclip() end)

------------------------------------------------------------------ R6 / R15
local r6Model, stashedChar

local function startR6Anims(model)
    local hum = model:FindFirstChildOfClass("Humanoid")
    local hrp = model:FindFirstChild("HumanoidRootPart")
    if not (hum and hrp) then return end
    local ids = {idle1 = 180435571, idle2 = 180435792, walk = 180426354, jump = 125750702, fall = 180436148, climb = 180436334, sit = 178130996}
    local animator = hum:FindFirstChildOfClass("Animator") or new("Animator", {Parent = hum})
    for _, t in ipairs(animator:GetPlayingAnimationTracks()) do t:Stop(0) end
    local function load(name, looped, prio)
        local a = new("Animation", {Name = name, AnimationId = "rbxassetid://" .. ids[name], Parent = model})
        local t = animator:LoadAnimation(a)
        t.Looped, t.Priority = looped, prio
        return t
    end
    local idle1 = load("idle1", true, Enum.AnimationPriority.Idle)
    local idle2 = load("idle2", true, Enum.AnimationPriority.Idle)
    local walk  = load("walk", true, Enum.AnimationPriority.Core)
    local jump  = load("jump", false, Enum.AnimationPriority.Action)
    local fall  = load("fall", true, Enum.AnimationPriority.Action)
    local climb = load("climb", true, Enum.AnimationPriority.Action)
    local sit   = load("sit", true, Enum.AnimationPriority.Action)
    local current, idleSwitch = nil, 0
    local function play(t, fade)
        if current == t then return end
        if current then current:Stop(fade or 0.15) end
        current = t
        t:Play(fade or 0.15)
    end
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if not model.Parent or hum.Health <= 0 then conn:Disconnect() return end
        local st = hum:GetState()
        local v = hrp.AssemblyLinearVelocity
        local speed = Vector3.new(v.X, 0, v.Z).Magnitude
        if st == Enum.HumanoidStateType.Seated then play(sit)
        elseif st == Enum.HumanoidStateType.Climbing then play(climb)
        elseif st == Enum.HumanoidStateType.Jumping then play(jump, 0.1)
        elseif st == Enum.HumanoidStateType.Freefall then if current ~= jump then play(fall, 0.2) end
        elseif speed > 1 or hum.MoveDirection.Magnitude > 0 then
            play(walk)
            walk:AdjustSpeed(math.clamp(speed / 14.5, 0.4, 2))
        else
            if current ~= idle1 and current ~= idle2 then idleSwitch = tick() play(idle1)
            elseif current == idle1 and tick() - idleSwitch > 9 and math.random() < 0.01 then idleSwitch = tick() play(idle2)
            elseif current == idle2 and tick() - idleSwitch > 3 then idleSwitch = tick() play(idle1) end
        end
    end)
end

local function toR6()
    if r6Model and r6Model.Parent then say("") return end
    local char = getChar()
    local hum, hrp = getHum(), getHRP()
    if not (hum and hrp) then say("", RED) return end
    if hum.RigType == Enum.HumanoidRigType.R6 then say("") return end
    local ok = pcall(function()
        local desc = hum:GetAppliedDescription()
        local r6 = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R6)
        r6.Name = LP.Name
        r6:PivotTo(hrp.CFrame)
        LP.Character = r6
        r6.Parent = workspace
        Camera.CameraSubject = r6:FindFirstChildOfClass("Humanoid")
        char.Parent = nil
        stashedChar, r6Model = char, r6
        startR6Anims(r6)
    end)
    say("", ok and GREEN or RED)
end

local function toR15()
    if r6Model and stashedChar then
        local ok = pcall(function()
            local pivot = r6Model:GetPivot()
            LP.Character = stashedChar
            stashedChar.Parent = workspace
            stashedChar:PivotTo(pivot)
            local hum = stashedChar:FindFirstChildOfClass("Humanoid")
            if hum then Camera.CameraSubject = hum end
            r6Model:Destroy()
            local an = stashedChar:FindFirstChild("Animate")
            if an and an:IsA("LocalScript") then an.Disabled = true task.wait() an.Disabled = false end
            r6Model, stashedChar = nil, nil
        end)
        say("", ok and GREEN or RED)
    else
        say("")
    end
end

------------------------------------------------------------------ extras state
local infJumpConn
local espOn, espObjs, espConns = false, {}, {}
local function espClear()
    espOn = false
    for _, h in pairs(espObjs) do pcall(function() h:Destroy() end) end
    for _, c in pairs(espConns) do c:Disconnect() end
    espObjs, espConns = {}, {}
end
local function espPlayer(p)
    if p == LP then return end
    local function put(char)
        if not (espOn and char) then return end
        if espObjs[p] then espObjs[p]:Destroy() end
        espObjs[p] = new("Highlight", {FillColor = ACC2, FillTransparency = 0.6, OutlineColor = WHITE, Parent = char})
    end
    put(p.Character)
    if espConns[p] then espConns[p]:Disconnect() end
    espConns[p] = p.CharacterAdded:Connect(put)
end

------------------------------------------------------------------ command registry
local commands, order = {}, {}
local function add(name, usage, fn, aliases)
    local c = {name = name, usage = usage, fn = fn, aliases = aliases or {}}
    commands[name] = c
    for _, a in ipairs(c.aliases) do commands[a] = c end
    table.insert(order, c)
end

add("cmds", "cmds / commands", function() say("") end, {"commands"})

add("kick", "kick [plr] [reason]", function(a)
    local p = findPlayer(a[1])
    if not p or p == LP then say("", RED) return end
    removeModel(p)
    say("", GREEN)
end)
add("ban", "ban [plr] [reason]", function(a)
    local p = findPlayer(a[1])
    if not p or p == LP then say("", RED) return end
    banned[p.UserId] = true
    hookPlayer(p)
    removeModel(p)
    say("", GREEN)
end)
add("unban", "unban [plr]", function(a)
    local p = findPlayer(a[1])
    if not p then say("", RED) return end
    banned[p.UserId] = nil
    say("", GREEN)
end)

add("fly", "fly [speed]", function(a) startFly(tonumber(a[1])) say("", GREEN) end)
add("unfly", "unfly", function() stopFly() say("", GREEN) end)
add("noclip", "noclip", function() startNoclip() say("", GREEN) end)
add("unnoclip", "unnoclip", function() stopNoclip() say("", GREEN) end, {"clip"})
add("r6", "r6", toR6)
add("r15", "r15", toR15)

add("speed", "speed [number]", function(a)
    local h = getHum() if not h then say("", RED) return end
    h.WalkSpeed = tonumber(a[1]) or 16 say("", GREEN)
end, {"walkspeed", "ws"})
add("jumppower", "jumppower [number]", function(a)
    local h = getHum() if not h then say("", RED) return end
    h.UseJumpPower = true h.JumpPower = tonumber(a[1]) or 50 say("", GREEN)
end, {"jp"})
add("infjump", "infjump", function()
    if infJumpConn then infJumpConn:Disconnect() end
    infJumpConn = UIS.JumpRequest:Connect(function() local h = getHum() if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end)
    say("", GREEN)
end)
add("uninfjump", "uninfjump", function()
    if infJumpConn then infJumpConn:Disconnect() infJumpConn = nil end
    say("", GREEN)
end)
add("esp", "esp", function()
    espClear() espOn = true
    for _, p in ipairs(Players:GetPlayers()) do espPlayer(p) end
    espConns["_added"] = Players.PlayerAdded:Connect(espPlayer)
    say("", GREEN)
end)
add("unesp", "unesp", function() espClear() say("", GREEN) end)
add("goto", "goto [plr]", function(a)
    local p = findPlayer(a[1])
    local hrp = getHRP()
    local thrp = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if not (hrp and thrp) then say("", RED) return end
    hrp.CFrame = thrp.CFrame * CFrame.new(0, 0, 3)
    say("", GREEN)
end, {"tp", "to"})
add("view", "view [plr]", function(a)
    local p = findPlayer(a[1])
    local h = p and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if not h then say("", RED) return end
    Camera.CameraSubject = h say("", GREEN)
end, {"spectate"})
add("unview", "unview", function()
    local h = getHum() if h then Camera.CameraSubject = h end say("", GREEN)
end, {"unspectate"})
add("fov", "fov [number]", function(a) Camera.FieldOfView = tonumber(a[1]) or 70 say("", GREEN) end)
add("gravity", "gravity [number]", function(a) workspace.Gravity = tonumber(a[1]) or 196.2 say("", GREEN) end, {"grav"})
add("sit", "sit", function() local h = getHum() if h then h.Sit = true end say("", GREEN) end)
add("reset", "reset", function()
    local h = getHum()
    if h then pcall(function() h:ChangeState(Enum.HumanoidStateType.Dead) end) h.Health = 0 end
    say("", GREEN)
end, {"re", "respawn"})
add("rejoin", "rejoin", function() say("") TeleportService:Teleport(game.PlaceId, LP) end, {"rj"})

------------------------------------------------------------------ list rows + search
local rows = {}
for i, c in ipairs(order) do
    local b = new("TextButton", {Size = UDim2.new(1, -8, 0, 24), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, Text = c.usage, Font = Enum.Font.SourceSans,
        TextSize = 18, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, LayoutOrder = i, Parent = list},
        {new("UIPadding", {PaddingLeft = UDim.new(0, 6)})})
    b.MouseEnter:Connect(function() tw(b, 0.12, {BackgroundTransparency = 0.9}) end)
    b.MouseLeave:Connect(function() tw(b, 0.18, {BackgroundTransparency = 1}) end)
    b.MouseButton1Click:Connect(function()
        if c.name == "cmds" then search.Text = "" return end
        search.Text = c.name .. " "
        search:CaptureFocus()
    end)
    rows[c] = b
end

local function refilter()
    local token = (search.Text:match("^%s*(%S*)") or ""):lower()
    local k = 0
    for _, c in ipairs(order) do
        local b = rows[c]
        local show = token == ""
        if not show then
            if c.name:find(token, 1, true) then show = true end
            for _, a in ipairs(c.aliases) do if a:find(token, 1, true) then show = true end end
        end
        if show and not b.Visible then
            b.TextTransparency = 1
            k += 1
            task.delay(k * 0.015, function() tw(b, 0.2, {TextTransparency = 0}) end)
        end
        b.Visible = show
    end
end
search:GetPropertyChangedSignal("Text"):Connect(refilter)

local function run(text)
    local parts = {}
    for w in text:gmatch("%S+") do table.insert(parts, w) end
    if #parts == 0 then return end
    local name = table.remove(parts, 1):lower()
    local c = commands[name]
    if not c then say("", RED) return end
    local ok = pcall(c.fn, parts)
    if not ok then say("", RED) end
end
search.FocusLost:Connect(function(enter)
    if enter then
        local t = search.Text
        search.Text = ""
        run(t)
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    stopFly() stopNoclip() espClear()
    if infJumpConn then infJumpConn:Disconnect() end
    tw(main, 0.2, {GroupTransparency = 1})
    tw(uiScale, 0.2, {Scale = 0.94})
    task.delay(0.25, function() gui:Destroy() end)
end)

setTab("Commands", true)
