
--========================================================
-- PRIMORDIAL HUB | ONE PIECE PRIMORDIAL
-- Single-file Luau UI + Automation Foundation
-- Version 2.0
--
-- WORKING:
-- GUI, tabs, dragging, controls, notifications,
-- settings, local configuration, automation state.
--
-- PLACEHOLDERS:
-- Barrel clicking, bowl interaction, game remotes,
-- combat and other game-specific automation.
--========================================================

-- SERVICES
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
if not Player then return end

local PlayerGui = Player:WaitForChild("PlayerGui", 10)
if not PlayerGui then return end

-- CLEANUP
pcall(function()
    local old = PlayerGui:FindFirstChild("PrimordialHub")
    if old then old:Destroy() end
end)

-- CONFIG
local C = {
    BG = Color3.fromRGB(11,11,14),
    PANEL = Color3.fromRGB(19,19,24),
    SECONDARY = Color3.fromRGB(29,29,36),
    RED = Color3.fromRGB(150,18,40),
    BRIGHT = Color3.fromRGB(225,35,60),
    TEXT = Color3.fromRGB(240,240,245),
    MUTED = Color3.fromRGB(135,135,150),
    KEY = Enum.KeyCode.RightControl
}

local State = {
    Master = false,
    BarrelFarm = false,
    BowlFarm = false,
    AutoTool = false,
    Noclip = false,
    Override = false,
    Notifications = true,
    CurrentTab = "Combat"
}

local Settings = {
    Cooldown = 15,
    HorizontalStep = 50,
    VerticalStep = 2,
    HighAltitude = 500,
    BowlMin = 45,
    BowlMax = 55,
    ClickRetries = 3,
    TargetTimeout = 5,
    ClickOffset = 2,
    HorizontalDelay = 0.02,
    VerticalDelay = 0.01
}

local OriginalCollision = {}
local Cooldowns = {}
local Connections = {}
local AutomationRunning = false
local BowlRunning = false
local Destroyed = false

