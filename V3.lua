-- LaskovDLC V3 | Roblox Mobile Executor Script (Delta APK compatible)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Config = {
	ESPEnabled = true,
	ESPIncludeNPC = true,
	ShowBox2D = true,
	ShowHitboxSquare = true, -- квадрат вокруг игрока / NPC
	HitboxEnabled = true,
	HitboxSize = 8, -- размер хитбокса (studs)
	ExpandHead = false, -- опционально расширять голову (осторожно при проверках античита игры)
}

-- Очистка предыдущего UI и старых объектов
local oldGui = CoreGui:FindFirstChild("LaskovDLC_UI")
if oldGui then
	oldGui:Destroy()
end

local oldVisualFolder = CoreGui:FindFirstChild("LaskovDLC_Visuals")
if oldVisualFolder then
	oldVisualFolder:Destroy()
end

local VisualFolder = Instance.new("Folder")
VisualFolder.Name = "LaskovDLC_Visuals"
pcall(function()
	VisualFolder.Parent = CoreGui
end)
if not VisualFolder.Parent then
	VisualFolder.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- ==========================================
-- ИНТЕРФЕЙС МЕНЮ С ЛОГОТИПОМ LASKOV DLC
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LaskovDLC_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

pcall(function()
	ScreenGui.Parent = CoreGui
end)
if not ScreenGui.Parent then
	ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "OpenMenuBtn"
ToggleBtn.Size = UDim2.new(0, 114, 0, 34)
ToggleBtn.Position = UDim2.new(0, 14, 0.5, -17)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
ToggleBtn.TextColor3 = Color3.fromRGB(56, 189, 248)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 12
ToggleBtn.Text = "LASKOV DLC"
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 8)

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Color3.fromRGB(56, 189, 248)
ToggleStroke.Thickness = 1.2
ToggleStroke.Parent = ToggleBtn

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 272, 0, 296)
MainFrame.Position = UDim2.new(0.5, -136, 0.5, -148)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 18, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(45, 53, 70)
MainStroke.Thickness = 1.2
MainStroke.Parent = MainFrame

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 46)
Header.BackgroundColor3 = Color3.fromRGB(22, 27, 38)
Header.BorderSizePixel = 0
Header.Parent = MainFrame
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

local LogoBadge = Instance.new("Frame")
LogoBadge.Size = UDim2.new(0, 28, 0, 28)
LogoBadge.Position = UDim2.new(0, 12, 0.5, -14)
LogoBadge.BackgroundColor3 = Color3.fromRGB(2, 132, 199)
LogoBadge.Parent = Header
Instance.new("UICorner", LogoBadge).CornerRadius = UDim.new(0, 6)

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
SubLabel.Text = "Fixed ESP (Players + NPC) & Hitbox"
SubLabel.TextColor3 = Color3.fromRGB(56, 189, 248)
SubLabel.Font = Enum.Font.GothamMedium
SubLabel.TextSize = 10
SubLabel.TextXAlignment = Enum.TextXAlignment.Left
SubLabel.Parent = Header

ToggleBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = not MainFrame.Visible
end)

local function createToggle(text, yPos, initial, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -24, 0, 32)
	btn.Position = UDim2.new(0, 12, 0, yPos)
	btn.BackgroundColor3 = initial and Color3.fromRGB(20, 83, 45) or Color3.fromRGB(29, 35, 48)
	btn.TextColor3 = Color3.fromRGB(241, 245, 249)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.Text = text .. ": " .. (initial and "ON" or "OFF")
	btn.Parent = MainFrame
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

	local state = initial
	btn.MouseButton1Click:Connect(function()
		state = not state
		btn.Text = text .. ": " .. (state and "ON" or "OFF")
		btn.BackgroundColor3 = state and Color3.fromRGB(20, 83, 45) or Color3.fromRGB(29, 35, 48)
		callback(state)
	end)
end

createToggle("ESP (Players + NPC)", 54, Config.ESPEnabled, function(v)
	Config.ESPEnabled = v
end)

createToggle("ESP Include NPC", 92, Config.ESPIncludeNPC, function(v)
	Config.ESPIncludeNPC = v
end)

createToggle("Hitbox Expand (Plr + NPC)", 130, Config.HitboxEnabled, function(v)
	Config.HitboxEnabled = v
end)

createToggle("Hitbox Square Around Target", 168, Config.ShowHitboxSquare, function(v)
	Config.ShowHitboxSquare = v
end)

