-- Оптимизированный скрипт: KFC Menu + Targeted Murderer Aimlock + Fast Coin Farm + Roles + Shaders + Fly
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Защита от дубликатов
if CoreGui:FindFirstChild("kfs") then
    CoreGui.kfs:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "kfs"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

-- ========================================================
-- ВСТРОЕННЫЙ КРУГ ДЛЯ АИМА (DRAWING API)
-- ========================================================

local AimCircle = Drawing.new("Circle")
AimCircle.Thickness = 1.5
AimCircle.Color = Color3.fromRGB(255, 50, 50)
AimCircle.Filled = false
AimCircle.Transparency = 0.8
AimCircle.NumSides = 64
AimCircle.Visible = false

local aimEnabled = false
local fovRadius = 150 -- Фиксированный радиус FOV

-- ========================================================
-- ВЕРХНИЙ ИНДИКАТОР FPS И PING
-- ========================================================

local StatsFrame = Instance.new("Frame")
StatsFrame.Name = "StatsFrame"
StatsFrame.Parent = ScreenGui
StatsFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
StatsFrame.BackgroundTransparency = 0.15
StatsFrame.Position = UDim2.new(0.5, -90, 0, 10)
StatsFrame.Size = UDim2.new(0, 180, 0, 30)
StatsFrame.Active = true
StatsFrame.Draggable = true

local StatsCorner = Instance.new("UICorner")
StatsCorner.CornerRadius = UDim.new(0, 8)
StatsCorner.Parent = StatsFrame

local StatsStroke = Instance.new("UIStroke")
StatsStroke.Parent = StatsFrame
StatsStroke.Color = Color3.fromRGB(255, 50, 50)
StatsStroke.Thickness = 1.5
StatsStroke.Transparency = 0.3

local StatsText = Instance.new("TextLabel")
StatsText.Parent = StatsFrame
StatsText.BackgroundTransparency = 1
StatsText.Size = UDim2.new(1, 0, 1, 0)
StatsText.Font = Enum.Font.GothamBold
StatsText.Text = "FPS: -- | PING: --ms"
StatsText.TextColor3 = Color3.fromRGB(240, 240, 240)
StatsText.TextSize = 12

local frameCount = 0
local lastTime = os.clock()

RunService.RenderStepped:Connect(function()
    frameCount = frameCount + 1
    local currentTime = os.clock()
    
    if currentTime - lastTime >= 1 then
        local fps = math.floor(frameCount / (currentTime - lastTime))
        local ping = 0
        pcall(function()
            ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        
        StatsText.Text = string.format("FPS: %d  |  PING: %d ms", fps, ping)
        
        frameCount = 0
        lastTime = currentTime
    end
end)

-- ========================================================
-- ПЕРЕДВИГАЕМАЯ КНОПКА «KILL ALL»
-- ========================================================

local KillAllGuiBtn = Instance.new("TextButton")
KillAllGuiBtn.Name = "KillAllActionButton"
KillAllGuiBtn.Parent = ScreenGui
KillAllGuiBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
KillAllGuiBtn.BackgroundTransparency = 0.1
KillAllGuiBtn.Position = UDim2.new(0.5, -60, 0.8, 0)
KillAllGuiBtn.Size = UDim2.new(0, 120, 0, 45)
KillAllGuiBtn.Font = Enum.Font.GothamBold
KillAllGuiBtn.Text = "KILL ALL 🔥"
KillAllGuiBtn.TextColor3 = Color3.fromRGB(255, 50, 50)
KillAllGuiBtn.TextSize = 14
KillAllGuiBtn.Visible = false
KillAllGuiBtn.Active = true
KillAllGuiBtn.Draggable = true

local KillAllCorner = Instance.new("UICorner")
KillAllCorner.CornerRadius = UDim.new(0, 10)
KillAllCorner.Parent = KillAllGuiBtn

local KillAllStroke = Instance.new("UIStroke")
KillAllStroke.Parent = KillAllGuiBtn
KillAllStroke.Color = Color3.fromRGB(255, 0, 0)
KillAllStroke.Thickness = 2
KillAllStroke.Transparency = 0.2

local isExecutingKillAll = false
local function ExecuteKillAll()
    if isExecutingKillAll then return end
    isExecutingKillAll = true
    
    local myChar = LocalPlayer.Character
    if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then 
        isExecutingKillAll = false
        return 
    end

    local weapon = myChar:FindFirstChildOfClass("Tool") 
        or (LocalPlayer:FindFirstChild("Backpack") and LocalPlayer.Backpack:FindFirstChildOfClass("Tool"))

    if weapon and weapon.Parent ~= myChar then
        myChar.Humanoid:EquipTool(weapon)
        task.wait(0.1)
    end

    local originalPos = myChar.HumanoidRootPart.CFrame

    for _, targetPlayer in ipairs(Players:GetPlayers()) do
        if targetPlayer ~= LocalPlayer and targetPlayer.Character then
            local targetRoot = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
            local targetHumanoid = targetPlayer.Character:FindFirstChildOfClass("Humanoid")

            if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
                myChar.HumanoidRootPart.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 2)
                task.wait(0.08)

                if weapon then
                    weapon:Activate()
                    local shootRemote = weapon:FindFirstChild("Shoot") 
                        or weapon:FindFirstChild("ShootGun") 
                        or weapon:FindFirstChild("ServerShoot")
                        or weapon:FindFirstChild("Stab")
                        or ReplicatedStorage:FindFirstChild("Shoot", true)

                    if shootRemote and shootRemote:IsA("RemoteEvent") then
                        pcall(function() shootRemote:FireServer(targetRoot.Position, targetRoot.Position) end)
                    end
                end
                task.wait(0.08)
            end
        end
    end

    myChar.HumanoidRootPart.CFrame = originalPos
    isExecutingKillAll = false
