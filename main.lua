local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local ALLOWED_USERS = {
    [11715499385] = true, -- Tu UserId 
[10644363245] = true, -- Tu UserId
[8481774053] = true, -- Tu UserId
}

if not ALLOWED_USERS[LocalPlayer.UserId] then
    return warn("No estás autorizado a usar este script.")
end
-- Configuración
local Config = {
    Enabled = true,
    AimbotKey = Enum.KeyCode.F,
    TargetPart = "Head",
    Smoothness = 0.15,
    MaxDistance = 2000,
    TeamCheck = true,
    WallCheck = true,
    ShowFOV = true,
    FOVRadius = 150,
    FriendList = {},
    VisibleOnly = true,
    -- NUEVO: Aimbot Magnético
    MagneticAim = true,
    MagneticStrength = 0.85,
    Prediction = true,
    StickyLock = true,
    LockAngle = 30,
    ESP = {
        Enabled = true,
        Tracers = true,
        Boxes = true,
        Names = true,
        Distance = true,
        MaxESPDistance = 1000
    }
}

-- Variables
local Target = nil
local Aiming = false
local ToggleAimbot = false
local ESPObjects = {}
local UI = {}

-- Colores tema
local Colors = {
    Background = Color3.fromRGB(20, 20, 25),
    Secondary = Color3.fromRGB(30, 30, 35),
    Accent = Color3.fromRGB(0, 170, 255),
    AccentDark = Color3.fromRGB(0, 120, 200),
    Success = Color3.fromRGB(0, 255, 100),
    Danger = Color3.fromRGB(255, 50, 50),
    Warning = Color3.fromRGB(255, 170, 0),
    Text = Color3.fromRGB(255, 255, 255),
    TextDark = Color3.fromRGB(150, 150, 150),
    Border = Color3.fromRGB(40, 40, 45)
}

-- FOV Circle
local FOVCircle = Drawing.new("Circle")
FOVCircle.Visible = false
FOVCircle.Thickness = 2
FOVCircle.Color = Colors.Accent
FOVCircle.Transparency = 0.8
FOVCircle.Filled = false
FOVCircle.NumSides = 100

