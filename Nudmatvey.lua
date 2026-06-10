-- Авто-удаление старых копий меню
local targetParent = game:GetService("CoreGui") or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
if targetParent:FindFirstChild("RayfieldExactMenu") then
    targetParent.RayfieldExactMenu:Destroy()
end

-- СЕРВИСЫ ROBLOX
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- НАСТРОЙКИ ПО УМОЛЧАНИЮ
_G.AimbotEnabled = false
_G.AimKey = Enum.KeyCode.E
_G.AimKeyType = "Keyboard"
_G.AimMouseCode = Enum.UserInputType.MouseButton2
_G.AimPart = "Head"

_G.ShowFOV = false
_G.FOVSize = 100
_G.FOVColor = Color3.fromRGB(0, 255, 0)

_G.EspNames = false
_G.EspBoxes = false
_G.EspChams = false

_G.HitboxEnabled = false
_G.HitboxSize = 10

local lockedTarget = nil

-- Создание круга FOV через Drawing API
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1.5
FOVCircle.NumSides = 60
FOVCircle.Filled = false
FOVCircle.Transparency = 0.8

------------------------------------------------------------------------
-- ИНТЕРФЕЙС И ОСНОВНОЕ ОКНО
------------------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RayfieldExactMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = targetParent

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 625, 0, 445)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundColor3 = Color3.fromRGB(13, 14, 15) 
MainFrame.BackgroundTransparency = 0.25 
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

-- Задний фон (Волны)
local BackgroundWaves = Instance.new("ImageLabel")
BackgroundWaves.Size = UDim2.new(1, 0, 1, 0)
BackgroundWaves.BackgroundTransparency = 1
BackgroundWaves.Image = "rbxassetid://10841732091" 
BackgroundWaves.ImageColor3 = Color3.fromRGB(120, 122, 130) 
BackgroundWaves.ImageTransparency = 0.88 
BackgroundWaves.ScaleType = Enum.ScaleType.Crop
BackgroundWaves.Parent = MainFrame
Instance.new("UICorner", BackgroundWaves).CornerRadius = UDim.new(0, 14)

-- Декоративный круг
local DecoCircle = Instance.new("ImageLabel")
DecoCircle.Size = UDim2.new(0, 150, 0, 150)
DecoCircle.Position = UDim2.new(0, -35, 0, -45)
DecoCircle.BackgroundTransparency = 1
DecoCircle.Image = "rbxassetid://12301137446"
DecoCircle.ImageColor3 = Color3.fromRGB(255, 255, 255)
DecoCircle.ImageTransparency = 0.88
DecoCircle.Parent = MainFrame

-- ШАПКА МЕНЮ
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 65)
Header.BackgroundTransparency = 1
Header.ZIndex = 3
Header.Parent = MainFrame

local LogoIcon = Instance.new("ImageLabel")
LogoIcon.Size = UDim2.new(0, 20, 0, 22)
LogoIcon.Position = UDim2.new(0, 22, 0, 22)
LogoIcon.BackgroundTransparency = 1
LogoIcon.Image = "rbxassetid://10952044816" 
LogoIcon.ImageColor3 = Color3.fromRGB(225, 225, 230)
LogoIcon.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0, 120, 0, 16)
Title.Position = UDim2.new(0, 52, 0, 18)
Title.Text = "Cps natural"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.BackgroundTransparency = 1
Title.Parent = Header

local Subtitle = Instance.new("TextLabel")
Subtitle.Size = UDim2.new(0, 120, 0, 12)
Subtitle.Position = UDim2.new(0, 52, 0, 35)
Subtitle.Text = "Mrpopcat14"
Subtitle.TextColor3 = Color3.fromRGB(130, 132, 138)
Subtitle.Font = Enum.Font.GothamMedium
Subtitle.TextSize = 11
Subtitle.TextXAlignment = Enum.TextXAlignment.Left
Subtitle.BackgroundTransparency = 1
Subtitle.Parent = Header

