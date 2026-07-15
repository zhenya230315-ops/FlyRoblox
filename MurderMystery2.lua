-- 🩸 MM2 GOD SCRIPT v7.0 FINAL | good 🩸
-- Полная интеграция твоего скрипта + все функции моего v6.0 + улучшения

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- ==================== ПЕРЕМЕННЫЕ ====================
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
local spinBotEnabled = false
local infJumpEnabled = false
local fovCircle = nil
local espObjects = {}
local gunESPObjects = {}
local flyBodyVelocity, flyBodyGyro

-- ==================== GUI ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MM2_GOD_V7"
ScreenGui.Parent = game.CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 680)
MainFrame.Position = UDim2.new(0.6, 0, 0.08, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
Title.Text = "🔪 MM2 GOD v7.0 FINAL | good 🔪"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 15
Title.Parent = MainFrame

local TabFrame = Instance.new("Frame")
TabFrame.Size = UDim2.new(1, 0, 0, 35)
TabFrame.Position = UDim2.new(0, 0, 0, 40)
TabFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
TabFrame.Parent = MainFrame

local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, 0, 1, -75)
ContentFrame.Position = UDim2.new(0, 0, 0, 75)
ContentFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
ContentFrame.Parent = MainFrame

-- ==================== ФУНКЦИИ GUI ====================
local function ClearContent()
    for _, child in pairs(ContentFrame:GetChildren()) do
        child:Destroy()
    end
end

local function CreateButton(text, position, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 30)
    btn.Position = position
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    btn.TextColor3 = Color3.fromRGB(230, 230, 230)
    btn.Text = text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = ContentFrame
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function CreateToggle(text, position, callback)
    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(1, -10, 0, 30)
    toggle.Position = position
    toggle.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    toggle.TextColor3 = Color3.fromRGB(230, 230, 230)
    toggle.Text = text .. ": OFF"
    toggle.Font = Enum.Font.GothamBold
    toggle.TextSize = 11
    toggle.Parent = ContentFrame
    
    local enabled = false
    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        toggle.Text = text .. (enabled and ": ON" or ": OFF")
        toggle.BackgroundColor3 = enabled and Color3.fromRGB(0, 160, 0) or Color3.fromRGB(30, 30, 30)
        callback(enabled)
    end)
    return toggle
end

local function CreateTab(name, position)
    local tab = Instance.new("TextButton")
    tab.Size = UDim2.new(0, 60, 0, 35)
    tab.Position = position
    tab.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    tab.TextColor3 = Color3.fromRGB(200, 200, 200)
    tab.Text = name
    tab.Font = Enum.Font.GothamBold
    tab.TextSize = 10
    tab.Parent = TabFrame
    return tab
end

-- ==================== FLING ====================
local function GetMurderer()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChildOfClass("Tool") then
            local tool = player.Character:FindFirstChildOfClass("Tool")
            if tool and (tool.Name == "Knife" or tool:FindFirstChild("Knife")) then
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
            if (tool and tool.Name == "Gun") or player.Backpack:FindFirstChild("Gun") then
                return player
            end
        end
    end
    return nil
end

local function FlingPlayer(targetPlayer)
    if not targetPlayer or not targetPlayer.Character or not targetPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    
    local targetRoot = targetPlayer.Character.HumanoidRootPart
    local myRoot = char.HumanoidRootPart
    local originalPos = myRoot.CFrame
    
    -- Основной флинг
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.Velocity = Vector3.new(0, 10000, 0)
    bv.Parent = targetRoot
    
    local bav = Instance.new("BodyAngularVelocity")
    bav.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bav.AngularVelocity = Vector3.new(1000, 1000, 1000)
    bav.Parent = targetRoot
    
    -- Дополнительный толчок через AlignPosition
    local a0 = Instance.new("Attachment", myRoot)
    local a1 = Instance.new("Attachment", targetRoot)
    a1.Position = Vector3.new(0, 20, 0)
    
    local ap = Instance.new("AlignPosition")
    ap.MaxForce = 999999999
    ap.MaxVelocity = 999999999
    ap.Responsiveness = 200
    ap.RigidityEnabled = true
    ap.Attachment0 = a0
    ap.Attachment1 = a1
    ap.Parent = targetRoot
    
    task.wait(0.3)
    bv:Destroy()
    bav:Destroy()
    ap:Destroy()
    a0:Destroy()
    a1:Destroy()
    myRoot.CFrame = originalPos
end

