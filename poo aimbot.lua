
-- Roblox Studio Testing Admin GUI
-- LocalScript in StarterPlayerScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local gui = Instance.new("ScreenGui")
gui.Name = "TestingAdmin"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(260, 340)
frame.Position = UDim2.new(0, 30, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "TESTING ADMIN"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.Parent = frame

local function button(name, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.85, 0, 0, 35)
    b.Position = UDim2.new(0.075, 0, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(55, 65, 100)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = name
    b.TextSize = 14
    b.Font = Enum.Font.Gotham
    b.Parent = frame

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b

    b.MouseButton1Click:Connect(callback)
    return b
end

local function slider(name, y, min, max, default, callback)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.85, 0, 0, 22)
    label.Position = UDim2.new(0.075, 0, 0, y)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1, 1, 1)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.Parent = frame

    local bar = Instance.new("TextButton")
    bar.Size = UDim2.new(0.85, 0, 0, 12)
    bar.Position = UDim2.new(0.075, 0, 0, y + 24)
    bar.Text = ""
    bar.BackgroundColor3 = Color3.fromRGB(65, 65, 80)
    bar.Parent = frame

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = Color3.fromRGB(80, 150, 255)
    fill.Size = UDim2.fromScale((default-min)/(max-min), 1)
    fill.Parent = bar

    local value = default

    local function update(x)
        local percent = math.clamp(
            (x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1
        )
        value = math.floor(min + percent * (max-min))
        fill.Size = UDim2.fromScale(percent, 1)
        label.Text = name .. ": " .. value
        callback(value)
    end

    label.Text = name .. ": " .. value

    bar.MouseButton1Down:Connect(function()
        update(UserInputService:GetMouseLocation().X)
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
        and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        and bar:IsDescendantOf(game) then
            local mouse = UserInputService:GetMouseLocation()
            if mouse.Y >= bar.AbsolutePosition.Y - 10
            and mouse.Y <= bar.AbsolutePosition.Y + 25 then
                update(mouse.X)
            end
        end
    end)

    return function()
        return value
    end
end

local function humanoid()
    local char = player.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

slider("WalkSpeed", 50, 8, 100, 16, function(v)
    local h = humanoid()
    if h then h.WalkSpeed = v end
end)

slider("JumpPower", 105, 20, 150, 50, function(v)
    local h = humanoid()
    if h then
        h.UseJumpPower = true
        h.JumpPower = v
    end
end)

local espEnabled = false
local espObjects = {}

local function clearESP()
    for _, object in pairs(espObjects) do
        object:Destroy()
    end
    table.clear(espObjects)
end

local function createESP(target)
    if target == player or espObjects[target] then return end

    local char = target.Character
    if not char then return end

    local highlight = Instance.new("Highlight")
    highlight.FillColor = Color3.fromRGB(255, 60, 60)
    highlight.OutlineColor = Color3.new(1, 1, 1)
    highlight.Adornee = char
    highlight.Parent = char

    espObjects[target] = highlight
end

button("ESP: OFF", 165, function()
    espEnabled = not espEnabled

    if espEnabled then
        for _, p in ipairs(Players:GetPlayers()) do
            createESP(p)
        end
    else
        clearESP()
    end
end).Text = "ESP TOGGLE"

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        if espEnabled then
            task.wait(1)
            createESP(p)
        end
    end)
end)

button("Reset Movement", 210, function()
    local h = humanoid()
    if h then
        h.WalkSpeed = 16
        h.UseJumpPower = true
        h.JumpPower = 50
    end
end)

button("Close GUI", 255, function()
    gui:Destroy()
    clearESP()
end)

-- Keep ESP updated after respawns
Players.PlayerRemoving:Connect(function(p)
    if espObjects[p] then
        espObjects[p]:Destroy()
        espObjects[p] = nil
    end
end)
