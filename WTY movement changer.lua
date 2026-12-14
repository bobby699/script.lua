--=====================================================================
--   HUSS VALLEY  ::  VENICE HUB
--   Mobile + PC  |  Floating button opens/closes  |  RightShift (PC)
--   God mode / fly / ESP / auto chase+dodge / noclip / teleports
--=====================================================================
if _G.VeniceHVUnload then pcall(_G.VeniceHVUnload) end

local Players        = game:GetService("Players")
local UIS            = game:GetService("UserInputService")
local RunService     = game:GetService("RunService")
local TweenService   = game:GetService("TweenService")
local Lighting       = game:GetService("Lighting")
local TeleportService= game:GetService("TeleportService")
local HttpService    = game:GetService("HttpService")
local VirtualUser    = game:GetService("VirtualUser")

local LP      = Players.LocalPlayer
local isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled

--===================== PALETTE =====================
local BG      = Color3.fromRGB(16, 16, 22)
local PANEL   = Color3.fromRGB(26, 26, 36)
local ROW     = Color3.fromRGB(36, 36, 48)
local ROWHOV  = Color3.fromRGB(46, 46, 62)
local ACCENT  = Color3.fromRGB(146, 92, 255)
local ACCENT2 = Color3.fromRGB(96, 190, 255)
local TEXT    = Color3.fromRGB(233, 233, 244)
local MUTED   = Color3.fromRGB(140, 140, 160)
local GREEN   = Color3.fromRGB(74, 222, 128)
local RED     = Color3.fromRGB(248, 113, 113)
local ROWH    = isMobile and 46 or 34

--===================== STATE ======================
local state = {
    god = false, antiTag = false, antiTagTP = true,
    speedOn = false, speed = 32, jumpOn = false, jump = 50,
    infJump = false, fly = false, flySpeed = 70, noclip = false,
    esp = false, espDist = false, fullbright = false, fpsBoost = false,
    autoRun = false, autoChase = false, autoDodge = false,
    antiAfk = true, autoRejoin = false,
}
local conns = {}
local function bind(c) conns[#conns + 1] = c return c end

--===================== HELPERS =====================
local function getChar() return LP.Character end
local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function getHRP()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function new(class, props, parent)
    local i = Instance.new(class)
    for k, v in pairs(props) do i[k] = v end
    i.Parent = parent
    return i
end
local function corner(o, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = o
    return c
end
local function stroke(o, col, t)
    local s = Instance.new("UIStroke")
    s.Color = col
    s.Thickness = t or 1
    s.Parent = o
    return s
end
local function pad(o, l, r, t, b)
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, l or 0)
    p.PaddingRight = UDim.new(0, r or 0)
    p.PaddingTop = UDim.new(0, t or 0)
    p.PaddingBottom = UDim.new(0, b or 0)
    p.Parent = o
    return p
end

--===================== ROOT GUI ===================
local gui = new("ScreenGui", {
    Name = "VeniceHV",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, (gethui and gethui()) or LP:WaitForChild("PlayerGui"))

-- toast container
local toastHolder = new("Frame", {
    Size = UDim2.new(1, 0, 0, 200),
    Position = UDim2.new(0, 0, 1, -220),
    BackgroundTransparency = 1,
}, gui)
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Vertical,
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, toastHolder)

local function notify(msg, col)
    local t = new("TextLabel", {
        Size = UDim2.new(0, 0, 0, 30),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = PANEL,
        BackgroundTransparency = 0.1,
        Text = "  " .. msg .. "  ",
        TextColor3 = col or TEXT,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        LayoutOrder = -tick(),
    }, toastHolder)
    corner(t, 8); stroke(t, ACCENT, 1)
    t.BackgroundTransparency = 1
    TweenService:Create(t, TweenInfo.new(0.18), { BackgroundTransparency = 0.1 }):Play()
    task.delay(2.4, function()
        TweenService:Create(t, TweenInfo.new(0.3), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
        task.wait(0.32); t:Destroy()
    end)
end

--===================== FLOATING BUTTON ============
local toggleBtn = new("TextButton", {
    Size = UDim2.fromOffset(56, 56),
    Position = UDim2.new(1, -72, 0.55, 0),
    BackgroundColor3 = ACCENT,
    Text = "HV",
    TextColor3 = TEXT,
    Font = Enum.Font.GothamBlack,
    TextSize = 18,
    AutoButtonColor = false,
    Text = "HV",
}, gui)
corner(toggleBtn, 28)
stroke(toggleBtn, Color3.fromRGB(190, 160, 255), 2)
new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 12),
    Position = UDim2.new(0, 0, 1, -13),
    BackgroundTransparency = 1,
    Text = "VENICE",
    TextColor3 = Color3.fromRGB(225, 210, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 8,
}, toggleBtn)

