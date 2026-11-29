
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

-- Main menu
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 280, 0, 310)
main.Position = UDim2.new(0.5, -140, 0.5, -155)
main.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
main.Visible = false
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 15)

-- Open / close button
local open = Instance.new("TextButton")
open.Size = UDim2.new(0, 65, 0, 65)
open.Position = UDim2.new(0, 20, 0.5, -32)
open.Text = "POO"
open.TextSize = 17
open.Font = Enum.Font.GothamBold
open.TextColor3 = Color3.new(1, 1, 1)
open.BackgroundColor3 = Color3.fromRGB(130, 80, 40)
open.Parent = gui

Instance.new("UICorner", open).CornerRadius = UDim.new(1, 0)

open.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "POO ADMIN"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.Parent = main

local function createButton(name, y)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0.85, 0, 0, 35)
    button.Position = UDim2.new(0.075, 0, 0, y)
    button.BackgroundColor3 = Color3.fromRGB(90, 90, 100)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = name
    button.Font = Enum.Font.GothamBold
    button.TextSize = 14
    button.Parent = main
    Instance.new("UICorner", button)
    return button
end

local flying = false
local espEnabled = false

local flyButton = createButton("FLY: OFF", 50)
local espButton = createButton("ESP: OFF", 95)

-- Walkspeed slider
local function createSlider(name, y, maximum, callback)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.85, 0, 0, 20)
    label.Position = UDim2.new(0.075, 0, 0, y)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1, 1, 1)
    label.Text = name .. ": 16"
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.Parent = main

    local bar = Instance.new("TextButton")
    bar.Size = UDim2.new(0.85, 0, 0, 12)
    bar.Position = UDim2.new(0.075, 0, 0, y + 23)
    bar.BackgroundColor3 = Color3.fromRGB(80, 80, 90)
    bar.Text = ""
    bar.Parent = main

    Instance.new("UICorner", bar)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(16 / maximum, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(170, 110, 60)
    fill.Parent = bar

    Instance.new("UICorner", fill)

    local dragging = false

    local function update(input)
        local percent = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X) /
            bar.AbsoluteSize.X, 0, 1
        )

        local value = math.floor(percent * maximum)

        fill.Size = UDim2.new(percent, 0, 1, 0)
        label.Text = name .. ": " .. value
        callback(value)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            update(input)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

createSlider("WALKSPEED", 145, 90, function(value)
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = value end
end)

createSlider("JUMPPOWER", 215, 60, function(value)
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = value
    end
end)

-- Fly toggle for your own character
flyButton.MouseButton1Click:Connect(function()
    flying = not flying
    flyButton.Text = flying and "FLY: ON" or "FLY: OFF"
end)

RunService.Heartbeat:Connect(function()
    if not flying then return end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local hum = character and character:FindFirstChildOfClass("Humanoid")

    if root and hum then
        hum:ChangeState(Enum.HumanoidStateType.Physics)
        local camera = workspace.CurrentCamera
        local direction = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then direction += camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then direction -= camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then direction -= camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then direction += camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then direction += Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then direction -= Vector3.yAxis end

        root.AssemblyLinearVelocity = direction.Unit * 50
        if direction.Magnitude == 0 then
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end
end)

-- ESP for other players
local highlights = {}

local function updateESP()
    for _, p in Players:GetPlayers() do
        if p ~= player then
            local character = p.Character

            if espEnabled and character then
                if not highlights[p] then
                    local highlight = Instance.new("Highlight")
                    highlight.FillColor = Color3.fromRGB(255, 150, 50)
                    highlight.OutlineColor = Color3.new(1, 1, 1)
                    highlight.Parent = character
                    highlights[p] = highlight
                end
            elseif highlights[p] then
                highlights[p]:Destroy()
                highlights[p] = nil
            end
        end
    end
end

espButton.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    espButton.Text = espEnabled and "ESP: ON" or "ESP: OFF"
    updateESP()
end)

RunService.Heartbeat:Connect(updateESP)

print("POO ADMIN LOADED")
