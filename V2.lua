-- LaskovDLC | Roblox Mobile Executor Script (Delta APK compatible)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Конфигурация функций
local Config = {
	ESPEnabled = true,
	ESPIncludeNPC = true,
	HitboxEnabled = true,
	HitboxSize = 6, -- размер куба/квадрата вокруг персонажа и NPC
	ShowHitboxBox = true, -- визуальный квадрат/рамка вокруг цели
}

-- Очистка старого UI при повторном запуске
local oldGui = CoreGui:FindFirstChild("LaskovDLC_UI")
if oldGui then
	oldGui:Destroy()
end

-- Создание UI меню с логотипом LaskovDLC
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LaskovDLC_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local okParent = pcall(function()
	ScreenGui.Parent = CoreGui
end)
if not okParent then
	ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Кнопка открытия/скрытия меню для мобильного экрана
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "OpenMenuBtn"
ToggleBtn.Size = UDim2.new(0, 110, 0, 34)
ToggleBtn.Position = UDim2.new(0, 14, 0.5, -17)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(24, 27, 36)
ToggleBtn.TextColor3 = Color3.fromRGB(56, 189, 248)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 12
ToggleBtn.Text = "LASKOV DLC"
ToggleBtn.Parent = ScreenGui

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 8)
ToggleCorner.Parent = ToggleBtn

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Color3.fromRGB(56, 189, 248)
ToggleStroke.Thickness = 1.2
ToggleStroke.Parent = ToggleBtn

-- Основное окно меню
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 265, 0, 270)
MainFrame.Position = UDim2.new(0.5, -132, 0.5, -135)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 19, 26)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(45, 52, 68)
MainStroke.Thickness = 1.2
MainStroke.Parent = MainFrame

-- Шапка с логотипом LaskovDLC
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 46)
Header.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local LogoBadge = Instance.new("Frame")
LogoBadge.Size = UDim2.new(0, 28, 0, 28)
LogoBadge.Position = UDim2.new(0, 12, 0.5, -14)
LogoBadge.BackgroundColor3 = Color3.fromRGB(14, 116, 144)
LogoBadge.Parent = Header

local BadgeCorner = Instance.new("UICorner")
BadgeCorner.CornerRadius = UDim.new(0, 6)
BadgeCorner.Parent = LogoBadge

local BadgeText = Instance.new("TextLabel")
BadgeText.Size = UDim2.new(1, 0, 1, 0)
BadgeText.BackgroundTransparency = 1
BadgeText.Text = "L"
BadgeText.TextColor3 = Color3.fromRGB(255, 255, 255)
BadgeText.Font = Enum.Font.GothamBlack
BadgeText.TextSize = 15
BadgeText.Parent = LogoBadge

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -54, 0, 20)
TitleLabel.Position = UDim2.new(0, 48, 0, 6)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "LaskovDLC"
TitleLabel.TextColor3 = Color3.fromRGB(248, 250, 252)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Header

local SubLabel = Instance.new("TextLabel")
SubLabel.Size = UDim2.new(1, -54, 0, 14)
SubLabel.Position = UDim2.new(0, 48, 0, 25)
SubLabel.BackgroundTransparency = 1
SubLabel.Text = "ESP (Players + NPC) & Hitbox"
SubLabel.TextColor3 = Color3.fromRGB(56, 189, 248)
SubLabel.Font = Enum.Font.GothamMedium
SubLabel.TextSize = 10
SubLabel.TextXAlignment = Enum.TextXAlignment.Left
SubLabel.Parent = Header

ToggleBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = not MainFrame.Visible
end)

-- Вспомогательная функция создания переключателей
local function createToggle(text, yPos, initial, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -24, 0, 34)
	btn.Position = UDim2.new(0, 12, 0, yPos)
	btn.BackgroundColor3 = initial and Color3.fromRGB(20, 83, 45) or Color3.fromRGB(30, 35, 48)
	btn.TextColor3 = Color3.fromRGB(241, 245, 249)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.Text = text .. ": " .. (initial and "ON" or "OFF")
	btn.Parent = MainFrame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = btn

	local state = initial
	btn.MouseButton1Click:Connect(function()
		state = not state
		btn.Text = text .. ": " .. (state and "ON" or "OFF")
		btn.BackgroundColor3 = state and Color3.fromRGB(20, 83, 45) or Color3.fromRGB(30, 35, 48)
		callback(state)
	end)