-- Función crear UI moderna
local function CreateModernUI()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "BlockSpinPro"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = game.CoreGui
    
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "Main"
    MainFrame.Size = UDim2.new(0, 420, 0, 550)
    MainFrame.Position = UDim2.new(0, 50, 0.5, -275)
    MainFrame.BackgroundColor3 = Colors.Background
    MainFrame.BorderSizePixel = 0
    MainFrame.Active = true
    MainFrame.Draggable = true
    MainFrame.Parent = ScreenGui
    
    local Shadow = Instance.new("ImageLabel")
    Shadow.Name = "Shadow"
    Shadow.Size = UDim2.new(1, 40, 1, 40)
    Shadow.Position = UDim2.new(0, -20, 0, -20)
    Shadow.BackgroundTransparency = 1
    Shadow.Image = "rbxassetid://5554236805"
    Shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
    Shadow.ImageTransparency = 0.6
    Shadow.ScaleType = Enum.ScaleType.Slice
    Shadow.SliceCenter = Rect.new(23, 23, 277, 277)
    Shadow.Parent = MainFrame
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 12)
    Corner.Parent = MainFrame
    
    -- Header
    local Header = Instance.new("Frame")
    Header.Name = "Header"
    Header.Size = UDim2.new(1, 0, 0, 50)
    Header.BackgroundColor3 = Colors.Secondary
    Header.BorderSizePixel = 0
    Header.Parent = MainFrame
    
    local HeaderCorner = Instance.new("UICorner")
    HeaderCorner.CornerRadius = UDim.new(0, 12)
    HeaderCorner.Parent = Header
    
    local HeaderFix = Instance.new("Frame")
    HeaderFix.Size = UDim2.new(1, 0, 0, 25)
    HeaderFix.Position = UDim2.new(0, 0, 0.5, 0)
    HeaderFix.BackgroundColor3 = Colors.Secondary
    HeaderFix.BorderSizePixel = 0
    HeaderFix.Parent = Header
    
    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.Size = UDim2.new(0.6, 0, 1, 0)
    Title.Position = UDim2.new(0, 20, 0, 0)
    Title.Text = "BLOCK SPIN PRO"
    Title.TextColor3 = Colors.Text
    Title.TextSize = 20
    Title.Font = Enum.Font.GothamBold
    Title.BackgroundTransparency = 1
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = Header
    
    local Subtitle = Instance.new("TextLabel")
    Subtitle.Size = UDim2.new(0.6, 0, 0, 20)
    Subtitle.Position = UDim2.new(0, 20, 0.5, 5)
    Subtitle.Text = "Aimbot + ESP | Press F to Toggle"
    Subtitle.TextColor3 = Colors.Accent
    Subtitle.TextSize = 12
    Subtitle.Font = Enum.Font.Gotham
    Subtitle.BackgroundTransparency = 1
    Subtitle.TextXAlignment = Enum.TextXAlignment.Left
    Subtitle.Parent = Header
    
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Name = "Close"
    CloseBtn.Size = UDim2.new(0, 30, 0, 30)
    CloseBtn.Position = UDim2.new(1, -40, 0.5, -15)
    CloseBtn.Text = "×"
    CloseBtn.TextColor3 = Colors.Danger
    CloseBtn.TextSize = 24
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.BackgroundColor3 = Colors.Background
    CloseBtn.AutoButtonColor = false
    CloseBtn.Parent = Header
    
    local CloseCorner = Instance.new("UICorner")
    CloseCorner.CornerRadius = UDim.new(0, 8)
    CloseCorner.Parent = CloseBtn
    
    local MinBtn = Instance.new("TextButton")
    MinBtn.Name = "Minimize"
    MinBtn.Size = UDim2.new(0, 30, 0, 30)
    MinBtn.Position = UDim2.new(1, -75, 0.5, -15)
    MinBtn.Text = "−"
    MinBtn.TextColor3 = Colors.TextDark
    MinBtn.TextSize = 24
    MinBtn.Font = Enum.Font.GothamBold
    MinBtn.BackgroundColor3 = Colors.Background
    MinBtn.AutoButtonColor = false
    MinBtn.Parent = Header
    
    local MinCorner = Instance.new("UICorner")
    MinCorner.CornerRadius = UDim.new(0, 8)
    MinCorner.Parent = MinBtn
    
    -- Tab Container
    local TabContainer = Instance.new("Frame")
    TabContainer.Name = "Tabs"
    TabContainer.Size = UDim2.new(1, -40, 0, 40)
    TabContainer.Position = UDim2.new(0, 20, 0, 60)
    TabContainer.BackgroundColor3 = Colors.Secondary
    TabContainer.BorderSizePixel = 0
    TabContainer.Parent = MainFrame
    
    local TabCorner = Instance.new("UICorner")
    TabCorner.CornerRadius = UDim.new(0, 8)
    TabCorner.Parent = TabContainer
    
    local Tabs = {"Aimbot", "ESP", "Target", "Friends", "Settings"}
    local TabButtons = {}
    local TabFrames = {}
    
    for i, tabName in ipairs(Tabs) do
        local TabBtn = Instance.new("TextButton")
        TabBtn.Name = tabName
        TabBtn.Size = UDim2.new(1/#Tabs, -4, 1, -8)
        TabBtn.Position = UDim2.new((i-1)/#Tabs, 4, 0, 4)
        TabBtn.Text = tabName
        TabBtn.TextColor3 = i == 1 and Colors.Text or Colors.TextDark
        TabBtn.TextSize = 12
        TabBtn.Font = Enum.Font.GothamBold
        TabBtn.BackgroundColor3 = i == 1 and Colors.Accent or Colors.Background
        TabBtn.AutoButtonColor = false
        TabBtn.Parent = TabContainer
        
        local BtnCorner = Instance.new("UICorner")
        BtnCorner.CornerRadius = UDim.new(0, 6)
        BtnCorner.Parent = TabBtn
        
        TabButtons[tabName] = TabBtn
        
        local TabFrame = Instance.new("ScrollingFrame")
        TabFrame.Name = tabName.."Frame"
        TabFrame.Size = UDim2.new(1, -40, 1, -120)
        TabFrame.Position = UDim2.new(0, 20, 0, 110)
        TabFrame.BackgroundTransparency = 1
        TabFrame.BorderSizePixel = 0
        TabFrame.ScrollBarThickness = 4
        TabFrame.ScrollBarImageColor3 = Colors.Accent
        TabFrame.Visible = i == 1
        TabFrame.CanvasSize = UDim2.new(0, 0, 0, 600)
        TabFrame.Parent = MainFrame
        
        TabFrames[tabName] = TabFrame
    end
    
    -- Status Bar
    local StatusBar = Instance.new("Frame")
    StatusBar.Name = "Status"
    StatusBar.Size = UDim2.new(1, -40, 0, 30)
    StatusBar.Position = UDim2.new(0, 20, 1, -40)
    StatusBar.BackgroundColor3 = Colors.Secondary
    StatusBar.BorderSizePixel = 0
    StatusBar.Parent = MainFrame
    
    local StatusCorner = Instance.new("UICorner")
    StatusCorner.CornerRadius = UDim.new(0, 6)
    StatusCorner.Parent = StatusBar
    
    local StatusText = Instance.new("TextLabel")
    StatusText.Name = "StatusText"
    StatusText.Size = UDim2.new(1, -20, 1, 0)
    StatusText.Position = UDim2.new(0, 10, 0, 0)
    StatusText.Text = "● Press F to Toggle Aimbot"
    StatusText.TextColor3 = Colors.TextDark
    StatusText.TextSize = 12
    StatusText.Font = Enum.Font.Gotham
    StatusText.BackgroundTransparency = 1
    StatusText.TextXAlignment = Enum.TextXAlignment.Left
    StatusText.Parent = StatusBar
    
    local KeybindText = Instance.new("TextLabel")
    KeybindText.Size = UDim2.new(0, 150, 1, 0)
    KeybindText.Position = UDim2.new(1, -160, 0, 0)
    KeybindText.Text = "F: Toggle"
    KeybindText.TextColor3 = Colors.TextDark
    KeybindText.TextSize = 11
    KeybindText.Font = Enum.Font.Gotham
    KeybindText.BackgroundTransparency = 1
    KeybindText.TextXAlignment = Enum.TextXAlignment.Right
    KeybindText.Parent = StatusBar
    
    UI = {
        ScreenGui = ScreenGui,
        MainFrame = MainFrame,
        TabButtons = TabButtons,
        TabFrames = TabFrames,
        StatusText = StatusText,
        CloseBtn = CloseBtn,
        MinBtn = MinBtn
    }
    
    return UI
end

-- UI Components
local function CreateToggle(parent, text, default, callback, pos)
    local ToggleFrame = Instance.new("Frame")
    ToggleFrame.Size = UDim2.new(1, 0, 0, 50)
    ToggleFrame.Position = pos
    ToggleFrame.BackgroundTransparency = 1
    ToggleFrame.Parent = parent
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.Text = text
    Label.TextColor3 = Colors.Text
    Label.TextSize = 14
    Label.Font = Enum.Font.Gotham
    Label.BackgroundTransparency = 1
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = ToggleFrame
    
    local Switch = Instance.new("Frame")
    Switch.Size = UDim2.new(0, 50, 0, 26)
    Switch.Position = UDim2.new(1, -50, 0.5, -13)
    Switch.BackgroundColor3 = default and Colors.Success or Colors.Danger
    Switch.BorderSizePixel = 0
    Switch.Parent = ToggleFrame
    
    local SwitchCorner = Instance.new("UICorner")
    SwitchCorner.CornerRadius = UDim.new(1, 0)
    SwitchCorner.Parent = Switch
    
    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 22, 0, 22)
    Knob.Position = default and UDim2.new(1, -24, 0, 2) or UDim2.new(0, 2, 0, 2)
    Knob.BackgroundColor3 = Colors.Text
    Knob.BorderSizePixel = 0
    Knob.Parent = Switch
    
    local KnobCorner = Instance.new("UICorner")
    KnobCorner.CornerRadius = UDim.new(1, 0)
    KnobCorner.Parent = Knob
    
    local enabled = default
    
    local function Toggle()
        enabled = not enabled
        local targetPos = enabled and UDim2.new(1, -24, 0, 2) or UDim2.new(0, 2, 0, 2)
        local targetColor = enabled and Colors.Success or Colors.Danger
        
        TweenService:Create(Knob, TweenInfo.new(0.2), {Position = targetPos}):Play()
        TweenService:Create(Switch, TweenInfo.new(0.2), {BackgroundColor3 = targetColor}):Play()
        
        if callback then callback(enabled) end
    end
    
    Switch.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            Toggle()
        end
    end)
    
    return ToggleFrame, Toggle
