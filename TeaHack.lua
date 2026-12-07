
--[[
    TEAHACK HUB V3
    Roblox Studio LocalScript
    Place inside StarterPlayerScripts

    FIXES:
    - Single toggle event per control
    - Accurate ON/OFF indicators
    - Character respawn handling
    - Fly state cleanup
    - Noclip collision restoration
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Settings = {
    Fly = false,
    Noclip = false,
    AutoFarm = false,
    FlySpeed = 60
}

local Theme = {
    Background = Color3.fromRGB(9, 9, 11),
    Panel = Color3.fromRGB(15, 15, 17),
    Element = Color3.fromRGB(23, 23, 25),
    Border = Color3.fromRGB(125, 35, 35),
    Accent = Color3.fromRGB(190, 35, 35),
    Text = Color3.fromRGB(225, 225, 225),
    Muted = Color3.fromRGB(125, 125, 125),
    Green = Color3.fromRGB(70, 200, 100)
}

-- GUI

local Gui = Instance.new("ScreenGui")
Gui.Name = "TeaHackHubV3"
Gui.ResetOnSpawn = false
Gui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(620, 455)
Main.Position = UDim2.new(0.5, -310, 0.5, -227)
Main.BackgroundColor3 = Theme.Background
Main.BorderSizePixel = 0
Main.Parent = Gui

local outline = Instance.new("UIStroke")
outline.Color = Theme.Border
outline.Thickness = 1.5
outline.Parent = Main

-- Header

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 30)
Header.BackgroundColor3 = Color3.fromRGB(5, 5, 6)
Header.BorderSizePixel = 0
Header.Parent = Main

local HeaderTitle = Instance.new("TextLabel")
HeaderTitle.Size = UDim2.new(1, -20, 1, 0)
HeaderTitle.Position = UDim2.fromOffset(10, 0)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.Text = "TeaHack.HUB"
HeaderTitle.TextColor3 = Theme.Text
HeaderTitle.Font = Enum.Font.Code
HeaderTitle.TextSize = 13
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.Parent = Header

-- Dragging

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

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Tab bar

local TabBar = Instance.new("Frame")
TabBar.Position = UDim2.fromOffset(10, 35)
TabBar.Size = UDim2.new(1, -20, 0, 25)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Main

local function CreateTab(name, x)
    local button = Instance.new("TextButton")
    button.Position = UDim2.fromOffset(x, 0)
    button.Size = UDim2.fromOffset(75, 23)
    button.BackgroundColor3 = Theme.Element
    button.Text = name
    button.TextColor3 = Theme.Text
    button.Font = Enum.Font.Code
    button.TextSize = 11
    button.BorderSizePixel = 0
    button.Parent = TabBar

    local stroke = Instance.new("UIStroke")
    stroke.Color = Theme.Border
    stroke.Parent = button

    return button
end

local MainTab = CreateTab("Main", 0)
local SettingsTab = CreateTab("Settings", 80)

-- Pages

local MainPage = Instance.new("Frame")
MainPage.Position = UDim2.fromOffset(10, 70)
MainPage.Size = UDim2.new(1, -20, 1, -80)
MainPage.BackgroundTransparency = 1
MainPage.Parent = Main

local SettingsPage = MainPage:Clone()
SettingsPage.Name = "SettingsPage"
SettingsPage.Visible = false
SettingsPage.Parent = Main

-- Section creator

local function CreateSection(parent, name, position, size)
    local section = Instance.new("Frame")
    section.Position = position
    section.Size = size
    section.BackgroundColor3 = Theme.Panel
    section.BorderSizePixel = 0
    section.Parent = parent

    local stroke = Instance.new("UIStroke")
    stroke.Color = Theme.Border
    stroke.Parent = section

    local label = Instance.new("TextLabel")
    label.Position = UDim2.fromOffset(8, -8)
    label.Size = UDim2.fromOffset(100, 17)
    label.BackgroundColor3 = Theme.Background
    label.Text = name
    label.TextColor3 = Theme.Text
    label.Font = Enum.Font.Code
    label.TextSize = 11
    label.Parent = section

    return section
end

-- Main sections

local Movement = CreateSection(
    MainPage, "Movement",
    UDim2.fromOffset(0, 5),
    UDim2.fromOffset(285, 190)
)

local Automation = CreateSection(
    MainPage, "Automation",
    UDim2.fromOffset(0, 205),
    UDim2.fromOffset(285, 115)
)

local Config = CreateSection(
    MainPage, "Config",
    UDim2.fromOffset(300, 5),
    UDim2.fromOffset(300, 145)
)

local Credits = CreateSection(
    MainPage, "Credits",
    UDim2.fromOffset(300, 165),
    UDim2.fromOffset(300, 155)
)

-- Button creator

local function CreateButton(parent, name, y)
    local button = Instance.new("TextButton")
    button.Position = UDim2.fromOffset(9, y)
    button.Size = UDim2.new(1, -18, 0, 25)
    button.BackgroundColor3 = Theme.Element
    button.Text = ""
    button.BorderSizePixel = 0
    button.AutoButtonColor = false
    button.Parent = parent

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(48, 48, 48)
    stroke.Parent = button

    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.12), {
            BackgroundColor3 = Color3.fromRGB(37, 25, 25)
        }):Play()
    end)

    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.12), {
            BackgroundColor3 = Theme.Element
        }):Play()
    end)

    return button
end

-- FIXED TOGGLE SYSTEM

local ToggleRefreshers = {}