local SizeRow = Instance.new("Frame")
SizeRow.Size = UDim2.new(1, -24, 0, 42)
SizeRow.Position = UDim2.new(0, 12, 0, 208)
SizeRow.BackgroundColor3 = Color3.fromRGB(24, 29, 40)
SizeRow.Parent = MainFrame
Instance.new("UICorner", SizeRow).CornerRadius = UDim.new(0, 8)

local SizeLabel = Instance.new("TextLabel")
SizeLabel.Size = UDim2.new(0.56, -8, 1, 0)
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

local function refreshSizeText()
	SizeLabel.Text = "Hitbox Size: " .. tostring(Config.HitboxSize)
end

MinusBtn.MouseButton1Click:Connect(function()
	Config.HitboxSize = math.max(2, Config.HitboxSize - 1)
	refreshSizeText()
end)

PlusBtn.MouseButton1Click:Connect(function()
	Config.HitboxSize = math.min(35, Config.HitboxSize + 1)
	refreshSizeText()
end)

-- ==========================================
-- ПОИСК ЦЕЛЕЙ (ИГРОКИ И NPC)
-- ==========================================
local function getRootPart(model)
	return model:FindFirstChild("HumanoidRootPart")
		or model:FindFirstChild("UpperTorso")
		or model:FindFirstChild("Torso")
		or model.PrimaryPart
end

local function collectTargets()
	local targets = {}
	local seenModels = {}
	local playerModelSet = {}

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			playerModelSet[plr.Character] = true
		end
	end

	-- Игроки
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		if plr ~= LocalPlayer and char and not seenModels[char] then
			local hum = char:FindFirstChildOfClass("Humanoid")
			local root = getRootPart(char)
			if hum and root and hum.Health > 0 then
				seenModels[char] = true
				table.insert(targets, {
					model = char,
					root = root,
					hum = hum,
					name = plr.DisplayName ~= "" and plr.DisplayName or plr.Name,
					isNPC = false,
				})
			end
		end
	end

	-- NPC (любые модели с живым Humanoid вне персонажей игроков)
	if Config.ESPIncludeNPC or Config.HitboxEnabled then
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if obj:IsA("Model") and not seenModels[obj] and not playerModelSet[obj] and obj ~= LocalPlayer.Character then
				local hum = obj:FindFirstChildOfClass("Humanoid")
				local root = getRootPart(obj)
				if hum and root and hum.Health > 0 then
					seenModels[obj] = true
					table.insert(targets, {
						model = obj,
						root = root,
						hum = hum,
						name = obj.Name,
						isNPC = true,
					})
				end
			end
		end
	end

	return targets
end

-- ==========================================
-- УПРАВЛЕНИЕ ХИТБОКСАМИ (ИГРОКИ + NPC)
-- ==========================================
local originalParts = {} -- [BasePart] = { Size = Vector3, Transparency = number, CanCollide = boolean }

local function saveAndExpandPart(part, targetSize)
	if not part or not part:IsA("BasePart") then
		return
	end
	if not originalParts[part] then
		originalParts[part] = {
			Size = part.Size,
			Transparency = part.Transparency,
			CanCollide = part.CanCollide,
		}
	end
	part.Size = targetSize
	part.CanCollide = false
	if part.Transparency < 0.7 then
		part.Transparency = 0.75
	end
end

local function restoreAllParts()
	for part, data in pairs(originalParts) do
		if part and part.Parent then
			pcall(function()
				part.Size = data.Size
				part.Transparency = data.Transparency
				part.CanCollide = data.CanCollide
			end)
		end
		originalParts[part] = nil
	end
end

local function updateHitboxes(targets)
	if not Config.HitboxEnabled then
		restoreAllParts()
		return
	end

	local activeParts = {}
	local hrpSize = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize)

	for _, t in ipairs(targets) do
		local hrp = t.model:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:IsA("BasePart") then
			activeParts[hrp] = true
			saveAndExpandPart(hrp, hrpSize)
		end

		if Config.ExpandHead then
			local head = t.model:FindFirstChild("Head")
			if head and head:IsA("BasePart") then
				activeParts[head] = true
				local hSize = math.max(2, Config.HitboxSize * 0.45)
				saveAndExpandPart(head, Vector3.new(hSize, hSize, hSize))
			end
		end
	end

	for part, data in pairs(originalParts) do
		if not activeParts[part] then
			if part and part.Parent then
				pcall(function()
					part.Size = data.Size
					part.Transparency = data.Transparency
					part.CanCollide = data.CanCollide
				end)
			end
			originalParts[part] = nil
		end
	end
end