local VersionTag = Instance.new("TextLabel")
VersionTag.Size = UDim2.new(0, 54, 0, 22)
VersionTag.Position = UDim2.new(0, 152, 0, 20)
VersionTag.BackgroundColor3 = Color3.fromRGB(254, 203, 0)
VersionTag.Text = "V2.0.1"
VersionTag.TextColor3 = Color3.fromRGB(13, 14, 15)
VersionTag.Font = Enum.Font.GothamBold
VersionTag.TextSize = 10
VersionTag.Parent = Header
Instance.new("UICorner", VersionTag).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("ImageButton")
CloseBtn.Size = UDim2.new(0, 14, 0, 14)
CloseBtn.Position = UDim2.new(1, -28, 0, 24)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Image = "rbxassetid://6031094678"
CloseBtn.ImageColor3 = Color3.fromRGB(100, 102, 105)
CloseBtn.Parent = Header

------------------------------------------------------------------------
-- СКРИПТ ПЕРЕТАСКИВАНИЯ МЕНЮ (DRAG SYSTEM)
------------------------------------------------------------------------
local dragging, dragInput, dragStart, startPos

local function updateDrag(input)
    local delta = input.Position - dragStart
    MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        updateDrag(input)
    end
end)

------------------------------------------------------------------------
-- ОТКРЫТИЕ / ЗАКРЫТИЕ МЕНЮ (Right Shift)
------------------------------------------------------------------------
local isOpen = true
local isTweening = false

local function toggleMenu()
    if isTweening then return end
    isTweening = true
    if isOpen then
        TweenService:Create(MainFrame, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1}):Play()
        task.wait(0.15)
        MainFrame.Visible = false
        isOpen = false
    else
        MainFrame.Visible = true
        TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 625, 0, 445), BackgroundTransparency = 0.25}):Play()
        task.wait(0.2)
        isOpen = true
    end
    isTweening = false
end

UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.RightShift then toggleMenu() end
end)
CloseBtn.MouseButton1Click:Connect(toggleMenu)

------------------------------------------------------------------------
-- ПАНЕЛИ И ВКЛАДКИ
------------------------------------------------------------------------
local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, 0, 1, -65)
ContentFrame.Position = UDim2.new(0, 0, 0, 65)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 165, 1, -15)
Sidebar.Position = UDim2.new(0, 12, 0, 0)
Sidebar.BackgroundTransparency = 1
Sidebar.Parent = ContentFrame

Instance.new("UIListLayout", Sidebar).Padding = UDim.new(0, 6)

local Separator = Instance.new("Frame")
Separator.Size = UDim2.new(0, 1, 1, -10)
Separator.Position = UDim2.new(0, 185, 0, 0)
Separator.BackgroundColor3 = Color3.fromRGB(35, 36, 40)
Separator.BorderSizePixel = 0
Separator.Parent = ContentFrame

local TabContainer = Instance.new("Frame")
TabContainer.Position = UDim2.new(0, 200, 0, 0)
TabContainer.Size = UDim2.new(1, -215, 1, -15)
TabContainer.BackgroundTransparency = 1
TabContainer.Parent = ContentFrame

local tabs = {}

local function createTab(name, iconId)
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.ScrollBarThickness = 0
    page.CanvasSize = UDim2.new(0, 0, 1.4, 0)
    page.Parent = TabContainer
    
    Instance.new("UIListLayout", page).Padding = UDim.new(0, 10)

    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 38)
    button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    button.BackgroundTransparency = 1 
    button.Text = "              " .. name 
    button.TextColor3 = Color3.fromRGB(150, 152, 155)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.TextXAlignment = Enum.TextXAlignment.Left
    button.Parent = Sidebar
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

    local icon = Instance.new("ImageLabel")
    icon.Size = UDim2.new(0, 16, 0, 16)
    icon.Position = UDim2.new(0, 14, 0.5, -8)
    icon.BackgroundTransparency = 1
    icon.Image = iconId
    icon.ImageColor3 = Color3.fromRGB(150, 152, 155)
    icon.Parent = button

    button.MouseButton1Click:Connect(function()
        for _, t in pairs(tabs) do
            t.page.Visible = false
            TweenService:Create(t.button, TweenInfo.new(0.12), {BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 152, 155)}):Play()
            TweenService:Create(t.icon, TweenInfo.new(0.12), {ImageColor3 = Color3.fromRGB(150, 152, 155)}):Play()
        end
        page.Visible = true
        TweenService:Create(button, TweenInfo.new(0.12), {BackgroundTransparency = 0.85, TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        TweenService:Create(icon, TweenInfo.new(0.12), {ImageColor3 = Color3.fromRGB(255, 255, 255)}):Play()
    end)

    tabs[name] = {page = page, button = button, icon = icon}
    return page
end

local function createSectionTitle(parent, text)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -15, 0, 35)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.Position = UDim2.new(0, 16, 0, 0)
    label.Text = text
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.BackgroundTransparency = 1
    label.Parent = frame
