MOBILE HUB | FULL REBUILT VERSION
-- ESP / AIM / BUTTON / FRIEND / HOODSIDE / CONFIG

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")

local Config = {
    ESP = true,
    Highlight = true,
    Name = true,
    Distance = true,
    Health = true,
    ESPMaxDistance = 500,

    AIM = false,
    FOV = 150,
    MaxDistance = 300,
    Smoothness = 8,
    TargetPart = "Head",
    ShowFOV = false,

    HoodsideAIM = false,
    HoodsideShowFOV = true,
    HoodsideADSOnly = false,
    HoodsideFOV = 150,
    HoodsideSmoothness = 8,
    HoodsideMaxDistance = 300,
    HoodsideTargetPart = "Head",

    ShowAimButton = false,
    ShowESPButton = false
}

local Friends = {}
local Highlights = {}
local Labels = {}
local Connections = {}
local PageConnections = {}

local Camera = workspace.CurrentCamera
local CurrentTab = "ESP"
local Menu

local function connect(signal, callback, page)
    local connection = signal:Connect(callback)
    table.insert(page and PageConnections or Connections, connection)
    return connection
end

local function clearPageConnections()
    for _, connection in ipairs(PageConnections) do
        if connection.Connected then
            connection:Disconnect()
        end
    end
    table.clear(PageConnections)
end

local function getCamera()
    Camera = workspace.CurrentCamera
    return Camera
end

local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = object
end

local old = PlayerGui:FindFirstChild("MobileESP_AIM")
if old then
    old:Destroy()
end

local GUI = Instance.new("ScreenGui")
GUI.Name = "MobileESP_AIM"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.Parent = PlayerGui

local function makeButton(parent, text, height)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -12, 0, height or 38)
    button.BackgroundColor3 = Color3.fromRGB(42, 42, 55)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = 13
    button.Font = Enum.Font.Gotham
    button.Text = text
    button.Parent = parent
    corner(button)
    return button
end

local function makeLabel(parent, text, size)
    local label = Instance.new("TextLabel")
    label.Size = size or UDim2.new(1, -12, 0, 28)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.Text = text
    label.Parent = parent
    return label
end

-- MENU

Menu = Instance.new("Frame")
Menu.Name = "MainMenu"
Menu.Size = UDim2.fromOffset(320, 490)
Menu.Position = UDim2.new(0.5, -160, 0.5, -245)
Menu.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
Menu.BorderSizePixel = 0
Menu.Active = true
Menu.Parent = GUI
corner(Menu, 12)

local Header = makeButton(Menu, "MOBILE HUB  |  DRAG", 36)
Header.Position = UDim2.fromOffset(5, 5)
Header.Size = UDim2.new(1, -10, 0, 36)

local Tabs = Instance.new("Frame")
Tabs.Position = UDim2.fromOffset(5, 46)
Tabs.Size = UDim2.new(1, -10, 0, 36)
Tabs.BackgroundTransparency = 1
Tabs.Parent = Menu

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 3)
TabLayout.Parent = Tabs

local Content = Instance.new("ScrollingFrame")
Content.Position = UDim2.fromOffset(5, 88)
Content.Size = UDim2.new(1, -10, 1, -94)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 4
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.CanvasSize = UDim2.new()
Content.Parent = Menu

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Padding = UDim.new(0, 5)
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Parent = Content

local function clearContent()
    clearPageConnections()
    for _, child in ipairs(Content:GetChildren()) do
        if child ~= ContentLayout then
            child:Destroy()
        end
    end
    Content.CanvasPosition = Vector2.zero
end

-- DRAG

local function makeDraggable(object)
    local dragging = false
    local startPosition
    local objectPosition
    local activeTouch

    connect(object.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            activeTouch = input
            startPosition = input.Position
            objectPosition = object.Position
        elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            startPosition = input.Position
            objectPosition = object.Position
        end
    end)

    connect(UIS.InputChanged, function(input)
        if not dragging then return end

        local validTouch = activeTouch
            and input.UserInputType == Enum.UserInputType.Touch
            and input == activeTouch

        local validMouse = not activeTouch
            and input.UserInputType == Enum.UserInputType.MouseMovement

        if validTouch or validMouse then
            local delta = input.Position - startPosition
            object.Position = UDim2.new(
                objectPosition.X.Scale,
                objectPosition.X.Offset + delta.X,
                objectPosition.Y.Scale,
                objectPosition.Y.Offset + delta.Y
            )
        end
    end)

    connect(UIS.InputEnded, function(input)
        if input == activeTouch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
            activeTouch = nil
        end
    end)
