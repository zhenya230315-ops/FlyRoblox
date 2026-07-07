local Players = game:GetService("Players")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

local defaultWalkSpeed = 16
local defaultJumpPower = 50

local currentWalkSpeed = defaultWalkSpeed
local currentJumpPower = defaultJumpPower

local function updateStats()
	humanoid.WalkSpeed = math.clamp(currentWalkSpeed, 0, 256)
	humanoid.JumpPower = math.clamp(currentJumpPower, 0, 256)
end

updateStats()

-- Получаем кнопки по именам
local gui = script.Parent
local btnSpeedDown = gui:FindFirstChild("BtnSpeedDown")
local btnSpeedUp = gui:FindFirstChild("BtnSpeedUp")
local btnJumpDown = gui:FindFirstChild("BtnJumpDown")
local btnJumpUp = gui:FindFirstChild("BtnJumpUp")
local btnReset = gui:FindFirstChild("BtnReset")

if btnSpeedDown then
	btnSpeedDown.MouseButton1Click:Connect(function()
		currentWalkSpeed = currentWalkSpeed - 2
		updateStats()
	end)
end

if btnSpeedUp then
	btnSpeedUp.MouseButton1Click:Connect(function()
		currentWalkSpeed = currentWalkSpeed + 2
		updateStats()
	end)
end

if btnJumpDown then
	btnJumpDown.MouseButton1Click:Connect(function()
		currentJumpPower = currentJumpPower - 5
		updateStats()
	end)
end

if btnJumpUp then
	btnJumpUp.MouseButton1Click:Connect(function()
		currentJumpPower = currentJumpPower + 5
		updateStats()
	end)
end

if btnReset then
	btnReset.MouseButton1Click:Connect(function()
		currentWalkSpeed = defaultWalkSpeed
		currentJumpPower = defaultJumpPower
		updateStats()
	end)
end

-- На случай респауна персонажа
player.CharacterAdded:Connect(function(newChar)
	character = newChar
	humanoid = character:WaitForChild("Humanoid")
	updateStats()
end)