end

local function createToggle(parent, text, globalVar)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -20, 0, 50)
    card.BackgroundColor3 = Color3.fromRGB(21, 22, 23)
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.Position = UDim2.new(0, 16, 0, 0)
    label.Text = text
    label.TextColor3 = Color3.fromRGB(240, 240, 245)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.BackgroundTransparency = 1
    label.Parent = card

    local clicker = Instance.new("TextButton")
    clicker.Size = UDim2.new(1, 0, 1, 0)
    clicker.BackgroundTransparency = 1
    clicker.Text = ""
    clicker.Parent = card

    local switchBg = Instance.new("Frame")
    switchBg.Size = UDim2.new(0, 42, 0, 22)
    switchBg.Position = UDim2.new(1, -58, 0.5, -11)
    switchBg.BackgroundColor3 = Color3.fromRGB(55, 55, 58)
    switchBg.Parent = card
    Instance.new("UICorner", switchBg).CornerRadius = UDim.new(1, 0)

    local circle = Instance.new("Frame")
    circle.Size = UDim2.new(0, 14, 0, 14)
    circle.Position = UDim2.new(0, 4, 0.5, -7)
    circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    circle.Parent = switchBg
    Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

    if _G[globalVar] then
        switchBg.BackgroundColor3 = Color3.fromRGB(100, 102, 108)
        circle.Position = UDim2.new(1, -18, 0.5, -7)
    end

    clicker.MouseButton1Click:Connect(function()
        _G[globalVar] = not _G[globalVar]
        if _G[globalVar] then
            TweenService:Create(switchBg, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(100, 102, 108)}):Play()
            TweenService:Create(circle, TweenInfo.new(0.12), {Position = UDim2.new(1, -18, 0.5, -7)}):Play()
        else
            TweenService:Create(switchBg, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(55, 55, 58)}):Play()
            TweenService:Create(circle, TweenInfo.new(0.12), {Position = UDim2.new(0, 4, 0.5, -7)}):Play()
        end
    end)
end

local function createSlider(parent, text, min, max, default, callback)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -20, 0, 50)
    card.BackgroundColor3 = Color3.fromRGB(21, 22, 23)
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.4, 0, 1, 0)
    label.Position = UDim2.new(0, 16, 0, 0)
    label.Text = text
    label.TextColor3 = Color3.fromRGB(240, 240, 245)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.BackgroundTransparency = 1
    label.Parent = card

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0, 35, 1, 0)
    valueLabel.Position = UDim2.new(0.6, -35, 0, 0)
    valueLabel.Text = tostring(default)
    valueLabel.TextColor3 = Color3.fromRGB(140, 142, 148)
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextSize = 12
    valueLabel.BackgroundTransparency = 1
    valueLabel.Parent = card

    local sliderBar = Instance.new("Frame")
    sliderBar.Size = UDim2.new(0, 130, 0, 4)
    sliderBar.Position = UDim2.new(1, -150, 0.5, -2)
    sliderBar.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    sliderBar.BorderSizePixel = 0
    sliderBar.Parent = card

    local sliderDot = Instance.new("TextButton")
    sliderDot.Size = UDim2.new(0, 12, 0, 12)
    sliderDot.Position = UDim2.new(0, (default - min) / (max - min) * 130 - 6, 0.5, -6)
    sliderDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sliderDot.Text = ""
    sliderDot.Parent = sliderBar
    Instance.new("UICorner", sliderDot).CornerRadius = UDim.new(1, 0)

    local holding = false
    sliderDot.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then holding = true end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then holding = false end
    end)
    RunService.RenderStepped:Connect(function()
        if holding then
            local mousePos = UserInputService:GetMouseLocation().X
            local barPosX = sliderBar.AbsolutePosition.X
            local relativeX = math.clamp(mousePos - barPosX, 0, 130)
            sliderDot.Position = UDim2.new(0, relativeX - 6, 0.5, -6)
            local finalVal = math.floor(min + (relativeX / 130) * (max - min))
            valueLabel.Text = tostring(finalVal)
            callback(finalVal)
        end
    end)
