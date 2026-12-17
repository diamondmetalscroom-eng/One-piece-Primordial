-- ONE PIECE LEGENDARY HUB
-- Standalone LocalScript (Complete Fixed Version)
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
    if not character