--===================== MAIN WINDOW ================
local win = new("Frame", {
    Size = isMobile and UDim2.fromScale(0.94, 0.78) or UDim2.fromOffset(348, 512),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
    Visible = false,
}, gui)
corner(win, 12); stroke(win, ACCENT, 1.5)

if isMobile then
    local sc = new("UIScale", { Scale = 1 }, win)
    if workspace.CurrentCamera.ViewportSize.X < 380 then sc.Scale = 0.9 end
end

local header = new("Frame", {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = PANEL,
}, win)
corner(header, 12)
new("Frame", {
    Size = UDim2.new(1, 0, 0, 12),
    Position = UDim2.new(0, 0, 1, -12),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
}, header)
new("TextLabel", {
    Size = UDim2.new(1, -90, 1, 0),
    Position = UDim2.new(0, 14, 0, 0),
    BackgroundTransparency = 1,
    Text = "HUSS VALLEY  •  VENICE",
    TextColor3 = TEXT,
    Font = Enum.Font.GothamBlack,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)
new("TextLabel", {
    Size = UDim2.new(1, -90, 0, 12),
    Position = UDim2.new(0, 14, 1, -14),
    BackgroundTransparency = 1,
    Text = "mobile + pc  •  rightshift",
    TextColor3 = MUTED,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local closeBtn = new("TextButton", {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -36, 0, 7),
    BackgroundColor3 = ROW,
    Text = "×",
    TextColor3 = TEXT,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    AutoButtonColor = false,
}, header)
corner(closeBtn, 8)

--===================== SCROLL BODY ================
local scroll = new("ScrollingFrame", {
    Size = UDim2.new(1, -16, 1, -54),
    Position = UDim2.new(0, 8, 0, 48),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = isMobile and 5 or 3,
    ScrollBarImageColor3 = ACCENT,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
}, win)
new("UIListLayout", {
    Padding = UDim.new(0, 10),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, scroll)

--===================== WIDGETS ====================
local order = 0
local function section(title)
    order = order + 1
    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = order,
    }, scroll)
    local head = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        Text = string.upper(title),
        TextColor3 = ACCENT2,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)
    local list = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.new(0, 0, 0, 20),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, holder)
    new("UIListLayout", {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, list)
    return list
end

local function toggleRow(parent, text, default, cb)
    local row = new("TextButton", {
        Size = UDim2.new(1, 0, 0, ROWH),
        BackgroundColor3 = ROW,
        Text = "",
        AutoButtonColor = false,
    }, parent)
    corner(row, 7)
    new("TextLabel", {
        Size = UDim2.new(1, -64, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = TEXT,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local sw = new("Frame", {
        Size = UDim2.fromOffset(38, 20),
        Position = UDim2.new(1, -48, 0.5, -10),
        BackgroundColor3 = Color3.fromRGB(58, 58, 74),
    }, row)
    corner(sw, 10)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.new(0, 2, 0.5, -8),
        BackgroundColor3 = TEXT,
    }, sw)
    corner(knob, 8)
    local value = false
    local api = {}
    function api.Set(v, silent)
        value = v
        TweenService:Create(sw, TweenInfo.new(0.15), {
            BackgroundColor3 = v and GREEN or Color3.fromRGB(58, 58, 74),
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = v and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
        }):Play()
        if not silent and cb then cb(v) end
    end
    function api.Get() return value end
    row.MouseButton1Click:Connect(function() api.Set(not value) end)
    row.MouseEnter:Connect(function() row.BackgroundColor3 = ROWHOV end)
    row.MouseLeave:Connect(function() row.BackgroundColor3 = ROW end)
    if default then api.Set(true, true); if cb then cb(true) end end
    return api
end

local function sliderRow(parent, text, min, max, default, fmt, cb)
    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, ROWH + 20),
        BackgroundColor3 = ROW,
    }, parent)
    corner(holder, 7)
    local label = new("TextLabel", {
        Size = UDim2.new(1, -86, 0, 20),
        Position = UDim2.new(0, 10, 0, 2),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = TEXT,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)
    local valueLabel = new("TextLabel", {
        Size = UDim2.new(0, 66, 0, 20),
        Position = UDim2.new(1, -76, 0, 2),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = ACCENT2,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, holder)
    local bar = new("Frame", {
        Size = UDim2.new(1, -20, 0, 8),
        Position = UDim2.new(0, 10, 0, ROWH - 2),
        BackgroundColor3 = Color3.fromRGB(58, 58, 74),
    }, holder)
    corner(bar, 4)
    local fill = new("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = ACCENT,
    }, bar)
    corner(fill, 4)

    local value = default
    local function set(v, silent)
        value = math.clamp(v, min, max)
        local a = (value - min) / (max - min)
        fill.Size = UDim2.fromScale(a, 1)
        valueLabel.Text = fmt and fmt(value) or tostring(math.floor(value))
        if not silent and cb then cb(value) end
    end
    local function fromX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        set(min + (max - min) * rel)
    end
    bind(bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            fromX(i.Position.X)
        end
    end))
    bind(UIS.InputChanged:Connect(function(i)
        if (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch)
            and bar:IsDescendantOf(gui) and UIS:GetFocusedTextBox() == nil
            and (UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or #UIS:GetTouches() > 0) then
            local m = UIS:GetMouseLocation()
            if bar.AbsolutePosition.X <= m.X and m.X <= bar.AbsolutePosition.X + bar.AbsoluteSize.X then
                fromX(m.X)
            end
        end
    end))
    set(default, true); if cb then cb(default) end
    return { Set = set, Get = function() return value end }
end

local function buttonRow(parent, text, col, cb)
    local b = new("TextButton", {
        Size = UDim2.new(1, 0, 0, ROWH),
        BackgroundColor3 = col or ROW,
        Text = text,
        TextColor3 = TEXT,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        AutoButtonColor = false,
    }, parent)
    corner(b, 7)
    b.MouseButton1Click:Connect(cb)
    b.MouseEnter:Connect(function() b.BackgroundColor3 = ROWHOV end)
    b.MouseLeave:Connect(function() b.BackgroundColor3 = col or ROW end)
    return b
end

--===================== OPEN / CLOSE ===============
local open = false
local function setOpen(v)
    open = v
    win.Visible = v
    TweenService:Create(toggleBtn, TweenInfo.new(0.15), {
        BackgroundColor3 = v and ACCENT2 or ACCENT,
    }):Play()
end
toggleBtn.MouseButton1Click:Connect(function() setOpen(not open) end)
closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)