end

local function createButton(parent, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 44)
    btn.BackgroundColor3 = Color3.fromRGB(26, 27, 30)
    btn.Text = "    " .. text
    btn.TextColor3 = Color3.fromRGB(240, 240, 245)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

------------------------------------------------------------------------
-- ЦВЕТОВОЙ КРУГ И ПЛАВНЫЙ СЛАЙДЕР ЯРКОСТИ
------------------------------------------------------------------------
local function createColorPicker(parent, text, defaultColor, callback)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -20, 0, 50)
    card.BackgroundColor3 = Color3.fromRGB(21, 22, 23)
    card.ClipsDescendants = true
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.6, 0, 0, 50)
    label.Position = UDim2.new(0, 16, 0, 0)
    label.Text = text
    label.TextColor3 = Color3.fromRGB(240, 240, 245)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.BackgroundTransparency = 1
    label.Parent = card

    local colorBox = Instance.new("TextButton")
    colorBox.Size = UDim2.new(0, 26, 0, 26)
    colorBox.Position = UDim2.new(1, -42, 0, 12)
    colorBox.BackgroundColor3 = defaultColor
    colorBox.Text = ""
    colorBox.Parent = card
    Instance.new("UICorner", colorBox).CornerRadius = UDim.new(0, 6)

    local pickerPanel = Instance.new("Frame")
    pickerPanel.Size = UDim2.new(1, -32, 0, 110)
    pickerPanel.Position = UDim2.new(0, 16, 0, 55)
    pickerPanel.BackgroundTransparency = 1
    pickerPanel.Parent = card

    local colorPalette = Instance.new("TextButton")
    colorPalette.Size = UDim2.new(0, 160, 0, 110)
    colorPalette.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    colorPalette.Text = ""
    colorPalette.AutoButtonColor = false
    colorPalette.Parent = pickerPanel
    Instance.new("UICorner", colorPalette).CornerRadius = UDim.new(0, 6)

    local rainbowGrad = Instance.new("UIGradient")
    rainbowGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
    })
    rainbowGrad.Parent = colorPalette

    local darknessSlider = Instance.new("TextButton")
    darknessSlider.Size = UDim2.new(0, 22, 0, 110)
    darknessSlider.Position = UDim2.new(0, 185, 0, 0)
    darknessSlider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    darknessSlider.Text = ""
    darknessSlider.AutoButtonColor = false
    darknessSlider.Parent = pickerPanel
    Instance.new("UICorner", darknessSlider).CornerRadius = UDim.new(0, 6)
    
    local darkGrad = Instance.new("UIGradient")
    darkGrad.Rotation = 90
    darkGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, defaultColor),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
    })
    darkGrad.Parent = darknessSlider

    local isExpanded = false
    colorBox.MouseButton1Click:Connect(function()
        isExpanded = not isExpanded
        TweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Size = isExpanded and UDim2.new(1, -20, 0, 180) or UDim2.new(1, -20, 0, 50)}):Play()
    end)

    local currentHueColor = defaultColor
    local currentDarkness = 0 

    local function updateColor()
        local h, s, v = currentHueColor:ToHSV()
        local finalColor = Color3.fromHSV(h, s, 1 - currentDarkness)
        colorBox.BackgroundColor3 = finalColor
        callback(finalColor)
    end

    local selectingPalette = false
    colorPalette.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then selectingPalette = true end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then selectingPalette = false end
    end)

    local selectingDarkness = false
    darknessSlider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then selectingDarkness = true end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then selectingDarkness = false end
    end)

    RunService.RenderStepped:Connect(function()
        local mousePos = UserInputService:GetMouseLocation()
        local inset = game:GetService("GuiService"):GetGuiInset()
        local realMouseY = mousePos.Y - inset.Y
        local realMouseX = mousePos.X - inset.X
        
        if selectingPalette then
            local relativeX = math.clamp((realMouseX - colorPalette.AbsolutePosition.X) / colorPalette.AbsoluteSize.X, 0, 1)
            currentHueColor = Color3.fromHSV(relativeX, 1, 1)
            darkGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, currentHueColor),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
            })
            updateColor()
        elseif selectingDarkness then
            local relativeY = math.clamp((realMouseY - darknessSlider.AbsolutePosition.Y) / darknessSlider.AbsoluteSize.Y, 0, 1)
            currentDarkness = relativeY
            updateColor()
        end
    end)
