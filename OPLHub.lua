-- One Piece Legendary Script Hub (Clean Layout + Binds + Melee Credit)
-- Auto Void + Mobility (Fixed Fly + Pretty Menu)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

-- ======================
-- SETTINGS
-- ======================
local Settings = {
    AutoVoid = false,
    VoidHeight = -500,
    VoidRange = 120,
    VoidDelay = 0.12,

    Fly = false,
    FlySpeed = 80,

    Speed = false,
    WalkSpeed = 50,

    Noclip = false,
}

-- Keybinds (change these or use the menu)
local Binds = {
    Flight = Enum.KeyCode.F,
    AutoVoid = Enum.KeyCode.V,
}

local Blacklist = {"Dummy", "Training", "NPC"}

-- ======================
-- UTILS
-- ======================
local function isNPC(model)
    if not model:IsA("Model") then return false end
    if not model:FindFirstChild("Humanoid") or not model:FindFirstChild("HumanoidRootPart") then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    for _, name in ipairs(Blacklist) do
        if string.find(string.lower(model.Name), string.lower(name)) then
            return false
        end
    end
    return true
end

-- Try to give melee credit when voiding
local function GiveMeleeCredit(targetRoot)
    -- Attempts to fire your melee so the game registers the kill as yours
    pcall(function()
        local tool = Character:FindFirstChild("melee") or Character:FindFirstChildWhichIsA("Tool")
        if tool then
            tool:Activate()
        end
    end)
    -- Extra fallback: try common remote names
    pcall(function()
        local remote = game:GetService("ReplicatedStorage"):FindFirstChild("melee") 
            or game:GetService("ReplicatedStorage"):FindFirstChild("Melee")
            or game:GetService("ReplicatedStorage"):FindFirstChild("Combat")
        if remote and remote:IsA("RemoteEvent") then
            remote:FireServer(targetRoot)
        end
    end)
end

-- ======================
-- FEATURES
-- ======================

-- Auto Void (with melee credit)
task.spawn(function()
    while true do
        if Settings.AutoVoid and Character and HumanoidRootPart then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if isNPC(obj) then
                    local root = obj:FindFirstChild("HumanoidRootPart")
                    if root then
                        local dist = (root.Position - HumanoidRootPart.Position).Magnitude
                        if dist <= Settings.VoidRange then
                            GiveMeleeCredit(root) -- give you the credit first
                            root.CFrame = CFrame.new(root.Position.X, Settings.VoidHeight, root.Position.Z)
                            task.wait(Settings.VoidDelay)
                        end
                    end
                end
            end
        end
        task.wait(0.25)
    end
end)

-- Fly (FIXED)
local BodyVelocity, BodyGyro
local function ToggleFly(state)
    Settings.Fly = state
    if state then
        BodyVelocity = Instance.new("BodyVelocity")
        BodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        BodyVelocity.Velocity = Vector3.zero
        BodyVelocity.Parent = HumanoidRootPart

        BodyGyro = Instance.new("BodyGyro")
        BodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        BodyGyro.P = 9e4
        BodyGyro.Parent = HumanoidRootPart

        Humanoid.PlatformStand = true
    else
        if BodyVelocity then BodyVelocity:Destroy() BodyVelocity = nil end
        if BodyGyro then BodyGyro:Destroy() BodyGyro = nil end
        Humanoid.PlatformStand = false
    end
end

RunService.RenderStepped:Connect(function()
    if Settings.Fly and BodyVelocity and BodyGyro and HumanoidRootPart then
        local cam = workspace.CurrentCamera
        local move = Vector3.zero

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end

        if move.Magnitude > 0 then
            BodyVelocity.Velocity = move.Unit * Settings.FlySpeed
        else
            BodyVelocity.Velocity = Vector3.zero
        end
        BodyGyro.CFrame = cam.CFrame
    end
end)

-- Speed
local function ToggleSpeed(state)
    Settings.Speed = state
    if Humanoid then
        Humanoid.WalkSpeed = state and Settings.WalkSpeed or 16
    end
end

