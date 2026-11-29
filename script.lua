-- Universal Admin Menu
-- Roblox Studio LocalScript

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local speed = 16
local flying = false
local espEnabled = false

local gui = Instance.new("ScreenGui")
gui.Name = "UniversalMenu"
gui.ResetOnSpawn = false
gui.Parent = player.PlayerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(250, 280)
main.Position = UDim2.new(0.5, -125, 0.5, -140)
main.BackgroundColor3 = Color3.fromRGB(25,25,30)
main.Parent = gui

local function button(name, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 35)
    b.Position = UDim2.fromOffset(10, y)
    b.Text = name
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = Color3.fromRGB(55,55,65)
    b.Parent = main
    b.MouseButton1Click:Connect(callback)
    return b
end

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.fromOffset(100, 35)
toggle.Position = UDim2.fromOffset(10, 10)
toggle.Text = "Open / Close"
toggle.Parent = gui

toggle.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

button("Fly: OFF", 10, function()
    flying = not flying
end)

button("ESP NPCs: OFF", 55, function()
    espEnabled = not espEnabled
end)

button("WalkSpeed +5", 100, function()
    speed = speed + 5
    if player.Character then
        player.Character.Humanoid.WalkSpeed = speed
    end
end)

button("WalkSpeed Reset", 145, function()
    speed = 16
    if player.Character then
        player.Character.Humanoid.WalkSpeed = 16
    end
end)

button("Close Menu", 190, function()
    main.Visible = false
end)