-- UTILITIES
local function Create(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function Corner(obj, radius)
    Create("UICorner", {
        CornerRadius = UDim.new(0,radius or 7)
    },obj)
end

local function Stroke(obj)
    Create("UIStroke", {
        Color = C.RED,
        Thickness = 1,
        Transparency = 0.35
    },obj)
end

local function Tween(obj, props, duration)
    local t = TweenService:Create(
        obj,
        TweenInfo.new(duration or 0.2,Enum.EasingStyle.Quart),
        props
    )
    t:Play()
    return t
end

-- GUI
local GUI = Create("ScreenGui", {
    Name = "PrimordialHub",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
},PlayerGui)

local Main = Create("Frame", {
    Size = UDim2.fromOffset(720,460),
    Position = UDim2.new(0.5,-360,0.5,-230),
    BackgroundColor3 = C.BG,
    BorderSizePixel = 0,
    ClipsDescendants = true
},GUI)

Corner(Main,12)
Stroke(Main)

-- NOTIFICATIONS
local function Notify(title,message)
    if not State.Notifications then return end

    local frame = Create("Frame",{
        Size = UDim2.fromOffset(270,72),
        Position = UDim2.new(1,300,1,-95),
        BackgroundColor3 = C.PANEL,
        BorderSizePixel = 0
    },GUI)

    Corner(frame,8)
    Stroke(frame)

    Create("TextLabel",{
        Position = UDim2.fromOffset(13,7),
        Size = UDim2.new(1,-20,0,22),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = C.BRIGHT,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left
    },frame)

    Create("TextLabel",{
        Position = UDim2.fromOffset(13,30),
        Size = UDim2.new(1,-20,0,30),
        BackgroundTransparency = 1,
        Text = message,
        TextColor3 = C.TEXT,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left
    },frame)

    Tween(frame,{
        Position = UDim2.new(1,-285,1,-95)
    },0.3)

    task.delay(3,function()
        if frame.Parent then
            Tween(frame,{
                Position = UDim2.new(1,300,1,-95)
            },0.25)
            task.wait(0.3)
            frame:Destroy()
        end
    end)
end

-- HEADER
local Header = Create("Frame",{
    Size = UDim2.new(1,0,0,55),
    BackgroundColor3 = C.PANEL,
    BorderSizePixel = 0
},Main)

Create("Frame",{
    Size = UDim2.new(1,0,0,2),
    BackgroundColor3 = C.RED,
    BorderSizePixel = 0
},Header)

Create("TextLabel",{
    Position = UDim2.fromOffset(18,5),
    Size = UDim2.fromOffset(280,26),
    BackgroundTransparency = 1,
    Text = "PRIMORDIAL HUB",
    TextColor3 = C.TEXT,
    TextSize = 19,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left
},Header)

Create("TextLabel",{
    Position = UDim2.fromOffset(19,31),
    Size = UDim2.fromOffset(260,15),
    BackgroundTransparency = 1,
    Text = "ONE PIECE PRIMORDIAL  |  V2.0",
    TextColor3 = C.MUTED,
    TextSize = 9,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
},Header)

local Minimize = Create("TextButton",{
    Position = UDim2.new(1,-75,0,10),
    Size = UDim2.fromOffset(28,28),
    BackgroundColor3 = C.SECONDARY,
    Text = "-",
    TextColor3 = C.TEXT,
    TextSize = 19,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
},Header)
Corner(Minimize,5)

local Close = Create("TextButton",{
    Position = UDim2.new(1,-39,0,10),
    Size = UDim2.fromOffset(28,28),
    BackgroundColor3 = C.RED,
    Text = "X",
    TextColor3 = C.TEXT,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
},Header)
Corner(Close,5)

-- DRAGGING
local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position-dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset+delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset+delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- SIDEBAR
local Sidebar = Create("Frame",{
    Position = UDim2.fromOffset(0,55),
    Size = UDim2.new(0,160,1,-55),
    BackgroundColor3 = C.PANEL,
    BorderSizePixel = 0
},Main)

Create("UIPadding",{
    PaddingTop = UDim.new(0,12),
    PaddingLeft = UDim.new(0,9),
    PaddingRight = UDim.new(0,9)
},Sidebar)

Create("UIListLayout",{
    Padding = UDim.new(0,5),
    SortOrder = Enum.SortOrder.LayoutOrder
},Sidebar)

-- CONTENT
local Content = Create("Frame",{
    Position = UDim2.fromOffset(160,55),
    Size = UDim2.new(1,-160,1,-55),
    BackgroundColor3 = C.BG,
    BorderSizePixel = 0
},Main)

local TabTitle = Create("TextLabel",{
    Position = UDim2.fromOffset(20,12),
    Size = UDim2.new(1,-40,0,28),
    BackgroundTransparency = 1,
    Text = "COMBAT",
    TextColor3 = C.TEXT,
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left
},Content)

local Description = Create("TextLabel",{
    Position = UDim2.fromOffset(20,40),
    Size = UDim2.new(1,-40,0,20),
    BackgroundTransparency = 1,
    Text = "Combat configuration",
    TextColor3 = C.MUTED,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left
},Content)

local Page = Create("ScrollingFrame",{
    Position = UDim2.fromOffset(15,70),
    Size = UDim2.new(1,-30,1,-82),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.RED,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new()
},Content)

Create("UIPadding",{
    PaddingTop = UDim.new(0,5),
    PaddingBottom = UDim.new(0,10),
    PaddingLeft = UDim.new(0,3),
    PaddingRight = UDim.new(0,8)
},Page)

Create("UIListLayout",{
    Padding = UDim.new(0,8),
    SortOrder = Enum.SortOrder.LayoutOrder
},Page)

-- CONTROL HELPERS
local function ClearPage()
    for _,obj in ipairs(Page:GetChildren()) do
        if not obj:IsA("UIListLayout")
            and not obj:IsA("UIPadding") then
            obj:Destroy()
        end
    end
end

local function Section(name)
    Create("TextLabel",{
        Size = UDim2.new(1,0,0,25),
        BackgroundTransparency = 1,
        Text = "  "..string.upper(name),
        TextColor3 = C.BRIGHT,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left
    },Page)
end

local function Label(name,desc)
    local f = Create("Frame",{
        Size = UDim2.new(1,0,0,45),
        BackgroundColor3 = C.PANEL,
        BorderSizePixel = 0
    },Page)
    Corner(f,7)

    Create("TextLabel",{
        Position = UDim2.fromOffset(12,4),
        Size = UDim2.new(1,-20,0,18),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = C.TEXT,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    },f)

    Create("TextLabel",{
        Position = UDim2.fromOffset(12,23),
        Size = UDim2.new(1,-20,0,17),
        BackgroundTransparency = 1,
        Text = desc,
        TextColor3 = C.MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left
    },f)
end

local function Toggle(name,desc,default,callback)
    local value = default or false

    local f = Create("Frame",{
        Size = UDim2.new(1,0,0,52),
        BackgroundColor3 = C.PANEL,
        BorderSizePixel = 0
    },Page)
    Corner(f,7)

    Create("TextLabel",{
        Position = UDim2.fromOffset(12,5),
        Size = UDim2.new(1,-95,0,20),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = C.TEXT,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    },f)

    Create("TextLabel",{
        Position = UDim2.fromOffset(12,26),
        Size = UDim2.new(1,-95,0,16),
        BackgroundTransparency = 1,
        Text = desc,
        TextColor3 = C.MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left
    },f)

    local b = Create("TextButton",{
        Position = UDim2.new(1,-65,0.5,-12),
        Size = UDim2.fromOffset(51,24),
        BackgroundColor3 = value and C.RED or C.SECONDARY,
        Text = value and "ON" or "OFF",
        TextColor3 = C.TEXT,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        BorderSizePixel = 0
    },f)
    Corner(b,12)

    b.MouseButton1Click:Connect(function()
        value = not value
        b.Text = value and "ON" or "OFF"

        Tween(b,{
            BackgroundColor3 = value and C.RED or C.SECONDARY
        },0.15)

        if callback then
            local success,err = pcall(callback,value)
            if not success then
                warn("[PRIMORDIAL]",err)
                Notify("Error",tostring(err))
            end
        end
    end)
end

local function Slider(name,min,max,default,callback)
    local value = default

    local f = Create("Frame",{
        Size = UDim2.new(1,0,0,65),
        BackgroundColor3 = C.PANEL,
        BorderSizePixel = 0
    },Page)
    Corner(f,7)

    Create("TextLabel",{
        Position = UDim2.fromOffset(12,5),
        Size = UDim2.new(1,-80,0,20),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = C.TEXT,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left
    },f)

    local display = Create("TextLabel",{
        Position = UDim2.new(1,-60,0,5),
        Size = UDim2.fromOffset(48,20),
        BackgroundTransparency = 1,
        Text = tostring(value),
        TextColor3 = C.BRIGHT,
        Font = Enum.Font.GothamBold,
        TextSize = 11
    },f)

    local bar = Create("Frame",{
        Position = UDim2.fromOffset(12,38),
        Size = UDim2.new(1,-24,0,7),
        BackgroundColor3 = C.SECONDARY,
        BorderSizePixel = 0
    },f)
    Corner(bar,5)

    local fill = Create("Frame",{
        Size = UDim2.new((value-min)/(max-min),0,1,0),
        BackgroundColor3 = C.RED,
        BorderSizePixel = 0
    },bar)
    Corner(fill,5)

    local button = Create("TextButton",{
        Size = UDim2.new(1,0,1,10),
        Position = UDim2.fromOffset(0,-5),
        BackgroundTransparency = 1,
        Text = ""
    },bar)

    local sliding = false

    local function SetValue(x)
        local p = math.clamp(
            (x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,
            0,1
        )
        value = math.floor(min+p*(max-min))
        fill.Size = UDim2.new(p,0,1,0)
        display.Text = tostring(value)

        if callback then callback(value) end
    end

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            sliding = true
            SetValue(input.Position.X)
        end
    end)

    button.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            sliding = false
        end
    end)

    local connection = UserInputService.InputChanged:Connect(function(input)
        if sliding and input.UserInputType == Enum.UserInputType.MouseMovement then
            SetValue(input.Position.X)
        end
    end)

    table.insert(Connections,connection)
