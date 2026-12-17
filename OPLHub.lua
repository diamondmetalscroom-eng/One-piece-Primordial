local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Mouse = Player:GetMouse()

local Config = {
	Theme = Color3.fromRGB(168, 85, 247),
	Background = Color3.fromRGB(19, 19, 27),
	Transparency = 0.05,
	Keybinds = {
		Hub = "RightShift",
		ClickTP = "T",
		ESP = "E",
		Spectate = "G",
		FruitFinder = "F",
		BossFinder = "B",
		Flight = "V",
		Speed = "N"
	}
}

local Enabled = {
	ClickTP = false,
	ESP = false,
	Spectate = false,
	FruitFinder = false,
	BossFinder = false
}

local SelectedPlayer = nil
local SpectateIndex = 1
local Recording = nil
local Highlights = {}
local FinderHighlights = {}
local SliderFills = {}

local playerGui = Player:FindFirstChildOfClass("PlayerGui") or Player:WaitForChild("PlayerGui", 10)
if not playerGui then
	return
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "OnePieceLegendaryHub"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = playerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(540, 410)
Main.Position = UDim2.new(0.5, -270, 0.5, -205)
Main.BackgroundColor3 = Config.Background
Main.BackgroundTransparency = Config.Transparency
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = Gui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Config.Theme
Stroke.Thickness = 1.5
Stroke.Parent = Main

local function Create(class, properties, parent)
	local obj = Instance.new(class)
	for property, value in pairs(properties) do
		obj[property] = value
	end
	obj.Parent = parent
	return obj
end

local function MakeButton(parent, text, callback, height)
	local button = Create("TextButton", {
		Size = UDim2.new(1, -12, 0, height or 34),
		BackgroundColor3 = Color3.fromRGB(42, 42, 55),
		TextColor3 = Color3.new(1, 1, 1),
		Text = text,
		TextSize = 13,
		Font = Enum.Font.GothamSemibold,
		BorderSizePixel = 0,
		AutoButtonColor = true
	}, parent)

	Create("UICorner", {
		CornerRadius = UDim.new(0, 7)
	}, button)

	button.MouseButton1Click:Connect(callback)
	return button
end

local function MakeLabel(parent, text, height)
	return Create("TextLabel", {
		Size = UDim2.new(1, -12, 0, height or 26),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = Color3.fromRGB(225, 225, 235),
		TextSize = 13,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left
	}, parent)
end

local function MakeSlider(parent, labelText, minVal, maxVal, defaultVal, callback)
	local container = Create("Frame", {
		Size = UDim2.new(1, -12, 0, 48),
		BackgroundTransparency = 1
	}, parent)

	local titleLabel = Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = labelText .. ": " .. tostring(defaultVal),
		TextColor3 = Color3.fromRGB(225, 225, 235),
		TextSize = 13,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left
	}, container)

	local bar = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 12),
		Position = UDim2.fromOffset(0, 26),
		BackgroundColor3 = Color3.fromRGB(42, 42, 55),
		BorderSizePixel = 0
	}, container)

	Create("UICorner", {
		CornerRadius = UDim.new(1, 0)
	}, bar)

	local startPercent = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)

	local fill = Create("Frame", {
		Size = UDim2.new(startPercent, 0, 1, 0),
		BackgroundColor3 = Config.Theme,
		BorderSizePixel = 0
	}, bar)

	Create("UICorner", {
		CornerRadius = UDim.new(1, 0)
	}, fill)

	table.insert(SliderFills, fill)

	local dragging = false

	local function updateFromInput(inputPosX)
		local relX = math.clamp((inputPosX - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local value = math.floor(minVal + (maxVal - minVal) * relX + 0.5)
		fill.Size = UDim2.new(relX, 0, 1, 0)
		titleLabel.Text = labelText .. ": " .. tostring(value)
		callback(value)
	end

	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			Main.Draggable = false
			updateFromInput(input.Position.X)
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input.Position.X)
		end
	end)

	UIS.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			Main.Draggable = true
		end
	end)

	return titleLabel, fill
end

local function MakePage()
	local page = Create("ScrollingFrame", {
		Size = UDim2.new(1, -145, 1, -58),
		Position = UDim2.fromOffset(140, 50),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y
	}, Main)

	Create("UIListLayout", {
		Padding = UDim.new(0, 7),
		SortOrder = Enum.SortOrder.LayoutOrder
	}, page)

	Create("UIPadding", {
		PaddingLeft = UDim.new(0, 5),
		PaddingRight = UDim.new(0, 8),
		PaddingTop = UDim.new(0, 5),
		PaddingBottom = UDim.new(0, 10)
	}, page)

	return page