--===================== DRAG: BUTTON + WINDOW =======
local function makeDraggable(frame, handle, onTap)
    local dragging, startPos, startInput, moved = false, nil, nil, false
    bind(handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, moved, startInput, startPos = true, false, i.Position, frame.Position
            bind(i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end))
        end
    end))
    bind(UIS.InputChanged:Connect(function(i)
        if not dragging then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            local d = i.Position - startInput
            if d.Magnitude > 6 then moved = true end
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
    if onTap then
        bind(handle.InputEnded:Connect(function(i)
            if not moved and (i.UserInputType == Enum.UserInputType.MouseButton1
                or i.UserInputType == Enum.UserInputType.Touch) then
                onTap()
            end
        end))
    end
end
makeDraggable(win, header)
makeDraggable(toggleBtn, toggleBtn, function() setOpen(not open) end)

--===================== CORE FEATURES ===============
local function applyCharacter(char)
    local hum = char:WaitForChild("Humanoid", 5)
    if not hum then return end
    if state.speedOn then hum.WalkSpeed = state.speed end
    if state.jumpOn then hum.JumpPower = state.jump end
    if state.god then
        hum.MaxHealth = math.huge
        hum.Health = math.huge
    end
    if state.infJump then
        bind(hum.StateChanged:Connect(function(_, ns)
            if state.infJump and (ns == Enum.HumanoidStateType.Landed or ns == Enum.HumanoidStateType.Freefall) then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end))
    end
end
bind(LP.CharacterAdded:Connect(function(c) task.wait(0.4); applyCharacter(c) end))
if LP.Character then task.spawn(applyCharacter, LP.Character) end

-- god loop
task.spawn(function()
    while gui.Parent do
        if state.god then
            local hum = getHum()
            if hum then
                if hum.MaxHealth ~= math.huge then hum.MaxHealth = math.huge end
                hum.Health = math.huge
            end
        end
        task.wait(0.15)
    end
end)

-- speed / jump enforcement
task.spawn(function()
    while gui.Parent do
        local hum = getHum()
        if hum then
            if state.speedOn then hum.WalkSpeed = state.speed end
            if state.jumpOn then hum.JumpPower = state.jump end
        end
        task.wait(0.1)
    end
end)

-- noclip
task.spawn(function()
    while gui.Parent do
        if state.noclip then
            local c = getChar()
            if c then
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end
        task.wait(0.1)
    end
end)

--===================== ANTI-TAG (BETA) =============
local tagKeys = { "tag", "tagged", "it", "chaser", "caught", "tagger", "istag" }
local function isTagged(char)
    if not char then return false end
    for k, v in pairs(char:GetAttributes()) do
        local lk = string.lower(k)
        for _, key in ipairs(tagKeys) do
            if string.find(lk, key, 1, true) and v ~= false and v ~= nil and v ~= "" then
                return true
            end
        end
    end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BoolValue") and d.Value then
            local ln = string.lower(d.Name)
            for _, key in ipairs(tagKeys) do
                if string.find(ln, key, 1, true) then return true end
            end
        end
    end
    return false
end

task.spawn(function()
    local last = false
    while gui.Parent do
        if state.antiTag then
            local t = isTagged(getChar())
            if t and not last then
                notify("TAG DETECTED", RED)
                if state.antiTagTP then
                    local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
                    local hrp = getHRP()
                    if spawn and hrp then
                        hrp.CFrame = spawn.CFrame + Vector3.new(0, 4, 0)
                    end
                end
            end
            last = t
        end
        task.wait(0.25)
    end
end)

--===================== FLY ========================
local flyParts, flyLoop
local mobileVec = { f = 0, s = 0, v = 0 }

local function stopFly()
    if flyParts then
        for _, p in ipairs(flyParts) do pcall(function() p:Destroy() end) end
        flyParts = nil
    end
    if flyLoop then flyLoop:Disconnect(); flyLoop = nil end
    local hum = getHum()
    if hum then hum.PlatformStand = false end
end

local function startFly()
    local hrp = getHRP()
    if not hrp then return end
    stopFly()
    local bv = Instance.new("BodyVelocity")
    bv.Name = "VeniceFly"
    bv.MaxForce = Vector3.new(1, 1, 1) * 1e5
    bv.Parent = hrp
    local bg = Instance.new("BodyGyro")
    bg.Name = "VeniceGyro"
    bg.MaxTorque = Vector3.new(1, 1, 1) * 1e5
    bg.P = 2500; bg.D = 250
    bg.CFrame = hrp.CFrame
    bg.Parent = hrp
    flyParts = { bv, bg }
    local hum = getHum()
    if hum then hum.PlatformStand = true end

    flyLoop = RunService.RenderStepped:Connect(function()
        local cam = workspace.CurrentCamera
        local h = getHRP()
        if not h or not flyParts then return end
        local fwd, strafe, vert = 0, 0, 0
        if UIS:IsKeyDown(Enum.KeyCode.W) then fwd += 1 end
        if UIS:IsKeyDown(Enum.KeyCode.S) then fwd -= 1 end
        if UIS:IsKeyDown(Enum.KeyCode.D) then strafe += 1 end
        if UIS:IsKeyDown(Enum.KeyCode.A) then strafe -= 1 end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then vert += 1 end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then vert -= 1 end
        fwd += mobileVec.f; strafe += mobileVec.s; vert += mobileVec.v

        local dir = (cam.CFrame.LookVector * fwd) + (cam.CFrame.RightVector * strafe)
                    + Vector3.new(0, vert, 0)
        if dir.Magnitude > 0 then dir = dir.Unit end
        flyParts[1].Velocity = dir * state.flySpeed
        flyParts[2].CFrame = CFrame.new(h.Position) * (cam.CFrame - cam.CFrame.Position)
    end)
end

-- mobile fly pad
local pad = new("Frame", {
    Size = UDim2.fromOffset(150, 124),
    Position = UDim2.new(0, 14, 1, -96),
    AnchorPoint = Vector2.new(0, 1),
    BackgroundColor3 = BG,
    BackgroundTransparency = 0.25,
    Visible = false,
}, gui)
corner(pad, 12); stroke(pad, ACCENT, 1)
local function padBtn(txt, x, y, setter)
    local b = new("TextButton", {
        Size = UDim2.fromOffset(42, 36),
        Position = UDim2.fromOffset(x, y),
        BackgroundColor3 = ROW,
        Text = txt,
        TextColor3 = TEXT,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        AutoButtonColor = false,
    }, pad)
    corner(b, 8)
    bind(b.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            b.BackgroundColor3 = ACCENT
            setter(1)
        end
    end))
    local function stop()
        b.BackgroundColor3 = ROW
        setter(0)
    end
    bind(b.InputEnded:Connect(stop))
    bind(b.MouseLeave:Connect(function() if b.BackgroundColor3 == ACCENT then stop() end end))
end
padBtn("⇧", 54, 6, function(v) mobileVec.v = v end)
padBtn("◀", 6, 44, function(v) mobileVec.s = -v end)
padBtn("▲", 54, 44, function(v) mobileVec.f = v end)
padBtn("▶", 102, 44, function(v) mobileVec.s = v end)
padBtn("⇩", 54, 82, function(v) mobileVec.v = -v end)
new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 12),
    Position = UDim2.new(0, 0, 1, -14),
    BackgroundTransparency = 1,
    Text = "FLY PAD",
    TextColor3 = MUTED,
    Font = Enum.Font.GothamBold,
    TextSize = 8,
}, pad)