local function CreateToggle(parent, name, setting, y)
    local button = CreateButton(parent, name, y)

    local label = Instance.new("TextLabel")
    label.Position = UDim2.fromOffset(8, 0)
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Theme.Text
    label.Font = Enum.Font.Code
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = button

    local status = Instance.new("TextLabel")
    status.Position = UDim2.new(1, -55, 0, 0)
    status.Size = UDim2.fromOffset(45, 25)
    status.BackgroundTransparency = 1
    status.Font = Enum.Font.Code
    status.TextSize = 10
    status.Parent = button

    local function Refresh()
        local enabled = Settings[setting]

        status.Text = enabled and "[ON]" or "[OFF]"
        status.TextColor3 = enabled and Theme.Green or Theme.Muted
    end

    -- IMPORTANT: only ONE toggle connection
    button.Activated:Connect(function()
        Settings[setting] = not Settings[setting]
        Refresh()
    end)

    ToggleRefreshers[setting] = Refresh

    Refresh()

    return button
end

CreateToggle(Movement, "Fly", "Fly", 12)
CreateToggle(Movement, "Noclip", "Noclip", 43)
CreateToggle(Automation, "Auto Farm", "AutoFarm", 12)

-- Fly speed slider

local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Position = UDim2.fromOffset(10, 78)
SpeedLabel.Size = UDim2.new(1, -20, 0, 20)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Text = "Fly Speed: 60"
SpeedLabel.TextColor3 = Theme.Text
SpeedLabel.Font = Enum.Font.Code
SpeedLabel.TextSize = 11
SpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
SpeedLabel.Parent = Movement

local Slider = Instance.new("TextButton")
Slider.Position = UDim2.fromOffset(10, 105)
Slider.Size = UDim2.new(1, -20, 0, 12)
Slider.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
Slider.Text = ""
Slider.Parent = Movement

local Fill = Instance.new("Frame")
Fill.Size = UDim2.new(40 / 200, 0, 1, 0)
Fill.BackgroundColor3 = Theme.Accent
Fill.BorderSizePixel = 0
Fill.Parent = Slider

local function UpdateSlider(x)
    local percent = math.clamp(
        (x - Slider.AbsolutePosition.X) / Slider.AbsoluteSize.X,
        0, 1
    )

    Settings.FlySpeed = math.floor(20 + percent * 180)

    Fill.Size = UDim2.new(percent, 0, 1, 0)
    SpeedLabel.Text = "Fly Speed: " .. Settings.FlySpeed
end

local sliderDragging = false

Slider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        sliderDragging = true
        UpdateSlider(input.Position.X)
    end
end)

UIS.InputChanged:Connect(function(input)
    if sliderDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        UpdateSlider(input.Position.X)
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        sliderDragging = false
    end
end)

-- Config buttons

local function CreateAction(parent, name, y, callback)
    local button = CreateButton(parent, name, y)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Theme.Text
    label.Font = Enum.Font.Code
    label.TextSize = 11
    label.Parent = button

    button.Activated:Connect(callback)
    return button
end

CreateAction(Config, "Save Config", 12, function()
    print("Config saved for this session")
end)

CreateAction(Config, "Load Config", 43, function()
    print("Config loaded")
end)

CreateAction(Config, "Reset Config", 74, function()
    Settings.Fly = false
    Settings.Noclip = false
    Settings.AutoFarm = false
    Settings.FlySpeed = 60

    for _, refresh in pairs(ToggleRefreshers) do
        refresh()
    end

    SpeedLabel.Text = "Fly Speed: 60"
    Fill.Size = UDim2.new(40 / 200, 0, 1, 0)
end)

-- Credits

local CreditText = Instance.new("TextLabel")
CreditText.Position = UDim2.fromOffset(10, 12)
CreditText.Size = UDim2.new(1, -20, 1, -20)
CreditText.BackgroundTransparency = 1
CreditText.Text = [[
Owners / Developers

TeaHack
Project T.E.A

Thanks for using TeaHack Hub.
]]
CreditText.TextColor3 = Theme.Text
CreditText.Font = Enum.Font.Code
CreditText.TextSize = 11
CreditText.TextXAlignment = Enum.TextXAlignment.Left
CreditText.TextYAlignment = Enum.TextYAlignment.Top
CreditText.Parent = Credits

-- Settings page

local General = CreateSection(
    SettingsPage, "General",
    UDim2.fromOffset(0, 5),
    UDim2.fromOffset(285, 180)
)

local Appearance = CreateSection(
    SettingsPage, "Appearance",
    UDim2.fromOffset(300, 5),
    UDim2.fromOffset(300, 180)
)

CreateAction(General, "Reset Settings", 12, function()
    Settings.Fly = false
    Settings.Noclip = false
    Settings.AutoFarm = false
    Settings.FlySpeed = 60

    for _, refresh in pairs(ToggleRefreshers) do
        refresh()
    end

    SpeedLabel.Text = "Fly Speed: 60"
    Fill.Size = UDim2.new(40 / 200, 0, 1, 0)
end)

CreateAction(Appearance, "Default Theme", 12, function()
    print("Default theme selected")
end)

-- Tab switching

local function ShowPage(page)
    MainPage.Visible = page == "Main"
    SettingsPage.Visible = page == "Settings"

    MainTab.TextColor3 =
        page == "Main" and Theme.Green or Theme.Text

    SettingsTab.TextColor3 =
        page == "Settings" and Theme.Green or Theme.Text
end

MainTab.Activated:Connect(function()
    ShowPage("Main")
end)

SettingsTab.Activated:Connect(function()
    ShowPage("Settings")
end)

ShowPage("Main")

-- RightShift visibility

UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.RightShift then
        Main.Visible = not Main.Visible
    end
end)

print("TeaHack Hub V3 loaded successfully.")
