-- ONE PIECE LEGENDARY HUB
-- Standalone LocalScript
-- No external UI libraries required

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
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

-- GUI
local Gui = Instance.new("ScreenGui")
Gui.Name = "OnePieceLegendaryHub"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = Player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(540, 390)
Main.Position = UDim2.new(0.5, -270, 0.5, -195)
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
        Size = UDim2.new(1, -12, 0, height or 28),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(225, 225, 235),
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, parent)
end

local function MakePage()
    local page = Create("ScrollingFrame", {
        Size = UDim2.new(1, -145, 1, -58),
        Position = UDim2.fromOffset(140, 50),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y
    }, Main)

    Create("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    Create("UIPadding", {
        PaddingLeft = UDim.new(0, 5),
        PaddingRight = UDim.new(0, 5),
        PaddingTop = UDim.new(0, 5)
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

-- PLAYER PAGE
MakeLabel(Pages.Player, "PLAYER MANAGEMENT", 26)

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

local PlayerLayout = Create("UIListLayout", {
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
                MakeLabel(Pages.Player, "Selected: " .. target.Name, 25)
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

-- ==========================================
-- MOVEMENT SYSTEM
-- ==========================================

local MovementPage = Pages.Player

local TreasureConfig = nil
do
    local ok, result = pcall(function()
        return require(ReplicatedStorage.Shared.Configs.TreasureConfig)
    end)
    if ok then
        TreasureConfig = result
    end
end

local FlightEnabled = false
local WalkSpeedEnabled = false
local WalkSpeed = 100
local FlightSpeed = 80

local FlightConnection
local FlightObjects = {}

-- COMPASS VARIABLES

local AutoCompassEnabled = false
local CompassConnection = nil

-- CHARACTER

local function GetCharacter()
    local character = Player.Character
    if not character then return end

    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if not root or not humanoid then return end

    return character, root, humanoid
end

-- FLIGHT CLEANUP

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
        root.AssemblyLinearVelocity
