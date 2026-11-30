
-- POO ADMIN MENU
-- LocalScript inside StarterPlayerScripts

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "PooAdmin"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local flying = false
local flySpeed = 50
local walkSpeed = 16
local jumpPower = 50

local flyConnection
local attachment
local velocity
local orientation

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
local menu = Instance.new("ScrollingFrame")
menu.Size = UDim2.fromOffset(300, 390)
menu.Position = UDim2.new(0.5, -150, 0.5, -195)
menu.BackgroundColor3 = Color3.fromRGB(30,30,35)
menu.Visible = false
menu.ScrollBarThickness = 5
menu.CanvasSize = UDim2.fromOffset(0, 430)
menu.Parent = gui
corner(menu, 15)

open.Activated:Connect(function()
    menu.Visible = not menu.Visible
end)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 12)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = menu

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 12)
padding.PaddingBottom = UDim.new(0, 12)
padding.Parent = menu

local function makeButton(text, order)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.88, 0, 0, 42)
    b.BackgroundColor3 = Color3.fromRGB(95,75,55)
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = text
    b.TextSize = 15
    b.Font = Enum.Font.GothamBold
    b.LayoutOrder = order
    b.Parent = menu
    corner(b, 9)
    return b
end

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0.88, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "POO ADMIN"
title.TextColor3 = Color3.new(1,1,1)
title.TextSize = 21
title.Font = Enum.Font.GothamBold
title.LayoutOrder = 1
title.Parent = menu

-- SLIDERS
local function makeSlider(name, maxValue, default, order, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(0.88, 0, 0, 65)
    holder.BackgroundTransparency = 1
    holder.LayoutOrder = order
    holder.Parent = menu

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1,0,0,25)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1,1,1)
    label.TextSize = 14
    label.Font = Enum.Font.GothamBold
    label.Text = name .. ": " .. default
    label.Parent = holder

    local bar = Instance.new("TextButton")
    bar.Size = UDim2.new(1,0,0,16)
    bar.Position = UDim2.new(0,0,0,35)
    bar.BackgroundColor3 = Color3.fromRGB(75,75,85)
    bar.Text = ""
    bar.Parent = holder
    corner(bar, 8)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(default/maxValue,0,1,0)
    fill.BackgroundColor3 = Color3.fromRGB(190,120,65)
    fill.Parent = bar
    corner(fill, 8)

    local dragging = false

    local function update(x)
        local percent = math.clamp(
            (x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
            0, 1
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
            update(input.Position.X)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            update(input.Position.X)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

local flyButton = makeButton("FLY: OFF", 2)

makeSlider("WALKSPEED", 90, 16, 3, function(value)
    walkSpeed = value
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = value end
end)

makeSlider("JUMP POWER", 60, 50, 4, function(value)
    jumpPower = value
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = value
    end
end)

makeSlider("FLY SPEED", 150, 50, 5, function(value)
    flySpeed = value
end)

-- FLY SETUP
local function stopFly()
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end

    if velocity then velocity:Destroy() velocity = nil end
    if orientation then orientation:Destroy() orientation = nil end
    if attachment then attachment:Destroy() attachment = nil end

    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.AutoRotate = true
        hum.PlatformStand = false
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
end

local function startFly()
    stopFly()

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local hum = character and character:FindFirstChildOfClass("Humanoid")

    if not root or not hum then return end

    hum.AutoRotate = false
    hum.PlatformStand = true

    attachment = Instance.new("Attachment")
    attachment.Parent = root

    velocity = Instance.new("LinearVelocity")
    velocity.Attachment0 = attachment
    velocity.RelativeTo = Enum.ActuatorRelativeTo.World
    velocity.MaxForce = math.huge
    velocity.VectorVelocity = Vector3.zero
    velocity.Parent = root

    orientation = Instance.new("AlignOrientation")
    orientation.Attachment0 = attachment
    orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
    orientation.MaxTorque = math.huge
    orientation.Responsiveness = 25
    orientation.Parent = root

    flyConnection = RunService.Heartbeat:Connect(function()
        if not root.Parent then
            stopFly()
            return
        end

        local camera = workspace.CurrentCamera
        local move = hum.MoveDirection

        -- Camera-relative movement
        local forward = Vector3.new(
            camera.CFrame.LookVector.X,
            camera.CFrame.LookVector.Y,
            camera.CFrame.LookVector.Z
        )

        local right = camera.CFrame.RightVector

        local input = Vector3.zero

        if move.Magnitude > 0.05 then
            local flatForward = Vector3.new(forward.X, 0, forward.Z)

            if flatForward.Magnitude > 0.01 then
                flatForward = flatForward.Unit
            end

            local flatRight = Vector3.new(right.X, 0, right.Z)

            if flatRight.Magnitude > 0.01 then
                flatRight = flatRight.Unit
            end

            input = flatForward * move:Dot(flatForward)
                + flatRight * move:Dot(flatRight)
        end

        velocity.VectorVelocity = input * flySpeed

        -- Keep body upright
        local look = Vector3.new(
            camera.CFrame.LookVector.X,
            0,
            camera.CFrame.LookVector.Z
        )

        if look.Magnitude > 0.01 then
            orientation.CFrame = CFrame.lookAt(
                Vector3.zero,
                look.Unit
            )
        end
    end)
end

flyButton.Activated:Connect(function()
    flying = not flying

    flyButton.Text = flying and "FLY: ON" or "FLY: OFF"

    if flying then
        startFly()
    else
        stopFly()
    end
end)

player.CharacterAdded:Connect(function(character)
    flying = false
    stopFly()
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