end

makeDraggable(Header)

-- ESP

local function removeESP(player)
    if Highlights[player] then
        Highlights[player]:Destroy()
        Highlights[player] = nil
    end

    if Labels[player] then
        Labels[player]:Destroy()
        Labels[player] = nil
    end
end

local function createESP(player)
    if player == LP then return end

    if not Highlights[player] then
        local h = Instance.new("Highlight")
        h.Name = "PlayerHighlight"
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Parent = workspace
        Highlights[player] = h
    end

    if not Labels[player] then
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "PlayerInfo"
        billboard.Size = UDim2.fromOffset(180, 65)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Enabled = false
        billboard.Parent = PlayerGui

        local label = Instance.new("TextLabel")
        label.Name = "InfoText"
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextStrokeTransparency = 0
        label.TextScaled = true
        label.Font = Enum.Font.GothamBold
        label.Parent = billboard

        Labels[player] = billboard
    end
end

local function updateESP()
    local character = LP.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            local char = player.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")

            local distance = math.huge
            if root and myRoot then
                distance = (root.Position - myRoot.Position).Magnitude * 0.28
            end

            if Config.ESP and char and root and humanoid
            and humanoid.Health > 0
            and distance <= Config.ESPMaxDistance then
                createESP(player)

                local highlight = Highlights[player]
                highlight.Adornee = char
                highlight.Enabled = Config.Highlight

                if Friends[player.UserId] then
                    highlight.FillColor = Color3.fromRGB(0, 255, 80)
                    highlight.OutlineColor = Color3.fromRGB(120, 255, 150)
                else
                    highlight.FillColor = Color3.fromRGB(255, 40, 40)
                    highlight.OutlineColor = Color3.new(1, 1, 1)
                end

                local billboard = Labels[player]
                billboard.Adornee = root
                billboard.Enabled = Config.Name or Config.Distance or Config.Health

                local lines = {}

                if Config.Name then
                    table.insert(lines, player.DisplayName)
                end

                if Config.Distance and myRoot then
                    table.insert(lines, math.floor(distance) .. " m")
                end

                if Config.Health then
                    table.insert(lines, "HP: " ..
                        math.floor(humanoid.Health) .. "/" ..
                        math.floor(humanoid.MaxHealth))
                end

                billboard.InfoText.Text = table.concat(lines, "\n")
            else
                if Highlights[player] then
                    Highlights[player].Enabled = false
                end

                if Labels[player] then
                    Labels[player].Enabled = false
                end
            end
        end
    end
end

-- AIM

local function isADSActive()
    local character = LP.Character
    if not character then return false end

    local tool = character:FindFirstChildOfClass("Tool")
    if not tool then return false end

    if tool:GetAttribute("ADS") == true then
        return true
    end

    local value = tool:FindFirstChild("ADS")
        or tool:FindFirstChild("IsAiming")
        or tool:FindFirstChild("Aiming")

    return value ~= nil
        and value:IsA("BoolValue")
        and value.Value
end

local function isVisible(character, part)
    local camera = getCamera()
    if not camera or not LP.Character then return false end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LP.Character}
    params.IgnoreWater = true

    local origin = camera.CFrame.Position
    local result = workspace:Raycast(origin, part.Position - origin, params)

    return result ~= nil and result.Instance:IsDescendantOf(character)
end