end

local function CreateSlider(parent, text, min, max, default, callback, pos)
    local SliderFrame = Instance.new("Frame")
    SliderFrame.Size = UDim2.new(1, 0, 0, 60)
    SliderFrame.Position = pos
    SliderFrame.BackgroundTransparency = 1
    SliderFrame.Parent = parent
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.7, 0, 0, 20)
    Label.Text = text
    Label.TextColor3 = Colors.Text
    Label.TextSize = 14
    Label.Font = Enum.Font.Gotham
    Label.BackgroundTransparency = 1
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = SliderFrame
    
    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Size = UDim2.new(0.3, 0, 0, 20)
    ValueLabel.Position = UDim2.new(0.7, 0, 0, 0)
    ValueLabel.Text = tostring(default)
    ValueLabel.TextColor3 = Colors.Accent
    ValueLabel.TextSize = 14
    ValueLabel.Font = Enum.Font.GothamBold
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
    ValueLabel.Parent = SliderFrame
    
    local Track = Instance.new("Frame")
    Track.Size = UDim2.new(1, 0, 0, 6)
    Track.Position = UDim2.new(0, 0, 0, 35)
    Track.BackgroundColor3 = Colors.Secondary
    Track.BorderSizePixel = 0
    Track.Parent = SliderFrame
    
    local TrackCorner = Instance.new("UICorner")
    TrackCorner.CornerRadius = UDim.new(1, 0)
    TrackCorner.Parent = Track
    
    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    Fill.BackgroundColor3 = Colors.Accent
    Fill.BorderSizePixel = 0
    Fill.Parent = Track
    
    local FillCorner = Instance.new("UICorner")
    FillCorner.CornerRadius = UDim.new(1, 0)
    FillCorner.Parent = Fill
    
    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 16, 0, 16)
    Knob.Position = UDim2.new((default - min) / (max - min), -8, 0.5, -8)
    Knob.BackgroundColor3 = Colors.Text
    Knob.BorderSizePixel = 0
    Knob.Parent = Track
    
    local KnobCorner = Instance.new("UICorner")
    KnobCorner.CornerRadius = UDim.new(1, 0)
    KnobCorner.Parent = Knob
    
    local dragging = false
    
    local function Update(input)
        local pos = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
        local value = math.floor(min + (max - min) * pos)
        
        Fill.Size = UDim2.new(pos, 0, 1, 0)
        Knob.Position = UDim2.new(pos, -8, 0.5, -8)
        ValueLabel.Text = tostring(value)
        
        if callback then callback(value) end
    end
    
    Knob.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
        end
    end)
    
    Track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            Update(input)
            dragging = true
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            Update(input)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    return SliderFrame
end