-- Noclip
RunService.Stepped:Connect(function()
    if Settings.Noclip and Character then
        for _, part in ipairs(Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

-- ======================
-- KEYBINDS
-- ======================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Binds.Flight then
        ToggleFly(not Settings.Fly)
    elseif input.KeyCode == Binds.AutoVoid then
        Settings.AutoVoid = not Settings.AutoVoid
    end
end)

-- ======================
-- GUI (Matching the pink-bordered dark style)
-- ======================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OPLHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = CoreGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 420, 0, 340)
Main.Position = UDim2.new(0.5, -210, 0.5, -170)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(220, 60, 140)
MainStroke.Thickness = 2
MainStroke.Parent = Main

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = Main

-- Title bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 32)
TitleBar.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = Main

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = TitleBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "sentinel.fun"
Title.TextColor3 = Color3.fromRGB(255, 160, 210)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -30, 0, 2)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(220, 100, 140)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 20
CloseBtn.Parent = TitleBar
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Tab bar
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, 0, 0, 28)
TabBar.Position = UDim2.new(0, 0, 0, 32)
TabBar.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
TabBar.BorderSizePixel = 0
TabBar.Parent = Main

local Tabs = {"Combat", "Visuals", "Movement", "World", "Automation", "Player", "Settings"}
local CurrentTab = "Movement"
local TabButtons = {}
local ContentFrames = {}

local function CreateTabContent(name)
    local frame = Instance.new("ScrollingFrame")
    frame.Name = name
    frame.Size = UDim2.new(1, -16, 1, -70)
    frame.Position = UDim2.new(0, 8, 0, 64)
    frame.BackgroundTransparency = 1
    frame.BorderSizePixel = 0
    frame.ScrollBarThickness = 4
    frame.ScrollBarImageColor3 = Color3.fromRGB(220, 60, 140)
    frame.Visible = (name == "Movement")
    frame.CanvasSize = UDim2.new(0, 0, 0, 450)
    frame.Parent = Main
    ContentFrames[name] = frame
    return frame
end

for i, tabName in ipairs(Tabs) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 58, 1, 0)
    btn.Position = UDim2.new(0, (i-1)*58, 0, 0)
    btn.BackgroundTransparency = 1
    btn.Text = tabName
    btn.TextColor3 = (tabName == "Movement") and Color3.fromRGB(255, 140, 200) or Color3.fromRGB(160, 160, 170)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.Parent = TabBar
    TabButtons[tabName] = btn

    CreateTabContent(tabName)

    btn.MouseButton1Click:Connect(function()
        CurrentTab = tabName
        for name, frame in pairs(ContentFrames) do
            frame.Visible = (name == tabName)
        end
        for name, b in pairs(TabButtons) do
            b.TextColor3 = (name == tabName) and Color3.fromRGB(255, 140, 200) or Color3.fromRGB(160, 160, 170)
        end
    end)
end

-- Helper creators
local function CreateSection(parent, title, y)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 22)
    label.Position = UDim2.new(0, 0, 0, y)
    label.BackgroundTransparency = 1
    label.Text = title
    label.TextColor3 = Color3.fromRGB(255, 160, 210)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    return y + 26
end

local function CreateToggle(parent, text, y, default, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 26)
    btn.Position = UDim2.new(0, 5, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 5)
    corner.Parent = btn

    local check = Instance.new("Frame")
    check.Size = UDim2.new(0, 16, 0, 16)
    check.Position = UDim2.new(0, 8, 0.5, -8)
    check.BackgroundColor3 = default and Color3.fromRGB(220, 60, 140) or Color3.fromRGB(50, 50, 60)
    check.BorderSizePixel = 0
    check.Parent = btn

    local checkCorner = Instance.new("UICorner")
    checkCorner.CornerRadius = UDim.new(0, 3)
    checkCorner.Parent = check

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -40, 1, 0)
    label.Position = UDim2.new(0, 32, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = btn

    local enabled = default
    btn.MouseButton1Click:Connect(function()
        enabled = not enabled
        check.BackgroundColor3 = enabled and Color3.fromRGB(220, 60, 140) or Color3.fromRGB(50, 50, 60)
        callback(enabled)
    end)

    return y + 32
end

local function CreateSlider(parent, text, y, min, max, default, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -10, 0, 42)
    container.Position = UDim2.new(0, 5, 0, y)
    container.BackgroundTransparency = 1
    container.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 18)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. default
    label.TextColor3 = Color3.fromRGB(200, 200, 210)
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, 8)
    bar.Position = UDim2.new(0, 0, 0, 24)
    bar.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    bar.BorderSizePixel = 0
    bar.Parent = container

    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = bar

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(220, 60, 140)
    fill.BorderSizePixel = 0
    fill.Parent = bar

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 4)
    fillCorner.Parent = fill

    local dragging = false
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local rel = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local value = math.floor(min + (max - min) * rel)
            fill.Size = UDim2.new(rel, 0, 1, 0)
            label.Text = text .. ": " .. value
            callback(value)
        end
    end)

    return y + 48