end

local Title = Create("TextLabel", {
	Size = UDim2.new(1, -90, 0, 42),
	Position = UDim2.fromOffset(14, 3),
	BackgroundTransparency = 1,
	Text = "ONE PIECE LEGENDARY",
	TextColor3 = Config.Theme,
	TextSize = 18,
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left
}, Main)

local Close = MakeButton(Main, "X", function()
	Gui:Destroy()
end, 28)

Close.Size = UDim2.fromOffset(32, 28)
Close.Position = UDim2.new(1, -40, 0, 8)
Close.BackgroundColor3 = Color3.fromRGB(130, 45, 55)

local Minimize = MakeButton(Main, "-", function()
	for _, child in ipairs(Main:GetChildren()) do
		if child ~= Title and child ~= Close
			and child ~= Minimize and child ~= Corner
			and child ~= Stroke then
			child.Visible = not child.Visible
		end
	end
end, 28)

Minimize.Size = UDim2.fromOffset(32, 28)
Minimize.Position = UDim2.new(1, -78, 0, 8)

local Pages = {
	Player = MakePage(),
	Finder = MakePage(),
	Settings = MakePage()
}

Pages.Finder.Visible = false
Pages.Settings.Visible = false

local function SwitchPage(name)
	for pageName, page in pairs(Pages) do
		page.Visible = pageName == name
	end
end

local Sidebar = Create("Frame", {
	Size = UDim2.new(0, 125, 1, -55),
	Position = UDim2.fromOffset(10, 48),
	BackgroundTransparency = 1
}, Main)

Create("UIListLayout", {
	Padding = UDim.new(0, 7)
}, Sidebar)

for _, name in ipairs({"Player", "Finder", "Settings"}) do
	MakeButton(Sidebar, name, function()
		SwitchPage(name)
	end, 38)
end

local MovementPage = Pages.Player
local FlightEnabled = false
local WalkSpeedEnabled = false
local WalkSpeed = 100
local FlightSpeed = 80
local FlightConnection
local FlightObjects = {}

local AutoCompassEnabled = false
local AutoCompleteCompass = false
local CompassConnection = nil
local LastCompassTP = 0

local function GetCharacter()
	local character = Player.Character
	if not character then return end

	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if not root or not humanoid then return end

	return character, root, humanoid
end

local function StopFlight()
	FlightEnabled = false

	if FlightConnection then
		FlightConnection:Disconnect()
		FlightConnection = nil
	end

	for _, object in ipairs(FlightObjects) do
		if object and object.Parent then
			object:Destroy()
		end
	end

	table.clear(FlightObjects)

	local _, root, humanoid = GetCharacter()

	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end

	if humanoid then
		humanoid.AutoRotate = true
		humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
end

local function StartFlight()
	local character, root, humanoid = GetCharacter()
	if not character then return end

	StopFlight()
	FlightEnabled = true

	humanoid.AutoRotate = false
	humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)

	local attachment = Instance.new("Attachment")
	attachment.Name = "HubFlightAttachment"
	attachment.Parent = root

	local velocity = Instance.new("LinearVelocity")
	velocity.Name = "HubFlightVelocity"
	velocity.Attachment0 = attachment
	velocity.RelativeTo = Enum.ActuatorRelativeTo.World
	velocity.MaxForce = math.huge
	velocity.VectorVelocity = Vector3.zero
	velocity.Parent = root

	local orientation = Instance.new("AlignOrientation")
	orientation.Name = "HubFlightOrientation"
	orientation.Attachment0 = attachment
	orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
	orientation.MaxTorque = math.huge
	orientation.Responsiveness = 200
	orientation.CFrame = workspace.CurrentCamera and workspace.CurrentCamera.CFrame or root.CFrame
	orientation.Parent = root

	table.insert(FlightObjects, attachment)
	table.insert(FlightObjects, velocity)
	table.insert(FlightObjects, orientation)

	FlightConnection = RunService.RenderStepped:Connect(function()
		if not FlightEnabled or not root.Parent then
			StopFlight()
			return
		end

		local camera = workspace.CurrentCamera
		if not camera then return end

		local look = camera.CFrame.LookVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		if flatLook.Magnitude > 0.01 then
			orientation.CFrame = CFrame.lookAt(root.Position, root.Position + flatLook)
		end

		local direction = Vector3.zero

		if UIS:IsKeyDown(Enum.KeyCode.W) then
			direction += camera.CFrame.LookVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.S) then
			direction -= camera.CFrame.LookVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.A) then
			direction -= camera.CFrame.RightVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.D) then
			direction += camera.CFrame.RightVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then
			direction += Vector3.yAxis
		end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
			direction -= Vector3.yAxis
		end

		if direction.Magnitude > 0 then
			velocity.VectorVelocity = direction.Unit * FlightSpeed
		else
			velocity.VectorVelocity = Vector3.zero
		end
	end)