-- ==================== FORCE PICKUP GUN ====================
local function ForcePickupGun()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name == "Gun" or obj.Name == "GunDrop" or obj:FindFirstChild("GunDrop")) then
            char.HumanoidRootPart.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))
            task.wait(0.2)
            
            local tool = obj:FindFirstChildOfClass("Tool") or workspace:FindFirstChild("Gun")
            if tool then
                local remote = workspace:FindFirstChild("PickupGun") or workspace:FindFirstChild("Pickup")
                if remote then remote:FireServer(tool) end
                if char:FindFirstChildOfClass("Humanoid") then
                    char:FindFirstChildOfClass("Humanoid"):EquipTool(tool)
                end
            end
            return
        end
    end
end

-- ==================== AUTO CLAIM GUN ====================
local function AutoClaimGunLoop()
    while autoClaimGun do
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local hasGun = false
            local tool = char:FindFirstChildOfClass("Tool")
            if tool and tool.Name == "Gun" then hasGun = true end
            
            if not hasGun then
                for _, obj in pairs(workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and (obj.Name == "Gun" or obj.Name == "GunDrop" or obj:FindFirstChild("GunDrop")) then
                        char.HumanoidRootPart.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))
                        task.wait(0.3)
                        local gunTool = workspace:FindFirstChild("Gun") or workspace:FindFirstChildOfClass("Tool")
                        if gunTool then
                            local remote = workspace:FindFirstChild("PickupGun") or workspace:FindFirstChild("Pickup")
                            if remote then remote:FireServer(gunTool) end
                            char:FindFirstChildOfClass("Humanoid"):EquipTool(gunTool)
                        end
                        break
                    end
                end
            end
            
            if hasGun then
                local murderer = GetMurderer()
                if murderer and murderer.Character and murderer.Character:FindFirstChild("Head") then
                    char.HumanoidRootPart.CFrame = murderer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 8)
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, murderer.Character.Head.Position)
                end
            end
        end
        task.wait(0.5)
    end
end

-- ==================== AIMBOT + PREDICTION ====================
local function GetClosestPlayerInFOV(fovRadius)
    local closest = nil
    local closestDist = fovRadius
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") and player.Character:FindFirstChild("Humanoid") then
            if player.Character.Humanoid.Health > 0 then
                local head = player.Character.Head
                local targetPos = head.Position
                
                if predictionEnabled then
                    local velocity = player.Character.HumanoidRootPart and player.Character.HumanoidRootPart.Velocity or Vector3.zero
                    local dist = (head.Position - Camera.CFrame.Position).Magnitude
                    local timeToTarget = dist / 500
                    targetPos = head.Position + velocity * timeToTarget
                end
                
                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPos)
                if onScreen then
                    local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                    if dist2D < closestDist then
                        closestDist = dist2D
                        closest = player
                    end
                end
            end
        end
    end
    return closest
end

local function AimbotLoop()
    while AimbotEnabled do
        local target = GetClosestPlayerInFOV(200)
        if target and target.Character and target.Character:FindFirstChild("Head") then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
        end
        RunService.RenderStepped:Wait()
    end
end

-- ==================== SILENT AIM ====================
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local args = {...}
    local method = getnamecallmethod()
    
    if SilentAimEnabled and method == "FireServer" and self.Name == "Shoot" then
        local target = GetClosestPlayerInFOV(300)
        if target and target.Character and target.Character:FindFirstChild("Head") then
            return oldNamecall(self, target.Character.Head.Position)
        end
    end
    
    return oldNamecall(self, ...)
end)

-- ==================== TRIGGERBOT ====================
local function TriggerBotLoop()
    while TriggerBotEnabled do
        local target = GetClosestPlayerInFOV(40)
        if target then
            mouse1press()
            task.wait(0.03)
            mouse1release()
        end
        task.wait(0.08)
    end
end

-- ==================== KILL AURA ====================
local function KillAuraLoop()
    while killAuraEnabled do
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") then
                    if player.Character.Humanoid.Health > 0 then
                        local dist = (player.Character.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude
                        if dist < 8 then
                            char.HumanoidRootPart.CFrame = player.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 1.5)
                            task.wait(0.05)
                            local tool = char:FindFirstChildOfClass("Tool")
                            if tool and tool:FindFirstChild("Shoot") then
                                tool.Shoot:FireServer(player.Character.HumanoidRootPart.Position)
                            end
                            task.wait(0.1)
                        end
                    end
                end
            end
        end
        task.wait(0.01)
    end
end

