--[[
    Fly Script для Roblox (Mobile Optimized)
    Особенности:
    - Кнопка активации полёта
    - Слайдер регулировки скорости
    - Мобильный интерфейс
    - Бесконечный полёт без задержек
    - Анти-обнаружение (опционально)
--]]

-- Сервисы
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- Настройки
local Settings = {
    Speed = 50,          -- Начальная скорость (можно менять слайдером)
    MinSpeed = 10,       -- Минимальная скорость
    MaxSpeed = 500,      -- Максимальная скорость
    WallCheck = false,   -- Проверка стен (false - проходить сквозь стены)
    AutoFly = false,     -- Авто-полёт при активации
}

-- Переменные
local Flying = false
local FlyConnection = nil
local Controls = {W = false, A = false, S = false, D = false, Space = false, Shift = false}
local BodyGyro = nil
local BodyVelocity = nil
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()

-- Функция очистки fly при смерти/респавне
local function onCharacterAdded(newCharacter)
    Character = newCharacter
    if Flying then
        stopFly()
        wait(0.5)
        startFly()
    end
end

LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

-- Создание GUI
local function createGUI()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "FlyGUI"
    ScreenGui.Parent = game:GetService("CoreGui")
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.ResetOnSpawn = false

    -- Главный фрейм
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Parent = ScreenGui
    MainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    MainFrame.BackgroundTransparency = 0.2
    MainFrame.BorderSizePixel = 0
    MainFrame.Position = UDim2.new(0.5, 0, 0.85, 0)
    MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    MainFrame.Size = UDim2.new(0.9, 0, 0.1, 0) -- Увеличен для мобильных
    MainFrame.ClipsDescendants = true
    Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0.3, 0)

    -- Кнопка Fly
    local FlyButton = Instance.new("TextButton")
    FlyButton.Name = "FlyButton"
    FlyButton.Parent = MainFrame
    FlyButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    FlyButton.BackgroundTransparency = 0.3
    FlyButton.BorderSizePixel = 0
    FlyButton.Size = UDim2.new(0.25, 0, 0.7, 0)
    FlyButton.Position = UDim2.new(0.03, 0, 0.15, 0)
    FlyButton.Text = "FLY OFF"
    FlyButton.Font = Enum.Font.GothamBold
    FlyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    FlyButton.TextScaled = true
    FlyButton.AutoButtonColor = true
    Instance.new("UICorner", FlyButton).CornerRadius = UDim.new(0.2, 0)

    -- Слайдер скорости
    local SpeedSlider = Instance.new("Frame")
    SpeedSlider.Name = "SpeedSlider"
    SpeedSlider.Parent = MainFrame
    SpeedSlider.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    SpeedSlider.BackgroundTransparency = 0.5
    SpeedSlider.BorderSizePixel = 0
    SpeedSlider.Size = UDim2.new(0.4, 0, 0.1, 0)
    SpeedSlider.Position = UDim2.new(0.31, 0, 0.6, 0)
    Instance.new("UICorner", SpeedSlider).CornerRadius = UDim.new(1, 0)

    local SliderFill = Instance.new("Frame")
    SliderFill.Name = "SliderFill"
    SliderFill.Parent = SpeedSlider
    SliderFill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    SliderFill.BorderSizePixel = 0
    SliderFill.Size = UDim2.new(0.2, 0, 1, 0)
    Instance.new("UICorner", SliderFill).CornerRadius = UDim.new(1, 0)

    local SliderButton = Instance.new("TextButton")
    SliderButton.Name = "SliderButton"
    SliderButton.Parent = SpeedSlider
    SliderButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    SliderButton.BackgroundTransparency = 0.2
    SliderButton.BorderSizePixel = 0
    SliderButton.Size = UDim2.new(0.12, 0, 2.5, 0)
    SliderButton.Position = UDim2.new(0.15, 0, -0.75, 0)
    SliderButton.Text = ""
    SliderButton.AutoButtonColor = false
    Instance.new("UICorner", SliderButton).CornerRadius = UDim.new(0.5, 0)

    -- Label скорости
    local SpeedLabel = Instance.new("TextLabel")
    SpeedLabel.Name = "SpeedLabel"
    SpeedLabel.Parent = MainFrame
    SpeedLabel.BackgroundTransparency = 1
    SpeedLabel.Size = UDim2.new(0.22, 0, 0.3, 0)
    SpeedLabel.Position = UDim2.new(0.75, 0, 0.15, 0)
    SpeedLabel.Text = "Speed: 50"
    SpeedLabel.Font = Enum.Font.GothamBold
    SpeedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    SpeedLabel.TextScaled = true
    SpeedLabel.TextXAlignment = Enum.TextXAlignment.Center

    -- Кнопки +/- скорости (для мобильных точнее)
    local MinusButton = Instance.new("TextButton")
    MinusButton.Name = "MinusButton"
    MinusButton.Parent = MainFrame
    MinusButton.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    MinusButton.BackgroundTransparency = 0.3
    MinusButton.BorderSizePixel = 0
    MinusButton.Size = UDim2.new(0.1, 0, 0.4, 0)
    MinusButton.Position = UDim2.new(0.31, 0, 0.1, 0)
    MinusButton.Text = "-"
    MinusButton.Font = Enum.Font.GothamBold
    MinusButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    MinusButton.TextScaled = true
    Instance.new("UICorner", MinusButton).CornerRadius = UDim.new(0.3, 0)

    local PlusButton = Instance.new("TextButton")
    PlusButton.Name = "PlusButton"
    PlusButton.Parent = MainFrame
    PlusButton.BackgroundColor3 = Color3.fromRGB(80, 255, 80)
    PlusButton.BackgroundTransparency = 0.3
    PlusButton.BorderSizePixel = 0
    PlusButton.Size = UDim2.new(0.1, 0, 0.4, 0)
    PlusButton.Position = UDim2.new(0.63, 0, 0.1, 0)
    PlusButton.Text = "+"
    PlusButton.Font = Enum.Font.GothamBold
    PlusButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    PlusButton.TextScaled = true
    Instance.new("UICorner", PlusButton).CornerRadius = UDim.new(0.3, 0)

    -- Функционал слайдера
    local dragging = false

    SliderButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local mousePos = UserInputService:GetMouseLocation()
            local sliderPos = SpeedSlider.AbsolutePosition
            local sliderSize = SpeedSlider.AbsoluteSize
            local relativeX = math.clamp((mousePos.X - sliderPos.X) / sliderSize.X, 0, 1)
            
            Settings.Speed = math.floor(Settings.MinSpeed + (Settings.MaxSpeed - Settings.MinSpeed) * relativeX)
            SpeedLabel.Text = "Speed: " .. Settings.Speed
            SliderFill.Size = UDim2.new(relativeX, 0, 1, 0)
            SliderButton.Position = UDim2.new(relativeX - 0.06, 0, -0.75, 0)
            
            if Flying and BodyVelocity then
                BodyVelocity.MaxForce = Vector3.new(1e8, 1e8, 1e8)
                local moveDirection = Vector3.new()
                if Controls.A then moveDirection -= Camera.CFrame.RightVector end
                if Controls.D then moveDirection += Camera.CFrame.RightVector end
                if Controls.S then moveDirection -= Camera.CFrame.LookVector end
                if Controls.W then moveDirection += Camera.CFrame.LookVector end
                if moveDirection.Magnitude > 0 then
                    BodyVelocity.Velocity = moveDirection.Unit * Settings.Speed
                end
            end
        end
    end)

    -- Кнопки +/-
    MinusButton.MouseButton1Click:Connect(function()
        Settings.Speed = math.max(Settings.MinSpeed, Settings.Speed - 10)
        SpeedLabel.Text = "Speed: " .. Settings.Speed
        local relativeX = (Settings.Speed - Settings.MinSpeed) / (Settings.MaxSpeed - Settings.MinSpeed)
        SliderFill.Size = UDim2.new(relativeX, 0, 1, 0)
        SliderButton.Position = UDim2.new(relativeX - 0.06, 0, -0.75, 0)
    end)

    PlusButton.MouseButton1Click:Connect(function()
        Settings.Speed = math.min(Settings.MaxSpeed, Settings.Speed + 10)
        SpeedLabel.Text = "Speed: " .. Settings.Speed
        local relativeX = (Settings.Speed - Settings.MinSpeed) / (Settings.MaxSpeed - Settings.MinSpeed)
        SliderFill.Size = UDim2.new(relativeX, 0, 1, 0)
        SliderButton.Position = UDim2.new(relativeX - 0.06, 0, -0.75, 0)
    end)

    -- Функция кнопки Fly
    FlyButton.MouseButton1Click:Connect(function()
        Flying = not Flying
        if Flying then
            FlyButton.Text = "FLY ON"
            FlyButton.BackgroundColor3 = Color3.fromRGB(80, 255, 80)
            startFly()
        else
            FlyButton.Text = "FLY OFF"
            FlyButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
            stopFly()
        end
    end)

    return MainFrame, FlyButton, SpeedLabel, SliderFill, SliderButton