end

KillAllGuiBtn.MouseButton1Click:Connect(ExecuteKillAll)

-- ========================================================
-- ГЛАВНОЕ ОКНО МЕНЮ И ФОНОВОЕ ИЗОБРАЖЕНИЕ
-- ========================================================

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.BackgroundTransparency = 0.25
MainFrame.Position = UDim2.new(0.5, -275, 0.5, -190)
MainFrame.Size = UDim2.new(0, 550, 0, 380)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true

local BackgroundImage = Instance.new("ImageLabel")
BackgroundImage.Name = "KFCBackground"
BackgroundImage.Parent = MainFrame
BackgroundImage.Size = UDim2.new(1, 0, 1, 0)
BackgroundImage.Position = UDim2.new(0, 0, 0, 0)
BackgroundImage.BackgroundTransparency = 1
BackgroundImage.Image = "rbxassetid://18319562496"
BackgroundImage.ImageTransparency = 0.35
BackgroundImage.ScaleType = Enum.ScaleType.Fit
BackgroundImage.ZIndex = 1

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

local Glow = Instance.new("UIStroke")
Glow.Parent = MainFrame
Glow.Color = Color3.fromRGB(255, 0, 0)
Glow.Thickness = 2.5
Glow.Transparency = 0.2

local UIGradient = Instance.new("UIGradient")
UIGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 100, 100)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
})
UIGradient.Parent = Glow

task.spawn(function()
    while true do
        TweenService:Create(UIGradient, TweenInfo.new(4, Enum.EasingStyle.Linear), {Rotation = UIGradient.Rotation + 360}):Play()
        task.wait(4)
    end
end)

local ToggleMenuBtn = Instance.new("TextButton")
ToggleMenuBtn.Name = "ToggleMenuBtn"
ToggleMenuBtn.Parent = ScreenGui
ToggleMenuBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
ToggleMenuBtn.Position = UDim2.new(0, 15, 0, 15)
ToggleMenuBtn.Size = UDim2.new(0, 65, 0, 40)
ToggleMenuBtn.Font = Enum.Font.GothamBold
ToggleMenuBtn.Text = "KFC"
ToggleMenuBtn.TextColor3 = Color3.fromRGB(255, 50, 50)
ToggleMenuBtn.TextSize = 13
ToggleMenuBtn.Active = true
ToggleMenuBtn.Draggable = true

local ToggleMenuCorner = Instance.new("UICorner")
ToggleMenuCorner.CornerRadius = UDim.new(0, 8)
ToggleMenuCorner.Parent = ToggleMenuBtn

local ToggleMenuStroke = Instance.new("UIStroke")
ToggleMenuStroke.Parent = ToggleMenuBtn
ToggleMenuStroke.Color = Color3.fromRGB(255, 0, 0)
ToggleMenuStroke.Thickness = 1.5
ToggleMenuStroke.Transparency = 0.2

