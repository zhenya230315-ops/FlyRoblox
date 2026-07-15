-- 🩸 MM2 GOD SCRIPT v6.0 | good 🩸
-- Добавлены: Fling Murderer, Fling Sheriff, Force Pickup Gun, Auto Claim Gun, Gun ESP

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- ==================== Глобальные переменные ====================
local AimbotTarget = nil
local AimbotEnabled = false
local SilentAimEnabled = false
local TriggerBotEnabled = false
local AutoDodgeEnabled = false
local espEnabled = false
local killAuraEnabled = false
local farmEnabled = false
local godMode = false
local autoShoot = false
local flyEnabled = false
local noclipEnabled = false
local antiAfk = false
local autoPickup = false
local instaKill = false
local autoClaimGun = false
local predictionEnabled = true
local fovCircle = nil
local espObjects = {}
local lootESP = {}
local gunESPObjects = {}
local flyBodyVelocity, flyBodyGyro
local spinBotEnabled = false
local infJumpEnabled = false

-- ==================== GUI ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MM2_GOD_V6"
ScreenGui.Parent = game.CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 280, 0, 650)
MainFrame.Position = UDim2.new(0.65, 0, 0.1, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
Title.Text = "🔪 MM2 GOD v6.0 | good 🔪"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = MainFrame

local TabFrame = Instance.new("Frame")
TabFrame.Size = UDim2.new(1, 0, 0, 30)
TabFrame.Position = UDim2.new(0, 0, 0, 35)
TabFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
TabFrame.Parent = MainFrame

local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, 0, 1, -65)
ContentFrame.Position = UDim2.new(0, 0, 0, 65)
ContentFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
ContentFrame.Parent = MainFrame

-- ==================== Вспомогательные функции GUI ====================
local function ClearContent()
    for _, child in pairs(ContentFrame:GetChildren()) do
        if child:IsA("GuiObject") then
            child.Visible = false
        end
    end
end

local function CreateButton(text, position, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 28)
    btn.Position = position
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    btn.TextColor3 = Color3.fromRGB(220, 220, 220)
    btn.Text = text
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 11
    btn.Parent = ContentFrame
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function CreateToggle(text, position, callback)
    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(1, -10, 0, 28)
    toggle.Position = position
    toggle.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    toggle.TextColor3 = Color3.fromRGB(220, 220, 220)
    toggle.Text = text .. ": OFF"
    toggle.Font = Enum.Font.Gotham
    toggle.TextSize = 11
    toggle.Parent = ContentFrame
    
    local enabled = false
    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        toggle.Text = text .. (enabled and ": ON" or ": OFF")
        toggle.BackgroundColor3 = enabled and Color3.fromRGB(0, 140, 0) or Color3.fromRGB(35, 35, 35)
        callback(enabled)
    end)
    return toggle
end

local function CreateTab(name, position)
    local tab = Instance.new("TextButton")
    tab.Size = UDim2.new(0, 56, 0, 30)
    tab.Position = position
    tab.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    tab.TextColor3 = Color3.fromRGB(180, 180, 180)
    tab.Text = name
    tab.Font = Enum.Font.Gotham
    tab.TextSize = 10
    tab.Parent = TabFrame
    return tab
end

-- Вкладки
local CombatTab = CreateTab("⚔ Combat", UDim2.new(0, 0, 0, 0))
local FlingTab = CreateTab("💫 Fling", UDim2.new(0, 56, 0, 0))
local VisualsTab = CreateTab("👁 Visuals", UDim2.new(0, 112, 0, 0))
local FarmTab = CreateTab("💰 Farm", UDim2.new(0, 168, 0, 0))
local MoveTab = CreateTab("🏃 Move", UDim2.new(0, 224, 0, 0))

-- ==================== FLING ФУНКЦИИ ====================
local function GetMurderer()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChildOfClass("Tool") then
            local tool = player.Character:FindFirstChildOfClass("Tool")
            if tool.Name == "Knife" or tool:FindFirstChild("Knife") then
                return player
            end
        end
    end
    return nil
end