--===================== AUTO MOVEMENT ==============
local function nearestPlayer(filter)
    local hrp = getHRP()
    if not hrp then return nil, math.huge end
    local best, bestD = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local t = p.Character:FindFirstChild("HumanoidRootPart")
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            if t and h and h.Health > 0 and (not filter or filter(p)) then
                local d = (t.Position - hrp.Position).Magnitude
                if d < bestD then best, bestD = p, d end
            end
        end
    end
    return best, bestD
end

task.spawn(function()
    while gui.Parent do
        if not state.fly then
            local hum, hrp = getHum(), getHRP()
            if hum and hrp then
                local cam = workspace.CurrentCamera
                local flat = cam.CFrame.LookVector * Vector3.new(1, 0, 1)
                if flat.Magnitude > 0 then flat = flat.Unit end

                if state.autoChase then
                    local target = nearestPlayer(function(p)
                        return not LP.Team or not p.Team or p.Team ~= LP.Team
                    end)
                    if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                        local tp = target.Character.HumanoidRootPart.Position
                        local d = tp - hrp.Position
                        flat = (d * Vector3.new(1, 0, 1))
                        if flat.Magnitude > 0 then flat = flat.Unit end
                    end
                    hum:Move(flat, false)
                elseif state.autoDodge then
                    local near, d = nearestPlayer()
                    if near and near.Character and near.Character:FindFirstChild("HumanoidRootPart") and d < 20 then
                        local away = hrp.Position - near.Character.HumanoidRootPart.Position
                        away = away * Vector3.new(1, 0, 1)
                        if away.Magnitude > 0 then flat = away.Unit end
                    end
                    hum:Move(flat, false)
                elseif state.autoRun then
                    hum:Move(flat, false)
                end
            end
        end
        task.wait(0.05)
    end
end)

