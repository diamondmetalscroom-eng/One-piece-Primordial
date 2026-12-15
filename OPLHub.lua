-- One Piece Legendary Script Hub
-- Auto Void + Mobility

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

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

local Blacklist = {"Dummy", "Training", "NPC"} -- add names you don't want to void

-- ======================
-- GUI
-- ======================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OPLHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 280, 0, 320)
Main.Position = UDim2.new(0.05, 0, 0.3, 0)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
Title.Text = "One Piece Legendary Hub 💦"
Title.TextColor3 = Color3.fromRGB(255, 180, 220)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.Parent = Main

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = Title

local function CreateToggle(name, yPos, callback)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0.9, 0, 0, 32)
    Button.Position = UDim2.new(0.05, 0, 0, yPos)
    Button.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    Button.Text = name .. ": OFF"
    Button.TextColor3 = Color3.fromRGB(200, 200, 200)
    Button.Font = Enum.Font.Gotham
    Button.TextSize = 14
    Button.Parent = Main

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = Button

    local enabled = false
    Button.MouseButton1Click:Connect(function()
        enabled = not enabled
        Button.Text = name .. (enabled and ": ON 💦" or ": OFF")
        Button.BackgroundColor3 = enabled and Color3.fromRGB(90, 40, 70) or Color3.fromRGB(40, 40, 50)
        callback(enabled)
    end)
end

-- ======================
-- FEATURES
-- ======================

-- Auto Void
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

task.spawn(function()
    while true do
        if Settings.AutoVoid and Character and HumanoidRootPart then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if isNPC(obj) then
                    local root = obj.HumanoidRootPart
                    local dist = (root.Position - HumanoidRootPart.Position).Magnitude
                    if dist <= Settings.VoidRange then
                        root.CFrame = CFrame.new(root.Position.X, Settings.VoidHeight, root.Position.Z)
                        task.wait(Settings.VoidDelay)
                    end
                end
            end
        end
        task.wait(0.25)
    end
end)

-- Fly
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
        if BodyVelocity then BodyVelocity:Destroy() end
        if BodyGyro then BodyGyro:Destroy() end
        Humanoid.PlatformStand = false
    end
end

RunService.RenderStepped:Connect(function()
    if Settings.Fly and BodyVelocity and BodyGyro then
        local cam = workspace.CurrentCamera
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end

        BodyVelocity.Velocity = move.Unit * Settings.FlySpeed
        BodyGyro.CFrame = cam.CFrame
    end
end)

-- Speed
local function ToggleSpeed(state)
    Settings.Speed = state
    Humanoid.WalkSpeed = state and Settings.WalkSpeed or 16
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
-- TOGGLES
-- ======================
CreateToggle("Auto Void NPCs", 50, function(state)
    Settings.AutoVoid = state
end)

CreateToggle("Fly", 95, function(state)
    ToggleFly(state)
end)

CreateToggle("Speed", 140, function(state)
    ToggleSpeed(state)
end)

CreateToggle("Noclip", 185, function(state)
    Settings.Noclip = state
end)

-- Character respawn support
LocalPlayer.CharacterAdded:Connect(function(char)
    Character = char
    Humanoid = char:WaitForChild("Humanoid")
    HumanoidRootPart = char:WaitForChild("HumanoidRootPart")
    if Settings.Fly then ToggleFly(true) end
    if Settings.Speed then ToggleSpeed(true) end
end)

print("One Piece Legendary Hub loaded… ready to ruin the map with you 😈💦")