local function GetSheriff()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local tool = player.Character:FindFirstChildOfClass("Tool")
            local backpackItem = player.Backpack:FindFirstChild("Gun")
            if (tool and tool.Name == "Gun") or backpackItem then
                return player
            end
        end
    end
    return nil
end

local function FlingPlayer(targetPlayer)
    if not targetPlayer or not targetPlayer.Character or not targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
        print("Цель не найдена!")
        return
    end
    
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    
    local targetRoot = targetPlayer.Character.HumanoidRootPart
    local myRoot = char.HumanoidRootPart
    
    -- Сохраняем оригинальную позицию
    local originalPos = myRoot.CFrame
    
    -- Создаём мощный BodyVelocity на цели
    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bodyVelocity.Velocity = Vector3.new(0, 5000, 0)
    bodyVelocity.Parent = targetRoot
    
    -- Создаём BodyAngularVelocity для вращения
    local bodyAngular = Instance.new("BodyAngularVelocity")
    bodyAngular.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bodyAngular.AngularVelocity = Vector3.new(500, 500, 500)
    bodyAngular.Parent = targetRoot
    
    -- Дополнительный толчок через Attachments
    local attachment0 = Instance.new("Attachment")
    attachment0.Parent = myRoot
    
    local attachment1 = Instance.new("Attachment")
    attachment1.Parent = targetRoot
    attachment1.Position = Vector3.new(0, 10, 0)
    
    local alignPosition = Instance.new("AlignPosition")
    alignPosition.MaxForce = 999999999
    alignPosition.MaxVelocity = 999999999
    alignPosition.Responsiveness = 200
    alignPosition.RigidityEnabled = true
    alignPosition.Attachment0 = attachment0
    alignPosition.Attachment1 = attachment1
    alignPosition.Parent = targetRoot
    
    -- Убираем через 0.5 секунды для максимального эффекта
    task.wait(0.5)
    
    bodyVelocity:Destroy()
    bodyAngular:Destroy()
    alignPosition:Destroy()
    attachment0:Destroy()
    attachment1:Destroy()
    
    -- Возвращаемся на место
    myRoot.CFrame = originalPos
    
    print("Флинг выполнен! " .. targetPlayer.Name .. " отправлен в полёт!")
end

local function FlingAllMurderers()
    local murderer = GetMurderer()
    if murderer then
        FlingPlayer(murderer)
    else
        print("Убийца не найден!")
    end
end

local function FlingSheriff()
    local sheriff = GetSheriff()
    if sheriff then
        FlingPlayer(sheriff)
    else
        print("Шериф не найден!")
    end
end

local function FlingAll()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            FlingPlayer(player)
            task.wait(0.1)
        end
    end
end

-- ==================== FORCE PICKUP GUN ====================
local function ForcePickupGun()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        print("Персонаж не загружен!")
        return
    end
    
    local gunFound = false
    
    -- Поиск пистолета в рабочем пространстве
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name == "Gun" or obj.Name == "GunDrop" or obj:FindFirstChild("GunDrop")) then
            gunFound = true
            
            -- Телепорт к пистолету
            local gunPos = obj.Position
            char.HumanoidRootPart.CFrame = CFrame.new(gunPos + Vector3.new(0, 3, 0))
            
            task.wait(0.2)
            
            -- Симуляция подбора
            -- Пытаемся подобрать через проксимити или FireServer
            local tool = obj:FindFirstChildOfClass("Tool")
            if not tool then
                -- Ищем Tool поблизости
                for _, child in pairs(workspace:GetDescendants()) do
                    if child:IsA("Tool") and child.Name == "Gun" then
                        tool = child
                        break
                    end
                end
            end
            
            if tool then
                -- Попытка подобрать через Remote
                local pickupRemote = workspace:FindFirstChild("PickupGun") or workspace:FindFirstChild("Pickup")
                if pickupRemote then
                    pickupRemote:FireServer(tool)
                end
                
                -- Fallback: прямое перемещение в инвентарь
                task.wait(0.1)
                char.Humanoid:EquipTool(tool)
                print("Пистолет подобран!")
            else
                print("Пистолет найден, но не удалось подобрать автоматически. Попробуйте нажать E.")
            end
            
            break
        end
    end
    
    if not gunFound then
        print("Пистолет не найден на карте!")
    end