--===================== ESP ========================
local espFolder = {}
local function clearESP()
    for plr, objs in pairs(espFolder) do
        for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end
        espFolder[plr] = nil
    end
end
local function buildESP()
    clearESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local col = (p.Team and p.Team.TeamColor and p.Team.TeamColor.Color) or ACCENT2
                local hl = Instance.new("Highlight")
                hl.FillColor = col
                hl.OutlineColor = Color3.new(1, 1, 1)
                hl.FillTransparency = 0.7
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = p.Character
                local bb = Instance.new("BillboardGui")
                bb.Size = UDim2.fromOffset(180, 34)
                bb.StudsOffset = Vector3.new(0, 3.4, 0)
                bb.AlwaysOnTop = true
                bb.MaxDistance = 400
                bb.Parent = hrp
                local nameL = new("TextLabel", {
                    Size = UDim2.fromScale(1, 0.6),
                    BackgroundTransparency = 1,
                    Text = p.Name,
                    TextColor3 = col,
                    Font = Enum.Font.GothamBold,
                    TextSize = 12,
                    TextStrokeTransparency = 0.4,
                }, bb)
                local distL = new("TextLabel", {
                    Size = UDim2.fromScale(1, 0.4),
                    Position = UDim2.fromScale(0, 0.6),
                    BackgroundTransparency = 1,
                    Text = "",
                    TextColor3 = TEXT,
                    Font = Enum.Font.Gotham,
                    TextSize = 10,
                    TextStrokeTransparency = 0.4,
                    Visible = state.espDist,
                }, bb)
                espFolder[p] = { hl, bb }
                p.CharacterAdded:Connect(function() if state.esp then task.wait(0.5); buildESP() end end)
            end
        end
    end
