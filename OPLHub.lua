
-- MOVEMENT SYSTEM

local MovementPage = Pages and Pages.Player

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TreasureConfig = require(
    ReplicatedStorage.Shared.Configs.TreasureConfig
)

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
        root.AssemblyLinearVelocity = Vector3.zero
    end

    if humanoid then
        humanoid.PlatformStand = false
        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
end

-- FLIGHT

local function StartFlight()
    local character, root, humanoid = GetCharacter()
    if not character then return end

    StopFlight()
    FlightEnabled = true

    humanoid.PlatformStand = true

    local attachment = Instance.new("Attachment")
    attachment.Name = "HubFlightAttachment"
    attachment.Parent = root

    local velocity = Instance.new("LinearVelocity")
    velocity.Name = "HubFlightVelocity"
    velocity.Attachment0 = attachment
    velocity.RelativeTo = Enum.ActuatorRelativeTo.World
    velocity.MaxForce = 100000
    velocity.VectorVelocity = Vector3.zero
    velocity.Parent = root

    table.insert(FlightObjects, attachment)
    table.insert(FlightObjects, velocity)

    FlightConnection = RunService.Heartbeat:Connect(function()
        if not FlightEnabled or not root.Parent then
            StopFlight()
            return
        end

        local camera = workspace.CurrentCamera
        if not camera then return end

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

-- WALK SPEED

local function ApplyWalkSpeed()
    local _, _, humanoid = GetCharacter()
    if not humanoid then return end

    if WalkSpeedEnabled then
        humanoid.WalkSpeed = math.clamp(WalkSpeed, 16, 500)
    else
        humanoid.WalkSpeed = 16
    end
end

-- ==========================================
-- COMPASS AUTO FINDER
-- ==========================================

local function FindCompass()
    local containers = {
        Player.Character,
        Player:FindFirstChildOfClass("Backpack")
    }

    for _, container in ipairs(containers) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and
                    TreasureConfig.Compasses[item.Name] then
                    return item
                end
            end
        end
    end
end

local function GetCompassTarget()
    local compass = FindCompass()

    if not compass then
        return nil, "No compass found"
    end

    local target = compass:GetAttribute(
        TreasureConfig.TargetAttribute
    )

    if typeof(target) ~= "Vector3" then
        return nil, "Waiting for compass target"
    end

    return target
end

local function StopAutoCompass()
    AutoCompassEnabled = false

    if CompassConnection then
        CompassConnection:Disconnect()
        CompassConnection = nil
    end
end

-- COMPASS DISPLAY

MakeLabel(MovementPage, "COMPASS AUTO FINDER", 26)

local CompassStatus = MakeLabel(
    MovementPage,
    "Status: Disabled",
    22
)

local CompassCoordinates = MakeLabel(
    MovementPage,
    "Destination: Unknown",
    22
)

local CompassDistance = MakeLabel(
    MovementPage,
    "Distance: Unknown",
    22
)

local function StartAutoCompass()
    StopAutoCompass()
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

        CompassStatus.Text = "Status: Target Found"

        CompassCoordinates.Text = string.format(
            "Destination: X %.1f | Y %.1f | Z %.1f",
            target.X,
            target.Y,
            target.Z
        )

        CompassDistance.Text = string.format(
            "Distance: %.0f studs",
            distance
        )
    end)
end

local function ToggleAutoCompass()
    if AutoCompassEnabled then
        StopAutoCompass()

        CompassStatus.Text = "Status: Disabled"
        CompassCoordinates.Text = "Destination: Unknown"
        CompassDistance.Text = "Distance: Unknown"
    else
        StartAutoCompass()
    end
end

MakeButton(
    MovementPage,
    "Toggle Compass Auto-Finder",
    ToggleAutoCompass
)

-- ==========================================
-- MOVEMENT CONTROLS
-- ==========================================

MakeLabel(MovementPage, "MOVEMENT CONTROLS", 26)

MakeButton(MovementPage, "Toggle Flight", ToggleFlight)

-- WALK SPEED BOX

MakeLabel(MovementPage, "WALK SPEED: 100", 25)

local SpeedBox = Create("TextBox", {
    Size = UDim2.new(1, -12, 0, 32),
    BackgroundColor3 = Color3.fromRGB(40, 40, 50),
    TextColor3 = Color3.new(1, 1, 1),
    Text = "100",
    PlaceholderText = "16 - 500",
    Font = Enum.Font.Gotham,
    TextSize = 13,
    ClearTextOnFocus = false
}, MovementPage)

SpeedBox.FocusLost:Connect(function()
    local value = tonumber(SpeedBox.Text)

    if value then
        WalkSpeed = math.clamp(value, 16, 500)
        SpeedBox.Text = tostring(WalkSpeed)
        ApplyWalkSpeed()
    else
        SpeedBox.Text = tostring(WalkSpeed)
    end
end)

MakeButton(MovementPage, "Enable / Disable Speed", function()
    WalkSpeedEnabled = not WalkSpeedEnabled
    ApplyWalkSpeed()
end)

-- FLIGHT SPEED

MakeLabel(MovementPage, "FLIGHT SPEED: 80", 25)

local FlightBox = Create("TextBox", {
    Size = UDim2.new(1, -12, 0, 32),
    BackgroundColor3 = Color3.fromRGB(40, 40, 50),
    TextColor3 = Color3.new(1, 1, 1),
    Text = "80",
    PlaceholderText = "10 - 300",
    Font = Enum.Font.Gotham,
    TextSize = 13,
    ClearTextOnFocus = false
}, MovementPage)

FlightBox.FocusLost:Connect(function()
    local value = tonumber(FlightBox.Text)

    if value then
        FlightSpeed = math.clamp(value, 10, 300)
        FlightBox.Text = tostring(FlightSpeed)
    else
        FlightBox.Text = tostring(FlightSpeed)
    end
end)

-- FLIGHT KEYBIND

Config.Keybinds.Flight = "V"

KeyButtons.Flight = MakeButton(
    Pages.Settings,
    "Flight: V",
    function()
        Recording = "Flight"
    end
)

-- SPEED KEYBIND

Config.Keybinds.Speed = "N"

KeyButtons.Speed = MakeButton(
    Pages.Settings,
    "Speed: N",
    function()
        Recording = "Speed"
    end
)

-- ADD TO EXISTING Toggle(action):
-- elseif action == "Flight" then
--     ToggleFlight()
-- elseif action == "Speed" then
--     WalkSpeedEnabled = not WalkSpeedEnabled
--     ApplyWalkSpeed()

-- CLEANUP ON RESPAWN

Player.CharacterAdded:Connect(function()
    StopFlight()
    StopAutoCompass()
    WalkSpeedEnabled = false
end)