-- ==========================================
-- ТОЧНЫЙ 3D-TO-2D ESP И КВАДРАТ ВОКРУГ ЦЕЛИ
-- ==========================================
local hasDrawing = type(Drawing) == "table" and type(Drawing.new) == "function"
local espDrawings = {} -- [Model] = { box = Square, hbSquare = Square, label = Text }
local billboardCache = {} -- [Model] = BillboardGui (резерв, если Drawing не работает)

local function getModelBounds(model, root)
	local ok, cf, size = pcall(function()
		return model:GetBoundingBox()
	end)
	if ok and cf and size and size.Magnitude > 0.1 then
		return cf, size
	end
	return root.CFrame, Vector3.new(4, 5.5, 2)
end

local function projectModelToScreen(model, root)
	local cf, size = getModelBounds(model, root)
	local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5

	local corners = {
		cf * Vector3.new(-hx, -hy, -hz),
		cf * Vector3.new(-hx, -hy, hz),
		cf * Vector3.new(-hx, hy, -hz),
		cf * Vector3.new(-hx, hy, hz),
		cf * Vector3.new(hx, -hy, -hz),
		cf * Vector3.new(hx, -hy, hz),
		cf * Vector3.new(hx, hy, -hz),
		cf * Vector3.new(hx, hy, hz),
	}

	local minX, minY = math.huge, math.huge
	local maxX, maxY = -math.huge, -math.huge
	local anyBehind = false
	local anyOnScreen = false

	local vpSize = Camera.ViewportSize

	for _, corner in ipairs(corners) do
		local screenPos, visible = Camera:WorldToViewportPoint(corner)
		if screenPos.Z <= 0 then
			anyBehind = true
		end
		if visible or screenPos.Z > 0 then
			if screenPos.X < minX then minX = screenPos.X end
			if screenPos.X > maxX then maxX = screenPos.X end
			if screenPos.Y < minY then minY = screenPos.Y end
			if screenPos.Y > maxY then maxY = screenPos.Y end
		end
		if visible and screenPos.Z > 0 and screenPos.X >= 0 and screenPos.X <= vpSize.X and screenPos.Y >= 0 and screenPos.Y <= vpSize.Y then
			anyOnScreen = true
		end
	end

	if anyBehind or not anyOnScreen then
		return nil
	end

	minX = math.clamp(minX, -200, vpSize.X + 200)
	maxX = math.clamp(maxX, -200, vpSize.X + 200)
	minY = math.clamp(minY, -200, vpSize.Y + 200)
	maxY = math.clamp(maxY, -200, vpSize.Y + 200)

	if (maxX - minX) < 4 or (maxY - minY) < 6 then
		return nil
	end

	local dist = (Camera.CFrame.Position - root.Position).Magnitude
	return {
		minX = minX,
		minY = minY,
		maxX = maxX,
		maxY = maxY,
		width = maxX - minX,
		height = maxY - minY,
		centerX = (minX + maxX) * 0.5,
		centerY = (minY + maxY) * 0.5,
		distance = dist,
	}
end

local function ensureDrawingSet(model)
	if not hasDrawing then
		return nil
	end
	if not espDrawings[model] then
		local box = Drawing.new("Square")
		box.Thickness = 1.8
		box.Filled = false
		box.Visible = false

		local hbSquare = Drawing.new("Square")
		hbSquare.Thickness = 2
		hbSquare.Filled = false
		hbSquare.Visible = false

		local label = Drawing.new("Text")
		label.Size = 13
		label.Center = true
		label.Outline = true
		label.Visible = false

		espDrawings[model] = {
			box = box,
			hbSquare = hbSquare,
			label = label,
		}
	end
	return espDrawings[model]
end

local function hideAllDrawings()
	for model, set in pairs(espDrawings) do
		if set.box then set.box.Visible = false end
		if set.hbSquare then set.hbSquare.Visible = false end
		if set.label then set.label.Visible = false end
		if not model or not model.Parent then
			pcall(function()
				set.box:Remove()
				set.hbSquare:Remove()
				set.label:Remove()
			end)
			espDrawings[model] = nil
		end
	end
end

