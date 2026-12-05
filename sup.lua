-- Pandoris Admin [BETA]
-- Type a command in the search box and press Enter. Click a command in the list to fill it in.
-- Settings tab: profile picture, username, display name, join date + censor buttons.
-- RightShift hides/shows the window.  All effects are client-side (only you see them).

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

------------------------------------------------------------------ GUI (classic dark look, light polish)
local BG, BAR, BTN, BTN_ON = Color3.fromRGB(44, 44, 44), Color3.fromRGB(28, 28, 28), Color3.fromRGB(66, 66, 66), Color3.fromRGB(96, 96, 96)
local WHITE, DIM = Color3.new(1, 1, 1), Color3.new(1, 1, 1)
local LINE = Color3.fromRGB(95, 95, 95)
local ACC2 = Color3.fromRGB(0, 170, 255)
local GREEN, RED = Color3.fromRGB(110, 255, 160), Color3.fromRGB(255, 100, 110)

local gui = new("ScreenGui", {Name = "PandorisAdmin", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
gui.Parent = parent

local main = new("Frame", {Size = UDim2.fromOffset(520, 320), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, -160),
    BackgroundColor3 = BG, BorderSizePixel = 0, ClipsDescendants = true, Parent = gui})
local uiScale = new("UIScale", {Scale = 0.94, Parent = main})

local bar = new("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = BAR, BorderSizePixel = 0, Parent = main})
new("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "Pandoris Admin [BETA]", Font = Enum.Font.SourceSans, TextSize = 15, TextColor3 = WHITE, Parent = bar})
local function squareBtn(x, color, hover)
    local b = new("TextButton", {Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, x, 0, 5), BackgroundColor3 = color, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Parent = bar})
    b.MouseEnter:Connect(function() tw(b, 0.15, {BackgroundColor3 = hover}) end)
    b.MouseLeave:Connect(function() tw(b, 0.2, {BackgroundColor3 = color}) end)
    return b
end
local minBtn = squareBtn(-44, Color3.fromRGB(115, 115, 115), Color3.fromRGB(155, 155, 155))
local closeBtn = squareBtn(-22, Color3.fromRGB(190, 25, 25), Color3.fromRGB(230, 55, 55))

local body = new("Frame", {Size = UDim2.new(1, 0, 1, -28), Position = UDim2.fromOffset(0, 28), BackgroundTransparency = 1, Parent = main})

-- open animation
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
    local p = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = pagesHolder})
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
    if old then old.Visible = false end
    local p = pages[name]
    p.Visible = true
    if instant then
        p.Position = UDim2.fromOffset(0, 0)
    else
        p.Position = UDim2.fromOffset(18, 0)
        tw(p, 0.25, {Position = UDim2.fromOffset(0, 0)})
    end
end
for i, name in ipairs({"Commands", "Settings"}) do
    local b = new("TextButton", {Size = UDim2.fromOffset(124, 24), Position = UDim2.new(1, -132, 0, 8 + (i - 1) * 30), BackgroundColor3 = BTN, BorderSizePixel = 0, Text = name,
        Font = Enum.Font.SourceSans, TextSize = 16, TextColor3 = WHITE, AutoButtonColor = false, Parent = body}, {new("UICorner", {CornerRadius = UDim.new(0, 4)})})
    b.MouseEnter:Connect(function() if currentTab ~= name then tw(b, 0.15, {BackgroundColor3 = Color3.fromRGB(84, 84, 84)}) end end)
    b.MouseLeave:Connect(function() if currentTab ~= name then tw(b, 0.2, {BackgroundColor3 = BTN}) end end)
    b.MouseButton1Click:Connect(function() setTab(name) end)
    tabButtons[name] = b
end

-- Commands page: search row + list
new("Frame", {Size = UDim2.fromOffset(12, 12), Position = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, Parent = cmdPage},
    {new("UIStroke", {Color = WHITE, Thickness = 1.5}), new("UICorner", {CornerRadius = UDim.new(1, 0)})})
new("Frame", {Size = UDim2.fromOffset(7, 2), Position = UDim2.fromOffset(21, 27), Rotation = 45, BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = cmdPage})
local search = new("TextBox", {Size = UDim2.new(1, -40, 0, 26), Position = UDim2.fromOffset(34, 6), BackgroundTransparency = 1, ClearTextOnFocus = false, Text = "", PlaceholderText = "Search",
    PlaceholderColor3 = WHITE, Font = Enum.Font.SourceSans, TextSize = 17, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, Parent = cmdPage})