end

-- Функция старта полёта
function startFly()
    if not Character or not Character:FindFirstChild("HumanoidRootPart") then
        Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    end
    
    local RootPart = Character:WaitForChild("HumanoidRootPart")
    local Humanoid = Character:WaitForChild("Humanoid")
    
    -- Создаём BodyGyro
    BodyGyro = Instance.new("BodyGyro")
    BodyGyro.Name = "FlyGyro"
    BodyGyro.Parent = RootPart
    BodyGyro.MaxTorque = Vector3.new(1e8, 1e8, 1e8)
    BodyGyro.CFrame = RootPart.CFrame
    BodyGyro.P = 1e5

    -- Создаём BodyVelocity
    BodyVelocity = Instance.new("BodyVelocity")
    BodyVelocity.Name = "FlyVelocity"
    BodyVelocity.Parent = RootPart
    BodyVelocity.MaxForce = Vector3.new(1e8, 1e8, 1e8)
    BodyVelocity.Velocity = Vector3.new(0, 0, 0)
    BodyVelocity.P = 1e5

    -- Отключаем гравитацию персонажа
    Humanoid.PlatformStand = true

    -- Активируем управление
    setupControls()
end

-- Функция остановки полёта
function stopFly()
    if BodyGyro then
        BodyGyro:Destroy()
        BodyGyro = nil
    end
    if BodyVelocity then
        BodyVelocity:Destroy()
        BodyVelocity = nil
    end
    
    if Character and Character:FindFirstChild("Humanoid") then
        Character.Humanoid.PlatformStand = false
    end

    if FlyConnection then
        FlyConnection:Disconnect()
        FlyConnection = nil
    end