end

local function Dropdown(name,options,default,callback)
    local index = table.find(options,default) or 1

    local f = Create("Frame",{
        Size = UDim2.new(1,0,0,53),
        BackgroundColor3 = C.PANEL,
        BorderSizePixel = 0
    },Page)
    Corner(f,7)

    Create("TextLabel",{
        Position = UDim2.fromOffset(12,5),
        Size = UDim2.new(0.5,0,0,40),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = C.TEXT,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left
    },f)

    local b = Create("TextButton",{
        Position = UDim2.new(1,-145,0.5,-14),
        Size = UDim2.fromOffset(130,28),
        BackgroundColor3 = C.SECONDARY,
        Text = options[index],
        TextColor3 = C.BRIGHT,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        BorderSizePixel = 0
    },f)
    Corner(b,5)

    b.MouseButton1Click:Connect(function()
        index = index % #options + 1
        b.Text = options[index]
        if callback then callback(options[index]) end
    end)
end

local function Action(name,desc)
    local f = Create("Frame",{
        Size = UDim2.new(1,0,0,53),
        BackgroundColor3 = C.PANEL,
        BorderSizePixel = 0
    },Page)
    Corner(f,7)

    Create("TextLabel",{
        Position = UDim2.fromOffset(12,5),
        Size = UDim2.new(1,-110,0,42),
        BackgroundTransparency = 1,
        Text = name.."\n"..desc,
        TextColor3 = C.TEXT,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left
    },f)

    local b = Create("TextButton",{
        Position = UDim2.new(1,-95,0.5,-13),
        Size = UDim2.fromOffset(80,26),
        BackgroundColor3 = C.RED,
        Text = "OPEN",
        TextColor3 = C.TEXT,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        BorderSizePixel = 0
    },f)
    Corner(b,5)

    b.MouseButton1Click:Connect(function()
        Notify(name,desc)
    end)