local function getTarget(fov, maxDistance, targetPart)
    local camera = getCamera()
    if not camera then return nil, nil end

    local myCharacter = LP.Character
    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil, nil end

    local center = camera.ViewportSize / 2
    local bestPlayer
    local bestPart
    local bestDistance = fov

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP and not Friends[player.UserId] then
            local char = player.Character
            local part = char and char:FindFirstChild(targetPart)
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")

            if part and root and humanoid and humanoid.Health > 0 then
                local worldDistance = (root.Position - myRoot.Position).Magnitude
                local screen, onScreen = camera:WorldToViewportPoint(part.Position)

                local screenDistance = (
                    Vector2.new(screen.X, screen.Y) - center
                ).Magnitude

                if worldDistance <= maxDistance
                and screenDistance < bestDistance
                and onScreen
                and isVisible(char, part) then
                    bestDistance = screenDistance
                    bestPlayer = player
                    bestPart = part
                end
            end
        end
    end

    return bestPlayer, bestPart
end

-- FOV CIRCLES

local function makeCircle(name)
    local circle = Instance.new("Frame")
    circle.Name = name
    circle.AnchorPoint = Vector2.new(0.5, 0.5)
    circle.Position = UDim2.fromScale(0.5, 0.5)
    circle.BackgroundTransparency = 1
    circle.BorderSizePixel = 0
    circle.Parent = GUI
    corner(circle, 1000)

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 2
    stroke.Color = Color3.new(1, 1, 1)
    stroke.Parent = circle

    return circle
end

local AimCircle = makeCircle("AIM_FOV")
local HoodsideCircle = makeCircle("HOODSIDE_FOV")

-- FLOATING BUTTONS

local function makeFloatingButton(text, position, callback)
    local button = Instance.new("TextButton")
    button.Name = text .. "FloatingButton"
    button.Size = UDim2.fromOffset(58, 58)
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(42, 42, 55)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = text
    button.TextSize = 13
    button.Font = Enum.Font.GothamBold
    button.Active = true
    button.Parent = GUI
    corner(button, 1000)

    local dragging = false
    local moved = false
    local startPosition
    local objectPosition
    local activeTouch

    connect(button.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            activeTouch = input
            startPosition = input.Position
            objectPosition = button.Position
        elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            moved = false
            startPosition = input.Position
            objectPosition = button.Position
        end
    end)

    connect(UIS.InputChanged, function(input)
        if not dragging then return end

        local validTouch = activeTouch
            and input.UserInputType == Enum.UserInputType.Touch
            and input == activeTouch

        local validMouse = not activeTouch
            and input.UserInputType == Enum.UserInputType.MouseMovement

        if validTouch or validMouse then
            local delta = input.Position - startPosition
            if delta.Magnitude > 6 then moved = true end

            button.Position = UDim2.new(
                objectPosition.X.Scale,
                objectPosition.X.Offset + delta.X,
                objectPosition.Y.Scale,
                objectPosition.Y.Offset + delta.Y
            )
        end
    end)

    connect(UIS.InputEnded, function(input)
        if input == activeTouch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            if dragging and not moved then
                callback()
            end

            dragging = false
            activeTouch = nil
        end
    end)

    return button
end

local MenuButton = makeFloatingButton(
    "MENU",
    UDim2.fromOffset(18, 220),
    function()
        Menu.Visible = not Menu.Visible
    end
)

local AimButton
local ESPButton

local function refreshFloatingButtons()
    if Config.ShowAimButton then
        if not AimButton then
            AimButton = makeFloatingButton(
                "AIM",
                UDim2.new(1, -75, 0.55, 0),
                function()
                    Config.AIM = not Config.AIM
                end
            )
        end
        AimButton.Visible = true
    elseif AimButton then
        AimButton.Visible = false
    end

    if Config.ShowESPButton then
        if not ESPButton then
            ESPButton = makeFloatingButton(
                "ESP",
                UDim2.new(1, -75, 0.7, 0),
                function()
                    Config.ESP = not Config.ESP
                end
            )
        end
        ESPButton.Visible = true
    elseif ESPButton then
        ESPButton.Visible = false
    end
end

-- UI CONTROLS

local function addToggle(label, key, callback)
    local button = makeButton(Content, "")
    local function refresh()
        button.Text = label .. ": " .. (Config[key] and "ON" or "OFF")
    end

    refresh()

    connect(button.Activated, function()
        Config[key] = not Config[key]
        refresh()
        if callback then
            callback()
        end
    end, true)

    return button
