
--[[
    ONE PIECE PRIMORDIAL HUB
    Dark Red / Black UI Prototype
    Roblox Studio LocalScript
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Configuration
local Config = {
    Accent = Color3.fromRGB(190, 25, 45),
    Background = Color3.fromRGB(13, 13, 17),
    Secondary = Color3.fromRGB(23, 23, 29),
    Text = Color3.fromRGB(245, 245, 245),
    Muted = Color3.fromRGB(145, 145, 155)
}

-- Remove previous GUI
local old = PlayerGui:FindFirstChild("PrimordialHub")
if old then old:Destroy() end

-- GUI
local Screen = Instance.new("ScreenGui")
Screen.Name = "PrimordialHub"
Screen.ResetOnSpawn = false
Screen.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(650, 430)
Main.Position = UDim2.new(0.5, -325, 0.5, -215)
Main.BackgroundColor3 = Config.Background
Main.BorderSizePixel = 0
Main.Parent = Screen

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

corner(Main, 12)

local Stroke = Instance.new("UIStroke")
Stroke.Color = Config.Accent
Stroke.Thickness = 1.5
Stroke.Parent = Main

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 55)
Header.BackgroundColor3 = Config.Secondary
Header.BorderSizePixel = 0
Header.Parent = Main
corner(Header, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -110, 1, 0)
Title.Position = UDim2.fromOffset(18, 0)
Title.BackgroundTransparency = 1
Title.Text = "PRIMORDIAL HUB"
Title.TextColor3 = Config.Text
Title.TextSize = 20
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Version = Instance.new("TextLabel")
Version.Size = UDim2.fromOffset(100, 25)
Version.Position = UDim2.new(1, -115, 0, 15)
Version.BackgroundTransparency = 1
Version.Text = "V1.0"
Version.TextColor3 = Config.Accent
Version.Font = Enum.Font.GothamBold
Version.TextSize = 13
Version.Parent = Header

-- Dragging
local dragging = false
local dragStart, startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Position = UDim2.fromOffset(12, 68)
Sidebar.Size = UDim2.fromOffset(145, 350)
Sidebar.BackgroundColor3 = Config.Secondary
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main
corner(Sidebar, 8)

local SideLayout = Instance.new("UIListLayout")
SideLayout.Padding = UDim.new(0, 7)
SideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SideLayout.SortOrder = Enum.SortOrder.LayoutOrder
SideLayout.Parent = Sidebar

local SidePadding = Instance.new("UIPadding")
SidePadding.PaddingTop = UDim.new(0, 12)
SidePadding.Parent = Sidebar

-- Content
local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(170, 68)
Content.Size = UDim2.new(1, -182, 1, -80)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Pages = {}
local CurrentPage

local function createPage(name)
    local Page = Instance.new("ScrollingFrame")
    Page.Name = name
    Page.Size = UDim2.fromScale(1, 1)
    Page.BackgroundTransparency = 1
    Page.BorderSizePixel = 0
    Page.ScrollBarThickness = 3
    Page.ScrollBarImageColor3 = Config.Accent
    Page.CanvasSize = UDim2.new()
    Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Page.Visible = false
    Page.Parent = Content

    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 10)
    Layout.Parent = Page

    Pages[name] = Page
    return Page
end

local function switchPage(name)
    for pageName, page in pairs(Pages) do
        page.Visible = pageName == name
    end
    CurrentPage = name
end

-- UI Elements
local function section(page, title)
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -8, 0, 32)
    Label.BackgroundTransparency = 1
    Label.Text = "  " .. title
    Label.TextColor3 = Config.Accent
    Label.TextSize = 15
    Label.Font = Enum.Font.GothamBold
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = page
end

local function button(page, title, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -8, 0, 38)
    Btn.BackgroundColor3 = Config.Secondary
    Btn.Text = title
    Btn.TextColor3 = Config.Text
    Btn.TextSize = 13
    Btn.Font = Enum.Font.GothamMedium
    Btn.AutoButtonColor = false
    Btn.Parent = page
    corner(Btn, 7)

    Btn.MouseEnter:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), {
            BackgroundColor3 = Config.Accent
        }):Play()
    end)

    Btn.MouseLeave:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), {
            BackgroundColor3 = Config.Secondary
        }):Play()
    end)

    Btn.MouseButton1Click:Connect(function()
        if callback then callback() end
    end)

    return Btn
end

local function toggle(page, title, default, callback)
    local enabled = default or false

    local Btn = button(page, title .. " : OFF")

    local function update()
        enabled = not enabled
        Btn.Text = title .. (enabled and " : ON" or " : OFF")
        Btn.BackgroundColor3 = enabled and Config.Accent
            or Config.Secondary

        if callback then callback(enabled) end
    end

    Btn.MouseButton1Click:Connect(update)

    return {
        Get = function() return enabled end,
        Set = function(value)
            if enabled ~= value then update() end
        end
    }
end

