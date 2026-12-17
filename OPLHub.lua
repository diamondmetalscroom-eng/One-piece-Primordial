-- ONE PIECE LEGENDARY HUB
-- Standalone LocalScript
-- No external UI libraries required

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Mouse = Player:GetMouse()

-- CONFIGURATION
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

-- GUI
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

-- TITLE BAR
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

-- PAGES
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

-- ==========================================
-- UPGRADED MOVEMENT & COMPASS SYSTEM
-- ==========================================

local MovementPage = Pages.Player

local TreasureConfig = nil
local okConfig, resultConfig = pcall(function()
    local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
    local configsFolder = sharedFolder and sharedFolder:FindFirstChild("Configs")
    local treasureModule = configsFolder and configsFolder:FindFirstChild("TreasureConfig")
    if treasureModule and treasureModule:IsA("ModuleScript") then
        return require(treasureModule)
    end
    return nil
end)
if okConfig then
    TreasureConfig = resultConfig
end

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

-- COMPASS AUTO FINDER + AUTO-COMPLETE
local function FindCompass()
    if not TreasureConfig or not TreasureConfig.Compasses then
        return nil
    end

    local containers = {
        Player.Character,
        Player:FindFirstChildOfClass("Backpack")
    }

    for _, container in ipairs(containers) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and TreasureConfig.Compasses[item.Name] then
                    return item
                end
            end
        end
    end
end

local function GetCompassTarget()
    if not TreasureConfig then
        return nil, "TreasureConfig not found"
    end

    local compass = FindCompass()
    if not compass then
        return nil, "No compass found"
    end

    local target = compass:GetAttribute(TreasureConfig.TargetAttribute)
    if typeof(target) ~= "Vector3" then
        return nil, "Waiting for compass target"
    end

    return target, nil, compass
end

local function TriggerNearbyPrompts(position, radius)
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled then
            local parent = obj.Parent
            local part = parent and (parent:IsA("BasePart") and parent or parent:FindFirstChildWhichIsA("BasePart"))
            if part and (part.Position - position).Magnitude <= radius then
                if type(fireproximityprompt) == "function" then
                    pcall(fireproximityprompt, obj)
                end
            end
        elseif obj:IsA("ClickDetector") then
            local part = obj.Parent
            if part and part:IsA("BasePart") and (part.Position - position).Magnitude <= radius then
                if type(fireclickdetector) == "function" then
                    pcall(fireclickdetector, obj)
                end
            end
        end
    end
end

local function TeleportToCompass(target)
    local _, root = GetCharacter()
    if not root then return end
    root.CFrame = CFrame.new(target + Vector3.new(0, 4, 0))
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
            if distance > 8 then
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
    AutoCompleteBtn.Text = AutoCompleteCompass and "Auto-Complete Compass: ON" or "Auto-Complete Compass: OFF"
end)

MakeButton(MovementPage, "Toggle Compass Tracker Only", function()
    if AutoCompassEnabled and not AutoCompleteCompass then
        StopAutoCompass()
        CompassStatus.Text = "Status: Disabled"
        CompassCoordinates.Text = "Destination: Unknown"
        CompassDistance.Text = "Distance: Unknown"
    else
        AutoCompleteCompass = false
        AutoCompleteBtn.Text = "Auto-Complete Compass: OFF"
        StartAutoCompass()
    end
end)

-- PLAYER MANAGEMENT
MakeLabel(Pages.Player, "PLAYER MANAGEMENT", 24)

local SelectedLabel = MakeLabel(Pages.Player, "Selected: None", 22)

