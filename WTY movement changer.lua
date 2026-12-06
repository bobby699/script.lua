-- ============================================================
--  WTY SCRIPTS | Universal Movement GUI
--  Mobile + PC | Delta Executor compatible
--  Right Shift: open / close GUI
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- Clean up a previous instance before loading again.
if getgenv and getgenv().WTY then
	local old = getgenv().WTY
	if old.Restore then pcall(old.Restore) end
	if old.Gui then old.Gui:Destroy() end
	for _, connection in ipairs(old.Connections or {}) do
		pcall(function() connection:Disconnect() end)
	end
	if old.OriginalGravity then
		workspace.Gravity = old.OriginalGravity
	end
end

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local originalGravity = workspace.Gravity
local connections = {}
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

local state = {
	speed = 16,
	jump = 50,
	speedValue = 50,
	jumpValue = 100,
	speedBoost = false,
	jumpBoost = false,
	fly = false,
	noclip = false,
	invisible = false,
	godmode = false,
	infJump = false,
	gravity = false,
	flySpeed = 55,
}

local COLORS = {
	bg = Color3.fromHex("#151714"),
	panel = Color3.fromHex("#1C1F1B"),
	panelHover = Color3.fromHex("#242821"),
	stroke = Color3.fromHex("#30352B"),
	text = Color3.fromHex("#F4F6EF"),
	muted = Color3.fromHex("#858D7C"),
	lime = Color3.fromHex("#C8FF5A"),
	danger = Color3.fromHex("#FF6B6B"),
}

local gui = Instance.new("ScreenGui")
gui.Name = "WTY"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = player:WaitForChild("PlayerGui")

local function make(className, properties, parent)
	local object = Instance.new(className)
	for property, value in pairs(properties) do
		object[property] = value
	end
	if parent then object.Parent = parent end
	return object
end

local function corner(object, radius)
	return make("UICorner", { CornerRadius = UDim.new(0, radius or 12) }, object)
end

local function stroke(object, color, transparency)
	return make("UIStroke", {
		Color = color or COLORS.stroke,
		Thickness = 1,
		Transparency = transparency or 0.15,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, object)
end

local function textLabel(text, size, color, parent)
	return make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Font = Enum.Font.GothamMedium,
		Text = text,
		TextColor3 = color or COLORS.text,
		TextSize = size or 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}, parent)
end

local main = make("Frame", {
	Name = "MovementPanel",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.fromOffset(330, 540),
	BackgroundColor3 = COLORS.bg,
	BorderSizePixel = 0,
}, gui)
corner(main, 18)
stroke(main, COLORS.stroke, 0.05)

local header = make("Frame", {
	Size = UDim2.new(1, 0, 0, 58),
	BackgroundTransparency = 1,
	Active = true,
}, main)

local logo = make("Frame", {
	Position = UDim2.fromOffset(16, 14),
	Size = UDim2.fromOffset(38, 30),
	BackgroundColor3 = COLORS.lime,
	BorderSizePixel = 0,
}, header)
corner(logo, 9)
local logoText = textLabel("WTY", 10, Color3.fromHex("#11140D"), logo)
logoText.Font = Enum.Font.GothamBold
logoText.TextXAlignment = Enum.TextXAlignment.Center

local titles = make("Frame", {
	Position = UDim2.fromOffset(64, 13),
	Size = UDim2.fromOffset(180, 32),
	BackgroundTransparency = 1,
}, header)
local titleText = textLabel("WTY SCRIPTS", 12, COLORS.text, titles)
titleText.Font = Enum.Font.GothamBold
titleText.Size = UDim2.fromOffset(180, 16)
local subtitleText = textLabel("UNIVERSAL MOVEMENT", 8, COLORS.muted, titles)
subtitleText.Position = UDim2.fromOffset(0, 17)
subtitleText.Size = UDim2.fromOffset(180, 12)
subtitleText.TextXAlignment = Enum.TextXAlignment.Left

local keyHint = make("TextLabel", {
	Position = UDim2.new(1, -106, 0, 19),
	Size = UDim2.fromOffset(58, 21),
	BackgroundColor3 = COLORS.panel,
	BorderSizePixel = 0,
	Font = Enum.Font.GothamMedium,
	Text = "R SHIFT",
	TextColor3 = COLORS.muted,
	TextSize = 8,
}, header)
corner(keyHint, 6)