end

local function addSlider(label, key, minValue, maxValue, step, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -10, 0, 68)
    holder.BackgroundColor3 = Color3.fromRGB(42, 42, 55)
    holder.Parent = Content
    corner(holder)

    local title = makeLabel(holder, "", UDim2.new(1, -12, 0, 25))
    title.Position = UDim2.fromOffset(6, 2)
    title.TextXAlignment = Enum.TextXAlignment.Left

    local track = Instance.new("Frame")
    track.Position = UDim2.new(0, 10, 0, 39)
    track.Size = UDim2.new(1, -20, 0, 8)
    track.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    track.BorderSizePixel = 0
    track.Active = true
    track.Parent = holder
    corner(track, 10)

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    fill.BorderSizePixel = 0
    fill.Parent = track
    corner(fill, 10)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(16, 16)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.fromScale(0, 0.5)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Active = true
    knob.Parent = track
    corner(knob, 100)

    local activeInput
    local currentValue = Config[key] or minValue

    local function refresh()
        currentValue = math.clamp(currentValue, minValue, maxValue)
        local alpha = (currentValue - minValue) / (maxValue - minValue)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        title.Text = label .. ": " .. tostring(currentValue)
    end

    local function setFromX(x)
        local width = track.AbsoluteSize.X
        if width <= 0 then return end

        local alpha = math.clamp(
            (x - track.AbsolutePosition.X) / width,
            0,
            1
        )

        local value = minValue + alpha * (maxValue - minValue)
        value = minValue + math.floor((value - minValue) / step + 0.5) * step
        currentValue = math.clamp(value, minValue, maxValue)
        Config[key] = currentValue
        refresh()

        if callback then
            callback(currentValue)
        end
    end

    local function beginDrag(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            activeInput = input
            setFromX(input.Position.X)
        end
    end

    connect(track.InputBegan, beginDrag, true)
    connect(knob.InputBegan, beginDrag, true)

    connect(UIS.InputChanged, function(input)
        if not activeInput then return end

        local validMouse =
            activeInput.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement

        local validTouch =
            activeInput.UserInputType == Enum.UserInputType.Touch
            and input == activeInput

        if validMouse or validTouch then
            setFromX(input.Position.X)
        end
    end, true)

    connect(UIS.InputEnded, function(input)
        if input == activeInput
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            activeInput = nil
        end
    end, true)

    refresh()
end

local function addChoice(label, key, choices)
    local button = makeButton(Content, "")
    local function refresh()
        button.Text = label .. ": " .. tostring(Config[key])
    end

    refresh()
    connect(button.Activated, function()
        local index = table.find(choices, Config[key]) or 0
        index = index % #choices + 1
        Config[key] = choices[index]
        refresh()
    end, true)
    return button
end

-- ESP TAB

local function showESP()
    clearContent()
    makeLabel(Content, "ESP SETTINGS")
    addToggle("ESP", "ESP")
    addToggle("Highlight", "Highlight")
    addToggle("Player Name", "Name")
    addToggle("Distance", "Distance")
    addToggle("Health", "Health")
    addSlider("Max Distance", "ESPMaxDistance", 50, 2000, 50)
    addToggle("Floating ESP Button", "ShowESPButton", refreshFloatingButtons)
end

-- AIM TAB

local function showAim()
    clearContent()
    makeLabel(Content, "AIM SETTINGS")
    addToggle("Aim Assist", "AIM")
    addToggle("Show AIM FOV", "ShowFOV")
    addSlider("AIM FOV", "FOV", 25, 500, 5)
    addSlider("AIM Smoothness", "Smoothness", 1, 30, 1)
    addSlider("AIM Max Distance", "MaxDistance", 25, 1000, 25)
    addChoice("AIM Target Part", "TargetPart", {"Head", "HumanoidRootPart", "UpperTorso"})
    addToggle("Floating AIM Button", "ShowAimButton", refreshFloatingButtons)
end

-- FRIEND TAB

local function showFriends()
    clearContent()
    makeLabel(Content, "FRIEND LIST")
    makeLabel(Content, "Tap a player to mark/unmark as friend. Friends are excluded from target selection.")

    local found = false
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            found = true
            local button = makeButton(Content, "")
            local function refresh()
                local isFriend = Friends[player.UserId] == true
                button.Text = (isFriend and "[FRIEND] " or "[ENEMY] ") .. player.DisplayName
                button.BackgroundColor3 = isFriend
                    and Color3.fromRGB(30, 115, 65)
                    or Color3.fromRGB(42, 42, 55)
            end

            refresh()
            connect(button.Activated, function()
                Friends[player.UserId] = not Friends[player.UserId]
                refresh()
            end, true)
        end
    end

    if not found then
        makeLabel(Content, "No other players in this server.")
    end

    local refreshButton = makeButton(Content, "REFRESH PLAYER LIST")
    connect(refreshButton.Activated, showFriends, true)
end

-- HOODSIDE TAB

local function showHoodside()
    clearContent()
    makeLabel(Content, "HOODSIDE AIM SETTINGS")
    addToggle("Hoodside Aim", "HoodsideAIM")
    addToggle("Show Hoodside FOV", "HoodsideShowFOV")
    addToggle("ADS Only", "HoodsideADSOnly")
    addSlider("Hoodside FOV", "HoodsideFOV", 25, 500, 5)
    addSlider("Hoodside Smoothness", "HoodsideSmoothness", 1, 30, 1)
    addSlider("Hoodside Max Distance", "HoodsideMaxDistance", 25, 1000, 25)
    addChoice("Hoodside Target Part", "HoodsideTargetPart", {"Head", "HumanoidRootPart", "UpperTorso"})
end

-- TAB BUTTONS

local function makeTabButton(text, callback)
    local button = makeButton(Tabs, text, 32)
    button.Size = UDim2.fromOffset(72, 32)
    connect(button.Activated, callback)
    return button
end

makeTabButton("AIM", function()
    CurrentTab = "AIM"
    showAim()
end)

makeTabButton("ESP", function()
    CurrentTab = "ESP"
    showESP()
end)

makeTabButton("FRIEND", function()
    CurrentTab = "FRIEND"
    showFriends()
end)

makeTabButton("HOODSIDE", function()
    CurrentTab = "HOODSIDE"
    showHoodside()
end)

-- AIM UPDATE

local function updateAim()
    local camera = getCamera()
    if not camera then return end

    local active = false
    local fov = Config.FOV
    local maxDistance = Config.MaxDistance
    local smoothness = Config.Smoothness
    local targetPart = Config.TargetPart
    local showFOV = Config.ShowFOV

    if Config.HoodsideAIM and (not Config.HoodsideADSOnly or isADSActive()) then
        active = true
        fov = Config.HoodsideFOV
        maxDistance = Config.HoodsideMaxDistance
        smoothness = Config.HoodsideSmoothness
        targetPart = Config.HoodsideTargetPart
    elseif Config.AIM then
        active = true
    end

    AimCircle.Visible = Config.ShowFOV and Config.AIM
    AimCircle.Size = UDim2.fromOffset(Config.FOV * 2, Config.FOV * 2)

    HoodsideCircle.Visible = Config.HoodsideShowFOV
    HoodsideCircle.Size = UDim2.fromOffset(Config.HoodsideFOV * 2, Config.HoodsideFOV * 2)

    if not active then return end

    local _, part = getTarget(fov, maxDistance, targetPart)
    if not part then return end

    local targetCFrame = CFrame.lookAt(camera.CFrame.Position, part.Position)
    local alpha = 1 / math.max(smoothness, 1)
    camera.CFrame = camera.CFrame:Lerp(targetCFrame, alpha)
end

-- ESP AND AIM UPDATE

connect(RunService.RenderStepped, function()
    updateESP()
    updateAim()
end)

connect(Players.PlayerRemoving, function(player)
    removeESP(player)
    Friends[player.UserId] = nil
end)

-- INITIALIZE

showESP()
refreshFloatingButtons()