local PlayerList = Create("ScrollingFrame", {
    Size = UDim2.new(1, -12, 0, 115),
    BackgroundColor3 = Color3.fromRGB(29, 29, 39),
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Pages.Player)

Create("UICorner", {
    CornerRadius = UDim.new(0, 7)
}, PlayerList)

Create("UIListLayout", {
    Padding = UDim.new(0, 3)
}, PlayerList)

local function RefreshPlayers()
    for _, child in ipairs(PlayerList:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= Player then
            local button = Create("TextButton", {
                Size = UDim2.new(1, -5, 0, 27),
                BackgroundColor3 = Color3.fromRGB(47, 42, 60),
                TextColor3 = Color3.new(1, 1, 1),
                Text = target.DisplayName .. " (@" .. target.Name .. ")",
                TextSize = 12,
                Font = Enum.Font.Gotham,
                BorderSizePixel = 0
            }, PlayerList)

            button.MouseButton1Click:Connect(function()
                SelectedPlayer = target
                SelectedLabel.Text = "Selected: " .. target.Name
            end)
        end
    end
end

MakeButton(Pages.Player, "Refresh Players", RefreshPlayers)

MakeButton(Pages.Player, "Spectate Selected", function()
    if not SelectedPlayer or not SelectedPlayer.Parent then return end

    local humanoid = SelectedPlayer.Character
        and SelectedPlayer.Character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        workspace.CurrentCamera.CameraSubject = humanoid
        Enabled.Spectate = true
    end
end)

MakeButton(Pages.Player, "Stop Spectating", function()
    Enabled.Spectate = false

    local humanoid = Player.Character
        and Player.Character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        workspace.CurrentCamera.CameraSubject = humanoid
    end
end)

MakeButton(Pages.Player, "Previous Player", function()
    local list = Players:GetPlayers()
    if #list <= 1 then return end

    SpectateIndex = math.max(1, SpectateIndex - 1)

    local target = list[SpectateIndex]
    if target and target ~= Player and target.Character then
        local hum = target.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            workspace.CurrentCamera.CameraSubject = hum
            Enabled.Spectate = true
        end
    end
end)

MakeButton(Pages.Player, "Next Player", function()
    local list = Players:GetPlayers()
    if #list <= 1 then return end

    SpectateIndex = SpectateIndex + 1
    if SpectateIndex > #list then SpectateIndex = 1 end

    local target = list[SpectateIndex]
    if target and target ~= Player and target.Character then
        local hum = target.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            workspace.CurrentCamera.CameraSubject = hum
            Enabled.Spectate = true
        end
    end
end)

-- ESP
local function ClearESP()
    for _, highlight in pairs(Highlights) do
        highlight:Destroy()
    end
    table.clear(Highlights)
end

local function ApplyESP()
    ClearESP()

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= Player and target.Character then
            local highlight = Instance.new("Highlight")
            highlight.Name = "HubESP"
            highlight.FillColor = Config.Theme
            highlight.OutlineColor = Color3.new(1, 1, 1)
            highlight.FillTransparency = 0.65
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Adornee = target.Character
            highlight.Parent = Gui

            table.insert(Highlights, highlight)
        end
    end
end

-- FINDER
local function ClearFinder()
    for _, highlight in pairs(FinderHighlights) do
        highlight:Destroy()
    end
    table.clear(FinderHighlights)
end

local function ScanObjects(kind)
    ClearFinder()

    local count = 0

    for _, obj in ipairs(workspace:GetDescendants()) do
        local name = obj.Name:lower()
        local matches = false

        if kind == "Fruit" then
            matches = name:find("fruit") ~= nil
                or name:find("devil") ~= nil
        elseif kind == "Boss" then
            matches = name:find("boss") ~= nil
        end

        if matches and (obj:IsA("Model") or obj:IsA("BasePart")) then
            local highlight = Instance.new("Highlight")
            highlight.Adornee = obj
            highlight.FillColor = Config.Theme
            highlight.OutlineColor = Color3.new(1, 1, 1)
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Parent = Gui

            table.insert(FinderHighlights, highlight)
            count = count + 1
        end
    end

    return count
end

-- FINDER PAGE
MakeLabel(Pages.Finder, "OBJECT FINDER", 28)

local FruitStatus = MakeLabel(Pages.Finder, "Fruits found: 0", 28)

MakeButton(Pages.Finder, "Find Fruits", function()
    local count = ScanObjects("Fruit")
    FruitStatus.Text = "Fruits found: " .. count
    Enabled.FruitFinder = true
end)

local BossStatus = MakeLabel(Pages.Finder, "Bosses found: 0", 28)

MakeButton(Pages.Finder, "Find Bosses", function()
    local count = ScanObjects("Boss")
    BossStatus.Text = "Bosses found: " .. count
    Enabled.BossFinder = true
end)

MakeButton(Pages.Finder, "Clear Finder Highlights", function()
    ClearFinder()
    FruitStatus.Text = "Fruits found: 0"
    BossStatus.Text = "Bosses found: 0"
end)

-- SETTINGS PAGE
MakeLabel(Pages.Settings, "KEYBIND SETTINGS", 28)

local KeyButtons = {}

local function RefreshKeyButtons()
    for action, button in pairs(KeyButtons) do
        button.Text = action .. ": " .. Config.Keybinds[action]
    end
end

local function AddKeybind(action)
    local button = MakeButton(Pages.Settings,
        action .. ": " .. Config.Keybinds[action],
        function()
            Recording = action
            button.Text = "Press any key..."
        end
    )

    KeyButtons[action] = button
end

AddKeybind("Hub")
AddKeybind("ClickTP")
AddKeybind("ESP")
AddKeybind("Spectate")
AddKeybind("FruitFinder")
AddKeybind("BossFinder")
AddKeybind("Flight")
AddKeybind("Speed")

MakeLabel(Pages.Settings, "THEME COLORS", 28)

local function SetTheme(color)
    Config.Theme = color
    Title.TextColor3 = color
    Stroke.Color = color

    for _, fill in ipairs(SliderFills) do
        fill.BackgroundColor3 = color
    end

    for _, highlight in ipairs(Highlights) do
        highlight.FillColor = color
    end

    for _, highlight in ipairs(FinderHighlights) do
        highlight.FillColor = color
    end
end

for _, theme in ipairs({
    {"Purple", Color3.fromRGB(168, 85, 247)},
    {"Red", Color3.fromRGB(239, 68, 68)},
    {"Blue", Color3.fromRGB(59, 130, 246)},
    {"Green", Color3.fromRGB(34, 197, 94)},
    {"Pink", Color3.fromRGB(236, 72, 153)},
    {"Orange", Color3.fromRGB(249, 115, 22)}
}) do
    MakeButton(Pages.Settings, theme[1], function()
        SetTheme(theme[2])
    end)
end

MakeLabel(Pages.Settings, "CUSTOM HEX COLOR", 25)

local HexBox = Create("TextBox", {
    Size = UDim2.new(1, -12, 0, 32),
    BackgroundColor3 = Color3.fromRGB(40, 40, 50),
    TextColor3 = Color3.new(1, 1, 1),
    PlaceholderText = "#A855F7",
    Text = "",
    Font = Enum.Font.Gotham,
    TextSize = 13,
    ClearTextOnFocus = false
}, Pages.Settings)

HexBox.FocusLost:Connect(function()
    local hex = HexBox.Text:gsub("#", "")

    if #hex == 6 and hex:match("^%x+$") then
        local r = tonumber(hex:sub(1, 2), 16)
        local g = tonumber(hex:sub(3, 4), 16)
        local b = tonumber(hex:sub(5, 6), 16)

        SetTheme(Color3.fromRGB(r, g, b))
    end
end)

MakeLabel(Pages.Settings, "TRANSPARENCY (0-80)", 25)

local TransparencyBox = Create("TextBox", {
    Size = UDim2.new(1, -12, 0, 32),
    BackgroundColor3 = Color3.fromRGB(40, 40, 50),
    TextColor3 = Color3.new(1, 1, 1),
    Text = "5",
    Font = Enum.Font.Gotham,
    TextSize = 13,
    ClearTextOnFocus = false
}, Pages.Settings)

TransparencyBox.FocusLost:Connect(function()
    local value = tonumber(TransparencyBox.Text)

    if value then
        value = math.clamp(value, 0, 80)
        Config.Transparency = value / 100
        Main.BackgroundTransparency = Config.Transparency
        TransparencyBox.Text = tostring(value)
    end
end)

MakeButton(Pages.Settings, "Reset Theme", function()
    SetTheme(Color3.fromRGB(168, 85, 247))
    Config.Transparency = 0.05
    Main.BackgroundTransparency = 0.05
    TransparencyBox.Text = "5"
end)

-- CLICK TELEPORT (with raycast fallback)
local function IsHubClick()
    local position = UIS:GetMouseLocation()
    local objects = GuiService:GetGuiObjectsAtPosition(
        position.X, position.Y
    )

    for _, object in ipairs(objects) do
        if object:IsDescendantOf(Gui) then
            return true
        end
    end

    return false
end

local function ClickTeleport()
    if not Enabled.ClickTP then return end
    if IsHubClick() then return end
    if UIS:GetFocusedTextBox() then return end

    local character = Player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local targetPos = nil
    if Mouse.Hit then
        targetPos = Mouse.Hit.Position
    else
        local ray = Mouse.UnitRay
        local result = workspace:Raycast(ray.Origin, ray.Direction * 1000)
        if result then
            targetPos = result.Position
        end
    end

    if targetPos then
        root.CFrame = CFrame.new(targetPos + Vector3.new(0, 4, 0))
    end
end

Mouse.Button1Down:Connect(ClickTeleport)

-- KEYBIND HANDLER
local function Toggle(action)
    if action == "ClickTP" then
        Enabled.ClickTP = not Enabled.ClickTP
        ClickTPButton.Text = Enabled.ClickTP and "Click TP: ON" or "Click TP: OFF"

    elseif action == "ESP" then
        Enabled.ESP = not Enabled.ESP
        if Enabled.ESP then
            ApplyESP()
        else
            ClearESP()
        end

    elseif action == "Spectate" then
        if Enabled.Spectate then
            Enabled.Spectate = false
            local humanoid = Player.Character
                and Player.Character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                workspace.CurrentCamera.CameraSubject = humanoid
            end
        elseif SelectedPlayer and SelectedPlayer.Character then
            local humanoid = SelectedPlayer.Character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                Enabled.Spectate = true
                workspace.CurrentCamera.CameraSubject = humanoid
            end
        end

    elseif action == "FruitFinder" then
        Enabled.FruitFinder = not Enabled.FruitFinder
        if Enabled.FruitFinder then
            ScanObjects("Fruit")
        else
            ClearFinder()
        end

    elseif action == "BossFinder" then
        Enabled.BossFinder = not Enabled.BossFinder
        if Enabled.BossFinder then
            ScanObjects("Boss")
        else
            ClearFinder()
        end

    elseif action == "Flight" then
        ToggleFlight()
        FlightButton.Text = FlightEnabled and "Flight: ON" or "Flight: OFF"

    elseif action == "Speed" then
        WalkSpeedEnabled = not WalkSpeedEnabled
        ApplyWalkSpeed()
        SpeedButton.Text = WalkSpeedEnabled and "Walk Speed: ON" or "Walk Speed: OFF"
    end
end

UIS.InputBegan:Connect(function(input, processed)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then
        return
    end

    if Recording then
        if input.KeyCode == Enum.KeyCode.Escape then
            Recording = nil
            RefreshKeyButtons()
            return
        end

        local key = input.KeyCode.Name

        if key ~= "Unknown" then
            for action, existingKey in pairs(Config.Keybinds) do
                if action ~= Recording and existingKey == key then
                    Config.Keybinds[action] = "None"
                end
            end

            Config.Keybinds[Recording] = key
            Recording = nil
            RefreshKeyButtons()
        end

        return
    end

    if UIS:GetFocusedTextBox() then return end

    for action, key in pairs(Config.Keybinds) do
        if input.KeyCode.Name == key then
            if action == "Hub" then
                Main.Visible = not Main.Visible
            else
                Toggle(action)
            end
            return
        end
    end
end)

-- KEEP ESP UPDATED
Players.PlayerAdded:Connect(function()
    if Enabled.ESP then
        task.wait(1)
        ApplyESP()
    end
end)

Players.PlayerRemoving:Connect(function()
    if Enabled.ESP then
        ApplyESP()
    end
end)

-- RESPAWN SUPPORT
Player.CharacterAdded:Connect(function()
    task.wait(1)

    StopFlight()
    StopAutoCompass()
    WalkSpeedEnabled = false
    FlightButton.Text = "Flight: OFF"
    SpeedButton.Text = "Walk Speed: OFF"
    AutoCompleteBtn.Text = "Auto-Complete Compass: OFF"

    if Enabled.Spectate then
        Enabled.Spectate = false
    end

    if Enabled.ESP then
        ApplyESP()
    end
end)

RefreshPlayers()

print("[One Piece Legendary Hub] Loaded successfully.")
print("[One Piece Legendary Hub] Press RightShift to toggle.")