local function CreateSelector(parent, options, default, callback, pos)
    local SelectorFrame = Instance.new("Frame")
    SelectorFrame.Size = UDim2.new(1, 0, 0, 70)
    SelectorFrame.Position = pos
    SelectorFrame.BackgroundTransparency = 1
    SelectorFrame.Parent = parent
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, 0, 0, 20)
    Label.Text = "Target Body Part"
    Label.TextColor3 = Colors.Text
    Label.TextSize = 14
    Label.Font = Enum.Font.Gotham
    Label.BackgroundTransparency = 1
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = SelectorFrame
    
    local ButtonContainer = Instance.new("Frame")
    ButtonContainer.Size = UDim2.new(1, 0, 0, 40)
    ButtonContainer.Position = UDim2.new(0, 0, 0, 25)
    ButtonContainer.BackgroundColor3 = Colors.Secondary
    ButtonContainer.BorderSizePixel = 0
    ButtonContainer.Parent = SelectorFrame
    
    local ContainerCorner = Instance.new("UICorner")
    ContainerCorner.CornerRadius = UDim.new(0, 8)
    ContainerCorner.Parent = ButtonContainer
    
    local selected = default
    
    for i, option in ipairs(options) do
        local Btn = Instance.new("TextButton")
        Btn.Size = UDim2.new(1/#options, -4, 1, -8)
        Btn.Position = UDim2.new((i-1)/#options, 4, 0, 4)
        Btn.Text = option:upper()
        Btn.TextColor3 = option == default and Colors.Text or Colors.TextDark
        Btn.TextSize = 12
        Btn.Font = Enum.Font.GothamBold
        Btn.BackgroundColor3 = option == default and Colors.Accent or Colors.Background
        Btn.AutoButtonColor = false
        Btn.Parent = ButtonContainer
        
        local BtnCorner = Instance.new("UICorner")
        BtnCorner.CornerRadius = UDim.new(0, 6)
        BtnCorner.Parent = Btn
        
        Btn.MouseButton1Click:Connect(function()
            selected = option
            for _, child in ipairs(ButtonContainer:GetChildren()) do
                if child:IsA("TextButton") then
                    child.BackgroundColor3 = Colors.Background
                    child.TextColor3 = Colors.TextDark
                end
            end
            Btn.BackgroundColor3 = Colors.Accent
            Btn.TextColor3 = Colors.Text
            if callback then callback(option) end
        end)
    end
    
    return SelectorFrame
end

-- Inicializar UI
local UI = CreateModernUI()

-- TAB AIMBOT
CreateToggle(UI.TabFrames["Aimbot"], "Enable Aimbot", Config.Enabled, function(v) 
    Config.Enabled = v 
    if not v then
        ToggleAimbot = false
        Aiming = false
    end
end, UDim2.new(0, 0, 0, 0))

CreateToggle(UI.TabFrames["Aimbot"], "Team Check", Config.TeamCheck, function(v) 
    Config.TeamCheck = v 
end, UDim2.new(0, 0, 0, 60))

CreateToggle(UI.TabFrames["Aimbot"], "Wall Check", Config.WallCheck, function(v) 
    Config.WallCheck = v 
end, UDim2.new(0, 0, 0, 120))

CreateToggle(UI.TabFrames["Aimbot"], "Show FOV Circle", Config.ShowFOV, function(v) 
    Config.ShowFOV = v 
end, UDim2.new(0, 0, 0, 180))

CreateSlider(UI.TabFrames["Aimbot"], "FOV Radius", 50, 400, Config.FOVRadius, function(v)
    Config.FOVRadius = v
end, UDim2.new(0, 0, 0, 240))

CreateSlider(UI.TabFrames["Aimbot"], "Smoothness", 1, 50, math.floor(Config.Smoothness * 100), function(v)
    Config.Smoothness = v / 100
end, UDim2.new(0, 0, 0, 310))

-- NUEVOS CONTROLES MAGNÉTICOS
CreateToggle(UI.TabFrames["Aimbot"], "Magnetic Aim (Strong)", Config.MagneticAim, function(v) 
    Config.MagneticAim = v 
end, UDim2.new(0, 0, 0, 380))

CreateSlider(UI.TabFrames["Aimbot"], "Magnetic Strength", 10, 98, math.floor(Config.MagneticStrength * 100), function(v)
    Config.MagneticStrength = v / 100
end, UDim2.new(0, 0, 0, 440))

CreateToggle(UI.TabFrames["Aimbot"], "Prediction", Config.Prediction, function(v) 
    Config.Prediction = v 
end, UDim2.new(0, 0, 0, 510))

CreateToggle(UI.TabFrames["Aimbot"], "Sticky Lock", Config.StickyLock, function(v) 
    Config.StickyLock = v 
end, UDim2.new(0, 0, 0, 570))

-- TAB ESP
CreateToggle(UI.TabFrames["ESP"], "Enable ESP", Config.ESP.Enabled, function(v)
    Config.ESP.Enabled = v
end, UDim2.new(0, 0, 0, 0))

CreateToggle(UI.TabFrames["ESP"], "Show Tracers", Config.ESP.Tracers, function(v)
    Config.ESP.Tracers = v
end, UDim2.new(0, 0, 0, 60))

CreateToggle(UI.TabFrames["ESP"], "Show Boxes", Config.ESP.Boxes, function(v)
    Config.ESP.Boxes = v
end, UDim2.new(0, 0, 0, 120))

CreateToggle(UI.TabFrames["ESP"], "Show Names", Config.ESP.Names, function(v)
    Config.ESP.Names = v
end, UDim2.new(0, 0, 0, 180))

CreateToggle(UI.TabFrames["ESP"], "Show Distance", Config.ESP.Distance, function(v)
    Config.ESP.Distance = v
end, UDim2.new(0, 0, 0, 240))

CreateSlider(UI.TabFrames["ESP"], "Max ESP Distance", 100, 2000, Config.ESP.MaxESPDistance, function(v)
    Config.ESP.MaxESPDistance = v
end, UDim2.new(0, 0, 0, 310))

-- TAB TARGET
CreateSelector(UI.TabFrames["Target"], {"Head", "Chest", "Random"}, "Head", function(part)
    if part == "Random" then
        Config.TargetPart = math.random() > 0.5 and "Head" or "UpperTorso"
    else
        Config.TargetPart = part == "Chest" and "UpperTorso" or part
    end
end, UDim2.new(0, 0, 0, 0))

CreateSlider(UI.TabFrames["Target"], "Max Distance", 100, 1000, Config.MaxDistance, function(v)
    Config.MaxDistance = v
end, UDim2.new(0, 0, 0, 90))

-- TAB FRIENDS
local FriendsListFrame = Instance.new("Frame")
FriendsListFrame.Size = UDim2.new(1, 0, 0, 300)
FriendsListFrame.Position = UDim2.new(0, 0, 0, 0)
FriendsListFrame.BackgroundColor3 = Colors.Secondary
FriendsListFrame.BorderSizePixel = 0
FriendsListFrame.Parent = UI.TabFrames["Friends"]

local FriendsCorner = Instance.new("UICorner")
FriendsCorner.CornerRadius = UDim.new(0, 8)
FriendsCorner.Parent = FriendsListFrame

local FriendsLabel = Instance.new("TextLabel")
FriendsLabel.Size = UDim2.new(1, -20, 0, 25)
FriendsLabel.Position = UDim2.new(0, 10, 0, 5)
FriendsLabel.Text = "PLAYERS IN SERVER"
FriendsLabel.TextColor3 = Colors.Accent
FriendsLabel.TextSize = 12
FriendsLabel.Font = Enum.Font.GothamBold
FriendsLabel.BackgroundTransparency = 1
FriendsLabel.TextXAlignment = Enum.TextXAlignment.Left
FriendsLabel.Parent = FriendsListFrame

local FriendsScroll = Instance.new("ScrollingFrame")
FriendsScroll.Size = UDim2.new(1, -20, 1, -35)
FriendsScroll.Position = UDim2.new(0, 10, 0, 30)
FriendsScroll.BackgroundColor3 = Colors.Background
FriendsScroll.BorderSizePixel = 0
FriendsScroll.ScrollBarThickness = 4
FriendsScroll.ScrollBarImageColor3 = Colors.Accent
FriendsScroll.Parent = FriendsListFrame

local ScrollCorner = Instance.new("UICorner")
ScrollCorner.CornerRadius = UDim.new(0, 6)
ScrollCorner.Parent = FriendsScroll

local function UpdateFriendsList()
    for _, child in ipairs(FriendsScroll:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    
    local yPos = 5
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local isFriend = table.find(Config.FriendList, player.Name) ~= nil
            
            local Btn = Instance.new("TextButton")
            Btn.Size = UDim2.new(1, -10, 0, 35)
            Btn.Position = UDim2.new(0, 5, 0, yPos)
            Btn.Text = "  " .. player.Name .. (isFriend and "  [FRIEND]" or "")
            Btn.TextColor3 = isFriend and Colors.Success or Colors.Text
            Btn.TextSize = 13
            Btn.Font = Enum.Font.Gotham
            Btn.BackgroundColor3 = isFriend and Color3.fromRGB(0, 60, 30) or Colors.Secondary
            Btn.AutoButtonColor = false
            Btn.TextXAlignment = Enum.TextXAlignment.Left
            Btn.Parent = FriendsScroll
            
            local BtnCorner = Instance.new("UICorner")
            BtnCorner.CornerRadius = UDim.new(0, 6)
            BtnCorner.Parent = Btn
            
            Btn.MouseEnter:Connect(function()
                TweenService:Create(Btn, TweenInfo.new(0.2), {BackgroundColor3 = isFriend and Color3.fromRGB(0, 80, 40) or Color3.fromRGB(50, 50, 55)}):Play()
            end)
            
            Btn.MouseLeave:Connect(function()
                TweenService:Create(Btn, TweenInfo.new(0.2), {BackgroundColor3 = isFriend and Color3.fromRGB(0, 60, 30) or Colors.Secondary}):Play()
            end)
            
            Btn.MouseButton1Click:Connect(function()
                if isFriend then
                    for i, name in ipairs(Config.FriendList) do
                        if name == player.Name then
                            table.remove(Config.FriendList, i)
                            break
                        end
                    end
                else
                    table.insert(Config.FriendList, player.Name)
                end
                UpdateFriendsList()
            end)
            
            yPos = yPos + 40
        end
    end
    
    FriendsScroll.CanvasSize = UDim2.new(0, 0, 0, yPos)
end

Players.PlayerAdded:Connect(UpdateFriendsList)
Players.PlayerRemoving:Connect(UpdateFriendsList)

-- TAB SETTINGS
local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(1, -20, 0, 350)
InfoLabel.Position = UDim2.new(0, 10, 0, 10)
InfoLabel.Text = [[BLOCK SPIN PRO v2.0 - MAGNETIC

Controls:
• F - Toggle Aimbot ON/OFF
• Drag Header - Move Menu

Magnetic Features:
• Magnetic Aim - Strong sticky aim
• Prediction - Tracks moving targets
• Sticky Lock - Won't switch targets easily

ESP Colors:
• Green = Current Target
• Blue = Enemy
• Orange = Friend]]
InfoLabel.TextColor3 = Colors.Text
InfoLabel.TextSize = 13
InfoLabel.Font = Enum.Font.Gotham
InfoLabel.BackgroundTransparency = 1
InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
InfoLabel.TextYAlignment = Enum.TextYAlignment.Top
InfoLabel.Parent = UI.TabFrames["Settings"]

-- Cambiar tabs
for name, btn in pairs(UI.TabButtons) do
    btn.MouseButton1Click:Connect(function()
        for _, b in pairs(UI.TabButtons) do
            b.BackgroundColor3 = Colors.Background
            b.TextColor3 = Colors.TextDark
        end
        for _, f in pairs(UI.TabFrames) do
            f.Visible = false
        end
        
        btn.BackgroundColor3 = Colors.Accent
        btn.TextColor3 = Colors.Text
        UI.TabFrames[name].Visible = true
        
        if name == "Friends" then
            UpdateFriendsList()
        end
    end)
end

-- Cerrar y minimizar
UI.CloseBtn.MouseButton1Click:Connect(function()
    UI.ScreenGui:Destroy()
    FOVCircle:Remove()
    for _, obj in pairs(ESPObjects) do
        for _, drawing in pairs(obj) do
            if drawing and drawing.Remove then
                drawing:Remove()
            end
        end
    end
end)

local minimized = false
UI.MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    UI.MainFrame:TweenSize(
        minimized and UDim2.new(0, 420, 0, 50) or UDim2.new(0, 420, 0, 550),
        Enum.EasingDirection.Out,
        Enum.EasingStyle.Quad,
        0.3,
        true
    )
    UI.MinBtn.Text = minimized and "+" or "−"
end)

-- ESP FUNCTIONS
local function CreateESPObject(player)
    if ESPObjects[player] then return end
    
    local objects = {
        Box = Drawing.new("Square"),
        Tracer = Drawing.new("Line"),
        Name = Drawing.new("Text"),
        Distance = Drawing.new("Text")
    }
    
    objects.Box.Visible = false
    objects.Box.Thickness = 2
    objects.Box.Filled = false
    objects.Box.Transparency = 1
    
    objects.Tracer.Visible = false
    objects.Tracer.Thickness = 1
    objects.Tracer.Transparency = 0.8
    
    objects.Name.Visible = false
    objects.Name.Size = 14
    objects.Name.Center = true
    objects.Name.Outline = true
    objects.Name.Font = 2
    
    objects.Distance.Visible = false
    objects.Distance.Size = 13
    objects.Distance.Center = true
    objects.Distance.Outline = true
    objects.Distance.Font = 2
    
    ESPObjects[player] = objects
end

local function RemoveESPObject(player)
    if ESPObjects[player] then
        for _, obj in pairs(ESPObjects[player]) do
            if obj and obj.Remove then
                obj:Remove()
            end
        end
        ESPObjects[player] = nil
    end
end

local function UpdateESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if not ESPObjects[player] then
                CreateESPObject(player)
            end
            
            local objects = ESPObjects[player]
            local character = player.Character
            local isFriend = table.find(Config.FriendList, player.Name) ~= nil
            
            if Config.ESP.Enabled and character and character:FindFirstChild("HumanoidRootPart") and character:FindFirstChild("Humanoid") then
                local hrp = character.HumanoidRootPart
                local head = character:FindFirstChild("Head")
                local humanoid = character.Humanoid
                
                local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                local distance = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")) and 
                    (LocalPlayer.Character.HumanoidRootPart.Position - hrp.Position).Magnitude or 0
                
                if onScreen and distance <= Config.ESP.MaxESPDistance then
                    local isTarget = (Target == player)
                    local color = isTarget and Colors.Success or (isFriend and Colors.Warning or Colors.Accent)
                    
                    local headPos = head and Camera:WorldToViewportPoint(head.Position) or pos
                    local rootPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
                    
                    local boxHeight = math.abs(rootPos.Y - headPos.Y) * 1.2
                    local boxWidth = boxHeight * 0.6
                    local boxPos = Vector2.new(pos.X - boxWidth/2, headPos.Y - boxHeight * 0.1)
                    
                    if Config.ESP.Boxes then
                        objects.Box.Visible = true
                        objects.Box.Size = Vector2.new(boxWidth, boxHeight)
                        objects.Box.Position = boxPos
                        objects.Box.Color = color
                    else
                        objects.Box.Visible = false
                    end
                    
                    if Config.ESP.Tracers then
                        objects.Tracer.Visible = true
                        objects.Tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                        objects.Tracer.To = Vector2.new(pos.X, pos.Y + boxHeight/2)
                        objects.Tracer.Color = color
                    else
                        objects.Tracer.Visible = false
                    end
                    
                    if Config.ESP.Names then
                        objects.Name.Visible = true
                        objects.Name.Position = Vector2.new(pos.X, boxPos.Y - 18)
                        objects.Name.Text = player.Name .. (isFriend and " [FRIEND]" or "") .. (isTarget and " [TARGET]" or "")
                        objects.Name.Color = color
                    else
                        objects.Name.Visible = false
                    end
                    
                    if Config.ESP.Distance then
                        objects.Distance.Visible = true
                        objects.Distance.Position = Vector2.new(pos.X, boxPos.Y + boxHeight + 2)
                        objects.Distance.Text = math.floor(distance) .. "m"
                        objects.Distance.Color = Colors.Text
                    else
                        objects.Distance.Visible = false
                    end
                else
                    for _, obj in pairs(objects) do
                        obj.Visible = false
                    end
                end
            else
                for _, obj in pairs(objects) do
                    obj.Visible = false
                end
            end
        end
    end
end

Players.PlayerRemoving:Connect(RemoveESPObject)

-- AIMBOT FUNCTIONS - MAGNÉTICO
local function GetTargetPart(character)
    if not character then return nil end
    
    if Config.TargetPart == "Head" then
        return character:FindFirstChild("Head") 
            or character:FindFirstChild("UpperTorso")
            or character:FindFirstChild("HumanoidRootPart")
    else
        return character:FindFirstChild("UpperTorso") 
            or character:FindFirstChild("Torso")
            or character:FindFirstChild("HumanoidRootPart")
    end
end

local function IsFriend(player)
    return table.find(Config.FriendList, player.Name) ~= nil
end

local function IsVisible(targetPart)
    if not Config.WallCheck then return true end
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("Head") then return false end
    
    local origin = LocalPlayer.Character.Head.Position
    local destination = targetPart.Position
    local direction = (destination - origin).Unit
    local distance = (destination - origin).Magnitude
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character}
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    
    local result = workspace:Raycast(origin, direction * distance, raycastParams)
    
    if result then
        local hitModel = result.Instance:FindFirstAncestorOfClass("Model")
        if hitModel and hitModel:FindFirstChild("Humanoid") then
            local hitPlayer = Players:GetPlayerFromCharacter(hitModel)
            if hitPlayer then
                return true
            end
        end
        return false
    end
    
    return true
end

local function IsValidTarget(player)
    if player == LocalPlayer then return false end
    if not player.Character then return false end
    if IsFriend(player) then return false end
    
    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return false end
    
    if Config.TeamCheck and player.Team == LocalPlayer.Team then
        return false
    end
    
    if Config.WallCheck then
        local targetPart = GetTargetPart(player.Character)
        if targetPart and not IsVisible(targetPart) then
            return false
        end
    end
    
    return true
end

-- STICKY LOCK: No cambia de target fácilmente
local function GetClosestPlayer()
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    
    -- Sticky Lock: Mantener target actual si sigue válido
    if Config.StickyLock and Target and IsValidTarget(Target) then
        local targetPart = GetTargetPart(Target.Character)
        if targetPart then
            local pos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
            if onScreen then
                local distFromCenter = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                -- Tolerancia aumentada para sticky lock
                if distFromCenter <= (Config.FOVRadius + Config.LockAngle) then
                    if not Config.WallCheck or IsVisible(targetPart) then
                        return Target
                    end
                end
            end
        end
    end
    
    -- Buscar nuevo target
    local closest = nil
    local shortestDist = math.huge
    
    for _, player in ipairs(Players:GetPlayers()) do
        if IsValidTarget(player) then
            local targetPart = GetTargetPart(player.Character)
            if targetPart then
                local pos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                if onScreen then
                    local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    
                    if dist <= Config.FOVRadius then
                        local worldDist = (LocalPlayer.Character.HumanoidRootPart.Position - targetPart.Position).Magnitude
                        if worldDist <= Config.MaxDistance and dist < shortestDist then
                            closest = player
                            shortestDist = dist
                        end
                    end
                end
            end
        end
    end
    
    return closest
end

-- AIMBOT MAGNÉTICO CON PREDICCIÓN
local function AimAt(targetPos, targetVelocity)
    local current = Camera.CFrame
    
    -- PREDICCIÓN: Calcular posición futura
    if Config.Prediction and targetVelocity then
        local distance = (targetPos - current.Position).Magnitude
        local predictionFactor = math.clamp(distance / 100, 0.5, 2.0)
        targetPos = targetPos + (targetVelocity * 0.05 * predictionFactor)
    end
    
    local targetDir = (targetPos - current.Position).Unit
    local targetCF = CFrame.new(current.Position, current.Position + targetDir)
    
    -- AIMBOT MAGNÉTICO FUERTE
    if Config.MagneticAim then
        local strength = math.clamp(Config.MagneticStrength, 0.1, 0.98)
        
        -- Aumentar fuerza cuando está locked en un target
        if Target and Config.StickyLock then
            strength = math.min(strength * 1.2, 0.98)
        end
        
        -- Interpolación suave pero fuerte
        Camera.CFrame = current:Lerp(targetCF, strength)
    else
        Camera.CFrame = current:Lerp(targetCF, Config.Smoothness)
    end
end

-- Input handling
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Config.AimbotKey then
        ToggleAimbot = not ToggleAimbot
        
        if ToggleAimbot and Config.Enabled then
            Aiming = true
            UI.StatusText.Text = "● Aimbot: ON"
            UI.StatusText.TextColor3 = Colors.Success
        else
            Aiming = false
            Target = nil
            UI.StatusText.Text = "● Aimbot: OFF"
            UI.StatusText.TextColor3 = Colors.Danger
        end
    end
end)