end
task.spawn(function()
    while gui.Parent do
        if state.esp then
            local hrp = getHRP()
            for plr, objs in pairs(espFolder) do
                if not plr.Character or not plr.Character.Parent then
                    for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end
                    espFolder[plr] = nil
                elseif hrp and objs[2] then
                    local t = plr.Character:FindFirstChild("HumanoidRootPart")
                    local dl = objs[2]:FindFirstChildOfClass("TextLabel")
                    local kids = objs[2]:GetChildren()
                    for _, k in ipairs(kids) do
                        if k:IsA("TextLabel") and k.TextSize == 10 then dl = k end
                    end
                    if t and dl then
                        dl.Text = math.floor((t.Position - hrp.Position).Magnitude) .. " studs"
                    end
                end
            end
        end
        task.wait(0.25)
    end
end)

--===================== LIGHTING ===================
local lightBackup
local function setFullbright(v)
    if v then
        if not lightBackup then
            lightBackup = {
                Brightness = Lighting.Brightness,
                ClockTime = Lighting.ClockTime,
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                FogEnd = Lighting.FogEnd,
            }
        end
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.fromRGB(150, 150, 150)
        Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 150)
        Lighting.FogEnd = 1e5
    elseif lightBackup then
        for k, val in pairs(lightBackup) do Lighting[k] = val end
        lightBackup = nil
    end