local closeButton = make("TextButton", {
	Position = UDim2.new(1, -42, 0, 13),
	Size = UDim2.fromOffset(28, 28),
	BackgroundColor3 = COLORS.panel,
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "×",
	TextColor3 = COLORS.text,
	TextSize = 18,
	AutoButtonColor = false,
}, header)
corner(closeButton, 8)

local divider = make("Frame", {
	Position = UDim2.fromOffset(0, 57),
	Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = COLORS.stroke,
	BorderSizePixel = 0,
}, main)

local body = make("Frame", {
	Position = UDim2.fromOffset(0, 58),
	Size = UDim2.new(1, 0, 1, -58),
	BackgroundTransparency = 1,
}, main)
local bodyPadding = make("UIPadding", {
	PaddingLeft = UDim.new(0, 14),
	PaddingRight = UDim.new(0, 14),
	PaddingTop = UDim.new(0, 12),
	PaddingBottom = UDim.new(0, 12),
}, body)
local bodyLayout = make("UIListLayout", {
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, body)

local function createToggle(title, key, order, callback)
	local button = make("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = COLORS.panel,
		BorderSizePixel = 0,
		LayoutOrder = order,
	}, body)
	corner(button, 10)
	stroke(button, COLORS.stroke, 0.45)

	local label = textLabel(title, 11, COLORS.text, button)
	label.Position = UDim2.fromOffset(12, 0)
	label.Size = UDim2.new(1, -76, 1, 0)
	label.Font = Enum.Font.GothamMedium

	local pill = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(40, 22),
		BackgroundColor3 = COLORS.stroke,
		BorderSizePixel = 0,
	}, button)
	corner(pill, 11)
	local dot = make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = COLORS.muted,
		BorderSizePixel = 0,
	}, pill)
	corner(dot, 8)

	local toggle = {
		Set = function(_, enabled)
			state[key] = enabled
			TweenService:Create(pill, TweenInfo.new(0.16), {
				BackgroundColor3 = enabled and COLORS.lime or COLORS.stroke,
			}):Play()
			TweenService:Create(dot, TweenInfo.new(0.16), {
				Position = enabled and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = enabled and Color3.fromHex("#17200C") or COLORS.muted,
			}):Play()
			callback(enabled)
		end,
	}

	-- A transparent top-layer button makes the whole row reliable on touch.
	local hitButton = make("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 10,
	}, button)

	hitButton.Activated:Connect(function()
		toggle:Set(not state[key])
	end)
	return toggle
end

local function createValueToggle(title, key, order, startValue, callback)
	local container = make("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = COLORS.panel,
		BorderSizePixel = 0,
		LayoutOrder = order,
	}, body)
	corner(container, 10)
	stroke(container, COLORS.stroke, 0.45)

	local label = textLabel(title, 11, COLORS.text, container)
	label.Position = UDim2.fromOffset(12, 0)
	label.Size = UDim2.new(1, -172, 1, 0)
	label.Font = Enum.Font.GothamMedium

	local currentValue = startValue
	local valueBox = make("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -110, 0.5, 0),
		Size = UDim2.fromOffset(48, 24),
		BackgroundColor3 = Color3.fromHex("#141811"),
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBold,
		Text = tostring(startValue),
		TextColor3 = COLORS.lime,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClearTextOnFocus = false,
		ZIndex = 3,
	}, container)
	corner(valueBox, 6)
	stroke(valueBox, COLORS.stroke, 0.2)

	local switchButton = make("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -56, 0.5, 0),
		Size = UDim2.fromOffset(44, 26),
		BackgroundColor3 = COLORS.stroke,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
	}, container)
	corner(switchButton, 13)

	local dot = make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = COLORS.muted,
		BorderSizePixel = 0,
	}, switchButton)
	corner(dot, 9)

	local function apply(enabled)
		state[key] = enabled
		TweenService:Create(switchButton, TweenInfo.new(0.16), {
			BackgroundColor3 = enabled and COLORS.lime or COLORS.stroke,
		}):Play()
		TweenService:Create(dot, TweenInfo.new(0.16), {
			Position = enabled and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 4, 0.5, 0),
			BackgroundColor3 = enabled and Color3.fromHex("#17200C") or COLORS.muted,
		}):Play()
		callback(enabled, currentValue)
	end

	local toggle = {
		Set = function(_, enabled)
			apply(enabled)
		end,
		SetValue = function(_, value)
			currentValue = math.clamp(math.floor(value + 0.5), 0, 1000)
			valueBox.Text = tostring(currentValue)
			callback(state[key], currentValue)
		end,
	}

	valueBox:GetPropertyChangedSignal("Text"):Connect(function()
		local numbersOnly = string.sub(string.gsub(valueBox.Text, "%D", ""), 1, 4)
		if numbersOnly ~= valueBox.Text then valueBox.Text = numbersOnly end
	end)

	valueBox.FocusLost:Connect(function()
		local typedValue = tonumber(valueBox.Text)
		if typedValue then
			toggle:SetValue(typedValue)
		else
			valueBox.Text = tostring(currentValue)
		end
	end)

	switchButton.Activated:Connect(function()
		toggle:Set(not state[key])
	end)

	return toggle