end

createToggle("ESP All (Players + NPC)", 56, Config.ESPEnabled, function(v)
	Config.ESPEnabled = v
end)

createToggle("Include NPCs in ESP", 96, Config.ESPIncludeNPC, function(v)
	Config.ESPIncludeNPC = v
end)

createToggle("Hitbox Square / Cube", 136, Config.HitboxEnabled, function(v)
	Config.HitboxEnabled = v
end)

-- Контроллер размера Hitbox (- / +)
local SizeRow = Instance.new("Frame")
SizeRow.Size = UDim2.new(1, -24, 0, 44)
SizeRow.Position = UDim2.new(0, 12, 0, 178)
SizeRow.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
SizeRow.Parent = MainFrame

local SizeCorner = Instance.new("UICorner")
SizeCorner.CornerRadius = UDim.new(0, 8)
SizeCorner.Parent = SizeRow

local SizeLabel = Instance.new("TextLabel")
SizeLabel.Size = UDim2.new(0.55, -8, 1, 0)
SizeLabel.Position = UDim2.new(0, 10, 0, 0)
SizeLabel.BackgroundTransparency = 1
SizeLabel.Text = "Hitbox Size: " .. tostring(Config.HitboxSize)
SizeLabel.TextColor3 = Color3.fromRGB(226, 232, 240)
SizeLabel.Font = Enum.Font.GothamBold
SizeLabel.TextSize = 12
SizeLabel.TextXAlignment = Enum.TextXAlignment.Left
SizeLabel.Parent = SizeRow

local MinusBtn = Instance.new("TextButton")
MinusBtn.Size = UDim2.new(0, 36, 0, 28)
MinusBtn.Position = UDim2.new(1, -82, 0.5, -14)
MinusBtn.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
MinusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinusBtn.Font = Enum.Font.GothamBold
MinusBtn.TextSize = 14
MinusBtn.Text = "-"
MinusBtn.Parent = SizeRow
Instance.new("UICorner", MinusBtn).CornerRadius = UDim.new(0, 6)

local PlusBtn = Instance.new("TextButton")
PlusBtn.Size = UDim2.new(0, 36, 0, 28)
PlusBtn.Position = UDim2.new(1, -42, 0.5, -14)
PlusBtn.BackgroundColor3 = Color3.fromRGB(2, 132, 199)
PlusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PlusBtn.Font = Enum.Font.GothamBold
PlusBtn.TextSize = 14
PlusBtn.Text = "+"
PlusBtn.Parent = SizeRow
Instance.new("UICorner", PlusBtn).CornerRadius = UDim.new(0, 6)

local function refreshSizeLabel()
	SizeLabel.Text = "Hitbox Size: " .. tostring(Config.HitboxSize)
end

MinusBtn.MouseButton1Click:Connect(function()
	Config.HitboxSize = math.max(2, Config.HitboxSize - 1)
	refreshSizeLabel()
end)

PlusBtn.MouseButton1Click:Connect(function()
	Config.HitboxSize = math.min(30, Config.HitboxSize + 1)
	refreshSizeLabel()
end)

-- Поиск всех целей: игроки + NPC (модели с Humanoid и RootPart, не являющиеся LocalPlayer)
local function getTargets()
	local list = {}
	local playerChars = {}

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			playerChars[plr.Character] = true
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
			if hum and hrp and hum.Health > 0 then
				table.insert(list, {
					model = plr.Character,
					hrp = hrp,
					hum = hum,
					label = plr.DisplayName .. " [PLR]",
					isNPC = false,
				})
			end
		end
	end

	if Config.ESPEnabled and Config.ESPIncludeNPC or Config.HitboxEnabled then
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if obj:IsA("Model") and not playerChars[obj] and obj ~= LocalPlayer.Character then
				local hum = obj:FindFirstChildOfClass("Humanoid")
				local hrp = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
				if hum and hrp and hum.Health > 0 then
					table.insert(list, {
						model = obj,
						hrp = hrp,
						hum = hum,
						label = obj.Name .. " [NPC]",
						isNPC = true,
					})
				end
			end
		end
	end

	return list