-- Main loop
RunService.RenderStepped:Connect(function()
    UpdateESP()
    
    FOVCircle.Visible = Config.ShowFOV and Config.Enabled
    FOVCircle.Radius = Config.FOVRadius
    FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    
    if Config.Enabled and ToggleAimbot and Aiming then
        local newTarget = GetClosestPlayer()
        
        if newTarget and newTarget.Character then
            -- Cambio de target
            if Target ~= newTarget then
                Target = newTarget
            end
            
            local part = GetTargetPart(Target.Character)
            if part then
                -- Obtener velocidad para predicción
                local velocity = Vector3.new(0, 0, 0)
                if Target.Character:FindFirstChild("HumanoidRootPart") then
                    velocity = Target.Character.HumanoidRootPart.Velocity
                end
                
                -- AIMBOT MAGNÉTICO
                AimAt(part.Position, velocity)
                
                FOVCircle.Color = Colors.Success
                
                local distance = 0
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    distance = (LocalPlayer.Character.HumanoidRootPart.Position - part.Position).Magnitude
                end
                
                local strength = math.floor(Config.MagneticStrength * 100)
                UI.StatusText.Text = "● LOCKED: " .. Target.Name .. " | " .. math.floor(distance) .. "m | " .. strength .. "%"
                UI.StatusText.TextColor3 = Colors.Success
            end
        else
            Target = nil
            FOVCircle.Color = Colors.Warning
            UI.StatusText.Text = "● Aimbot: ON - Searching..."
            UI.StatusText.TextColor3 = Colors.Warning
        end
    else
        Target = nil
        FOVCircle.Color = Colors.Accent
        if Config.Enabled then
            UI.StatusText.Text = ToggleAimbot and "● Aimbot: READY" or "● Aimbot: OFF (Press F)"
            UI.StatusText.TextColor3 = ToggleAimbot and Colors.Success or Colors.TextDark
        end
    end
end)
