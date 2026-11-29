
-- POO ADMIN MENU
-- LocalScript in StarterPlayerScripts

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "PooAdmin"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local flying = false
local speed = 50
local walkSpeed = 16
local jumpPower = 50

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

-- OPEN BUTTON
local open = Instance.new("TextButton")
open.Size = UDim2.fromOffset(65, 65)
open.Position = UDim2.new(0, 20, 0.5, -32)
open.Text = "POO"
open.TextSize = 17
open.Font = Enum.Font.GothamBold
open.TextColor3 = Color3.new(1,1,1)
open.BackgroundColor3 = Color3.fromRGB(130,75,35)
open.Parent = gui
corner(open, 100)

-- MENU
local menu = Instance.new("Frame")
menu.Size = UDim2.fromOffset(290, 285)
menu.Position = UDim2.new(0.5, -145, 0.5, -142)
menu.BackgroundColor3 = Color3.fromRGB(30,30,35)
menu.Visible = false
menu.Parent = gui
corner(menu, 15)

open.Activated:Connect(function()
    menu.Visible = not menu.Visible
end)

-- TITLE
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,45)
title.BackgroundTransparency = 1
title.Text = "POO ADMIN"
title.TextColor3 = Color3.new(1,1,1)
title.TextSize = 21
title.Font = Enum.Font.GothamBold
title.Parent = menu

local function makeButton(text, y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.85,0,0,38)
    b.Position = UDim2.new(0.075,0,0,y)
    b.BackgroundColor3 = Color3.fromRGB(95,75,55)
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = text
    b.TextSize = 15
    b.Font = Enum.Font.GothamBold
    b.Parent = menu
    corner(b, 9)
    return b
end

-- FLY
local flyButton = makeButton("FLY: OFF", 50)

flyButton.Activated:Connect(function()
    flying = not flying
    flyButton.Text = flying and "FLY: ON" or "FLY: OFF"
end)

-- SLIDERS
local function makeSlider(name, y, maxValue, default, callback)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.85,0,0,22)
    label.Position = UDim2.new(0.075,0,0,y)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1,1,1)
    label.TextSize = 13
    label.Font = Enum.Font.GothamBold
    label.Text = name .. ": " .. default
    label.Parent = menu

    local bar = Instance.new("TextButton")
    bar.Size = UDim2.new(0.85,0,0,12)
    bar.Position = UDim2.new(0.075,0,0,y+25)
    bar.BackgroundColor3 = Color3.fromRGB(75,75,85)
    bar.Text = ""
    bar.Parent = menu
    corner(bar, 8)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(default/maxValue,0,1,0)
    fill.BackgroundColor3 = Color3.fromRGB(190,120,65)
    fill.Parent = bar
    corner(fill, 8)

    local dragging = false

    local function update(input)
        local percent = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X) /
            bar.AbsoluteSize.X, 0, 1
        )

        local value = math.floor(percent * maxValue)
        fill.Size = UDim2.new(percent,0,1,0)
        label.Text = name .. ": " .. value
        callback(value)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(input)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            update(input)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

makeSlider("WALKSPEED", 110, 90, 16, function(value)
    walkSpeed = value
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = value end
end)

makeSlider("JUMP POWER", 185, 60, 50, function(value)
    jumpPower = value
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = value
    end
end)

-- CAMERA FLY
local flyConnection

local function startFly()
    if flyConnection then
        flyConnection:Disconnect()
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local hum = character and character:FindFirstChildOfClass("Humanoid")

    if not root or not hum then return end

    hum.PlatformStand = true

    flyConnection = RunService.RenderStepped:Connect(function()
        if not flying or not root.Parent then return end

        local camera = workspace.CurrentCamera
        local direction = hum.MoveDirection

        local velocity = Vector3.zero

        if direction.Magnitude > 0 then
            velocity = camera.CFrame.LookVector * speed
        end

        root.AssemblyLinearVelocity = velocity
    end)
end

local function stopFly()
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end

    local character = player.Character
    local hum = character and character:FindFirstChildOfClass("Humanoid")

    if hum then
        hum.PlatformStand = false
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
end

flyButton.Activated:Connect(function()
    if flying then
        startFly()
    else
        stopFly()
    end
end)

player.CharacterAdded:Connect(function(character)
    flying = false

    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end

    flyButton.Text = "FLY: OFF"

    task.wait(1)

    local hum = character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = walkSpeed
        hum.UseJumpPower = true
        hum.JumpPower = jumpPower
    end
end)

print("POO ADMIN LOADED")