end

-- 2D ESP рамки через Drawing API (если поддерживается экзекутором)
local hasDrawing = type(Drawing) == "table" and type(Drawing.new) == "function"
local espPool = {}

local function getOrCreateESP(key)
	if not hasDrawing then
		return nil
	end
	if not espPool[key] then
		local box = Drawing.new("Square")
		box.Thickness = 1.6
		box.Filled = false
		box.Visible = false

		local tag = Drawing.new("Text")
		tag.Size = 13
		tag.Center = true
		tag.Outline = true
		tag.Visible = false

		espPool[key] = { box = box, tag = tag }
	end
	return espPool[key]
end

local function hideAllESP()
	for _, entry in pairs(espPool) do
		entry.box.Visible = false
		entry.tag.Visible = false
	end
end

-- Визуальный квадрат/бокс Hitbox вокруг цели в 3D пространстве
local hitboxBoxes = {}

local function updateHitboxVisual(target)
	local key = target.hrp
	local box = hitboxBoxes[key]

	if not Config.HitboxEnabled or not Config.ShowHitboxBox then
		if box then
			box.Visible = false
		end
		return
	end

	if not box then
		box = Instance.new("BoxHandleAdornment")
		box.Name = "LaskovDLC_HitboxSquare"
		box.Adornee = target.hrp
		box.AlwaysOnTop = true
		box.ZIndex = 5
		box.Transparency = 0.65
		box.Parent = CoreGui
		hitboxBoxes[key] = box
	end

	local sz = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize)
	box.Size = sz
	box.Color3 = target.isNPC and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(56, 189, 248)
	box.Visible = true
end

-- Очистка старых BoxHandleAdornment для несуществующих частей
local function cleanupHitboxes(activeHrps)
	for hrp, box in pairs(hitboxBoxes) do
		if not activeHrps[hrp] or not hrp.Parent then
			pcall(function()
				box:Destroy()
			end)
			hitboxBoxes[hrp] = nil
		end
	end
end

-- Основной цикл обновления
RunService.RenderStepped:Connect(function()
	if not Camera then
		Camera = Workspace.CurrentCamera
	end
	if not Camera then
		return
	end

	local targets = getTargets()
	local activeKeys = {}
	local activeHrps = {}

	if not Config.ESPEnabled then
		hideAllESP()
	end

	for idx, t in ipairs(targets) do
		activeHrps[t.hrp] = true
		updateHitboxVisual(t)

		local showESP = Config.ESPEnabled and ((not t.isNPC) or Config.ESPIncludeNPC)
		if showESP and hasDrawing then
			local key = tostring(t.hrp:GetDebugId()) .. "_" .. tostring(idx)
			activeKeys[key] = true
			local entry = getOrCreateESP(key)

			local pos, onScreen = Camera:WorldToViewportPoint(t.hrp.Position)
			if onScreen and pos.Z > 0 then
				local dist = pos.Z
				local w = math.clamp(2200 / dist, 18, 160)
				local h = math.clamp(3200 / dist, 28, 220)
				local col = t.isNPC and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(34, 197, 94)

				entry.box.Size = Vector2.new(w, h)
				entry.box.Position = Vector2.new(pos.X - w / 2, pos.Y - h / 2)
				entry.box.Color = col
				entry.box.Visible = true

				entry.tag.Text = string.format("%s [%dHP | %dm]", t.label, math.floor(t.hum.Health), math.floor(dist))
				entry.tag.Position = Vector2.new(pos.X, pos.Y - h / 2 - 14)
				entry.tag.Color = col
				entry.tag.Visible = true
			else
				entry.box.Visible = false
				entry.tag.Visible = false
			end
		end
	end

	if hasDrawing then
		for k, entry in pairs(espPool) do
			if not activeKeys[k] then
				entry.box.Visible = false
				entry.tag.Visible = false
			end
		end
	end

	cleanupHitboxes(activeHrps)
end)