local function ToggleMainFrame()
    MainFrame.Visible = not MainFrame.Visible
end

ToggleMenuBtn.MouseButton1Click:Connect(ToggleMainFrame)

UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.RightShift then
        ToggleMainFrame()
    end
end)

local TopBar = Instance.new("Frame")
TopBar.Parent = MainFrame
TopBar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
TopBar.BackgroundTransparency = 0.3
TopBar.Size = UDim2.new(1, 0, 0, 35)
TopBar.ZIndex = 2

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 8)
TopCorner.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Parent = TopBar
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 15, 0, 0)
Title.Size = UDim2.new(0, 380, 1, 0)
Title.Font = Enum.Font.GothamBold
Title.Text = "KFC 🍗 // OPTIMIZED VERSION [Shift]"
Title.TextColor3 = Color3.fromRGB(255, 50, 50)
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 3

local CloseButton = Instance.new("TextButton")
CloseButton.Parent = TopBar
CloseButton.BackgroundTransparency = 1
CloseButton.Position = UDim2.new(1, -35, 0, 0)
CloseButton.Size = UDim2.new(0, 35, 1, 0)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Text = "✕"
CloseButton.TextColor3 = Color3.fromRGB(150, 150, 150)
CloseButton.TextSize = 14
CloseButton.ZIndex = 3
CloseButton.MouseButton1Click:Connect(ToggleMainFrame)

local Sidebar = Instance.new("Frame")
Sidebar.Parent = MainFrame
Sidebar.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
Sidebar.BackgroundTransparency = 0.4
Sidebar.Position = UDim2.new(0, 0, 0, 35)
Sidebar.Size = UDim2.new(0, 140, 1, -35)
Sidebar.ZIndex = 2

local Container = Instance.new("Frame")
Container.Parent = MainFrame
Container.BackgroundTransparency = 1
Container.Position = UDim2.new(0, 150, 0, 45)
Container.Size = UDim2.new(1, -160, 1, -55)
Container.ZIndex = 2

local function CreatePage(name)
    local ScrollingFrame = Instance.new("ScrollingFrame")
    ScrollingFrame.Name = name .. "Page"
    ScrollingFrame.Parent = Container
    ScrollingFrame.BackgroundTransparency = 1
    ScrollingFrame.Size = UDim2.new(1, 0, 1, 0)
    ScrollingFrame.CanvasSize = UDim2.new(0, 0, 1.5, 0)
    ScrollingFrame.ScrollBarThickness = 3
    ScrollingFrame.Visible = false
    ScrollingFrame.ZIndex = 2
    
    local UIList = Instance.new("UIListLayout")
    UIList.Parent = ScrollingFrame
    UIList.SortOrder = Enum.SortOrder.LayoutOrder
    UIList.Padding = UDim.new(0, 8)
    
    return ScrollingFrame
end

local MainTabPage = CreatePage("Main")
local RolesTabPage = CreatePage("Roles")
local FarmTabPage = CreatePage("Farm")
local ShadersTabPage = CreatePage("Shaders")
local SettingsTabPage = CreatePage("Settings")
MainTabPage.Visible = true

local function CreateTabButton(name, order, targetPage)
    local TabBtn = Instance.new("TextButton")
    TabBtn.Parent = Sidebar
    TabBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    TabBtn.BackgroundTransparency = 1
    TabBtn.Position = UDim2.new(0, 10, 0, 10 + (order - 1) * 35)
    TabBtn.Size = UDim2.new(0, 120, 0, 30)
    TabBtn.Font = Enum.Font.GothamSemibold
    TabBtn.Text = name
    TabBtn.TextColor3 = order == 1 and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(150, 150, 150)
    TabBtn.TextSize = 12
    TabBtn.ZIndex = 3
    
    TabBtn.MouseButton1Click:Connect(function()
        for _, child in ipairs(Container:GetChildren()) do
            if child:IsA("ScrollingFrame") then child.Visible = false end
        end
        for _, child in ipairs(Sidebar:GetChildren()) do
            if child:IsA("TextButton") then
                TweenService:Create(child, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(150, 150, 150)}):Play()
            end
        end
        targetPage.Visible = true
        TweenService:Create(TabBtn, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 50, 50)}):Play()
    end)
    return TabBtn
end