end

local function applyWalkSpeed()
	if humanoid then
		humanoid.WalkSpeed = state.speed
	end
end

local speedToggle = createValueToggle("Walk Speed", "speedBoost", 1, 50, function(enabled, value)
	state.speedValue = value
	state.speed = enabled and value or 16
	applyWalkSpeed()
end)

local function applyJumpPower()
	if humanoid then
		humanoid.UseJumpPower = true
		humanoid.JumpPower = state.jump
	end
end

local jumpToggle = createValueToggle("Jump Power", "jumpBoost", 2, 100, function(enabled, value)
	state.jumpValue = value
	state.jump = enabled and value or 50
	applyJumpPower()
end)

local bodyVelocity
local function startFly()
	if bodyVelocity then bodyVelocity:Destroy() end
	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Name = "WTYFly"
	bodyVelocity.MaxForce = Vector3.new(100000, 100000, 100000)
	bodyVelocity.Velocity = Vector3.zero
	bodyVelocity.P = 5000
	bodyVelocity.Parent = rootPart
	rootPart.AssemblyAngularVelocity = Vector3.zero
	humanoid.AutoRotate = false
	humanoid:ChangeState(Enum.HumanoidStateType.Physics)
end

local function stopFly()
	if bodyVelocity then
		bodyVelocity:Destroy()
		bodyVelocity = nil
	end
	if humanoid then
		humanoid.AutoRotate = true
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
end

local flyToggle = createValueToggle("Fly Speed", "fly", 3, 55, function(enabled, value)
	state.flySpeed = value
	if enabled then
		if not bodyVelocity then startFly() end
	else
		stopFly()
	end
end)

local function setNoclip(enabled)
	if character then
		for _, object in ipairs(character:GetDescendants()) do
			if object:IsA("BasePart") then object.CanCollide = not enabled end
		end
	end
end

local noclipToggle = createToggle("Noclip", "noclip", 4, setNoclip)

local originalPartModifiers = {}
local originalDisplayDistanceType
local function setInvisibility(enabled)
	if not character then return end

	if enabled then
		for _, object in ipairs(character:GetDescendants()) do
			if object:IsA("BasePart") then
				if originalPartModifiers[object] == nil then
					originalPartModifiers[object] = object.LocalTransparencyModifier
				end
				object.LocalTransparencyModifier = 1
			end
		end
		if humanoid then
			if originalDisplayDistanceType == nil then
				originalDisplayDistanceType = humanoid.DisplayDistanceType
			end
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	else
		for part, modifier in pairs(originalPartModifiers) do
			pcall(function()
				if part.Parent then part.LocalTransparencyModifier = modifier end
			end)
		end
		originalPartModifiers = {}
		if humanoid and originalDisplayDistanceType then
			humanoid.DisplayDistanceType = originalDisplayDistanceType
		end
		originalDisplayDistanceType = nil
	end
end

local invisibleToggle = createToggle("Invisible", "invisible", 5, setInvisibility)

