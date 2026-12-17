-- ONE PIECE LEGENDARY HUB
-- Standalone LocalScript (Debug-Safe)
-- No external UI libraries required

warn("[Hub Debug] Step 1: Starting script...")

local okMain, errMain = pcall(function()
    local Players = game:GetService("Players")
    local UIS = game:GetService("UserInputService")
    local GuiService = game:GetService("GuiService")
    local RunService = game:GetService("RunService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    local Player = Players.LocalPlayer or Players.PlayerAdded:Wait()
    local Mouse = Player:GetMouse()

    warn("[Hub Debug] Step 2: Services & Player ready")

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

    warn("[Hub Debug] Step 3: Base GUI helpers created")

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

    warn("[Hub Debug] Step 4: Pages & Player tab built")

    -- ==========================================
    -- MOVEMENT SYSTEM
    -- ==========================================

    local MovementPage = Pages.Player

    local TreasureConfig = nil
    do
        local ok, result = pcall(function()
            local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
            local configsFolder = sharedFolder and sharedFolder:FindFirstChild("Configs")
            local treasureModule = configsFolder and configsFolder:FindFirstChild("TreasureConfig")
            if treasureModule and treasureModule:IsA("ModuleScript") then
                return require(treasureModule)
            end
            return nil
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

    local AutoCompassEnabled = false
    local CompassConnection = nil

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
        end

        if humanoid then
            humanoid.PlatformStand = false
            humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end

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

        return target
    end

    local function StopAutoCompass()
        AutoCompassEnabled = false

        if CompassConnection then
            CompassConnection:Disconnect()
            CompassConnection = nil
        end
    end

    MakeLabel(MovementPage, "COMPASS AUTO FINDER", 26)
    local CompassStatus = MakeLabel(MovementPage, "Status: Disabled", 22)
    local CompassCoordinates = MakeLabel(MovementPage, "Destination: Unknown", 22)
    local CompassDistance = MakeLabel(MovementPage, "Distance: Unknown", 22)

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
                target.X, target.Y, target.Z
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

    MakeButton(MovementPage, "Toggle Compass Auto-Finder", ToggleAutoCompass)

    MakeLabel(MovementPage, "MOVEMENT CONTROLS", 26)
    MakeButton(MovementPage, "Toggle Flight", ToggleFlight)

    local WalkSpeedLabel = MakeLabel(MovementPage, "WALK SPEED: 100", 25)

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
            WalkSpeedLabel.Text = "WALK SPEED: " .. tostring(WalkSpeed)
            ApplyWalkSpeed()
        else
            SpeedBox.Text = tostring(WalkSpeed)
        end
    end)

    MakeButton(MovementPage, "Enable / Disable Speed", function()
        WalkSpeedEnabled = not WalkSpeedEnabled
        ApplyWalkSpeed()
    end)

    local FlightSpeedLabel = MakeLabel(MovementPage, "FLIGHT SPEED: 80", 25)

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
            FlightSpeedLabel.Text = "FLIGHT SPEED: " .. tostring(FlightSpeed)
        else
            FlightBox.Text = tostring(FlightSpeed)
        end
    end)

    warn("[Hub Debug] Step 5: Movement & Compass built")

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
        BossStatus.Text = "Bosses found: 0"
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

    -- CLICK TELEPORT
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

        local hit = Mouse.Hit
        if hit then
            root.CFrame = CFrame.new(hit.Position + Vector3.new(0, 4, 0))
        end
    end

    Mouse.Button1Down:Connect(ClickTeleport)

    -- KEYBIND HANDLER
    local function Toggle(action)
        if action == "ClickTP" then
            Enabled.ClickTP = not Enabled.ClickTP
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
        elseif action == "Speed" then
            WalkSpeedEnabled = not WalkSpeedEnabled
            ApplyWalkSpeed()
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

        if Enabled.Spectate then
            Enabled.Spectate = false
        end

        if Enabled.ESP then
            ApplyESP()
        end
    end)

    RefreshPlayers()

    warn("[Hub Debug] Step 6: Finished setup")
    print("[One Piece Legendary Hub] Loaded successfully.")
    print("[One Piece Legendary Hub] Press RightShift to toggle.")
end)

if not okMain then
    warn("[One Piece Legendary Hub] Runtime error:", errMain)
end