-- ==================== INSTA KILL ====================
local function InstaKillLoop()
    while instaKill do
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
                    local dist = (player.Character.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude
                    if dist < 6 then
                        local tool = char:FindFirstChildOfClass("Tool")
                        if tool and tool:FindFirstChild("Shoot") then
                            tool.Shoot:FireServer(player.Character.HumanoidRootPart.Position)
                        end
                    end
                end
            end
        end
        task.wait(0.001)
    end
end

-- ==================== AUTO DODGE ====================
local function AutoDodgeLoop()
    while AutoDodgeEnabled do
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                    local dist = (player.Character.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude
                    if dist < 12 then
                        local dodgeDir = (char.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Unit
                        char.HumanoidRootPart.CFrame = CFrame.new(char.HumanoidRootPart.Position + dodgeDir * 25 + Vector3.new(0, 8, 0))
                        break
                    end
                end
            end
        end
        task.wait(0.03)
    end
end

-- ==================== ESP PLAYERS ====================
local function CreatePlayerESP(player)
    if player == LocalPlayer then return end
    local box = Drawing.new("Square"); box.Visible = false; box.Thickness = 2; box.Filled = false
    local name = Drawing.new("Text"); name.Visible = false; name.Size = 13; name.Center = true; name.Outline = true
    local hpBar = Drawing.new("Line"); hpBar.Visible = false; hpBar.Thickness = 2
    local tracers = {}
    for i = 1, 2 do
        local t = Drawing.new("Line"); t.Visible = false; t.Thickness = 1.5; table.insert(tracers, t)
    end
    espObjects[player] = {Box = box, Name = name, HP = hpBar, Tracers = tracers}
end

local function UpdatePlayerESP()
    for player, data in pairs(espObjects) do
        if player and player.Character and player.Character:FindFirstChild("Head") and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") then
            local root = player.Character.HumanoidRootPart
            local head = player.Character.Head
            local hum = player.Character.Humanoid
            
            local rp, ro = Camera:WorldToViewportPoint(root.Position)
            local hp, ho = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
            
            if ro and ho then
                local h = math.abs(hp.Y - rp.Y)
                local w = h / 1.8
                
                data.Box.Size = Vector2.new(w, h)
                data.Box.Position = Vector2.new(rp.X - w/2, hp.Y - h)
                data.Box.Visible = true
                
                -- Роль и цвет
                local color = Color3.fromRGB(0, 255, 0)
                local role = "Innocent"
                local tool = player.Character:FindFirstChildOfClass("Tool")
                if tool then
                    if tool.Name == "Knife" or tool:FindFirstChild("Knife") then
                        color = Color3.fromRGB(255, 0, 0); role = "MURDERER"
                    elseif tool.Name == "Gun" then
                        color = Color3.fromRGB(0, 120, 255); role = "SHERIFF"
                    end
                end
                if player.Backpack:FindFirstChild("Gun") then
                    color = Color3.fromRGB(0, 120, 255); role = "SHERIFF"
                end
                
                data.Box.Color = color
                data.Name.Text = player.Name .. " [" .. role .. "]"
                data.Name.Position = Vector2.new(rp.X, hp.Y - 32)
                data.Name.Color = color
                data.Name.Visible = true
                
                -- HP bar
                local pct = hum.Health / hum.MaxHealth
                local hx = rp.X - w/2
                data.HP.From = Vector2.new(hx, rp.Y - 3)
                data.HP.To = Vector2.new(hx + w * pct, rp.Y - 3)
                data.HP.Color = pct > 0.5 and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
                data.HP.Visible = true
                
                -- Tracers
                local sb = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                for i, t in pairs(data.Tracers) do
                    t.From = Vector2.new(rp.X + (i-1.5)*2, rp.Y)
                    t.To = sb; t.Color = color; t.Transparency = 0.4; t.Visible = true
                end
            else
                data.Box.Visible = false; data.Name.Visible = false; data.HP.Visible = false
                for _, t in pairs(data.Tracers) do t.Visible = false end
            end
        end
    end
end

-- ==================== GUN ESP ====================
local function CreateGunESP(obj)
    if gunESPObjects[obj] then return end
    local hl = Instance.new("Highlight", obj)
    hl.Name = "GunESP_HL"
    hl.FillColor = Color3.fromRGB(255, 255, 0)
    hl.OutlineColor = Color3.fromRGB(255, 200, 0)
    hl.FillTransparency = 0.3
    
    local bb = Instance.new("BillboardGui", obj)
    bb.Name = "GunESP_BB"
    bb.Size = UDim2.new(0, 100, 0, 25)
    bb.AlwaysOnTop = true
    
    local lbl = Instance.new("TextLabel", bb)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = "🔫 GUN"
    lbl.TextColor3 = Color3.fromRGB(255, 255, 0)
    lbl.TextStrokeTransparency = 0
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 14
    
    local tracer = Drawing.new("Line")
    tracer.Thickness = 2; tracer.Color = Color3.fromRGB(255, 255, 0); tracer.Transparency = 0.5; tracer.Visible = true
    gunESPObjects[obj] = {HL = hl, BB = bb, Tracer = tracer}
end

local function ScanGuns()
    while espEnabled do
        -- Очистк