local function slider(page, title, minimum, maximum, default)
    local value = default

    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, -8, 0, 55)
    Container.BackgroundColor3 = Config.Secondary
    Container.Parent = page
    corner(Container, 7)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -15, 0, 25)
    Label.Position = UDim2.fromOffset(10, 2)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Config.Text
    Label.Text = title .. " : " .. value
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Container

    local Bar = Instance.new("TextButton")
    Bar.Size = UDim2.new(1, -20, 0, 8)
    Bar.Position = UDim2.fromOffset(10, 35)
    Bar.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
    Bar.Text = ""
    Bar.Parent = Container
    corner(Bar, 5)

    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.fromScale(
        (value - minimum) / (maximum - minimum), 1
    )
    Fill.BackgroundColor3 = Config.Accent
    Fill.Parent = Bar
    corner(Fill, 5)

    local function setValue(x)
        local percent = math.clamp(
            (x - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X,
            0, 1
        )
        value = math.floor(
            minimum + percent * (maximum - minimum)
        )
        Fill.Size = UDim2.fromScale(
            (value - minimum) / (maximum - minimum), 1
        )
        Label.Text = title .. " : " .. value
    end

    Bar.MouseButton1Down:Connect(function()
        setValue(UserInputService:GetMouseLocation().X)
    end)

    return {
        Get = function() return value end
    }
end

-- Pages
local Combat = createPage("Combat")
local Farming = createPage("Farming")
local Abilities = createPage("Abilities")
local Movement = createPage("Movement")
local Visuals = createPage("Visuals")
local Misc = createPage("Misc")
local Settings = createPage("Settings")

-- Combat
section(Combat, "COMBAT OPTIONS")
toggle(Combat, "Combat Assist", false)
toggle(Combat, "Combo Display", true)
toggle(Combat, "Damage Indicators", true)
toggle(Combat, "Cooldown Display", true)
slider(Combat, "Combo Delay", 1, 10, 3)

-- Farming
section(Farming, "FARMING OPTIONS")
toggle(Farming, "Auto Farm UI", false)
toggle(Farming, "Quest Tracker", true)
toggle(Farming, "Auto Quest UI", false)
toggle(Farming, "Drop Tracker", true)
slider(Farming, "Target Level", 1, 1000, 100)

-- Abilities
section(Abilities, "ABILITY OPTIONS")
toggle(Abilities, "Skill Cooldown Display", true)
toggle(Abilities, "Ability Notifications", true)
toggle(Abilities, "Fruit Skill Tracker", true)
toggle(Abilities, "Mastery Tracker", true)

-- Movement
section(Movement, "MOVEMENT SETTINGS")
slider(Movement, "Walk Speed Display", 1, 100, 16)
slider(Movement, "Jump Power Display", 1, 200, 50)
toggle(Movement, "Movement HUD", true)
toggle(Movement, "Sprint Indicator", true)

-- Visuals
section(Visuals, "VISUAL SETTINGS")
toggle(Visuals, "Player Name Display", false)
toggle(Visuals, "Health Display", false)
toggle(Visuals, "Quest Markers", true)
toggle(Visuals, "Fruit Notifications", true)

-- Misc
section(Misc, "MISCELLANEOUS")
toggle(Misc, "Performance Display", false)
toggle(Misc, "Notification Sounds", true)
toggle(Misc, "Hide Decorative UI", false)

button(Misc, "Show Welcome Message", function()
    print("Welcome to Primordial Hub!")
end)

-- Settings
section(Settings, "HUB SETTINGS")
toggle(Settings, "Show Version", true)
toggle(Settings, "Animations", true)

button(Settings, "Reset GUI Position", function()
    Main.Position = UDim2.new(0.5, -325, 0.5, -215)
end)

button(Settings, "Close Hub", function()
    Screen:Destroy()
end)

-- Sidebar buttons
local tabs = {
    {"Combat", Combat},
    {"Farming", Farming},
    {"Abilities", Abilities},
    {"Movement", Movement},
    {"Visuals", Visuals},
    {"Misc", Misc},
    {"Settings", Settings}
}

for _, tab in ipairs(tabs) do
    local name = tab[1]

    local TabButton = Instance.new("TextButton")
    TabButton.Size = UDim2.new(1, -16, 0, 36)
    TabButton.BackgroundColor3 = Config.Background
    TabButton.Text = name
    TabButton.TextColor3 = Config.Text
    TabButton.TextSize = 13
    TabButton.Font = Enum.Font.GothamMedium
    TabButton.AutoButtonColor = false
    TabButton.Parent = Sidebar
    corner(TabButton, 6)

    TabButton.MouseButton1Click:Connect(function()
        switchPage(name)

        for _, child in ipairs(Sidebar:GetChildren()) do
            if child:IsA("TextButton") then
                child.BackgroundColor3 = Config.Background
            end
        end

        TabButton.BackgroundColor3 = Config.Accent
    end)
end

switchPage("Combat")

print("Primordial Hub loaded successfully!")