CreateTabButton("Main Features", 1, MainTabPage)
CreateTabButton("Roles & Combat", 2, RolesTabPage)
CreateTabButton("Coin Farm", 3, FarmTabPage)
CreateTabButton("Shaders & FX", 4, ShadersTabPage)
CreateTabButton("Menu Settings", 5, SettingsTabPage)

local function CreateToggle(parent, text, initial, callback)
    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Parent = parent
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
    ToggleBtn.BackgroundTransparency = 0.3
    ToggleBtn.Size = UDim2.new(1, -10, 0, 36)
    ToggleBtn.AutoButtonColor = false
    ToggleBtn.Font = Enum.Font.Gotham
    ToggleBtn.Text = ""
    ToggleBtn.ZIndex = 3
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = ToggleBtn
    
    local Label = Instance.new("TextLabel")
    Label.Parent = ToggleBtn
    Label.BackgroundTransparency = 1
    Label.Position = UDim2.new(0, 12, 0, 0)
    Label.Size = UDim2.new(0, 240, 1, 0)
    Label.Font = Enum.Font.GothamMedium
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(200, 200, 200)
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.ZIndex = 4
    
    local Indicator = Instance.new("Frame")
    Indicator.Parent = ToggleBtn
    Indicator.BackgroundColor3 = initial and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(45, 45, 45)
    Indicator.Position = UDim2.new(1, -38, 0.5, -9)
    Indicator.Size = UDim2.new(0, 28, 0, 18)
    Indicator.ZIndex = 4
    Instance.new("UICorner", Indicator).CornerRadius = UDim.new(1, 0)
    
    local Circle = Instance.new("Frame")
    Circle.Parent = Indicator
    Circle.BackgroundColor3 = initial and Color3.fromRGB(15, 15, 15) or Color3.fromRGB(120, 120, 120)
    Circle.Position = initial and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    Circle.Size = UDim2.new(0, 14, 0, 14)
    Circle.ZIndex = 5
    Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)
    
    local enabled = initial
    ToggleBtn.MouseButton1Click:Connect(function()
        enabled = not enabled
        local colorInd = enabled and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(45, 45, 45)
        local posCirc = enabled and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
        local colCirc = enabled and Color3.fromRGB(15, 15, 15) or Color3.fromRGB(120, 120, 120)
        
        TweenService:Create(Indicator, TweenInfo.new(0.2), {BackgroundColor3 = colorInd}):Play()
        TweenService:Create(Circle, TweenInfo.new(0.2), {Position = posCirc, BackgroundColor3 = colCirc}):Play()
        
        callback(enabled)
    end)
    return ToggleBtn
end

local function CreateSlider(parent, text, min, max, default, callback)
    local SliderFrame = Instance.new("Frame")
    SliderFrame.Parent = parent
    SliderFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
    SliderFrame.BackgroundTransparency = 0.3
    SliderFrame.Size = UDim2.new(1, -10, 0, 50)
    SliderFrame.ZIndex = 3

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = SliderFrame

    local Label = Instance.new("TextLabel")
    Label.Parent = SliderFrame
    Label.BackgroundTransparency = 1
    Label.Position = UDim2.new(0, 12, 0, 5)
    Label.Size = UDim2.new(1, -24, 0, 20)
    Label.Font = Enum.Font.GothamMedium
    Label.Text = text .. ": " .. default
    Label.TextColor3 = Color3.fromRGB(200, 200, 200)
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.ZIndex = 4

    local Track = Instance.new("Frame")
    Track.Parent = SliderFrame
    Track.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    Track.Position = UDim2.new(0, 12, 0, 32)
    Track.Size = UDim2.new(1, -24, 0, 8)
    Track.ZIndex = 4
    Instance.new("UICorner", Track).CornerRadius = UDim.new(1, 0)

    local Fill = Instance.new("Frame")
    Fill.Parent = Track
    Fill.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    Fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    Fill.ZIndex = 5
    Instance.new("UICorner", Fill).CornerRadius = UDim.new(1, 0)

    local dragging = false

    local function Update(input)
        local pos = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
        local value = math.floor(min + (max - min) * pos)
        Fill.Size = UDim2.new(pos, 0, 1, 0)
        Label.Text = text .. ": " .. value
        callback(value)
    end

    Track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            Update(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            Update(input)
        end
    end)
end

