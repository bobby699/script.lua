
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

local attachment
local velocity
local orientation
local flyConnection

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

-- MAIN MENU
local menu = Instance.new("Frame")
menu.Size = UDim2.fromOffset(290, 350)
menu.Position = UDim2.new(0.5, -145, 0.5, -175)
menu.BackgroundColor3 = Color3.fromRGB(30,30,35)
menu.Visible = false
menu.Parent = gui
corner(menu, 15)

open.Activated:Connect(function()
    menu.Visible = not menu.Visible
end)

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

-- FLY BUTTON
local flyButton = makeButton("FLY: OFF", 50)

-- SLIDER CREATOR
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

makeSlider("WALKSPEED", 100, 90, 16, function(value)
    walkSpeed = value
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = value end
end)

makeSlider("JUMP POWER", 170, 60, 50, function(value)
    jumpPower = value
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = value
    end
end)

makeSlider("FLY SPEED", 240, 150, 50, function(value)
    flySpeed = math.max(1, value)
end)

-- CLEANUP FLY
local function stopFly()
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end

    if velocity then velocity:Destroy() velocity = nil end
    if orientation then orientation:Destroy() orientation = nil end
    if attachment then attachment:Destroy() attachment = nil end

    local character = player.Character
    local hum = character and character:FindFirstChildOfClass("Humanoid")

    if hum then
        hum.PlatformStand = false
        hum.AutoRotate = true
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
end

-- START FLY
local function startFly()
    stopFly()

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local hum = character and character:FindFirstChildOfClass("Humanoid")

    if not root or not hum then return end

    hum.PlatformStand = true
    hum.AutoRotate = false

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
    orientation.Responsiveness = 15
    orientation.Parent = root

    flyConnection = RunService.RenderStepped:Connect(function()
        if not flying or not root.Parent then return end

        local camera = workspace.CurrentCamera
        local move = hum.MoveDirection

        -- Camera-relative joystick movement
        local cameraLook = camera.CFrame.LookVector
        local cameraRight = camera.CFrame.RightVector

        local direction =
            cameraRight * move:Dot(Vector3.new(cameraRight.X, 0, cameraRight.Z).Unit)
            + cameraLook * move:Dot(Vector3.new(cameraLook.X, 0, cameraLook.Z).Unit)

        if move.Magnitude > 0.05 then
            direction = camera.CFrame:VectorToWorldSpace(
                Vector3.new(
                    move:Dot(camera.CFrame.RightVector),
                    move:Dot(camera.CFrame.UpVector),
                    move:Dot(camera.CFrame.LookVector)
                )
            )
        else
            direction = Vector3.zero
        end

        velocity.VectorVelocity = direction * flySpeed

        -- Keep character upright and facing camera
        local flatLook = Vector3.new(
            cameraLook.X, 0, cameraLook.Z
        )

        if flatLook.Magnitude > 0.01 then
            orientation.CFrame = CFrame.lookAt(
                Vector3.zero, flatLook.Unit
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