local underline = new("Frame", {Size = UDim2.new(1, -16, 0, 1), Position = UDim2.fromOffset(8, 34), BackgroundColor3 = LINE, BorderSizePixel = 0, Parent = cmdPage})
search.Focused:Connect(function() tw(underline, 0.25, {BackgroundColor3 = ACC2}) end)
search.FocusLost:Connect(function() tw(underline, 0.3, {BackgroundColor3 = LINE}) end)

local list = new("ScrollingFrame", {Size = UDim2.new(1, -8, 1, -42), Position = UDim2.fromOffset(8, 38), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = cmdPage}, {new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder})})

-- feedback without a text log: the underline flashes (green ok / red error)
local function say(_, color)
    color = color or ACC2
    underline.BackgroundColor3 = color
    tw(underline, 0.8, {BackgroundColor3 = search:IsFocused() and ACC2 or LINE})
end

-- Settings page
local avatar = new("ImageLabel", {Size = UDim2.fromOffset(84, 84), Position = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.fromRGB(66, 66, 66), BorderSizePixel = 0, Image = "", Parent = setPage},
    {new("UICorner", {CornerRadius = UDim.new(1, 0)}), new("UIStroke", {Color = Color3.fromRGB(130, 130, 130), Thickness = 2})})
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
        Font = Enum.Font.SourceSans, TextSize = 16, TextColor3 = WHITE, AutoButtonColor = false, Parent = setPage}, {new("UICorner", {CornerRadius = UDim.new(0, 4)})})
    b.MouseEnter:Connect(function() if not censor[key] then tw(b, 0.15, {BackgroundColor3 = Color3.fromRGB(84, 84, 84)}) end end)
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
        tw(uiScale, 0.3, {Scale = 1}, Enum.EasingStyle.Back)
    else
        tw(uiScale, 0.15, {Scale = 0.9})
        task.delay(0.16, function() if not shown then gui.Enabled = false end end)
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
local pendingRemoval = {}
local function removeModel(p)
    local c = p.Character
    if not c or pendingRemoval[p] then return end
    pendingRemoval[p] = true
    -- freeze first, then delete after 3 to 5 seconds
    for _, d in ipairs(c:GetDescendants()) do
        if d:IsA("BasePart") then d.Anchored = true end
    end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum.WalkSpeed = 0 hum.JumpPower = 0 end) end
    task.delay(math.random(3, 5), function()
        pendingRemoval[p] = nil
        if c.Parent then pcall(function() c:Destroy() end) end
    end)
