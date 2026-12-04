
-- WTY MOVEMENT SYSTEM
-- Roblox Studio | StarterPlayerScripts
-- Client-side movement interface for your own game

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local speed = 16
local jump = 50
local flying = false
local flySpeed = 65
local flyConnection

local function getCharacter()
    return player.Character or player.CharacterAdded:Wait()
end

local function applyMovement()
    local character = getCharacter()
    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid.WalkSpeed = speed
        humanoid.UseJumpPower = true
        humanoid.JumpPower = jump
    end
end

local gui = Instance.new("ScreenGui")
gui.Name = "WTYMovement"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local opener = create("TextButton", {
    Size = UDim2.fromOffset(58, 58),
    Position = UDim2.new(0, 25, 0.5, -29),
    BackgroundColor3 = Color3.fromRGB(25, 12, 40),
    Text = "WTY",
    TextColor3 = Color3.fromRGB(220, 140, 255),
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    Draggable = true
}, gui)

create("UICorner", {
    CornerRadius = UDim.new(0, 12)
}, opener)

create("UIStroke", {
    Color = Color3.fromRGB(190, 65, 255),
    Thickness = 2
}, opener)

local panel = create("Frame", {
    Size = UDim2.fromOffset(300, 350),
    Position = UDim2.new(0.5, -150, 0.5, -175),
    BackgroundColor3 = Color3.fromRGB(15, 10, 23),
    Visible = false
}, gui)

create("UICorner", {
    CornerRadius = UDim.new(0, 16)
}, panel)

create("UIStroke", {
    Color = Color3.fromRGB(190, 65, 255),
    Thickness = 2
}, panel)

local title = create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 55),
    BackgroundTransparency = 1,
    Text = "WTY MOVEMENT",
    TextColor3 = Color3.fromRGB(220, 140, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 21
}, panel)

local function makeSlider(name, y, initial, callback)
    create("TextLabel", {
        Position = UDim2.fromOffset(18, y),
        Size = UDim2.new(1, -36, 0, 25),
        BackgroundTransparency = 1,
        Text = name .. ": " .. initial,
        TextColor3 = Color3.new(1, 1, 1),
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamMedium,
        TextSize = 14
    }, panel).Name = name .. "Label"

    local bar = create("Frame", {
        Position = UDim2.fromOffset(18, y + 32),
        Size = UDim2.new(1, -36, 0, 9),
        BackgroundColor3 = Color3.fromRGB(55, 40, 65)
    }, panel)

    create("UICorner", {
        CornerRadius = UDim.new(1, 0)
    }, bar)

    local fill = create("Frame", {
        Size = UDim2.new(initial / 150, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(190, 65, 255)
    }, bar)

    create("UICorner", {
        CornerRadius = UDim.new(1, 0)
    }, fill)

    local dragging = false

    local function update(x)
        local amount = math.clamp(
            (x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
            0, 1
        )

        local value = math.floor(amount * 150)
        fill.Size = UDim2.new(amount, 0, 1, 0)

        panel[name .. "Label"].Text =
            name .. ": " .. value

        callback(value)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input.Position.X)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            update(input.Position.X)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

makeSlider("WalkSpeed", 85, 16, function(value)
    speed = value
    applyMovement()
end)

makeSlider("JumpPower", 150, 50, function(value)
    jump = value
    applyMovement()
end)

local flyButton = create("TextButton", {
    Position = UDim2.fromOffset(18, 225),
    Size = UDim2.new(1, -36, 0, 45),
    BackgroundColor3 = Color3.fromRGB(100, 35, 145),
    Text = "FLY: OFF",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 15
}, panel)

create("UICorner", {
    CornerRadius = UDim.new(0, 10)
}, flyButton)

local function stopFly()
    flying = false

    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if root then
        root.AssemblyLinearVelocity = Vector3.zero
    end

    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.PlatformStand = false
    end

    flyButton.Text = "FLY: OFF"
end

local function startFly()
    local character = getCharacter()
    local root = character:WaitForChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")

    flying = true
    humanoid.PlatformStand = true

    flyButton.Text = "FLY: ON"

    local attachment = Instance.new("Attachment")
    attachment.Parent = root

    local velocity = Instance.new("LinearVelocity")
    velocity.Attachment0 = attachment
    velocity.MaxForce = math.huge
    velocity.VectorVelocity = Vector3.zero
    velocity.Parent = root

    flyConnection = RunService.RenderStepped:Connect(function()
        if not flying or not root.Parent then
            stopFly()
            return
        end

        local move = humanoid.MoveDirection
        local vertical = 0

        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            vertical += 1
        end

        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            vertical -= 1
        end

        local direction =
            camera.CFrame.LookVector * move:Dot(camera.CFrame.LookVector)
            + camera.CFrame.RightVector * move:Dot(camera.CFrame.RightVector)

        velocity.VectorVelocity =
            direction * flySpeed
            + Vector3.new(0, vertical * flySpeed, 0)
    end)

    humanoid.Died:Once(stopFly)
end

flyButton.Activated:Connect(function()
    if flying then
        stopFly()
    else
        startFly()
    end
end)

opener.Activated:Connect(function()
    panel.Visible = not panel.Visible
end)

player.CharacterAdded:Connect(function()
    task.wait(0.5)
    applyMovement()
    stopFly()
end)

applyMovement()
