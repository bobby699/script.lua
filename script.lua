-- WTY HUB v1.1
local VERSION = "1.1"
print("[WTY HUB] v" .. VERSION .. " starting")

local function loadWindUI()
	local urls = {
		"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
		"https://cdn.jsdelivr.net/gh/Footagesus/WindUI@main/dist/main.lua",
	}
	for _, url in ipairs(urls) do
		local ok, res = pcall(function()
			return loadstring(game:HttpGet(url))()
		end)
		if ok and type(res) == "table" then
			print("[WTY HUB] library: " .. url)
			return res
		end
		warn("[WTY HUB] failed: " .. url .. " -> " .. tostring(res))
	end
	error("[WTY HUB] WindUI could not load")
end

local WindUI = loadWindUI()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local KEY = "WOWEYZOWEY"
local DISCORD = "https://discord.gg/4XuWABbY7"

local function copyText(text)
	pcall(function() setclipboard(text) end)
end

------------------------------------------------
-- Hub
------------------------------------------------
local function buildHub()
	local state = { WalkSpeed = 16, JumpPower = 50, FlySpeed = 60 }

	local function getHumanoid()
		local char = LocalPlayer.Character
		return char and char:FindFirstChildOfClass("Humanoid")
	end

	local function getRoot()
		local char = LocalPlayer.Character
		return char and char:FindFirstChild("HumanoidRootPart")
	end

	local function notify(title, content)
		WindUI:Notify({ Title = title, Content = content, Icon = "info", Duration = 3 })
	end

	local function applySpeed(v)
		state.WalkSpeed = v
		local hum = getHumanoid()
		if hum then hum.WalkSpeed = v end
	end

	local function applyJump(v)
		state.JumpPower = v
		local hum = getHumanoid()
		if hum then hum.JumpPower = v end
	end

	local Window = WindUI:CreateWindow({
		Title = "WTY HUB  |  v" .. VERSION,
		Author = "WTY HUB",
		Folder = "WTYHub",
		Icon = "solar:folder-2-bold-duotone",
		Theme = "Dark",
		Size = UDim2.fromOffset(600, 460),
		OpenButton = {
			Title = "WTY HUB",
			Enabled = true,
			Draggable = true,
			OnlyMobile = false,
			Scale = 0.5,
			Color = ColorSequence.new(
				Color3.fromRGB(24, 110, 220),
				Color3.fromRGB(108, 200, 255)
			),
		},
	})

	pcall(function() Window:SetToggleKey(Enum.KeyCode.RightShift) end)

	local function paintSkin()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		if not pg then return end
		local gui
		for _, obj in ipairs(pg:GetChildren()) do
			if obj:IsA("ScreenGui") and obj.Name ~= "WTYKeyGate" and obj.Name ~= "VeniceTouchControls" and obj.Name ~= "VeniceESP" then
				gui = obj
			end
		end
		if not gui then return end

		local best, bestArea = nil, 0
		for _, d in ipairs(gui:GetDescendants()) do
			if d:IsA("Frame") and d.BackgroundTransparency < 1 then
				local area = d.AbsoluteSize.X * d.AbsoluteSize.Y
				if area > bestArea then
					best, bestArea = d, area
				end
			end
		end
		if not best then return end

		best.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		if best.BackgroundTransparency >= 1 then
			best.BackgroundTransparency = 0.05
		end

		local grad = Instance.new("UIGradient")
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(4, 14, 30)),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(11, 63, 143)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 168, 255)),
		})
		grad.Rotation = 135
		grad.Parent = best

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(108, 200, 255)
		stroke.Transparency = 0.45
		stroke.Thickness = 1.5
		stroke.Parent = best
	end

	task.delay(1, paintSkin)

	local touchGui
	local flyPad
	local touchDirs = { Fwd = false, Back = false, Left = false, Right = false, Up = false, Down = false }

	local function ensureGui(name)
		local pg = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")
		local existing = pg:FindFirstChild(name)
		if existing then return existing end
		local gui = Instance.new("ScreenGui")
		gui.Name = name
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 999
		gui.Parent = pg
		return gui
	end

	local function ensureTouchGui()
		if touchGui and touchGui.Parent then return touchGui end
		touchGui = ensureGui("VeniceTouchControls")
		return touchGui
	end

	local function makeButton(parent, text, size, pos)
		local btn = Instance.new("TextButton")
		btn.Size = size
		btn.Position = pos
		btn.BackgroundColor3 = Color3.fromRGB(11, 63, 143)
		btn.BackgroundTransparency = 0.2
		btn.TextColor3 = Color3.fromRGB(220, 242, 255)
		btn.Text = text
		btn.TextSize = 12
		btn.Font = Enum.Font.GothamBold
		btn.AutoButtonColor = false
		btn.BorderSizePixel = 0
		btn.Parent = parent

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = btn

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(108, 200, 255)
		stroke.Transparency = 0.5
		stroke.Parent = btn

		return btn
	end

	local function bindHold(btn, setter)
		btn.MouseButton1Down:Connect(function() setter(true) end)
		btn.MouseButton1Up:Connect(function() setter(false) end)
		btn.MouseLeave:Connect(function() setter(false) end)
		btn.TouchEnded:Connect(function() setter(false) end)
	end

	local function clearFlyPad()
		touchDirs.Fwd, touchDirs.Back, touchDirs.Left, touchDirs.Right, touchDirs.Up, touchDirs.Down =
			false, false, false, false, false, false
		if flyPad then
			flyPad:Destroy()
			flyPad = nil
		end
	end

	local function buildFlyPad()
		if not UserInputService.TouchEnabled or flyPad then return end
		local gui = ensureTouchGui()

		flyPad = Instance.new("Frame")
		flyPad.Size = UDim2.fromOffset(130, 190)
		flyPad.Position = UDim2.new(1, -150, 1, -232)
		flyPad.BackgroundTransparency = 1
		flyPad.Parent = gui

		local layout = {
			{ key = "Up", text = "UP", pos = Vector2.new(0, 0) },
			{ key = "Fwd", text = "FWD", pos = Vector2.new(65, 0) },
			{ key = "Left", text = "LEFT", pos = Vector2.new(0, 65) },
			{ key = "Right", text = "RIGHT", pos = Vector2.new(65, 65) },
			{ key = "Down", text = "DOWN", pos = Vector2.new(0, 130) },
			{ key = "Back", text = "BACK", pos = Vector2.new(65, 130) },
		}

		for _, data in ipairs(layout) do
			local btn = makeButton(flyPad, data.text, UDim2.fromOffset(60, 60), UDim2.fromOffset(data.pos.X, data.pos.Y))
			bindHold(btn, function(on)
				touchDirs[data.key] = on
			end)
		end
	end

	local flyEnabled, flyConn, flyRoot = false, nil, nil

	local function stopFly()
		flyEnabled = false
		if flyConn then
			flyConn:Disconnect()
			flyConn = nil
		end
		clearFlyPad()
		if flyRoot then
			pcall(function() flyRoot.Anchored = false end)
			flyRoot = nil
		end
		local hum = getHumanoid()
		if hum then
			hum.PlatformStand = false
			hum.AutoRotate = true
			hum:ChangeState(Enum.HumanoidStateType.Running)
		end
	end

	local function startFly()
		local char = LocalPlayer.Character
		if not char then
			notify("Fly", "Character not loaded")
			return
		end
		local root = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not root or not hum then
			notify("Fly", "No HumanoidRootPart")
			return
		end

		flyEnabled = true
		flyRoot = root
		hum.PlatformStand = true
		hum.AutoRotate = false
		root.Anchored = true
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		buildFlyPad()

		flyConn = RunService.RenderStepped:Connect(function(dt)
			if not flyEnabled then return end
			local r = flyRoot
			if not r or not r.Parent then return end
			if not r.Anchored then
				r.Anchored = true
			end
			Camera = workspace.CurrentCamera

			local move = Vector3.zero
			local look = Camera.CFrame.LookVector
			local right = Camera.CFrame.RightVector

			if UserInputService:IsKeyDown(Enum.KeyCode.W) or touchDirs.Fwd then move += look end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) or touchDirs.Back then move -= look end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) or touchDirs.Left then move -= right end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) or touchDirs.Right then move += right end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) or touchDirs.Up then move += Vector3.yAxis end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or touchDirs.Down then move -= Vector3.yAxis end

			local newPos = r.CFrame.Position + move * state.FlySpeed * dt
			r.CFrame = CFrame.new(newPos) * Camera.CFrame.Rotation
		end)
	end

	local noclipConn
	local function startNoclip()
		noclipConn = RunService.Stepped:Connect(function()
			local char = LocalPlayer.Character
			if not char then return end
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then part.CanCollide = false end
			end
		end)
	end
	local function stopNoclip()
		if noclipConn then
			noclipConn:Disconnect()
			noclipConn = nil
		end
	end

	local infJumpConn
	local function startInfJump()
		infJumpConn = UserInputService.JumpRequest:Connect(function()
			local hum = getHumanoid()
			if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
		end)
	end
	local function stopInfJump()
		if infJumpConn then
			infJumpConn:Disconnect()
			infJumpConn = nil
		end
	end

	local esp = { Enabled = false, Boxes = true, Names = true, Health = true, Distance = true }
	local espData = {}
	local espConn, espGui, espAddedConn

	local function destroyESPFor(plr)
		local d = espData[plr]
		if not d then return end
		for _, obj in pairs(d) do
			if typeof(obj) == "Instance" then
				pcall(function() obj:Destroy() end)
			end
		end
		espData[plr] = nil
	end

	local function clearESP()
		for plr in pairs(espData) do
			destroyESPFor(plr)
		end
	end

	local function buildESPFor(plr)
		if plr == LocalPlayer or espData[plr] then return end
		local char = plr.Character
		if not char then return end
		local anchor = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		if not anchor then return end

		local d = {}

		local hl = Instance.new("Highlight")
		hl.Name = "WTYESP"
		hl.Adornee = char
		hl.FillColor = Color3.fromRGB(56, 168, 255)
		hl.FillTransparency = 0.75
		hl.OutlineColor = Color3.fromRGB(140, 215, 255)
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Enabled = esp.Boxes
		hl.Parent = char
		d.highlight = hl

		local bb = Instance.new("BillboardGui")
		bb.Name = "WTYESPText"
		bb.Adornee = anchor
		bb.Size = UDim2.fromOffset(160, 54)
		bb.StudsOffset = Vector3.new(0, 2.6, 0)
		bb.AlwaysOnTop = true
		bb.MaxDistance = 1500
		bb.Parent = anchor
		d.billboard = bb

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(1, 0, 0, 16)
		nameLabel.BackgroundTransparency = 1
		nameLabel.TextStrokeTransparency = 0.4
		nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLabel.TextSize = 14
		nameLabel.Font = Enum.Font.GothamBold
		nameLabel.Text = plr.Name
		nameLabel.Visible = esp.Names
		nameLabel.Parent = bb
		d.name = nameLabel

		local barBg = Instance.new("Frame")
		barBg.Size = UDim2.new(1, -20, 0, 5)
		barBg.Position = UDim2.fromOffset(10, 18)
		barBg.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
		barBg.BorderSizePixel = 0
		barBg.Visible = esp.Health
		barBg.Parent = bb
		d.healthBg = barBg

		local barFill = Instance.new("Frame")
		barFill.Size = UDim2.fromScale(1, 1)
		barFill.BackgroundColor3 = Color3.fromRGB(120, 255, 180)
		barFill.BorderSizePixel = 0
		barFill.Parent = barBg
		d.healthFill = barFill

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = barBg

		local distLabel = Instance.new("TextLabel")
		distLabel.Size = UDim2.new(1, 0, 0, 14)
		distLabel.Position = UDim2.fromOffset(0, 25)
		distLabel.BackgroundTransparency = 1
		distLabel.TextStrokeTransparency = 0.5
		distLabel.TextColor3 = Color3.fromRGB(200, 220, 235)
		distLabel.TextSize = 12
		distLabel.Font = Enum.Font.Gotham
		distLabel.Text = ""
		distLabel.Visible = esp.Distance
		distLabel.Parent = bb
		d.distance = distLabel

		espData[plr] = d
	end

	local function applyESPToggles()
		for _, d in pairs(espData) do
			if d.highlight then d.highlight.Enabled = esp.Boxes end
			if d.name then d.name.Visible = esp.Names end
			if d.healthBg then d.healthBg.Visible = esp.Health end
			if d.distance then d.distance.Visible = esp.Distance end
		end
	end

	local function espStep()
		Camera = workspace.CurrentCamera
		for plr, d in pairs(espData) do
			local char = plr.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")

			if not hrp or not hum or hum.Health <= 0 then
				destroyESPFor(plr)
				continue
			end

			local ok, onScreen = pcall(function()
				return select(2, Camera:WorldToViewportPoint(hrp.Position))
			end)
			local visible = ok and onScreen

			if d.billboard then
				d.billboard.Enabled = visible
			end

			if visible then
				if d.healthFill and hum.MaxHealth > 0 then
					d.healthFill.Size = UDim2.fromScale(math.clamp(hum.Health / hum.MaxHealth, 0, 1), 1)
				end
				if d.distance then
					local dist = (Camera.CFrame.Position - hrp.Position).Magnitude
					d.distance.Text = string.format("%dm", math.floor(dist))
				end
			end
		end
	end

	local function startESP()
		if esp.Enabled then return end
		esp.Enabled = true

		espGui = ensureGui("VeniceESP")
		espGui.DisplayOrder = 998

		for _, plr in ipairs(Players:GetPlayers()) do
			buildESPFor(plr)
		end

		espAddedConn = Players.PlayerAdded:Connect(function(plr)
			plr.CharacterAdded:Connect(function()
				task.wait(0.3)
				if esp.Enabled then buildESPFor(plr) end
			end)
			if esp.Enabled then
				task.wait(0.3)
				buildESPFor(plr)
			end
		end)

		Players.PlayerRemoving:Connect(function(plr)
			destroyESPFor(plr)
		end)

		espConn = RunService.RenderStepped:Connect(espStep)
		notify("ESP", "Enabled")
	end

	local function stopESP()
		esp.Enabled = false
		if espConn then
			espConn:Disconnect()
			espConn = nil
		end
		if espAddedConn then
			espAddedConn:Disconnect()
			espAddedConn = nil
		end
		clearESP()
		if espGui then
			espGui:Destroy()
			espGui = nil
		end
	end

	local lightDefaults = {
		Brightness = Lighting.Brightness,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		FogEnd = Lighting.FogEnd,
		GlobalShadows = Lighting.GlobalShadows,
	}

	local function setFullbright(on)
		if on then
			Lighting.Brightness = 3
			Lighting.Ambient = Color3.fromRGB(200, 200, 200)
			Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 100000
		else
			Lighting.Brightness = lightDefaults.Brightness
			Lighting.Ambient = lightDefaults.Ambient
			Lighting.OutdoorAmbient = lightDefaults.OutdoorAmbient
			Lighting.GlobalShadows = lightDefaults.GlobalShadows
			Lighting.FogEnd = lightDefaults.FogEnd
		end
	end

	local waypoints = {}

	local function teleportTo(vec)
		local hrp = getRoot()
		if hrp then
			hrp.CFrame = CFrame.new(vec + Vector3.new(0, 3, 0))
		end
	end

	LocalPlayer.CharacterAdded:Connect(function(character)
		local hum = character:WaitForChild("Humanoid")
		task.wait(0.25)
		hum.WalkSpeed = state.WalkSpeed
		hum.JumpPower = state.JumpPower
		if flyEnabled then
			stopFly()
			startFly()
		end
	end)

	local MainTab = Window:Tab({ Title = "WTY HUB", Icon = "solar:home-2-bold" })
	local MoveTab = Window:Tab({ Title = "Movement", Icon = "solar:square-transfer-horizontal-bold" })
	local VisualTab = Window:Tab({ Title = "Visuals", Icon = "solar:eye-bold" })
	local TpTab = Window:Tab({ Title = "Teleport", Icon = "solar:map-point-bold" })
	local WorldTab = Window:Tab({ Title = "World", Icon = "solar:globus-bold" })
	local UtilTab = Window:Tab({ Title = "Utility", Icon = "solar:settings-bold" })

	local MainSection = MainTab:Section({ Title = "WTY HUB  v" .. VERSION, Box = true, BoxBorder = true, Opened = true })
	MainSection:Paragraph({
		Title = "WTY HUB",
		Desc = "Universal menu by WTY. RightShift toggles the UI.",
		TextSize = 16,
	})
	MainSection:Space()
	MainSection:Button({
		Title = "Copy Game ID",
		Justify = "Center",
		Callback = function()
			copyText(tostring(game.PlaceId))
			notify("Copied", "PlaceId copied")
		end,
	})
	MainSection:Space()
	MainSection:Button({
		Title = "Copy Discord Invite",
		Justify = "Center",
		Callback = function()
			copyText(DISCORD)
			notify("Copied", "Discord invite copied")
		end,
	})

	local MoveSection = MoveTab:Section({ Title = "Speed", Box = true, BoxBorder = true, Opened = true })
	local SpeedSlider = MoveSection:Slider({
		Title = "WalkSpeed",
		Desc = "Default 16",
		Step = 1,
		IsTooltip = true,
		Value = { Min = 8, Max = 500, Default = 16 },
		Callback = applySpeed,
	})
	MoveSection:Space()
	MoveSection:Button({
		Title = "Reset WalkSpeed",
		Justify = "Center",
		Callback = function()
			SpeedSlider:Set(16)
			applySpeed(16)
		end,
	})

	local JumpSection = MoveTab:Section({ Title = "Jump", Box = true, BoxBorder = true, Opened = true })
	JumpSection:Slider({
		Title = "JumpPower",
		Desc = "Default 50",
		Step = 1,
		Value = { Min = 50, Max = 500, Default = 50 },
		Callback = applyJump,
	})
	JumpSection:Space()
	JumpSection:Toggle({
		Title = "Infinite Jump",
		Value = false,
		Callback = function(v)
			if v then startInfJump() else stopInfJump() end
		end,
	})

	local FlySection = MoveTab:Section({ Title = "Flight", Box = true, BoxBorder = true, Opened = true })
	FlySection:Toggle({
		Title = "Fly",
		Desc = "WASD on PC — on-screen pad on mobile",
		Value = false,
		Callback = function(v)
			if v then startFly() else stopFly() end
		end,
	})
	FlySection:Space()
	FlySection:Slider({
		Title = "Fly Speed",
		Step = 1,
		Value = { Min = 10, Max = 300, Default = 60 },
		Callback = function(v)
			state.FlySpeed = v
		end,
	})
	FlySection:Space()
	FlySection:Toggle({
		Title = "Noclip",
		Desc = "Walk through walls",
		Value = false,
		Callback = function(v)
			if v then startNoclip() else stopNoclip() end
		end,
	})

	local EspSection = VisualTab:Section({ Title = "Player ESP", Box = true, BoxBorder = true, Opened = true })
	EspSection:Toggle({
		Title = "Enable ESP",
		Value = false,
		Callback = function(v)
			if v then startESP() else stopESP() end
		end,
	})
	EspSection:Space()
	EspSection:Toggle({ Title = "Boxes", Value = true, Callback = function(v) esp.Boxes = v applyESPToggles() end })
	EspSection:Toggle({ Title = "Names", Value = true, Callback = function(v) esp.Names = v applyESPToggles() end })
	EspSection:Toggle({ Title = "Health", Value = true, Callback = function(v) esp.Health = v applyESPToggles() end })
	EspSection:Toggle({ Title = "Distance", Value = true, Callback = function(v) esp.Distance = v applyESPToggles() end })

	local LightSection = VisualTab:Section({ Title = "Lighting", Box = true, BoxBorder = true, Opened = true })
	LightSection:Toggle({
		Title = "Fullbright",
		Desc = "Removes darkness and fog",
		Value = false,
		Callback = setFullbright,
	})
	LightSection:Space()
	LightSection:Slider({
		Title = "Camera FOV",
		Step = 1,
		Value = { Min = 40, Max = 120, Default = 70 },
		Callback = function(v)
			Camera = workspace.CurrentCamera
			if Camera then Camera.FieldOfView = v end
		end,
	})

	local TpSection = TpTab:Section({ Title = "Movement", Box = true, BoxBorder = true, Opened = true })
	TpSection:Button({
		Title = "Teleport to Mouse",
		Justify = "Center",
		Callback = function()
			local mouse = LocalPlayer:GetMouse()
			if mouse.Hit then teleportTo(mouse.Hit.Position) end
		end,
	})
	TpSection:Space()
	TpSection:Dropdown({
		Title = "Teleport to Player",
		Values = (function()
			local list = {}
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer then table.insert(list, p.Name) end
			end
			if #list == 0 then table.insert(list, "none") end
			return list
		end)(),
		Callback = function(name)
			local target = Players:FindFirstChild(name)
			if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
				teleportTo(target.Character.HumanoidRootPart.Position)
			end
		end,
	})

	local WpSection = TpTab:Section({ Title = "Waypoints", Box = true, BoxBorder = true, Opened = true })
	local wpName = "spot"
	WpSection:Input({
		Title = "Waypoint Name",
		Value = "spot",
		Callback = function(v) wpName = v end,
	})
	WpSection:Space()
	WpSection:Button({
		Title = "Save Current Position",
		Justify = "Center",
		Callback = function()
			local hrp = getRoot()
			if not hrp then return end
			waypoints[wpName] = hrp.Position
			notify("Saved", "Waypoint '" .. wpName .. "' stored")
		end,
	})
	WpSection:Space()
	local WpDropdown = WpSection:Dropdown({
		Title = "Saved Waypoints",
		Values = { "none" },
		Callback = function(name)
			if waypoints[name] then teleportTo(waypoints[name]) end
		end,
	})
	WpSection:Space()
	WpSection:Button({
		Title = "Refresh Waypoint List",
		Justify = "Center",
		Callback = function()
			local list = {}
			for name in pairs(waypoints) do table.insert(list, name) end
			if #list == 0 then table.insert(list, "none") end
			pcall(function() WpDropdown:Refresh(list) end)
		end,
	})

	local WorldSection = WorldTab:Section({ Title = "Environment", Box = true, BoxBorder = true, Opened = true })
	WorldSection:Slider({
		Title = "Gravity",
		Desc = "Default 196.2",
		Step = 1,
		Value = { Min = 0, Max = 500, Default = 196 },
		Callback = function(v) workspace.Gravity = v end,
	})
	WorldSection:Space()
	WorldSection:Slider({
		Title = "Time of Day",
		Step = 1,
		Value = { Min = 0, Max = 24, Default = 14 },
		Callback = function(v) Lighting.ClockTime = v end,
	})
	WorldSection:Space()
	WorldSection:Button({
		Title = "Reset Gravity & Time",
		Justify = "Center",
		Callback = function()
			workspace.Gravity = 196.2
			Lighting.ClockTime = 14
		end,
	})

	local UtilSection = UtilTab:Section({ Title = "Session", Box = true, BoxBorder = true, Opened = true })
	UtilSection:Button({
		Title = "Rejoin Server",
		Justify = "Center",
		Callback = function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end,
	})
	UtilSection:Space()
	UtilSection:Button({
		Title = "Server Hop",
		Justify = "Center",
		Callback = function()
			local ok, body = pcall(function()
				return game:HttpGet(
					("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
				)
			end)
			if not ok then notify("Server Hop", "Failed to fetch servers") return end
			local decoded = HttpService:JSONDecode(body)
			for _, srv in ipairs(decoded.data or {}) do
				if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
					TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
					return
				end
			end
			notify("Server Hop", "No free servers found")
		end,
	})
	UtilSection:Space()
	UtilSection:Button({
		Title = "Reset Character",
		Justify = "Center",
		Callback = function()
			local hum = getHumanoid()
			if hum then hum.Health = 0 end
		end,
	})
	UtilSection:Space()
	UtilSection:Button({
		Title = "Copy Job ID",
		Justify = "Center",
		Callback = function()
			copyText(game.JobId)
			notify("Copied", "JobId copied")
		end,
	})
	UtilSection:Space()
	UtilSection:Button({
		Title = "Unload UI",
		Justify = "Center",
		Callback = function()
			stopESP()
			stopFly()
			stopNoclip()
			stopInfJump()
			if touchGui then touchGui:Destroy() end
			Window:Destroy()
		end,
	})

	notify("WTY HUB", "Loaded v" .. VERSION .. ". RightShift toggles the menu.")
	print("[WTY HUB] built v" .. VERSION)
end

------------------------------------------------
-- Key gate
------------------------------------------------
local function startKeyGate()
	local pg = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "WTYKeyGate"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 10000
	gui.Parent = pg

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(420, 330)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	frame.BorderSizePixel = 0
	frame.Parent = gui

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(4, 14, 30)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(11, 63, 143)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 168, 255)),
	})
	grad.Rotation = 135
	grad.Parent = frame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(108, 200, 255)
	stroke.Transparency = 0.4
	stroke.Thickness = 1.5
	stroke.Parent = frame

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -30, 0, 38)
	title.Position = UDim2.fromOffset(15, 14)
	title.BackgroundTransparency = 1
	title.Text = "WTY HUB"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextSize = 30
	title.Font = Enum.Font.GothamBlack
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = frame

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, -30, 0, 30)
	sub.Position = UDim2.fromOffset(15, 54)
	sub.BackgroundTransparency = 1
	sub.Text = "KEY SYSTEM  •  v" .. VERSION
	sub.TextColor3 = Color3.fromRGB(150, 205, 255)
	sub.TextSize = 13
	sub.Font = Enum.Font.GothamBold
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.Parent = frame

	local hint = Instance.new("TextLabel")
	hint.Size = UDim2.new(1, -30, 0, 26)
	hint.Position = UDim2.fromOffset(15, 84)
	hint.BackgroundTransparency = 1
	hint.Text = "Join the Discord below to get a key, then paste it here."
	hint.TextColor3 = Color3.fromRGB(195, 222, 245)
	hint.TextSize = 13
	hint.Font = Enum.Font.Gotham
	hint.TextWrapped = true
	hint.TextXAlignment = Enum.TextXAlignment.Left
	hint.Parent = frame

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -30, 0, 42)
	box.Position = UDim2.fromOffset(15, 118)
	box.BackgroundColor3 = Color3.fromRGB(10, 24, 46)
	box.BackgroundTransparency = 0.15
	box.BorderSizePixel = 0
	box.TextColor3 = Color3.fromRGB(235, 245, 255)
	box.PlaceholderText = "Paste your key"
	box.PlaceholderColor3 = Color3.fromRGB(140, 175, 210)
	box.Text = ""
	box.TextSize = 16
	box.Font = Enum.Font.Gotham
	box.ClearTextOnFocus = false
	box.Parent = frame

	local boxCorner = Instance.new("UICorner")
	boxCorner.CornerRadius = UDim.new(0, 8)
	boxCorner.Parent = box

	local boxPad = Instance.new("UIPadding")
	boxPad.PaddingLeft = UDim.new(0, 10)
	boxPad.PaddingRight = UDim.new(0, 10)
	boxPad.Parent = box

	local function makeAction(text, y, color)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -30, 0, 44)
		btn.Position = UDim2.fromOffset(15, y)
		btn.BackgroundColor3 = color
		btn.BorderSizePixel = 0
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Text = text
		btn.TextSize = 15
		btn.Font = Enum.Font.GothamBold
		btn.AutoButtonColor = false
		btn.Parent = frame

		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 8)
		c.Parent = btn
		return btn
	end

	local submit = makeAction("Submit Key", 172, Color3.fromRGB(24, 110, 220))
	local getKey = makeAction("Get Key — Join Discord", 224, Color3.fromRGB(20, 40, 70))

	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(1, -30, 0, 20)
	status.Position = UDim2.fromOffset(15, 274)
	status.BackgroundTransparency = 1
	status.Text = ""
	status.TextColor3 = Color3.fromRGB(255, 140, 140)
	status.TextSize = 13
	status.Font = Enum.Font.Gotham
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Parent = frame

	local link = Instance.new("TextButton")
	link.Size = UDim2.new(1, -30, 0, 20)
	link.Position = UDim2.fromOffset(15, 296)
	link.BackgroundTransparency = 1
	link.Text = DISCORD
	link.TextColor3 = Color3.fromRGB(150, 205, 255)
	link.TextSize = 13
	link.Font = Enum.Font.GothamBold
	link.TextXAlignment = Enum.TextXAlignment.Left
	link.Parent = frame

	local function submitKey()
		local typed = (box.Text or ""):gsub("%s+", "")
		if typed == KEY then
			gui:Destroy()
			task.wait(0.1)
			local ok, err = pcall(buildHub)
			if not ok then
				warn("[WTY HUB] build error: " .. tostring(err))
			end
		else
			status.TextColor3 = Color3.fromRGB(255, 140, 140)
			status.Text = "Invalid key"
		end
	end

	submit.MouseButton1Click:Connect(submitKey)
	box.FocusLost:Connect(function(enterPressed)
		if enterPressed then submitKey() end
	end)

	local function copyInvite()
		copyText(DISCORD)
		status.TextColor3 = Color3.fromRGB(140, 255, 180)
		status.Text = "Invite copied — join to get the key"
	end

	getKey.MouseButton1Click:Connect(copyInvite)
	link.MouseButton1Click:Connect(copyInvite)

	print("[WTY HUB] key gate shown")
end

startKeyGate()
