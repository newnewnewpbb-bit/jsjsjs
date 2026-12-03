
-- MobileScript
-- Mobile AIM + ESP Menu

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local AimEnabled = false
local ESPEnabled = false
local AimDistance = 300
local FOV = 200

local GUI = Instance.new("ScreenGui")
GUI.Name = "MobileScript"
GUI.ResetOnSpawn = false
GUI.Parent = LP:WaitForChild("PlayerGui")

local function makeButton(parent, text, pos, size)
    local b = Instance.new("TextButton")
    b.Parent = parent
    b.Text = text
    b.Position = pos
    b.Size = size
    b.TextScaled = true
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = Color3.fromRGB(40,40,50)
    Instance.new("UICorner", b)
    return b
end

-- MENU
local Menu = Instance.new("Frame")
Menu.Parent = GUI
Menu.Size = UDim2.fromOffset(230,220)
Menu.Position = UDim2.new(0,15,0,150)
Menu.BackgroundColor3 = Color3.fromRGB(25,25,32)
Menu.Visible = false
Instance.new("UICorner",Menu)

local Open = makeButton(
    GUI, "MENU",
    UDim2.new(0,15,0,95),
    UDim2.fromOffset(85,45)
)

Open.Activated:Connect(function()
    Menu.Visible = not Menu.Visible
end)

-- ESP
local ESPButton = makeButton(
    Menu, "ESP: OFF",
    UDim2.new(0,10,0,15),
    UDim2.new(1,-20,0,40)
)

local Highlights = {}

local function updateESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            local character = player.Character

            if character and ESPEnabled then
                if not Highlights[player] then
                    local h = Instance.new("Highlight")
                    h.FillColor = Color3.fromRGB(255,40,40)
                    h.OutlineColor = Color3.new(1,1,1)
                    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    Highlights[player] = h
                end

                Highlights[player].Adornee = character
                Highlights[player].Parent = character
                Highlights[player].Enabled = true
            elseif Highlights[player] then
                Highlights[player].Enabled = false
            end
        end
    end
end

ESPButton.Activated:Connect(function()
    ESPEnabled = not ESPEnabled
    ESPButton.Text = ESPEnabled and "ESP: ON" or "ESP: OFF"
    updateESP()
end)

-- AIM DISTANCE
local DistanceLabel = Instance.new("TextLabel")
DistanceLabel.Parent = Menu
DistanceLabel.Size = UDim2.new(1,-20,0,35)
DistanceLabel.Position = UDim2.new(0,10,0,65)
DistanceLabel.BackgroundTransparency = 1
DistanceLabel.TextColor3 = Color3.new(1,1,1)
DistanceLabel.Text = "DISTANCE: 300"
DistanceLabel.TextScaled = true

local Slider = makeButton(
    Menu, "",
    UDim2.new(0,10,0,110),
    UDim2.new(1,-20,0,20)
)

local Fill = Instance.new("Frame")
Fill.Parent = Slider
Fill.Size = UDim2.new(0.263,0,1,0)
Fill.BackgroundColor3 = Color3.fromRGB(40,180,90)

local draggingSlider = false

local function setDistance(x)
    local percent = math.clamp(
        (x-Slider.AbsolutePosition.X)/Slider.AbsoluteSize.X,
        0,1
    )
    AimDistance = math.floor(50+percent*950)
    Fill.Size = UDim2.new(percent,0,1,0)
    DistanceLabel.Text = "DISTANCE: "..AimDistance
end

Slider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingSlider = true
        setDistance(input.Position.X)
    end
end)

UIS.InputChanged:Connect(function(input)
    if draggingSlider then
        setDistance(input.Position.X)
    end
end)

UIS.InputEnded:Connect(function()
    draggingSlider = false
end)

-- FLOATING AIM BUTTON
local AimButton = makeButton(
    GUI, "AIM: OFF",
    UDim2.new(0.7,0,0.65,0),
    UDim2.fromOffset(125,55)
)

local moving = false
local moveInput
local startPosition
local buttonPosition

AimButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        moving = true
        moveInput = input
        startPosition = input.Position
        buttonPosition = AimButton.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if moving and input == moveInput then
        local delta = input.Position-startPosition
        AimButton.Position = UDim2.new(
            buttonPosition.X.Scale,
            buttonPosition.X.Offset+delta.X,
            buttonPosition.Y.Scale,
            buttonPosition.Y.Offset+delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input == moveInput then
        moving = false
    end
end)

AimButton.Activated:Connect(function()
    AimEnabled = not AimEnabled
    AimButton.Text = AimEnabled and "AIM: ON" or "AIM: OFF"
end)

-- ESP UPDATE
RunService.RenderStepped:Connect(function()
    updateESP()
end)

print("MobileScript loaded")