end

local function setFPSBoost(v)
    pcall(function()
        settings().Rendering.QualityLevel = v and Enum.QualityLevel.Level01 or Enum.QualityLevel.Level07
    end)
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") then
            d.Enabled = not v
        end
    end
end

--===================== TELEPORTS ==================
local function tpToPlayer(p)
    local hrp, t = getHRP(), p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if hrp and t then
        hrp.CFrame = t.CFrame * CFrame.new(0, 0, 3)
        notify("Teleported to " .. p.Name)
    end
end
local function tpToSpawn()
    local hrp = getHRP()
    local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
    if hrp and spawn then
        hrp.CFrame = spawn.CFrame + Vector3.new(0, 4, 0)
        notify("Teleported to spawn")
    else
        notify("No spawn found", RED)
    end
end
local function tpUp()
    local hrp = getHRP()
    if hrp then hrp.CFrame = hrp.CFrame + Vector3.new(0, 40, 0); notify("Lifted 40 studs") end
end

local function serverHop()
    notify("Searching servers...")
    task.spawn(function()
        local ok, res = pcall(function()
            local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100")
                :format(game.PlaceId)
            return HttpService:JSONDecode(game:HttpGet(url))
        end)
        if not ok or not res or not res.data then
            notify("Server hop failed", RED); return
        end
        for _, s in ipairs(res.data) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then
                pcall(function()
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP)
                end)
                return
            end
        end
        notify("No open servers", RED)
    end)
end

local function rejoin()
    pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
end

--===================== ANTI AFK ===================
bind(LP.Idled:Connect(function()
    if not state.antiAfk then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end))

--===================== CONFIG =====================
local CONFIG_FILE = "VeniceHV_config.json"
local function saveConfig()
    if not writefile then notify("Executor has no file API", RED); return end
    local data = {}
    for k, v in pairs(state) do if type(v) == "number" or type(v) == "boolean" then data[k] = v end end
    pcall(writefile, CONFIG_FILE, HttpService:JSONEncode(data))
    notify("Config saved", GREEN)
end
local function loadConfig()
    if not (isfile and readfile) then return end
    if not isfile(CONFIG_FILE) then notify("No saved config", RED); return end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CONFIG_FILE)) end)
    if ok and data then
        for k, v in pairs(data) do if state[k] ~= nil then state[k] = v end end
        notify("Config loaded — re-toggle features", GREEN)
    end
end

--===================== BUILD MENU =================
local S = section("Survival")
toggleRow(S, "God Mode  (health lock)", false, function(v)
    state.god = v
    local hum = getHum()
    if v and hum then hum.MaxHealth = math.huge; hum.Health = math.huge end
    if not v and hum then hum.MaxHealth = 100; hum.Health = math.min(hum.Health, 100) end
    notify(v and "God mode ON" or "God mode OFF", v and GREEN or RED)
end)
toggleRow(S, "Anti-Tag Detect  (beta)", false, function(v)
    state.antiTag = v
end)
toggleRow(S, "  ↳ auto-teleport on tag", true, function(v) state.antiTagTP = v end)
toggleRow(S, "Auto Dodge  (flee nearby)", false, function(v)
    state.autoDodge = v
    if v then state.autoRun = false end
end)
toggleRow(S, "Auto Rejoin on teleport", false, function(v) state.autoRejoin = v end)