local originalBreakJointsOnDeath
local originalRequiresNeck
local function setGodmode(enabled)
	if not humanoid then return end

	if enabled then
		if originalBreakJointsOnDeath == nil then
			originalBreakJointsOnDeath = humanoid.BreakJointsOnDeath
		end
		if originalRequiresNeck == nil then
			originalRequiresNeck = humanoid.RequiresNeck
		end
		humanoid.BreakJointsOnDeath = false
		humanoid.RequiresNeck = false
		humanoid.Health = humanoid.MaxHealth
	else
		if originalBreakJointsOnDeath ~= nil then
			humanoid.BreakJointsOnDeath = originalBreakJointsOnDeath
		end
		if originalRequiresNeck ~= nil then
			humanoid.RequiresNeck = originalRequiresNeck
		end
		originalBreakJointsOnDeath = nil
		originalRequiresNeck = nil
	end
end

local godmodeToggle = createToggle("Godmode", "godmode", 6, setGodmode)

local infJumpToggle = createToggle("Infinite Jump", "infJump", 7, function(_) end)

local gravityToggle = createToggle("Low Gravity", "gravity", 8, function(enabled)
	workspace.Gravity = enabled and 65 or originalGravity
end)

local resetButton = make("TextButton", {
	Size = UDim2.new(1, 0, 0, 38),
	BackgroundColor3 = COLORS.panel,
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "RESET TO DEFAULT",
	TextColor3 = COLORS.muted,
	TextSize = 10,
	AutoButtonColor = false,
	LayoutOrder = 9,
}, body)
corner(resetButton, 10)
stroke(resetButton, COLORS.stroke, 0.45)
resetButton.MouseEnter:Connect(function()
	resetButton.TextColor3 = COLORS.text
end)
resetButton.MouseLeave:Connect(function()
	resetButton.TextColor3 = COLORS.muted
end)
resetButton.Activated:Connect(function()
	speedToggle:SetValue(50)
	jumpToggle:SetValue(100)
	flyToggle:SetValue(55)
	speedToggle:Set(false)
	jumpToggle:Set(false)
	flyToggle:Set(false)
	noclipToggle:Set(false)
	invisibleToggle:Set(false)
	godmodeToggle:Set(false)
	infJumpToggle:Set(false)
	gravityToggle:Set(false)
end)

-- Mobile / clickable launch button.
local launcher = make("TextButton", {
	Name = "MobileLauncher",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -20, 1, -28),
	Size = UDim2.fromOffset(54, 54),
	BackgroundColor3 = COLORS.lime,
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "WTY",
	TextColor3 = Color3.fromHex("#151A0D"),
	TextSize = 11,
	AutoButtonColor = false,
}, gui)
corner(launcher, 17)
stroke(launcher, Color3.fromHex("#E2FFAB"), 0.1)
local launcherDot = make("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -2, 0, 1),
	Size = UDim2.fromOffset(12, 12),
	BackgroundColor3 = COLORS.lime,
	BorderSizePixel = 0,
}, launcher)
corner(launcherDot, 6)
stroke(launcherDot, COLORS.bg, 0)

local uiOpen = true
local function setOpen(open)
	uiOpen = open
	if open then
		main.Visible = true
		main.Position = UDim2.new(0.5, 0, 0.5, 24)
		TweenService:Create(main, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, 0, 0.5, 0),
		}):Play()
	else
		local tween = TweenService:Create(main, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
			Position = UDim2.new(0.5, 0, 0.5, 24),
		})
		tween:Play()
		tween.Completed:Once(function()
			if not uiOpen then main.Visible = false end
		end)
	end
end

closeButton.Activated:Connect(function() setOpen(false) end)
launcher.Activated:Connect(function() setOpen(not uiOpen) end)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.RightShift then
		setOpen(not uiOpen)
	end
end)

-- Drag the panel by its header (mouse and touch).
local draggingPanel = false
local dragStart = Vector2.zero
local panelStart = main.Position
header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingPanel = true
		dragStart = input.Position
		panelStart = main.Position
	end