-- Резервный квадрат-рамка через BillboardGui (если Drawing недоступен в сборке Delta)
local function updateFallbackSquare(target, showSquare)
	local model = target.model
	local bb = billboardCache[model]

	if not showSquare or not target.root or not target.root.Parent then
		if bb then
			bb.Enabled = false
		end
		return
	end

	if not bb then
		bb = Instance.new("BillboardGui")
		bb.Name = "LaskovDLC_Square"
		bb.AlwaysOnTop = true
		bb.LightInfluence = 0
		bb.Adornee = target.root
		bb.Parent = VisualFolder

		local frame = Instance.new("Frame")
		frame.Name = "SquareOutline"
		frame.Size = UDim2.new(1, 0, 1, 0)
		frame.BackgroundTransparency = 1
		frame.Parent = bb

		local stroke = Instance.new("UIStroke")
		stroke.Name = "Border"
		stroke.Thickness = 2
		stroke.Parent = frame

		billboardCache[model] = bb
	end

	local sqSize = math.max(2, Config.HitboxSize)
	bb.Size = UDim2.new(sqSize, 0, sqSize, 0)
	bb.Enabled = true

	local frame = bb:FindFirstChild("SquareOutline")
	local stroke = frame and frame:FindFirstChild("Border")
	if stroke then
		stroke.Color = target.isNPC and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(56, 189, 248)
	end
end

local function cleanupFallbackSquares(activeModels)
	for model, bb in pairs(billboardCache) do
		if not activeModels[model] or not model.Parent then
			pcall(function()
				bb:Destroy()
			end)
			billboardCache[model] = nil
		end
	end
end

-- ==========================================
-- ОСНОВНОЙ ЦИКЛ ОБНОВЛЕНИЯ
-- ==========================================
RunService.RenderStepped:Connect(function()
	Camera = Workspace.CurrentCamera
	if not Camera then
		return
	end

	local targets = collectTargets()
	updateHitboxes(targets)

	local activeModels = {}
	for _, t in ipairs(targets) do
		activeModels[t.model] = true
	end

	if not hasDrawing then
		for _, t in ipairs(targets) do
			local showSq = Config.ShowHitboxSquare and ((not t.isNPC) or Config.ESPIncludeNPC or Config.HitboxEnabled)
			updateFallbackSquare(t, showSq)
		end
		cleanupFallbackSquares(activeModels)
		return
	end

	for _, t in ipairs(targets) do
		local set = ensureDrawingSet(t.model)
		local allowTarget = (not t.isNPC) or Config.ESPIncludeNPC or Config.HitboxEnabled
		local rect = allowTarget and projectModelToScreen(t.model, t.root) or nil

		if rect then
			local baseColor = t.isNPC and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(34, 197, 94)
			local hbColor = t.isNPC and Color3.fromRGB(251, 146, 60) or Color3.fromRGB(56, 189, 248)

			-- ESP рамка по реальным габаритам модели
			local showESP = Config.ESPEnabled and ((not t.isNPC) or Config.ESPIncludeNPC)
			if showESP then
				set.box.Position = Vector2.new(rect.minX, rect.minY)
				set.box.Size = Vector2.new(rect.width, rect.height)
				set.box.Color = baseColor
				set.box.Visible = true

				local tagType = t.isNPC and "NPC" or "PLR"
				set.label.Text = string.format("%s [%s] | %dHP | %dm", t.name, tagType, math.floor(t.hum.Health), math.floor(rect.distance))
				set.label.Position = Vector2.new(rect.centerX, rect.minY - 16)
				set.label.Color = baseColor
				set.label.Visible = true
			else
				set.box.Visible = false
				set.label.Visible = false
			end

			-- Квадрат вокруг персонажа / NPC (масштабируется от HitboxSize)
			local showSquare = Config.ShowHitboxSquare and (Config.HitboxEnabled or (Config.ESPEnabled and ((not t.isNPC) or Config.ESPIncludeNPC)))
			if showSquare then
				local scaleFactor = math.clamp(Config.HitboxSize / 5, 0.4, 4.0)
				local side = math.clamp(math.max(rect.width, rect.height) * scaleFactor, 14, 340)
				set.hbSquare.Size = Vector2.new(side, side)
				set.hbSquare.Position = Vector2.new(rect.centerX - side * 0.5, rect.centerY - side * 0.5)
				set.hbSquare.Color = hbColor
				set.hbSquare.Visible = true
			else
				set.hbSquare.Visible = false
			end
		else
			set.box.Visible = false
			set.hbSquare.Visible = false
			set.label.Visible = false
		end
	end

	-- Скрытие/удаление рамок у вышедших или погибших сущностей
	for model, set in pairs(espDrawings) do
		if not activeModels[model] or not model.Parent then
			set.box.Visible = false
			set.hbSquare.Visible = false
			set.label.Visible = false
			if not model or not model.Parent then
				pcall(function()
					set.box:Remove()
					set.hbSquare:Remove()
					set.label:Remove()
				end)
				espDrawings[model] = nil
			end
		end
	end
end)