end

-- AUTOMATION FOUNDATION
local Automation = {}

function Automation.GetCharacter()
    local char = Player.Character
    if not char then return nil end

    local root = char:FindFirstChild("HumanoidRootPart")
    local humanoid = char:FindFirstChildOfClass("Humanoid")

    if not root or not humanoid then return nil end
    return char,root,humanoid
end

function Automation.GetBarrels()
    local folder = workspace:FindFirstChild("Barrels")
    if folder and folder:FindFirstChild("Barrels") then
        folder = folder.Barrels
    end

    if not folder then return {} end
    return folder:GetChildren()
end

function Automation.FindBowl()
    for _,obj in ipairs(workspace:GetDescendants()) do
        if obj.Name == "JuicingBowl" then
            local bowl = obj:FindFirstChild("Bowl",true)
            if bowl and bowl:IsA("BasePart") then
                return bowl
            end
        end
    end
    return nil
end

-- Game interactions deliberately fail closed until an
-- authorized Potassium interaction adapter is supplied.
function Automation.Interact(target)
    if not target then return false end

    local detector = target:FindFirstChildOfClass("ClickDetector")
    if not detector then return false end

    Notify(
        "Integration Required",
        "ClickDetector interaction needs a verified Potassium API."
    )

    return false
end

function Automation.SetNoclip(enabled)
    State.Noclip = enabled

    if not enabled then
        for part,original in pairs(OriginalCollision) do
            if part and part.Parent then
                part.CanCollide = original
            end
        end
        table.clear(OriginalCollision)
    end
end

Connections.Noclip = RunService.Stepped:Connect(function()
    if not State.Master or not State.Noclip then return end

    local char = Player.Character
    if not char then return end

    for _,part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            if OriginalCollision[part] == nil then
                OriginalCollision[part] = part.CanCollide
            end
            part.CanCollide = false
        end
    end
end)

function Automation.SetMaster(enabled)
    State.Master = enabled

    if not enabled then
        State.Override = false
        Automation.SetNoclip(false)
    end

    Notify("Automation",enabled and "Master enabled." or "Master disabled.")
end