end
local function hookPlayer(p)
    if hooked[p] or p == LP then return end
    hooked[p] = true
    p.CharacterAdded:Connect(function(c)
        if banned[p.UserId] then task.defer(function() pcall(function() c:Destroy() end) end) end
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

------------------------------------------------------------------ more commands
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local function num(v, d) return tonumber(v) or d end
local function charParts()
    local t, c = {}, getChar()
    if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then table.insert(t, p) end end end
    return t
end
local function clip(text) if setclipboard then setclipboard(text) return true end return false end

-- freeze / invisible / spin
local frozen = {}
add("freeze", "freeze", function()
    for _, p in ipairs(charParts()) do if not p.Anchored then frozen[p] = true p.Anchored = true end end
    say("", GREEN)
end, {"anchor"})
add("unfreeze", "unfreeze", function()
    for p in pairs(frozen) do if p.Parent then p.Anchored = false end end
    frozen = {} say("", GREEN)
end, {"thaw", "unanchor"})

local invisOrig = {}
add("invisible", "invisible", function()
    local c = getChar()
    if not c then say("", RED) return end
    for _, d in ipairs(c:GetDescendants()) do
        if invisOrig[d] == nil and d.Name ~= "HumanoidRootPart" then
            if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then invisOrig[d] = d.Transparency d.Transparency = 1 end
        end
    end
    say("", GREEN)
end, {"invis"})
add("visible", "visible", function()
    for d, t in pairs(invisOrig) do if d.Parent then d.Transparency = t end end
    invisOrig = {} say("", GREEN)
end, {"vis"})

local spinObj
add("spin", "spin [speed]", function(a)
    local hrp = getHRP()
    if not hrp then say("", RED) return end
    if spinObj then spinObj:Destroy() end
    spinObj = new("BodyAngularVelocity", {MaxTorque = Vector3.new(0, 1e9, 0), AngularVelocity = Vector3.new(0, num(a[1], 20), 0), P = 1e9, Parent = hrp})
    say("", GREEN)
end)
add("unspin", "unspin", function() if spinObj then spinObj:Destroy() spinObj = nil end say("", GREEN) end)

-- movement / character
add("jump", "jump", function() local h = getHum() if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end say("", GREEN) end)
add("hipheight", "hipheight [number]", function(a) local h = getHum() if not h then say("", RED) return end h.HipHeight = num(a[1], 2) say("", GREEN) end, {"hh"})
add("equiptools", "equiptools", function()
    local bp, c = LP:FindFirstChildOfClass("Backpack"), getChar()
    if bp and c then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then t.Parent = c end end end
    say("", GREEN)
end)
add("unequiptools", "unequiptools", function()
    local bp, c = LP:FindFirstChildOfClass("Backpack"), getChar()
    if bp and c then for _, t in ipairs(c:GetChildren()) do if t:IsA("Tool") then t.Parent = bp end end end
    say("", GREEN)
end)
add("refresh", "refresh", function()
    local hrp, h = getHRP(), getHum()
    if not (hrp and h) then say("", RED) return end
    local cf = hrp.CFrame
    local con
    con = LP.CharacterAdded:Connect(function(c)
        con:Disconnect()
        local r = c:WaitForChild("HumanoidRootPart", 5)
        if r then task.wait(0.1) r.CFrame = cf end
    end)
    pcall(function() h:ChangeState(Enum.HumanoidStateType.Dead) end)
    h.Health = 0
    say("", GREEN)
end, {"rf"})

-- teleport
local savedPos
add("savepos", "savepos", function() local h = getHRP() if h then savedPos = h.CFrame say("", GREEN) else say("", RED) end end)
add("loadpos", "loadpos", function() local h = getHRP() if h and savedPos then h.CFrame = savedPos say("", GREEN) else say("", RED) end end)
add("tppos", "tppos [x] [y] [z]", function(a)
    local h = getHRP()
    local x, y, z = tonumber(a[1]), tonumber(a[2]), tonumber(a[3])
    if not (h and x and y and z) then say("", RED) return end
    h.CFrame = CFrame.new(x, y, z) say("", GREEN)
end)
local clickTpConn
add("clicktp", "clicktp", function()
    if clickTpConn then clickTpConn:Disconnect() end
    local mouse = LP:GetMouse()
    clickTpConn = UIS.InputBegan:Connect(function(i, gp)
        if gp then return end
        if i.UserInputType == Enum.UserInputType.MouseButton1 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            local hrp = getHRP()
            if hrp and mouse.Hit then hrp.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0)) end
        end
    end)
    say("", GREEN)
end, {"ctp"})
add("unclicktp", "unclicktp", function() if clickTpConn then clickTpConn:Disconnect() clickTpConn = nil end say("", GREEN) end)
local clickDelConn
add("clickdel", "clickdel", function()
    if clickDelConn then clickDelConn:Disconnect() end
    local mouse = LP:GetMouse()
    clickDelConn = UIS.InputBegan:Connect(function(i, gp)
        if gp then return end
        if i.UserInputType == Enum.UserInputType.MouseButton1 and UIS:IsKeyDown(Enum.KeyCode.LeftAlt) then
            local t = mouse.Target
            if t and not (LP.Character and t:IsDescendantOf(LP.Character)) then pcall(function() t:Destroy() end) end
        end
    end)
    say("", GREEN)
end)
add("unclickdel", "unclickdel", function() if clickDelConn then clickDelConn:Disconnect() clickDelConn = nil end say("", GREEN) end)
local followConn
add("follow", "follow [plr]", function(a)
    local p = findPlayer(a[1])
    if not p or p == LP then say("", RED) return end
    if followConn then followConn:Disconnect() end
    followConn = RunService.Heartbeat:Connect(function()
        local h = getHum()
        local t = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if h and t then h:MoveTo(t.Position) end
    end)
    say("", GREEN)
end)
add("unfollow", "unfollow", function() if followConn then followConn:Disconnect() followConn = nil end say("", GREEN) end)

-- camera / visuals
add("zoom", "zoom [number]", function(a) LP.CameraMaxZoomDistance = num(a[1], 100000) say("", GREEN) end)
local lightOrig
local function saveLight()
    if not lightOrig then
        lightOrig = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart,
            Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, GlobalShadows = Lighting.GlobalShadows}
    end