end)
header.InputChanged:Connect(function(input)
	if draggingPanel then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(panelStart.X.Scale, panelStart.X.Offset + delta.X, panelStart.Y.Scale, panelStart.Y.Offset + delta.Y)
	end
end)
header.InputEnded:Connect(function() draggingPanel = false end)

-- Drag the launcher too.
local draggingLauncher = false
local launcherStart = launcher.Position
local launcherDragStart = Vector2.zero
launcher.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingLauncher = true
		launcherDragStart = input.Position
		launcherStart = launcher.Position
	end
end)
launcher.InputChanged:Connect(function(input)
	if draggingLauncher then
		local delta = input.Position - launcherDragStart
		launcher.Position = UDim2.new(launcherStart.X.Scale, launcherStart.X.Offset + delta.X, launcherStart.Y.Scale, launcherStart.Y.Offset + delta.Y)
	end
end)
launcher.InputEnded:Connect(function() draggingLauncher = false end)

UserInputService.JumpRequest:Connect(function()
	if state.infJump and humanoid then
		humanoid.Jump = true
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

connections[#connections + 1] = RunService.RenderStepped:Connect(function()
	camera = workspace.CurrentCamera
	if state.fly and rootPart and humanoid and bodyVelocity then
		local moveDirection = humanoid.MoveDirection
		rootPart.AssemblyAngularVelocity = Vector3.zero

		-- A small deadzone stops drift and spinning when the stick is released.
		if moveDirection.Magnitude < 0.12 then
			bodyVelocity.Velocity = Vector3.zero
		else
			local lookVector = camera.CFrame.LookVector
			local flatLook = Vector3.new(lookVector.X, 0, lookVector.Z)
			if flatLook.Magnitude < 0.01 then
				flatLook = Vector3.new(0, 0, -1)
			else
				flatLook = flatLook.Unit
			end

			local flatRight = flatLook:Cross(Vector3.yAxis)
			local forwardInput = math.clamp(moveDirection:Dot(flatLook), -1, 1)
			local rightInput = math.clamp(moveDirection:Dot(flatRight), -1, 1)

			-- Forward movement follows camera pitch: aim up to climb, down to dive.
			local flyDirection = (flatLook * forwardInput + flatRight * rightInput)
			flyDirection = flyDirection + Vector3.new(0, lookVector.Y * forwardInput, 0)
			if flyDirection.Magnitude > 1 then flyDirection = flyDirection.Unit end

			bodyVelocity.Velocity = flyDirection * state.flySpeed
			rootPart.CFrame = CFrame.lookAt(rootPart.Position, rootPart.Position + flatLook)
		end
	end
	if state.noclip and character then
		for _, object in ipairs(character:GetDescendants()) do
			if object:IsA("BasePart") then object.CanCollide = false end
		end
	end
end)

-- Reapply movement values after game scripts have had a chance to override them.
connections[#connections + 1] = RunService.Heartbeat:Connect(function()
	if state.invisible and character then
		setInvisibility(true)
	end
	if state.godmode and humanoid then
		setGodmode(true)
	end
	if humanoid then
		if state.speedBoost and humanoid.WalkSpeed ~= state.speed then
			applyWalkSpeed()
		end
		if state.jumpBoost and (not humanoid.UseJumpPower or humanoid.JumpPower ~= state.jump) then
			applyJumpPower()
		end
	end
end)

local function onCharacterAdded(newCharacter)
	character = newCharacter
	humanoid = character:WaitForChild("Humanoid")
	rootPart = character:WaitForChild("HumanoidRootPart")
	originalPartModifiers = {}
	originalDisplayDistanceType = nil
	originalBreakJointsOnDeath = nil
	originalRequiresNeck = nil
	applyWalkSpeed()
	applyJumpPower()
	if state.noclip then setNoclip(true) end
	if state.invisible then setInvisibility(true) end
	if state.godmode then setGodmode(true) end
	if state.fly then startFly() end
end
connections[#connections + 1] = player.CharacterAdded:Connect(onCharacterAdded)

getgenv().WTY = {
	Gui = gui,
	Connections = connections,
	OriginalGravity = originalGravity,
	State = state,
	Restore = function()
		setInvisibility(false)
		setGodmode(false)
	end,
}

print("[WTY] Loaded. Right Shift or tap WTY to toggle the GUI.")