-- AUTOMATION LOOP
function Automation.Start()
    if AutomationRunning then return end
    AutomationRunning = true

    task.spawn(function()
        while AutomationRunning and not Destroyed do
            if State.Master and State.BarrelFarm and not State.Override then
                for _,barrel in ipairs(Automation.GetBarrels()) do
                    if not AutomationRunning or not State.Master
                        or not State.BarrelFarm or State.Override then
                        break
                    end

                    if barrel:IsA("BasePart") then
                        local last = Cooldowns[barrel] or 0

                        if os.clock()-last >= Settings.Cooldown then
                            Automation.Interact(barrel)
                        end
                    end
                end
            end
            task.wait(0.5)
        end
    end)
end

function Automation.StartBowl()
    if BowlRunning then return end
    BowlRunning = true

    task.spawn(function()
        while BowlRunning and not Destroyed do
            task.wait(math.random(Settings.BowlMin,Settings.BowlMax))

            if State.Master and State.BowlFarm then
                local bowl = Automation.FindBowl()

                if bowl then
                    Automation.Interact(bowl)
                end
            end
        end
    end)
end

Automation.Start()

-- TABS
local Tabs = {
    "Combat",
    "Farming",
    "Devil Fruit",
    "Mastery",
    "Boss Tracker",
    "Visuals",
    "Movement",
    "Inventory",
    "Settings"
}

local Descriptions = {
    Combat = "Combat configuration and controls",
    Farming = "Barrel and bowl automation",
    ["Devil Fruit"] = "Devil Fruit management",
    Mastery = "Mastery configuration",
    ["Boss Tracker"] = "Boss tracking",
    Visuals = "Visual preferences",
    Movement = "Movement configuration",
    Inventory = "Inventory management",
    Settings = "Hub configuration"
}

local TabButtons = {}

local function BuildTab(tab)
    ClearPage()
    State.CurrentTab = tab
    TabTitle.Text = string.upper(tab)
    Description.Text = Descriptions[tab]

    if tab == "Combat" then
        Section("Combat")
        Toggle("Auto Attack","Placeholder.",false)
        Toggle("Skill Automation","Placeholder.",false)
        Toggle("Combat Notifications","Local preference.",true)

    elseif tab == "Farming" then
        Section("Automation")

        Toggle("Master Automation","Main automation controller.",State.Master,
            function(v) Automation.SetMaster(v) end)

        Toggle("Barrel Auto-Farm","Barrel detection foundation.",State.BarrelFarm,
            function(v)
                State.BarrelFarm = v
                Notify("Barrel Farm",v and "Enabled." or "Disabled.")
            end)

        Toggle("Juicing Bowl","Bowl detection foundation.",State.BowlFarm,
            function(v)
                State.BowlFarm = v
                if v then Automation.StartBowl() end
            end)

        Toggle("Auto Tool","Tool activation foundation.",State.AutoTool,
            function(v) State.AutoTool = v end)

        Section("Barrel configuration")

        Slider("Barrel Cooldown",1,60,Settings.Cooldown,
            function(v) Settings.Cooldown = v end)

        Slider("Horizontal Step",10,100,Settings.HorizontalStep,
            function(v) Settings.HorizontalStep = v end)

        Slider("Vertical Step",1,10,Settings.VerticalStep,
            function(v) Settings.VerticalStep = v end)

        Section("Bowl configuration")

        Slider("Bowl Minimum Delay",10,90,Settings.BowlMin,
            function(v)
                Settings.BowlMin = math.min(v,Settings.BowlMax)
            end)

        Slider("Bowl Maximum Delay",10,120,Settings.BowlMax,
            function(v)
                Settings.BowlMax = math.max(v,Settings.BowlMin)
            end)

        Dropdown("Farm Priority",{"Barrels First","Bowl First"},"Barrels First",
            function(v) State.Override = v == "Bowl First" end)

        Action("Automation Status","Interaction API not yet connected.")

    elseif tab == "Devil Fruit" then
        Section("Fruit management")
        Dropdown("Fruit Category",{"All","Common","Rare","Legendary","Mythical"},"All")
        Toggle("Fruit Notifications","Local preference.",true)
        Action("Fruit Tracker","Game integration placeholder.")

    elseif tab == "Mastery" then
        Section("Mastery")
        Dropdown("Mastery Type",{"Melee","Sword","Fruit","Gun"},"Melee")
        Slider("Mastery Goal",1,1000,300)
        Action("Mastery Manager","Game integration placeholder.")

    elseif tab == "Boss Tracker" then
        Section("Boss tracking")
        Dropdown("Boss Category",{"All","World","Raid","Special"},"All")
        Toggle("Boss Notifications","Local preference.",true)
        Action("Refresh Boss List","Game integration placeholder.")

    elseif tab == "Visuals" then
        Section("Visual settings")
        Toggle("UI Effects","Interface preference.",true)
        Toggle("Notifications","Notification preference.",State.Notifications,
            function(v) State.Notifications = v end)
        Dropdown("Theme",{"Crimson","Dark","Blood Red"},"Crimson")
        Slider("UI Scale Preview",75,125,100)

    elseif tab == "Movement" then
        Section("Movement")

        Toggle("Noclip","Local character collision setting.",State.Noclip,
            function(v) Automation.SetNoclip(v) end)

        Slider("Walk Speed Preview",8,100,16)
        Slider("Jump Power Preview",20,150,50)

        Action("Movement Manager","Additional movement integration unavailable.")

    elseif tab == "Inventory" then
        Section("Inventory")
        Dropdown("Category",{"All","Weapons","Fruits","Accessories","Materials"},"All")
        Toggle("Inventory Notifications","Local preference.",true)
        Action("Inventory Viewer","Game integration placeholder.")

    elseif tab == "Settings" then
        Section("General")
        Toggle("Notifications","Show notifications.",State.Notifications,
            function(v) State.Notifications = v end)

        Dropdown("Toggle Key",{"RightControl","LeftControl","Insert"},"RightControl",
            function(v)
                C.KEY = Enum.KeyCode[v]
                Notify("Keybind","Changed to "..v)
            end)

        Action("Hub Information","PRIMORDIAL HUB v2.0")
    end