CreateSlider(SettingsTabPage, "Menu Transparency (%)", 0, 90, 25, function(percent)
    local transparency = percent / 100
    MainFrame.BackgroundTransparency = transparency
    TopBar.BackgroundTransparency = math.clamp(transparency + 0.05, 0, 1)
    Sidebar.BackgroundTransparency = math.clamp(transparency + 0.15, 0, 1)
    BackgroundImage.ImageTransparency = math.clamp(transparency + 0.1, 0, 1)
end)

-- ========================================================
-- ФУНКЦИЯ ПОЛЕТА (FLY) В MENU SETTINGS
-- ========================================================

local flyEnabled = false
local flySpeed = 50
local flyConnection = nil

local function StartFly()
    local character = LocalPlayer.Character
    if not character then return end
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not rootPart or not humanoid then return end

    local bg = Instance.new("BodyGyro")
    bg.Name = "KfcFlyGyro"
    bg.P = 9e4
    bg.maxTorque = Vector3.new(9e4, 9e4, 9e4)
    bg.cframe = rootPart.CFrame
    bg.Parent = rootPart

    local bv = Instance.new("BodyVelocity")
    bv.Name = "KfcFlyVelocity"
    bv.velocity = Vector3.new(0, 0.1, 0)
    bv.maxForce = Vector3.new(9e4, 9e4, 9e4)
    bv.Parent = rootPart

    flyConnection = RunService.RenderStepped:Connect(function()
        if not flyEnabled or not character.Parent or not rootPart.Parent then return end
        
        local cameraCFrame = Camera.CFrame
        local moveDirection = Vector3.new()

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            moveDirection = moveDirection + cameraCFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            moveDirection = moveDirection - cameraCFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            moveDirection = moveDirection - cameraCFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            moveDirection = moveDirection + cameraCFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            moveDirection = moveDirection + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            moveDirection = moveDirection - Vector3.new(0, 1, 0)
        end

        bv.velocity = moveDirection * flySpeed
        bg.cframe = cameraCFrame
        humanoid.PlatformStand = true
    end)
end

local function StopFly()
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
    local character = LocalPlayer.Character
    if character then
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if rootPart then
            if rootPart:FindFirstChild("KfcFlyGyro") then rootPart.KfcFlyGyro:Destroy() end
            if rootPart:FindFirstChild("KfcFlyVelocity") then rootPart.KfcFlyVelocity:Destroy() end
        end
        if humanoid then
            humanoid.PlatformStand = false
        end
    end
end

CreateToggle(SettingsTabPage, "Fly (Enable Flight)", false, function(state)
    flyEnabled = state
    if flyEnabled then
        StartFly()
    else
        StopFly()
    end
end)

CreateSlider(SettingsTabPage, "Fly Speed", 20, 200, 50, function(value)
    flySpeed = value
end)

LocalPlayer.CharacterAdded:Connect(function(char)
    if flyEnabled then
        task.wait(1)
        StartFly()
    end
end)

CreateToggle(RolesTabPage, "Kill All Button (Movable)", false, function(state)
    KillAllGuiBtn.Visible = state
end)

-- ========================================================
-- ПЕРЕКЛЮЧАТЕЛЬ WALLBANG (SILENT AIM СТРЕЛЬБА СКВОЗЬ СТЕНЫ)
-- ========================================================

local wallbangEnabled = false

local function GetTargetThroughWalls()
    local centerScreen = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local closestPart = nil
    local shortestDist = math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local target = player.Character:FindFirstChild("UpperTorso") 
                or player.Character:FindFirstChild("HumanoidRootPart") 
                or player.Character:FindFirstChild("Head")
            
            if target then
                local screenPos, onScreen = Camera:WorldToViewportPoint(target.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - centerScreen).Magnitude
                    if dist < shortestDist then
                        shortestDist = dist
                        closestPart = target
                    end
                end
            end
        end
    end
    return closestPart
end

local toolActivatedConn = nil

local function hookGunWallbang(char)
    if toolActivatedConn then toolActivatedConn:Disconnect() end
    
    local tool = char:WaitForChild("Gun", 3) or char:FindFirstChildOfClass("Tool")
    if tool then
        toolActivatedConn = tool.Activated:Connect(function()
            if not wallbangEnabled then return end
            
            local targetPart = GetTargetThroughWalls()
            if targetPart then
                local shootRemote = tool:FindFirstChild("Shoot") 
                    or tool:FindFirstChild("ShootGun")
                    or tool:FindFirstChild("ServerShoot")
                    or ReplicatedStorage:FindFirstChild("Shoot", true)
                    or ReplicatedStorage:FindFirstChild("CreateBullet", true)

                if shootRemote and shootRemote:IsA("RemoteEvent") then
                    pcall(function() shootRemote:FireServer(targetPart.Position, targetPart.Position) end)
                    pcall(function() shootRemote:FireServer(CFrame.new(Camera.CFrame.Position, targetPart.Position)) end)
                end
            end
        end)
    end