end

local function CreateBindButton(parent, text, y, currentKey, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 26)
    btn.Position = UDim2.new(0, 5, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    btn.BorderSizePixel = 0
    btn.Text = text .. ": " .. tostring(currentKey.Name)
    btn.TextColor3 = Color3.fromRGB(220, 220, 230)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.AutoButtonColor = false
    btn.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 5)
    corner.Parent = btn

    local listening = false
    btn.MouseButton1Click:Connect(function()
        if listening then return end
        listening = true
        btn.Text = text .. ": Press a key..."
        btn.TextColor3 = Color3.fromRGB(255, 140, 200)

        local connection
        connection = UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Keyboard then
                callback(input.KeyCode)
                btn.Text = text .. ": " .. input.KeyCode.Name
                btn.TextColor3 = Color3.fromRGB(220, 220, 230)
                listening = false
                connection:Disconnect()
            end
        end)
    end)

    return y + 32
end

-- ======================
-- MOVEMENT TAB CONTENT
-- ======================
local mov = ContentFrames["Movement"]
local y = 8

y = CreateSection(mov, "Flight", y)
y = CreateToggle(mov, "Flight", y, false, function(state)
    ToggleFly(state)
end)
y = CreateSlider(mov, "Fly Speed", y, 20, 200, 80, function(val)
    Settings.FlySpeed = val
end)

y = CreateSection(mov, "SpeedBoost", y + 6)
y = CreateToggle(mov, "Speed", y, false, function(state)
    ToggleSpeed(state)
end)
y = CreateSlider(mov, "Walk Speed", y, 16, 120, 50, function(val)
    Settings.WalkSpeed = val
    if Settings.Speed and Humanoid then
        Humanoid.WalkSpeed = val
    end
end)

y = CreateSection(mov, "Noclip", y + 6)
y = CreateToggle(mov, "Noclip", y, false, function(state)
    Settings.Noclip = state
end)

-- ======================
-- AUTOMATION TAB
-- ======================
local auto = ContentFrames["Automation"]
local ay = 8
ay = CreateSection(auto, "Auto Void", ay)
ay = CreateToggle(auto, "Auto Void NPCs", ay, false, function(state)
    Settings.AutoVoid = state
end)
ay = CreateSlider(auto, "Void Range", ay, 50, 250, 120, function(val)
    Settings.VoidRange = val
end)
ay = CreateSlider(auto, "Void Height", ay, -1000, -100, -500, function(val)
    Settings.VoidHeight = val
end)

-- ======================
-- SETTINGS TAB (Keybinds)
-- ======================
local set = ContentFrames["Settings"]
local sy = 8
sy = CreateSection(set, "Keybinds", sy)
sy = CreateBindButton(set, "Toggle Flight", sy, Binds.Flight, function(key)
    Binds.Flight = key
end)
sy = CreateBindButton(set, "Toggle Auto Void", sy, Binds.AutoVoid, function(key)
    Binds.AutoVoid = key
end)

-- Character respawn support
LocalPlayer.CharacterAdded:Connect(function(char)
    Character = char
    Humanoid = char:WaitForChild("Humanoid")
    HumanoidRootPart = char:WaitForChild("HumanoidRootPart")
    if Settings.Fly then ToggleFly(true) end
    if Settings.Speed then ToggleSpeed(true) end
end)

print("Clean layout loaded… ready to void everything for you baby 😈💦")
