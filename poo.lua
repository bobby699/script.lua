local p = game.Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local Run = game:GetService("RunService")
local event = RS:WaitForChild("PremiumAdmin")

local gui = Instance.new("ScreenGui", p.PlayerGui)
gui.ResetOnSpawn = false

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(200,220)
frame.Position = UDim2.new(.5,-100,.5,-110)
frame.BackgroundColor3 = Color3.fromRGB(30,30,35)

local function button(name,y,callback)
    local b = Instance.new("TextButton",frame)
    b.Size = UDim2.new(1,-20,0,35)
    b.Position = UDim2.fromOffset(10,y)
    b.Text = name
    b.MouseButton1Click:Connect(callback)
end

local open = Instance.new("TextButton",gui)
open.Size = UDim2.fromOffset(100,35)
open.Text = "Admin Menu"
open.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible
end)

button("Speed 50",10,function()
    event:FireServer("Speed",50)
end)

button("Jump 100",50,function()
    event:FireServer("Jump",100)
end)

button("Heal",90,function()
    event:FireServer("Heal")
end)

local flying = false
local connection

button("Fly ON/OFF",130,function()
    flying = not flying
    event:FireServer("Fly",flying)
end)

event.OnClientEvent:Connect(function(action,state)
    if action ~= "Fly" then return end

    if connection then connection:Disconnect() end
    if not state then return end

    local char = p.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local velocity = Instance.new("BodyVelocity")
    velocity.MaxForce = Vector3.new(1e6,1e6,1e6)
    velocity.Parent = root

    connection = Run.RenderStepped:Connect(function()
        local camera = workspace.CurrentCamera
        local direction = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then direction += camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then direction -= camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then direction -= camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then direction += camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then direction += Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then direction -= Vector3.yAxis end

        velocity.Velocity = direction * 60
    end)
end)