end

if LocalPlayer.Character then
    hookGunWallbang(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(function(char)
    hookGunWallbang(char)
end)

CreateToggle(RolesTabPage, "Wallbang (Through Walls Shoot)", false, function(state)
    wallbangEnabled = state
    if LocalPlayer.Character then
        hookGunWallbang(LocalPlayer.Character)
    end
end)

-- ========================================================
-- ESP ДЛЯ ИГРОКОВ И ОРУЖИЯ
-- ========================================================

local espEnabled = false
local highlights = {}

task.spawn(function()
    while true do
        if espEnabled then
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer then
                    local character = player.Character
                    if character and character:FindFirstChild("HumanoidRootPart") then
                        local color = Color3.fromRGB(0, 255, 0)
                        local backpack = player:FindFirstChild("Backpack")
                        local hasKnife = character:FindFirstChild("Knife") or (backpack and backpack:FindFirstChild("Knife"))
                        local hasGun = character:FindFirstChild("Gun") or (backpack and backpack:FindFirstChild("Gun"))
                        
                        if hasKnife then color = Color3.fromRGB(255, 0, 0)
                        elseif hasGun then color = Color3.fromRGB(0, 120, 255) end
                        
                        if not highlights[player] or highlights[player].Parent ~= character then
                            if highlights[player] then highlights[player]:Destroy() end
                            local hl = Instance.new("Highlight")
                            hl.Name = "KfcHighlight"
                            hl.Adornee = character
                            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                            hl.FillTransparency = 0.5
                            hl.OutlineTransparency = 0
                            hl.Parent = character
                            highlights[player] = hl
                        end
                        highlights[player].FillColor = color
                        highlights[player].OutlineColor = color
                    end
                end
            end
        end
        task.wait(0.2)
    end
end)

CreateToggle(MainTabPage, "Player ESP (Roles Highlight)", false, function(state)
    espEnabled = state
    if not espEnabled then
        for _, hl in pairs(highlights) do if hl then hl:Destroy() end end
        highlights = {}
    end
end)

local gunEspEnabled = false
local gunHighlights = {}

task.spawn(function()
    while true do
        if gunEspEnabled then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj.Name == "GunDrop" or (obj:IsA("Tool") and obj.Name == "Gun" and obj.Parent == workspace) then
                    if not gunHighlights[obj] then
                        local hl = Instance.new("Highlight")
                        hl.Name = "KfcGunHighlight"
                        hl.Adornee = obj
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        hl.FillColor = Color3.fromRGB(255, 255, 0)
                        hl.OutlineColor = Color3.fromRGB(255, 200, 0)
                        hl.FillTransparency = 0.3
                        hl.OutlineTransparency = 0
                        hl.Parent = obj
                        gunHighlights[obj] = hl
                    end
                end
            end

            for obj, hl in pairs(gunHighlights) do
                if not obj or not obj.Parent or obj.Parent ~= workspace then
                    if hl then hl:Destroy() end
                    gunHighlights[obj] = nil
                end
            end
        end
        task.wait(0.5)
    end
end)

CreateToggle(MainTabPage, "Dropped Gun ESP (Yellow)", false, function(state)
    gunEspEnabled = state
    if not gunEspEnabled then
        for obj, hl in pairs(gunHighlights) do if hl then hl:Destroy() end end
        gunHighlights = {}
    end
end)

CreateToggle(MainTabPage, "Fake Ragdoll Mode", false, function(state)
    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    humanoid.PlatformStand = state
    for _, motor in ipairs(char:GetDescendants()) do
        if motor:IsA("Motor6D") then motor.Enabled = not state end
    end
end)

-- ========================================================
-- АИМБОТ С КРУГОМ (БЕЗ РАДИУСА И НАДПИСЕЙ)
-- ========================================================

local function GetMurdererPartInFOV()
    local centerScreen = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local backpack = player:FindFirstChild("Backpack")
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            
            local hasKnife = char:FindFirstChild("Knife") or (backpack and backpack:FindFirstChild("Knife"))
            
            if hasKnife and humanoid and humanoid.Health > 0 then
                local targetPart = char:FindFirstChild("Head") 
                    or char:FindFirstChild("UpperTorso") 
                    or char:FindFirstChild("HumanoidRootPart")
                
                if targetPart then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                    if onScreen then
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - centerScreen).Magnitude
                        if dist <= fovRadius then
                            return targetPart
                        end
                    end
                end
            end
        end
    end
    return nil
