-- سكربت Chop a Tree and Grow an Egg لـ Xeno
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- إعدادات افتراضية
local settings = {
	Fly = false,
	FlySpeed = 65,
	WalkSpeed = 32,
	JumpPower = 75,
	AutoCollectFruit = false,
	Noclip = false
}

-- إنشاء واجهة بسيطة
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ChopEggXenoGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 270, 0, 320)
MainFrame.Position = UDim2.new(0.05, 0, 0.25, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 38)
Title.BackgroundColor3 = Color3.fromRGB(35, 39, 48)
Title.Text = "Chop & Grow Egg | Xeno"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = Title

local Container = Instance.new("Frame")
Container.Size = UDim2.new(1, -20, 1, -50)
Container.Position = UDim2.new(0, 10, 0, 44)
Container.BackgroundTransparency = 1
Container.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 8)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Parent = Container

local function createToggle(text, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
	btn.Text = text .. ": OFF"
	btn.TextColor3 = Color3.fromRGB(230, 230, 230)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 13
	btn.Parent = Container

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 7)
	corner.Parent = btn

	local state = false
	btn.MouseButton1Click:Connect(function()
		state = not state
		btn.Text = text .. (state and ": ON" or ": OFF")
		btn.BackgroundColor3 = state and Color3.fromRGB(46, 134, 92) or Color3.fromRGB(45, 50, 62)
		callback(state)
	end)
end

local function createActionButton(text, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.BackgroundColor3 = Color3.fromRGB(58, 78, 122)
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 13
	btn.Parent = Container

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 7)
	corner.Parent = btn

	btn.MouseButton1Click:Connect(callback)
end

-- نظام الطيران (Fly)
local flyBodyVel, flyBodyGyro
local function setFly(enabled)
	settings.Fly = enabled
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if enabled and hrp and hum then
		hum.PlatformStand = true
		flyBodyVel = Instance.new("BodyVelocity")
		flyBodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		flyBodyVel.Velocity = Vector3.zero
		flyBodyVel.Parent = hrp

		flyBodyGyro = Instance.new("BodyGyro")
		flyBodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
		flyBodyGyro.P = 1e4
		flyBodyGyro.CFrame = hrp.CFrame
		flyBodyGyro.Parent = hrp
	else
		if flyBodyVel then flyBodyVel:Destroy() flyBodyVel = nil end
		if flyBodyGyro then flyBodyGyro:Destroy() flyBodyGyro = nil end
		if hum then hum.PlatformStand = false end
	end
end

RunService.RenderStepped:Connect(function()
	if settings.Fly and flyBodyVel and flyBodyGyro then
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end

		local moveDir = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.new(0, 1, 0) end

		if moveDir.Magnitude > 0 then
			moveDir = moveDir.Unit
		end

		flyBodyVel.Velocity = moveDir * settings.FlySpeed
		flyBodyGyro.CFrame = camera.CFrame
	end
end)

-- اختراق الجدران (Noclip)
RunService.Stepped:Connect(function()
	if settings.Noclip and player.Character then
		for _, part in ipairs(player.Character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end
end)

-- تطبيق السرعة والقفز
local function applyStats()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.UseJumpPower = true
		hum.WalkSpeed = settings.WalkSpeed
		hum.JumpPower = settings.JumpPower
	end
end

player.CharacterAdded:Connect(function()
	task.wait(0.5)
	if settings.Fly then setFly(false) end
	applyStats()
end)

-- سحب الفواكه القريبة تلقائياً بعد إسقاطها من الأشجار
task.spawn(function()
	while task.wait(0.35) do
		if settings.AutoCollectFruit then
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp then
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj:IsA("BasePart") and (string.find(string.lower(obj.Name), "fruit") or string.find(string.lower(obj.Name), "apple") or string.find(string.lower(obj.Name), "banana")) then
						if obj.Anchored == false and (obj.Position - hrp.Position).Magnitude < 120 then
							obj.CFrame = hrp.CFrame
						end
					end
				end
			end
		end
	end
end)

-- أزرار الواجهة
createToggle("طيران (WASD + Space/Ctrl)", function(state)
	setFly(state)
end)

createToggle("اختراق الجدران (Noclip)", function(state)
	settings.Noclip = state
end)

createToggle("سحب الفواكه القريبة", function(state)
	settings.AutoCollectFruit = state
end)

createToggle("سرعة وقفز عالي", function(state)
	settings.WalkSpeed = state and 55 or 16
	settings.JumpPower = state and 95 or 50
	applyStats()
end)

createActionButton("زيادة سرعة الطيران (+20)", function()
	settings.FlySpeed = math.min(settings.FlySpeed + 20, 200)
end)

createActionButton("إخفاء / إظهار القائمة (RightShift)", function()
	MainFrame.Visible = not MainFrame.Visible
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.RightShift then
		MainFrame.Visible = not MainFrame.Visible
	end
end)