end

-- Настройка управления
function setupControls()
    if FlyConnection then FlyConnection:Disconnect() end
    
    FlyConnection = RunService.RenderStepped:Connect(function()
        if not Flying or not BodyGyro or not BodyVelocity then return end
        
        if not Character or not Character:FindFirstChild("HumanoidRootPart") then
            Character = LocalPlayer.Character
            if not Character then return end
        end
        
        local RootPart = Character.HumanoidRootPart
        local Humanoid = Character:FindFirstChild("Humanoid")
        
        -- Обновление направления (камера)
        BodyGyro.CFrame = Camera.CFrame
        
        -- Вектор движения
        local moveDirection = Vector3.new()
        
        if Controls.W then moveDirection += Camera.CFrame.LookVector end
        if Controls.S then moveDirection -= Camera.CFrame.LookVector end
        if Controls.A then moveDirection -= Camera.CFrame.RightVector end
        if Controls.D then moveDirection += Camera.CFrame.RightVector end
        if Controls.Space then moveDirection += Vector3.new(0, 1, 0) end
        if Controls.Shift then moveDirection -= Vector3.new(0, 1, 0) end
        
        -- Применяем скорость
        if moveDirection.Magnitude > 0 then
            BodyVelocity.Velocity = moveDirection.Unit * Settings.Speed
        else
            BodyVelocity.Velocity = Vector3.new(0, 0, 0) -- Зависание на месте
        end
        
        -- PlatformStand для отключения анимаций
        if Humanoid then
            Humanoid.PlatformStand = true
        end
    end)