end

RunService.RenderStepped:Connect(function()
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    AimCircle.Position = screenCenter
    AimCircle.Radius = fovRadius
    AimCircle.Visible = aimEnabled

    if aimEnabled then
        local murdererPart = GetMurdererPartInFOV()
        if murdererPart then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, murdererPart.Position)
        end
    end
end)

CreateToggle(RolesTabPage, "Aim Lock", false, function(state)
    aimEnabled = state
end)

-- ========================================================
-- АВТО-ПОДБОР ВЫПАВШЕЙ ПУШКИ
-- ========================================================

local autoGrabGunEnabled = false
local isGrabbingGun = false

local function getDroppedGunPart()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v.Name == "GunDrop" or v.Name == "DroppedGun" or v.Name == "GunServer" then
            if v:IsA("BasePart") then return v end
            if v:IsA("Model") then
                local primary = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart")
                if primary then return primary end
            end
        elseif v:IsA("Tool") and v.Name == "Gun" and v.Parent == workspace then
            local handle = v:FindFirstChild("Handle") or v:FindFirstChildWhichIsA("BasePart")
            if handle then return handle end
        end
    end
    return nil
end

task.spawn(function()
    while true do
        if autoGrabGunEnabled and not isGrabbingGun then
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local backpack = LocalPlayer:FindFirstChild("Backpack")
                if not char:FindFirstChild("Gun") and not (backpack and backpack:FindFirstChild("Gun")) then
                    local targetGunPart = getDroppedGunPart()
                    if targetGunPart then
                        isGrabbingGun = true
                        local rootPart = char.HumanoidRootPart
                        local originalCFrame = rootPart.CFrame
                        local gunPos = targetGunPart.Position
                        
                        rootPart.CFrame = CFrame.new(gunPos + Vector3.new(0, 1.5, 0))
                        
                        if firetouchinterest then
                            pcall(function()
                                firetouchinterest(rootPart, targetGunPart, 0)
                                firetouchinterest(rootPart, targetGunPart, 1)
                            end)
                        end
                        
                        task.wait(0.12)
                        rootPart.CFrame = originalCFrame
                        task.wait(0.3)
                        isGrabbingGun = false
                    end
                end
            end
        end
        task.wait(0.15)
    end
end)

CreateToggle(RolesTabPage, "Auto Fetch Dropped Gun (Instant Teleport)", false, function(state)
    autoGrabGunEnabled = state
end)

-- ========================================================
-- ПОЛНАЯ ВКЛАДКА С ШЕЙДЕРАМИ И ЭФФЕКТАМИ
-- ========================================================

local activeEffects = {}

local function clearAllShaders()
    for _, obj in pairs(activeEffects) do
        if typeof(obj) == "Instance" then obj:Destroy() end
    end
    activeEffects = {}
    Lighting.ClockTime = 14
    Lighting.Brightness = 2
    Lighting.GlobalShadows = true
    Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
    Lighting.FogEnd = 100000
    Lighting.FogStart = 0
    Lighting.FogColor = Color3.fromRGB(192, 192, 192)
end

CreateToggle(ShadersTabPage, "👁️ Atmospheric Horror / Dark Void", false, function(state)
    if state then
        clearAllShaders()
        
        local cc = Instance.new("ColorCorrectionEffect", Lighting)
        cc.Brightness = -0.05
        cc.Contrast = 0.4
        cc.Saturation = -0.55
        cc.TintColor = Color3.fromRGB(80, 70, 85)
        table.insert(activeEffects, cc)

        local bloom = Instance.new("BloomEffect", Lighting)
        bloom.Intensity = 0.2
        bloom.Size = 10
        bloom.Threshold = 0.8
        table.insert(activeEffects, bloom)

        local atmosphere = Instance.new("Atmosphere", Lighting)
        atmosphere.Density = 0.4
        atmosphere.Offset = 0.2
        atmosphere.Color = Color3.fromRGB(40, 30, 45)
        atmosphere.Decay = Color3.fromRGB(20, 15, 25)
        table.insert(activeEffects, atmosphere)

        Lighting.ClockTime = 0
        Lighting.Brightness = 0.5
        Lighting.OutdoorAmbient = Color3.fromRGB(35, 30, 45)
        Lighting.FogStart = 50
        Lighting.FogEnd = 300
        Lighting.FogColor = Color3.fromRGB(25, 20, 30)
        Lighting.GlobalShadows = true
    else
        clearAllShaders()
    end
end)