local M = section("Movement")
sliderRow(M, "Walk Speed", 16, 250, 32, function(v) return math.floor(v) .. " ws" end, function(v)
    state.speed = v
    local hum = getHum()
    if hum and state.speedOn then hum.WalkSpeed = v end
end)
toggleRow(M, "Apply Speed", false, function(v)
    state.speedOn = v
    local hum = getHum()
    if hum then hum.WalkSpeed = v and state.speed or 16 end
end)
sliderRow(M, "Jump Power", 50, 300, 50, function(v) return math.floor(v) end, function(v)
    state.jump = v
    local hum = getHum()
    if hum and state.jumpOn then hum.JumpPower = v end
end)
toggleRow(M, "Apply Jump", false, function(v)
    state.jumpOn = v
    local hum = getHum()
    if hum then hum.JumpPower = v and state.jump or 50 end
end)
toggleRow(M, "Infinite Jump", false, function(v) state.infJump = v end)
toggleRow(M, "Noclip", false, function(v)
    state.noclip = v
    if not v and getChar() then
        for _, p in ipairs(getChar():GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = true end
        end
    end
end)
sliderRow(M, "Fly Speed", 20, 300, 70, function(v) return math.floor(v) end, function(v) state.flySpeed = v end)
toggleRow(M, "Fly  (mobile pad appears)", false, function(v)
    state.fly = v
    pad.Visible = v
    if v then startFly() else stopFly() end
end)
toggleRow(M, "Auto Run  (camera forward)", false, function(v)
    state.autoRun = v
    if v then state.autoDodge = false end
end)
toggleRow(M, "Auto Chase  (nearest enemy)", false, function(v) state.autoChase = v end)

local V = section("Visuals")
toggleRow(V, "Player ESP", false, function(v)
    state.esp = v
    if v then buildESP() else clearESP() end
end)
toggleRow(V, "  ↳ show distance", false, function(v)
    state.espDist = v
    for _, objs in pairs(espFolder) do
        for _, k in ipairs(objs[2]:GetChildren()) do
            if k:IsA("TextLabel") and k.TextSize == 10 then k.Visible = v end
        end
    end
end)
toggleRow(V, "Fullbright + no fog", false, function(v)
    state.fullbright = v
    setFullbright(v)
end)
toggleRow(V, "FPS Boost  (kills particles)", false, function(v)
    state.fpsBoost = v
    setFPSBoost(v)
end)

local T = section("Teleport")
buttonRow(T, "→ Teleport to Spawn", ROW, tpToSpawn)
buttonRow(T, "→ Lift 40 Studs", ROW, tpUp)
local playerList = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
}, T)
new("UIListLayout", { Padding = UDim.new(0, 5) }, playerList)

local function rebuildPlayers()
    playerList:ClearAllChildren()
    new("UIListLayout", { Padding = UDim.new(0, 5) }, playerList)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            buttonRow(playerList, p.Name, ROW, function() tpToPlayer(p) end)
        end
    end
end
task.spawn(function()
    while gui.Parent do
        if open then rebuildPlayers() end
        task.wait(3)
    end
end)

local X = section("Misc")
toggleRow(X, "Anti-AFK", true, function(v) state.antiAfk = v end)
buttonRow(X, "Server Hop", ACCENT, serverHop)
buttonRow(X, "Rejoin Same Server", ACCENT, rejoin)
buttonRow(X, "Save Config", ROW, saveConfig)
buttonRow(X, "Load Config", ROW, loadConfig)
buttonRow(X, "Unload Hub", RED, function()
    if _G.VeniceHVUnload then _G.VeniceHVUnload() end
end)

--===================== KEYBIND ====================
bind(UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        setOpen(not open)
    end
end))

--===================== UNLOAD ======================
_G.VeniceHVUnload = function()
    pcall(stopFly)
    pcall(clearESP)
    pcall(setFullbright, false)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() gui:Destroy() end)
    _G.VeniceHVUnload = nil
    _G.VeniceHV = nil
end
_G.VeniceHV = gui

notify("Venice Hub loaded", ACCENT2)
