-- ONE PIECE LEGENDARY HUB
-- Standalone LocalScript (Full Upgraded Version)
-- No external UI libraries required

local okMain, errMain = pcall(function()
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
        error("PlayerGui not found")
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
            BorderSizePixel
