local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")

local isFlying = false
local flySpeed = 50 -- скорость полёта
local keyCode = Enum.KeyCode.F -- клавиша для включения полёта

-- Отключаем гравитацию и физику для полёта
local originalGravity = workspace.Gravity
workspace.Gravity = 0

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	-- Если игрок печатает в чате, не включаем полёт
	if gameProcessed then return end

	if input.KeyCode == keyCode then
		isFlying = not isFlying

		if isFlying then
			humanoid.PlatformStand = true -- отключаем обычную физику персонажа
		else
			humanoid.PlatformStand = false
			workspace.Gravity = originalGravity -- возвращаем гравитацию
		end
	end
end)

game:GetService("RunService").RenderStepped:Connect(function()
	if not isFlying or not humanoidRootPart then return end

	local velocity = Vector3.new(0, 0, 0)

	-- Управление полётом через WASD + мышь (упрощённо)
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then
		velocity = velocity + Vector3.new(0, 0, -flySpeed)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then
		velocity = velocity + Vector3.new(0, 0, flySpeed)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then
		velocity = velocity + Vector3.new(-flySpeed, 0, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then
		velocity = velocity + Vector3.new(flySpeed, 0, 0)
	end

	-- Вверх/вниз через пробел и Shift
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		velocity = velocity + Vector3.new(0, flySpeed, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
		velocity = velocity + Vector3.new(0, -flySpeed, 0)
	end

	humanoidRootPart.Velocity = velocity
end)
