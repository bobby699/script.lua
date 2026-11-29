
-- MOBILE FLY SCRIPT
-- Put inside StarterPlayerScripts

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "MobileFly"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local flying = false
local speed = 50
local up = false
local down = false

local function button(text, pos)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 75, 0, 55)
    b.Position = pos
    b.Text = text
    b.TextSize = 16
    b.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Parent = gui
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
    return b
end

local toggle = button("FLY OFF", UDim2.new(1, -100, 0.65, 0))
local upButton = button("UP", UDim2.new(1, -100, 0.48, 0))
local downButton = button("DOWN", UDim2.new(1, -100, 0.82, 0))

local function setupCharacter()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not humanoid or not root then return end

    humanoid.PlatformStand = flying
end

toggle.Activated:Connect(function()
    flying = not flying
    toggle.Text = flying and "FLY ON" or "FLY OFF"
    upButton.Visible = flying
    downButton.Visible = flying
    setupCharacter()
end)

local function hold(button, callback)
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            callback(true)
        end
    end)

    button.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            callback(false)
        end
    end)
end

hold(upButton, function(v) up = v end)
hold(downButton, function(v) down = v end)

RunService.RenderStepped:Connect(function()
    if not flying then return end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if root and humanoid then
        local camera = workspace.CurrentCamera
        local direction = humanoid.MoveDirection

        local vertical = 0
        if up then vertical = speed end
        if down then vertical = -speed end

        root.AssemblyLinearVelocity =
            direction * speed + Vector3.new(0, vertical, 0)
    end
end)

player.CharacterAdded:Connect(function()
    flying = false
    up = false
    down = false
    toggle.Text = "FLY OFF"
end)

upButton.Visible = false
downButton.Visible = false