end

-- ==================== AUTO CLAIM GUN ====================
local function AutoClaimGunLoop()
    while autoClaimGun do
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            
            -- Проверяем, есть ли у нас уже пистолет
            local hasGun = false
            local tool = char:FindFirstChildOfClass("Tool")
            if tool and tool.Name == "Gun" then
                hasGun = true
            end
            
            if not hasGun then
                -- Ищем пистолет
                for _, obj in pairs(workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and (obj.Name == "Gun" or obj.Name == "GunDrop" or obj:FindFirstChild("GunDrop")) then
                        
                        -- Телепортируемся к нему
                        char.HumanoidRootPart.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))
                        
                        task.wait(0.3)
                        
                        -- Пытаемся подобрать
                        local gunTool = workspace:FindFirstChild("Gun") or workspace:FindFirstChildOfClass("Tool")
                        if gunTool then
                            local pickupRemote = workspace:FindFirstChild("PickupGun") or workspace:FindFirstChild("Pickup")
                            if pickupRemote then
                                pickupRemote:FireServer(gunTool)
                            end
                            if char:FindFirstChildOfClass("Humanoid") then
                                char:FindFirstChildOfClass("Humanoid"):EquipTool(gunTool)
                            end
                            print("Авто-подбор пистолета!")
                        end
                        break
                    end
                end
            end
            
            -- Если мы шериф с пистолетом — ищем убийцу
            if hasGun then
                local murderer = GetMurderer()
                if murderer and murderer.Character and murderer.Character:FindFirstChild("Head") then
                    char.HumanoidRootPart.CFrame = murderer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 5)
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, murderer.Character.Head.Position)
                end
            end
        end
        task.wait(0.5)
    end
end

-- ==================== GUN ESP ====================
local function CreateGunESP(obj)
    if gunESPObjects[obj] then return end
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "GunESP"
    highlight.FillColor = Color3.fromRGB(255, 255, 0) -- Жёлтый
    highlight.OutlineColor = Color3.fromRGB(255, 200, 0)
    highlight.FillTransparency = 0.3
    highlight.OutlineTransparency = 0
    highlight.Parent = obj
    gunESPObjects[obj] = highlight
    
    -- Billboard с надписью
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "GunESP_Label"
    billboard.Size = UDim2.new(0, 100, 0, 30)
    billboard.AlwaysOnTop = true
    billboard.Parent = obj
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "🔫 PISTOL"
    label.TextColor3 = Color3.fromRGB(255, 255, 0)
    label.TextStrokeTransparency = 0
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.Parent = billboard
    
    -- Луч к пистолету
    local tracer = Drawing.new("Line")
    tracer.Thickness = 2
    tracer.Color = Color3.fromRGB(255, 255, 0)
    tracer.Transparency = 0.5
    tracer.Visible = true
    
    table.insert(gunESPObjects, {Highlight = highlight, Billboard = billboard, Tracer = tracer})
end

local function UpdateGunESP()
    for _, data in pairs(gunESPObjects) do
        if type(data) == "table" and data.Highlight and data.Highlight.Parent then
            local obj = data.Highlight.Parent
            if obj and obj:IsA("BasePart") then
                local screenPos, onScreen = Camera:WorldToViewportPoint(obj.Position)
                local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
                
                if onScreen and data.Tracer then
                    data.Tracer.From = Vector2.new(screenPos.X, screenPos.Y)
                    data.Tracer.To = screenCenter
                    data.Tracer.Visible = true
                else
                    if data.Tracer then data.Tracer.Visible = false end
                end
            end
        end
    end
end