end

local function ToggleFlight()
	if FlightEnabled then
		StopFlight()
	else
		StartFlight()
	end
end

local function ApplyWalkSpeed()
	local _, _, humanoid = GetCharacter()
	if not humanoid then return end

	if WalkSpeedEnabled then
		humanoid.WalkSpeed = math.clamp(WalkSpeed, 16, 500)
	else
		humanoid.WalkSpeed = 16
	end
end

local function FindCompass()
	local containers = {
		Player.Character,
		Player:FindFirstChildOfClass("Backpack")
	}

	for _, container in ipairs(containers) do
		if container then
			for _, item in ipairs(container:GetChildren()) do
				if item:IsA("Tool") and item.Name:lower():find("compass") then
					return item
				end
			end
		end
	end
end

local function ExtractPosition(val)
	if typeof(val) == "Vector3" then
		return val
	elseif typeof(val) == "CFrame" then
		return val.Position
	elseif typeof(val) == "Instance" then
		if val:IsA("BasePart") then
			return val.Position
		elseif val:IsA("Model") then
			return val:GetPivot().Position
		end
	end
	return nil
end

local function GetCompassTarget()
	local compass = FindCompass()
	if not compass then
		return nil, "No compass found"
	end

	for _, holder in ipairs({compass, Player.Character, Player}) do
		if holder then
			for attrName, attrVal in pairs(holder:GetAttributes()) do
				local lower = attrName:lower()
				if lower:find("target") or lower:find("pos") or lower:find("goal") or lower:find("dest") or lower:find("treasure") or lower:find("island") then
					local pos = ExtractPosition(attrVal)
					if pos then
						return pos, nil, compass
					end
				end
			end
			for _, attrVal in pairs(holder:GetAttributes()) do
				local pos = ExtractPosition(attrVal)
				if pos then
					return pos, nil, compass
				end
			end
		end
	end

	for _, desc in ipairs(compass:GetDescendants()) do
		if desc:IsA("Vector3Value") or desc:IsA("CFrameValue") then
			local pos = ExtractPosition(desc.Value)
			if pos then
				return pos, nil, compass
			end
		elseif desc:IsA("ObjectValue") and desc.Value then
			local pos = ExtractPosition(desc.Value)
			if pos then
				return pos, nil, compass
			end
		end
	end

	for _, obj in ipairs(workspace:GetDescendants()) do
		local n = obj.Name:lower()
		if n:find("treasure") or n:find("compass") or n:find("waypoint") or n:find("beacon") then
			local pos = ExtractPosition(obj)
			if pos and not obj:IsDescendantOf(Player.Character) then
				return pos, nil, compass
			end
		end
	end

	return nil, "No compass target found"
end

local function SafeFirePrompt(prompt)
	pcall(function()
		local fn = rawget(_G, "fireproximityprompt")
		if type(fn) == "function" then
			fn(prompt)
		end
	end)
end

local function SafeFireClick(detector)
	pcall(function()
		local fn = rawget(_G, "fireclickdetector")
		if type(fn) == "function" then
			fn(detector)
		end
	end)
end

local function TriggerNearbyPrompts(position, radius)
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("ProximityPrompt") and obj.Enabled then
			local parent = obj.Parent
			local part = parent and (parent:IsA("BasePart") and parent or parent:FindFirstChildWhichIsA("BasePart"))
			if part and (part.Position - position).Magnitude <= radius then
				SafeFirePrompt(obj)
			end
		elseif obj:IsA("ClickDetector") then
			local part = obj.Parent
			if part and part:IsA("BasePart") and (part.Position - position).Magnitude <= radius then
				SafeFireClick(obj)
			end
		end
	end