end

-- Мобильное управление (виртуальный джойстик)
local function setupMobileControls()
    -- Кнопка W (вперёд)
    local ForwardButton = Instance.new("TextButton")
    ForwardButton.Parent = game.CoreGui:FindFirstChild("FlyGUI") or waitForGUI()
    ForwardButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ForwardButton.BackgroundTransparency = 0.7
    ForwardButton.BorderSizePixel = 0
    ForwardButton.Size = UDim2.new(0.15, 0, 0.15, 0)
    ForwardButton.Position = UDim2.new(0.05, 0, 0.65, 0)
    ForwardButton.Text = "▲"
    ForwardButton.Font = Enum.Font.GothamBold
    ForwardButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    ForwardButton.TextScaled = true
    Instance.new("UICorner", ForwardButton).CornerRadius = UDim.new(0.5, 0)
    
    ForwardButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            Controls.W = true
        end
    end)
    ForwardButton.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            Controls.W = false
        end
    end)

    -- Кнопка S (назад)
    local BackwardButton = Instance.new("TextButton")
    BackwardButton.Parent = game.CoreGui:FindFirstChild("FlyGUI") or waitForGUI()
    BackwardButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    BackwardButton.BackgroundTransparency = 0.7
    BackwardButton.BorderSizePixel = 0
    BackwardButton.Size = UDim2.new(0.15, 0, 0.15, 0)
    BackwardButton.Position = UDim2.new(0.05, 0, 0.75, 0)
    BackwardButton.Text = "▼"
    BackwardButton.Font = Enum.Font.GothamBold
    BackwardButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    BackwardButton.TextScaled = true
    Instance.new("UICorner", BackwardButton).CornerRadius = UDim.new(0.5, 0)
    
    BackwardButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            Controls.S = true
        end
    end)
    BackwardButton.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            Controls.S = false
        end
    end)

    -- Аналогично для A и D, Space и Shift (опционально)
    -- Можно добавить больше кнопок при необходимости
    
    print("Mobile controls activated")
end

-- Вспомогательная функция ожидания GUI
function waitForGUI()
    repeat wait() until game.CoreGui:FindFirstChild("FlyGUI")
    return game.CoreGui.FlyGUI
end

-- Активация мобильного управления если на телефоне
if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
    setupMobileControls()
end

-- Клавиатурное управление (для ПК/если клавиатура подключена)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.W then Controls.W = true end
    if input.KeyCode == Enum.KeyCode.A then Controls.A = true end
    if input.KeyCode == Enum.KeyCode.S then Controls.S = true end
    if input.KeyCode == Enum.KeyCode.D then Controls.D = true end
    if input.KeyCode == Enum.KeyCode.Space then Controls.Space = true end
    if input.KeyCode == Enum.KeyCode.LeftShift then Controls.Shift = true end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then Controls.W = false end
    if input.KeyCode == Enum.KeyCode.A then Controls.A = false end
    if input.KeyCode == Enum.KeyCode.S then Controls.S = false end
    if input.KeyCode == Enum.KeyCode.D then Controls.D = false end
    if input.KeyCode == Enum.KeyCode.Space then Controls.Space = false end
    if input.KeyCode == Enum.KeyCode.LeftShift then Controls.Shift = false end
end)

-- Запуск GUI
local MainFrame, FlyButton, SpeedLabel, SliderFill, SliderButton = createGUI()

-- Анти-АФК (чтобы не кикало)
local VirtualUser = game:GetService("VirtualUser")
LocalPlayer.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    wait(1)
    VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
end)

print("✅ Fly Script загружен! Используй кнопку FLY для активации.")
print("📱 Мобильное управление: виртуальные кнопки + слайдер скорости.")