local function ScanForGuns()
    while espEnabled do
        -- Очистка удалённых объектов
        local toRemove = {}
        for obj, data in pairs(gunESPObjects) do
            if type(data) == "table" and data.Highlight then
                if not data.Highlight.Parent or not data.Highlight.Parent:IsDescendantOf(workspace) then
                    table.insert(toRemove, obj)
                end
            elseif not obj:IsDescendantOf(workspace) then
                table.insert(toRemove, obj)
            end
        end
        
        for _, obj in pairs(toRemove) do
            if gunESPObjects[obj] then
                if type(gunESPObjects[obj]) == "table" then
                    if gunESPObjects[obj].Highlight then gunESPObjects[obj].Highlight:Destroy() end
                    if gunESPObjects[obj].Billboard then gunESPObjects[obj].Billboard:Destroy() end
                    if gunESPObjects[obj].Tracer then gunESPObjects[obj].Tracer:Remove() end
                end
                gunESPObjects[obj] = nil
            end
        end
        
        -- Поиск новых пистолетов
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and (obj.Name == "Gun" or obj.Name == "GunDrop" or obj:FindFirstChild("GunDrop")) then
                if not gunESPObjects[obj] then
                    CreateGunESP(obj)
                end
            end
        end
        
        UpdateGunESP()
        task.wait(0.5)
    end
    
    -- Очистка при выключении ESP
    for obj, data in pairs(gunESPObjects) do
        if type(data) == "table" then
            if data.Highlight then data.Highlight:Destroy() end
            if data.Billboard then data.Billboard:Destroy() end
            if data.Tracer then data.Tracer:Remove() end
        end
    end
    gunESPObjects = {}
end

-- ==================== ESP ИГРОКОВ ====================
local function CreatePlayerESP(player)
    if player == LocalPlayer then return end
    
    local box = Drawing.new("Square")
    box.Visible = false
    box.Thickness = 2
    box.Filled = false
    
    local name = Drawing.new("Text")
    name.Visible = false
    name.Size = 14
    name.Center = true
    name.Outline = true
    
    local healthBar = Drawing.new("Line")
    healthBar.Visible = false
    healthBar.Thickness = 2
    
    local tracers = {}
    for i = 1, 2 do
        local tracer = Drawing.new("Line")
        tracer.Visible = false
        tracer.Thickness = 1.5
        table.insert(tracers, tracer)
    end
    
    espObjects[player] = {Box = box, Name = name, HealthBar = healthBar, Tracers = tracers}
end

local function UpdatePlayerESP()
    for player, data in pairs(espObjects) do
        if player and player.Character and player.Character:FindFirstChild("Head") and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") then
            local root = player.Character.HumanoidRootPart
            local head = player.Character.Head
            local humanoid = player.Character.Humanoid
            
            local rootPos, rootOnScreen = Camera:WorldToViewportPoint(root.Position)
            local headPos, headOnScreen = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
            
            if rootOnScreen and headOnScreen then
                local height = math.abs(headPos.Y - rootPos.Y)
                local width = height / 1.8
                
                data.Box.Size = Vector2.new(width, height)
                data.Box.Position = Vector2.new(rootPos.X - width/2, headPos.Y - height)
                data.Box.Visible = true
                
                data.Name.Text = player.Name .. " [" .. math.floor(humanoid.Health) .. " HP]"
                data.Name.Position = Vector2.new(rootPos.X, headPos.Y - 35)
                data.Name.Visible = true
                
                -- Определение роли и цвета
                local color = Color3.fromRGB(0, 255, 0) -- Innocent (зелёный)
                local roleText = "👤 Innocent"
                
                local tool = player.Character:FindFirstChildOfClass("Tool")
                if tool then
                    if tool.Name == "Knife" or tool:FindFirstChild("Knife") then
                        color = Color3.fromRGB(255, 0, 0) -- Murderer (красный)
                        roleText = "🔪 MURDERER"
                    elseif tool.Name == "Gun" then
                        color = Color3.fromRGB(0, 120, 255) -- Sheriff (синий)
                        roleText = "🔫 SHERIFF"
                    end
                end
                
                -- Проверка рюкзака для шерифа
                if player.Backpack:FindFirstChild("Gun") then
                    color = Color3.fromRGB(0, 120, 255)
                    roleText = "🔫 SHERIFF (Gun in BP)"
                end
                
                data.Box.Color = color
                data.Name.Color = color
                data.Name.Text = player.Name .. "\n" .. roleText .. "\n[" .. math.floor(humanoid.Health) .. " HP]"
                
 