end
add("fullbright", "fullbright", function()
    saveLight()
    Lighting.Brightness = 2 Lighting.ClockTime = 14 Lighting.FogEnd = 1e9 Lighting.GlobalShadows = false
    Lighting.Ambient = Color3.fromRGB(178, 178, 178) Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
    say("", GREEN)
end, {"fb"})
add("unfullbright", "unfullbright", function()
    if lightOrig then for k, v in pairs(lightOrig) do Lighting[k] = v end lightOrig = nil end
    say("", GREEN)
end, {"unfb"})
add("time", "time [0-24]", function(a) saveLight() Lighting.ClockTime = num(a[1], 14) say("", GREEN) end)
add("day", "day", function() saveLight() Lighting.ClockTime = 14 say("", GREEN) end)
add("night", "night", function() saveLight() Lighting.ClockTime = 0 say("", GREEN) end)
add("nofog", "nofog", function() saveLight() Lighting.FogEnd = 1e9 Lighting.FogStart = 1e9 say("", GREEN) end)
local xrayOrig = {}
add("xray", "xray", function()
    for _, p in ipairs(workspace:GetDescendants()) do
        if p:IsA("BasePart") and p.Transparency < 0.6 then
            local m = p:FindFirstAncestorOfClass("Model")
            if not (m and m:FindFirstChildOfClass("Humanoid")) then xrayOrig[p] = p.Transparency p.Transparency = 0.6 end
        end
    end
    say("", GREEN)
end)
add("unxray", "unxray", function()
    for p, t in pairs(xrayOrig) do if p.Parent then p.Transparency = t end end
    xrayOrig = {} say("", GREEN)
end)
local hiddenGuis = {}
add("hidegui", "hidegui", function()
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    if pg then for _, g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") and g ~= gui and g.Enabled then hiddenGuis[g] = true g.Enabled = false end end end
    say("", GREEN)
end)
add("showgui", "showgui", function()
    for g in pairs(hiddenGuis) do if g.Parent then g.Enabled = true end end
    hiddenGuis = {} say("", GREEN)
end)

-- utility
add("copyid", "copyid [plr]", function(a) local p = findPlayer(a[1]) or LP say("", clip(tostring(p.UserId)) and GREEN or RED) end)
add("copyname", "copyname [plr]", function(a) local p = findPlayer(a[1]) or LP say("", clip(p.Name) and GREEN or RED) end)
add("copypos", "copypos", function()
    local h = getHRP()
    if not h then say("", RED) return end
    local p = h.Position
    say("", clip(string.format("%.2f, %.2f, %.2f", p.X, p.Y, p.Z)) and GREEN or RED)
end)
add("fpscap", "fpscap [number]", function(a) if setfpscap then setfpscap(num(a[1], 60)) say("", GREEN) else say("", RED) end end)
local afkConn
add("antiafk", "antiafk", function()
    if afkConn then afkConn:Disconnect() end
    local vu = game:GetService("VirtualUser")
    afkConn = LP.Idled:Connect(function() vu:CaptureController() vu:ClickButton2(Vector2.new()) end)
    say("", GREEN)
end, {"noafk"})
add("unantiafk", "unantiafk", function() if afkConn then afkConn:Disconnect() afkConn = nil end say("", GREEN) end)
add("serverhop", "serverhop", function()
    task.spawn(function()
        local ok, res = pcall(function()
            local data = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
            for _, s in ipairs(data.data) do
                if s.id ~= game.JobId and s.playing < s.maxPlayers then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP)
                    return true
                end
            end
        end)
        if not (ok and res) then say("", RED) end
    end)
    say("", GREEN)
end, {"shop", "hop"})
add("iy", "iy", function()
    local ok = pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))() end)
    say("", ok and GREEN or RED)
end)
add("leave", "leave", function() pcall(function() game:Shutdown() end) end, {"exit"})

local function cleanupExtras()
    if spinObj then spinObj:Destroy() end
    for _, c in ipairs({clickTpConn, clickDelConn, followConn, afkConn}) do if c then c:Disconnect() end end
end

------------------------------------------------------------------ list rows + search
local rows = {}
for i, c in ipairs(order) do
    local b = new("TextButton", {Size = UDim2.new(1, -8, 0, 24), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, Text = c.usage, Font = Enum.Font.SourceSans,
        TextSize = 18, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, LayoutOrder = i, Parent = list},
        {new("UICorner", {CornerRadius = UDim.new(0, 4)}), new("UIPadding", {PaddingLeft = UDim.new(0, 6)})})
    b.MouseEnter:Connect(function() tw(b, 0.12, {BackgroundTransparency = 0.82}) end)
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
    stopFly() stopNoclip() espClear() cleanupExtras()
    if infJumpConn then infJumpConn:Disconnect() end
    tw(uiScale, 0.18, {Scale = 0.9})
    task.delay(0.25, function() gui:Destroy() end)
end)

setTab("Commands", true)