end

------------------------------------------------------------------------
-- ИНИЦИАЛИЗАЦИЯ ВКЛАДОК
------------------------------------------------------------------------
local combatPage = createTab("Combat", "rbxassetid://6034287525")
local espPage = createTab("Esp", "rbxassetid://6034684937")
local hitboxPage = createTab("Hitbox", "rbxassetid://6031243242")

tabs["Combat"].button.BackgroundTransparency = 0.85
tabs["Combat"].button.TextColor3 = Color3.fromRGB(255, 255, 255)
tabs["Combat"].icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
tabs["Combat"].page.Visible = true

------------------------------------------------------------------------
-- НАПОЛНЕНИЕ COMBAT
------------------------------------------------------------------------
createSectionTitle(combatPage, "Aimbot Configuration")
createToggle(combatPage, "Глобальный мастер Аима", "AimbotEnabled")

local PartBtn = nil
PartBtn = createButton(combatPage, "Куда целиться: Head", function()
    if _G.AimPart == "Head" then
        _G.AimPart = "HumanoidRootPart"
        PartBtn.Text = "    Куда целиться: Torso (Тело)"
    else
        _G.AimPart = "Head"
        PartBtn.Text = "    Куда целиться: Head (Голова)"
    end
end)

local BindBtn = createButton(combatPage, "Зажать для Аима: E", function() end)
local listeningForBind = false
BindBtn.MouseButton1Click:Connect(function()
    listeningForBind = true
    BindBtn.Text = "    ...Нажмите любую кнопку..."
end)

UserInputService.InputBegan:Connect(function(input, gpe)
    if listeningForBind and not gpe then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            _G.AimKey = input.KeyCode
            _G.AimKeyType = "Keyboard"
            BindBtn.Text = "    Зажать для Аима: " .. _G.AimKey.Name
            listeningForBind = false
        elseif input.UserInputType.Name:find("MouseButton") then
            _G.AimMouseCode = input.UserInputType
            _G.AimKeyType = "Mouse"
            BindBtn.Text = "    Зажать для Аима: " .. _G.AimMouseCode.Name
            listeningForBind = false
        end
    end
end)

createSectionTitle(combatPage, "FOV Customization")
createToggle(combatPage, "Отображать FOV круг", "ShowFOV")
createSlider(combatPage, "Радиус захвата FOV", 10, 600, 100, function(v) _G.FOVSize = v end)

createColorPicker(combatPage, "Цвет круга FOV", Color3.fromRGB(0, 255, 0), function(selectedColor)
    _G.FOVColor = selectedColor
end)

------------------------------------------------------------------------
-- НАПОЛНЕНИЕ ESP И HITBOX
------------------------------------------------------------------------
createSectionTitle(espPage, "Visuals")
createToggle(espPage, "Никнеймы (Names)", "EspNames")
createToggle(espPage, "Квадраты (Boxes)", "EspBoxes")
createToggle(espPage, "Силуэты / Чамсы (Chams)", "EspChams")

createSectionTitle(hitboxPage, "Hitbox Expander")
createToggle(hitboxPage, "Активировать Хитбоксы", "HitboxEnabled")
createSlider(hitboxPage, "Размер зоны хитбокса", 2, 40, 10, function(v) _G.HitboxSize = v end)