CreateToggle(ShadersTabPage, "🌌 Galaxy Space Shader", false, function(state)
    if state then
        clearAllShaders()
        local bloom = Instance.new("BloomEffect", Lighting)
        bloom.Intensity = 0.8
        bloom.Size = 40
        bloom.Threshold = 0.5
        table.insert(activeEffects, bloom)

        local cc = Instance.new("ColorCorrectionEffect", Lighting)
        cc.Brightness = -0.1
        cc.Contrast = 0.4
        cc.Saturation = 0.5
        cc.TintColor = Color3.fromRGB(140, 100, 255)
        table.insert(activeEffects, cc)

        Lighting.ClockTime = 0
    else
        clearAllShaders()
    end
end)

CreateToggle(ShadersTabPage, "⚡ Cyberpunk Neon Mode", false, function(state)
    if state then
        clearAllShaders()
        local bloom = Instance.new("BloomEffect", Lighting)
        bloom.Intensity = 1.0
        bloom.Size = 56
        bloom.Threshold = 0.3
        table.insert(activeEffects, bloom)

        local cc = Instance.new("ColorCorrectionEffect", Lighting)
        cc.Brightness = -0.05
        cc.Contrast = 0.5
        cc.Saturation = 0.6
        cc.TintColor = Color3.fromRGB(0, 255, 220)
        table.insert(activeEffects, cc)

        Lighting.ClockTime = 2
    else
        clearAllShaders()
    end
end)

CreateToggle(ShadersTabPage, "⚡ No Shadows (FPS Booster)", false, function(state)
    Lighting.GlobalShadows = not state
end)

-- ========================================================
-- ИСПРАВЛЕННЫЙ АВТО-ФАРМ МОНЕТ
-- ========================================================

local coinFarmEnabled = false

local function getCoinContainer()
    for _, child in ipairs(workspace:GetChildren()) do
        if child:FindFirstChild("CoinContainer") then return child.CoinContainer end
    end
    return workspace:FindFirstChild("CoinContainer")
end

local function getValidCoinPart(coin)
    if not coin or not coin.Parent then return nil end
    if coin:IsA("BasePart") then return coin end
    local touch = coin:FindFirstChild("TouchInterest")
    if touch and touch.Parent and touch.Parent:IsA("BasePart") then
        return touch.Parent
    end
    return coin:FindFirstChildWhichIsA("BasePart")
end

task.spawn(function()
    while true do
        if coinFarmEnabled then
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")
            
            if root and humanoid and humanoid.Health > 0 then
                humanoid.PlatformStand = true
                
                local container = getCoinContainer()
                if container then
                    local closestCoin = nil
                    local shortestDist = math.huge
                    
                    for _, coin in ipairs(container:GetChildren()) do
                        local part = getValidCoinPart(coin)
                        if part then
                            local dist = (root.Position - part.Position).Magnitude
                            if dist < shortestDist then
                                shortestDist = dist
                                closestCoin = part
                            end
                        end
                    end
                    
                    if closestCoin and closestCoin.Parent then
                        root.CFrame = CFrame.new(closestCoin.Position)
                        root.AssemblyLinearVelocity = Vector3.zero
                        root.AssemblyAngularVelocity = Vector3.zero
                        
                        if firetouchinterest then
                            pcall(function()
                                firetouchinterest(root, closestCoin, 0)
                                firetouchinterest(root, closestCoin, 1)
                            end)
                        end
                    end
                end
            end
        end
        task.wait(0.02)
    end
end)

CreateToggle(FarmTabPage, "Instant Fast Coin Farm (No Delay)", false, function(state)
    coinFarmEnabled = state
    if not state then
        local char = LocalPlayer.Character
        if char and char:FindFirstChildOfClass("Humanoid") then
            char:FindFirstChildOfClass("Humanoid").PlatformStand = false
        end
    end
end)