end

-- TAB BUTTONS
for i,tab in ipairs(Tabs) do
    local b = Create("TextButton",{
        Size = UDim2.new(1,0,0,35),
        BackgroundColor3 = C.PANEL,
        Text = "   "..tab,
        TextColor3 = C.MUTED,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
        LayoutOrder = i
    },Sidebar)

    Corner(b,6)
    TabButtons[tab] = b

    b.MouseButton1Click:Connect(function()
        for other,button in pairs(TabButtons) do
            local selected = other == tab
            Tween(button,{
                BackgroundColor3 = selected and C.RED or C.PANEL,
                TextColor3 = selected and C.TEXT or C.MUTED
            },0.15)
        end

        BuildTab(tab)
    end)
end

-- MINIMIZE
local minimized = false

Minimize.MouseButton1Click:Connect(function()
    minimized = not minimized

    Tween(Main,{
        Size = minimized and UDim2.fromOffset(720,55)
            or UDim2.fromOffset(720,460)
    },0.2)

    Minimize.Text = minimized and "+" or "-"
end)

-- CLOSE
Close.MouseButton1Click:Connect(function()
    Destroyed = true
    AutomationRunning = false
    BowlRunning = false
    State.Master = false
    Automation.SetNoclip(false)

    for _,connection in ipairs(Connections) do
        pcall(function() connection:Disconnect() end)
    end

    for _,connection in pairs(Connections) do
        if typeof(connection) == "RBXScriptConnection" then
            pcall(function() connection:Disconnect() end)
        end
    end

    GUI:Destroy()
end)

-- KEYBIND
table.insert(Connections,UserInputService.InputBegan:Connect(function(input,processed)
    if processed then return end

    if input.KeyCode == C.KEY and not Destroyed then
        Main.Visible = not Main.Visible
    end
end))

-- INITIALIZE
BuildTab("Combat")
TabButtons.Combat.BackgroundColor3 = C.RED
TabButtons.Combat.TextColor3 = C.TEXT

Notify("PRIMORDIAL HUB","Successfully initialized.")
print("[PRIMORDIAL] Version 2.0 loaded.")
print("[PRIMORDIAL] Gameplay interaction adapter requires verification.")