------------------------------------------------------------------------
-- ДВИЖОК СКРИПТА (ИСПРАВЛЕННЫЙ И РАБОЧИЙ)
------------------------------------------------------------------------
local function getClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = _G.FOVSize

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild(_G.AimPart) and player.Character:FindFirstChildOfClass("Humanoid") and player.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
            local pos, onScreen = Camera:WorldToViewportPoint(player.Character[_G.AimPart].Position)
            if onScreen then
                local mousePos = UserInputService:GetMouseLocation()
                local distance = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
                if distance < shortestDistance then
                    closestPlayer = player
                    shortestDistance = distance
                end
            end
        end
    end
    return closestPlayer
end

-- Функция проверки нажатия кнопки (КЛАВИАТУРА И МЫШКА)
local function isAimKeyPressed()
    if _G.AimKeyType == "Keyboard" then
        return UserInputService:IsKeyDown(_G.AimKey)
    elseif _G.AimKeyType == "Mouse" then
        return UserInputService:IsMouseButtonPressed(_G.AimMouseCode)
    end
    return false
end

RunService.RenderStepped:Connect(function()
    FOVCircle.Visible = _G.ShowFOV and MainFrame.Visible
    FOVCircle.Radius = _G.FOVSize
    FOVCircle.Position = UserInputService:GetMouseLocation()
    FOVCircle.Color = _G.FOVColor

    -- Логика Аима с проверкой зажатого бинда
    if _G.AimbotEnabled and isAimKeyPressed() then
        if not lockedTarget then
            lockedTarget = getClosestPlayer()
        end

        if lockedTarget and lockedTarget.Character and lockedTarget.Character:FindFirstChild(_G.AimPart) and lockedTarget.Character:FindFirstChildOfClass("Humanoid") and lockedTarget.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, lockedTarget.Character[_G.AimPart].Position)
        else
            lockedTarget = nil
        end
    else
        lockedTarget = nil
    end

    -- Логика ЕСП и Хитбоксов
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local character = player.Character
            local head = character:FindFirstChild("Head")
            local hrp = character:FindFirstChild("HumanoidRootPart")

            if hrp then
                if _G.HitboxEnabled then
                    hrp.Size = Vector3.new(_G.HitboxSize, _G.HitboxSize, _G.HitboxSize)
                    hrp.Transparency = 0.6
                    hrp.Color = Color3.fromRGB(254, 203, 0)
                    hrp.Material = Enum.Material.Neon
                    hrp.CanCollide = false
                else
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                end
            end

            local highlight = character:FindFirstChild("EspHighlight")
            if _G.EspChams then
                if not highlight then
                    highlight = Instance.new("Highlight")
                    highlight.Name = "EspHighlight"
                    highlight.FillColor = Color3.fromRGB(254, 203, 0)
                    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                    highlight.FillTransparency = 0.5
                    highlight.Parent = character
                end
            else
                if highlight then highlight:Destroy() end
            end

            local bbg = character:FindFirstChild("EspGui")
            if _G.EspNames or _G.EspBoxes then
                if not bbg and head then
                    bbg = Instance.new("BillboardGui")
                    bbg.Name = "EspGui"
                    bbg.AlwaysOnTop = true
                    bbg.Size = UDim2.new(4.5, 0, 6, 0)
                    bbg.Adornee = character:FindFirstChild("HumanoidRootPart") or head
                    bbg.Parent = character

                    local box = Instance.new("Frame")
                    box.Name = "Box"
                    box.Size = UDim2.new(1, 0, 1, 0)
                    box.BackgroundTransparency = 1
                    box.BorderColor3 = Color3.fromRGB(254, 203, 0)
                    box.BorderSizePixel = 1.5
                    box.Parent = bbg

                    local nameLabel = Instance.new("TextLabel")
                    nameLabel.Name = "NameLabel"
                    nameLabel.Size = UDim2.new(1, 0, 0, 15)
                    nameLabel.Position = UDim2.new(0, 0, 0, -20)
                    nameLabel.BackgroundTransparency = 1
                    nameLabel.Text = player.Name
                    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                    nameLabel.Font = Enum.Font.GothamBold
                    nameLabel.TextSize = 11
                    nameLabel.Parent = bbg
                end

                if bbg then
                    bbg.Box.Visible = _G.EspBoxes
                    bbg.NameLabel.Visible = _G.EspNames
                end
            else
                if bbg then bbg:Destroy() end
            end
        end
    end
end)