end

local function TeleportToCompass(target)
	local _, root, humanoid = GetCharacter()
	if not root then return end

	if humanoid and humanoid.SeatPart then
		humanoid.Sit = false
		task.wait(0.05)
	end

	local rayOrigin = target + Vector3.new(0, 35, 0)
	local rayResult = workspace:Raycast(rayOrigin, Vector3.new(0, -120, 0))
	local finalPos = rayResult and (rayResult.Position + Vector3.new(0, 3.5, 0)) or (target + Vector3.new(0, 3.5, 0))

	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	root.CFrame = CFrame.new(finalPos)
end

local function StopAutoCompass()
	AutoCompassEnabled = false
	AutoCompleteCompass = false

	if CompassConnection then
		CompassConnection:Disconnect()
		CompassConnection = nil
	end
end

MakeLabel(MovementPage, "MOVEMENT CONTROLS", 24)

local ClickTPButton = MakeButton(MovementPage, "Click TP: OFF", function()
	Enabled.ClickTP = not Enabled.ClickTP
	ClickTPButton.Text = Enabled.ClickTP and "Click TP: ON" or "Click TP: OFF"
end)

local FlightButton = MakeButton(MovementPage, "Flight: OFF", function()
	ToggleFlight()
	FlightButton.Text = FlightEnabled and "Flight: ON" or "Flight: OFF"
end)

local SpeedButton = MakeButton(MovementPage, "Walk Speed: OFF", function()
	WalkSpeedEnabled = not WalkSpeedEnabled
	ApplyWalkSpeed()
	SpeedButton.Text = WalkSpeedEnabled and "Walk Speed: ON" or "Walk Speed: OFF"
end)

MakeSlider(MovementPage, "Walk Speed", 16, 500, WalkSpeed, function(val)
	WalkSpeed = val
	if WalkSpeedEnabled then
		ApplyWalkSpeed()
	end
end)

MakeSlider(MovementPage, "Flight Speed", 10, 300, FlightSpeed, function(val)
	FlightSpeed = val
end)

MakeLabel(MovementPage, "COMPASS AUTO FINDER", 24)

local CompassStatus = MakeLabel(MovementPage, "Status: Disabled", 20)
local CompassCoordinates = MakeLabel(MovementPage, "Destination: Unknown", 20)
local CompassDistance = MakeLabel(MovementPage, "Distance: Unknown", 20)

local function StartAutoCompass()
	if CompassConnection then
		CompassConnection:Disconnect()
		CompassConnection = nil
	end
	AutoCompassEnabled = true
	CompassStatus.Text = "Status: Searching..."

	CompassConnection = RunService.Heartbeat:Connect(function()
		if not AutoCompassEnabled then return end

		local target, message = GetCompassTarget()
		if not target then
			CompassStatus.Text = "Status: " .. message
			CompassCoordinates.Text = "Destination: Unknown"
			CompassDistance.Text = "Distance: Unknown"
			return
		end

		local _, root = GetCharacter()
		if not root then return end

		local distance = (root.Position - target).Magnitude
		CompassStatus.Text = AutoCompleteCompass and "Status: Auto-Completing..." or "Status: Target Found"
		CompassCoordinates.Text = string.format(
			"Destination: X %.1f | Y %.1f | Z %.1f",
			target.X, target.Y, target.Z
		)
		CompassDistance.Text = string.format(
			"Distance: %.0f studs",
			distance
		)

		if AutoCompleteCompass and os.clock() - LastCompassTP > 0.75 then
			LastCompassTP = os.clock()
			if distance > 6 then
				TeleportToCompass(target)
			end
			TriggerNearbyPrompts(target, 25)
		end
	end)
end

MakeButton(MovementPage, "TP to Compass Target Now", function()
	local target, message = GetCompassTarget()
	if not target then
		CompassStatus.Text = "Status: " .. message
		return
	end
	TeleportToCompass(target)
	task.wait(0.15)
	TriggerNearbyPrompts(target, 25)
	CompassStatus.Text = "Status: Teleported to Target"
end)

local AutoCompleteBtn = MakeButton(MovementPage, "Auto-Complete Compass: OFF", function()
	AutoCompleteCompass = not AutoCompleteCompass
	if AutoCompleteCompass and not AutoCompassEnabled then
		StartAutoCompass()
	end
	AutoCompleteBtn.Text = AutoCompleteCompass and
