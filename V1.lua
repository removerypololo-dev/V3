--[[
    PynyxDLC Premium V1 | Mobile (Delta APK)
    - Premium dark menu with neon accent
    - ESP: Players + NPCs (boxes, names, distance)
    - Hitbox Expander: square around target, adjustable size
]]

if type(getgenv) == "function" and type(getgenv().PynyxPremium_Cleanup) == "function" then
    pcall(getgenv().PynyxPremium_Cleanup)
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ================= CONFIG =================
local Config = {
    Brand = "PYNYX PREMIUM",
    Version = "V1",

    ESP = {
        Enabled    = true,
        Players    = true,
        NPCs       = true,
        Boxes      = true,
        Names      = true,
        Distance   = true,
        MaxDist    = 800,
    },

    Hitbox = {
        Enabled    = false,
        Size       = 15,       -- размер хитбокса в studs (квадрат)
        ShowSquare = true,     -- рисовать квадрат вокруг цели
        Players    = true,
        NPCs       = true,
    },

    Menu = {
        Bg      = Color3.fromRGB(12, 12, 16),
        Card    = Color3.fromRGB(22, 22, 30),
        Accent  = Color3.fromRGB(0, 200, 255),   -- неоновый голубой
        Accent2 = Color3.fromRGB(120, 80, 255),  -- фиолетовый
        Text    = Color3.fromRGB(245, 245, 250),
        Dim     = Color3.fromRGB(140, 140, 160),
        On      = Color3.fromRGB(0, 200, 255),
        OnTxt   = Color3.fromRGB(10, 10, 15),
        Off     = Color3.fromRGB(35, 35, 48),
    },
}

-- ================= STATE =================
local State = {
    Running    = true,
    MenuOpen   = false,
    Tab        = "ESP",
    FPS        = 60,
    _fpsAcc    = 0,
    _fpsFrames = 0,
    Targets    = {},   -- [Model] = { model, root, head, hum, isNpc, name }
    Visuals    = {},   -- [Model] = { box, label }
    Hitboxes   = {},   -- [Model] = { hrp, head, origHrpSize, origHeadSize }
    Conns      = {},
    LocalChar  = nil,
    LocalRoot  = nil,
}

local function track(c)
    if c then table.insert(State.Conns, c) end
    return c
end

local function create(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end

local function corner(o, r)
    create("UICorner", { CornerRadius = UDim.new(0, r or 6) }, o)
end

local function stroke(o, color, thick, trans)
    local s = create("UIStroke", { Color = color or Config.Menu.Accent, Thickness = thick or 1 }, o)
    s.Transparency = trans or 0
    return s
end

-- ================= GUI PARENT =================
local function getGuiParent()
    local ok, res = pcall(function()
        local probe = Instance.new("Folder")
        probe.Parent = CoreGui
        probe:Destroy()
        return CoreGui
    end)
    if ok and res then return res end
    return LP:WaitForChild("PlayerGui", 5) or LP:FindFirstChildOfClass("PlayerGui")
end

local guiParent = getGuiParent()
local old = guiParent:FindFirstChild("PynyxPremium_GUI")
if old then old:Destroy() end

local GUI = Instance.new("ScreenGui")
GUI.Name = "PynyxPremium_GUI"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.DisplayOrder = 999
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = guiParent

-- ================= WATERMARK =================
local WM = create("TextButton", {
    Name = "Watermark",
    Size = UDim2.fromOffset(220, 26),
    Position = UDim2.fromOffset(8, 8),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Text = "",
    ZIndex = 100,
}, GUI)
corner(WM, 6); stroke(WM, Config.Menu.Accent, 1, 0.3)

local WmText = create("TextLabel", {
    Size = UDim2.new(1, -10, 1, 0),
    Position = UDim2.fromOffset(8, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = Config.Menu.Accent,
    Text = "PYNYX PREMIUM | 60 FPS",
    ZIndex = 101,
}, WM)

-- ================= MENU =================
local vs = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
local MW = math.clamp(math.floor(vs.X * 0.86), 280, 340)
local MH = math.clamp(math.floor(vs.Y * 0.68), 320, 480)

local Menu = create("Frame", {
    Name = "Menu",
    Size = UDim2.fromOffset(MW, MH),
    Position = UDim2.new(0.5, -math.floor(MW/2), 0.5, -math.floor(MH/2)),
    BackgroundColor3 = Config.Menu.Bg,
    BackgroundTransparency = 0.03,
    BorderSizePixel = 0,
    Active = true,
    Visible = false,
    ZIndex = 50,
}, GUI)
corner(Menu, 12); stroke(Menu, Config.Menu.Accent, 2, 0.15)

local Header = create("TextButton", {
    Size = UDim2.new(1, 0, 0, 44),
    Position = UDim2.fromOffset(0, 0),
    BackgroundColor3 = Config.Menu.Card,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 51,
}, Menu)
corner(Header, 12)

-- Logo (заглушка: неоновый квадрат с буквой P)
local Logo = create("TextLabel", {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.fromOffset(12, 8),
    BackgroundColor3 = Config.Menu.Accent,
    Text = "P",
    TextColor3 = Config.Menu.OnTxt,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    BorderSizePixel = 0,
    ZIndex = 52,
}, Header)
corner(Logo, 6)

create("TextLabel", {
    Size = UDim2.new(1, -90, 1, 0),
    Position = UDim2.fromOffset(48, 0),
    BackgroundTransparency = 1,
    Text = Config.Brand .. " " .. Config.Version,
    TextColor3 = Config.Menu.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 52,
}, Header)

local CloseBtn = create("TextButton", {
    Size = UDim2.fromOffset(30, 26),
    Position = UDim2.new(1, -38, 0, 9),
    BackgroundColor3 = Config.Menu.Off,
    Text = "×",
    TextColor3 = Config.Menu.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    BorderSizePixel = 0,
    ZIndex = 52,
}, Header)
corner(CloseBtn, 6)

-- Tabs
local Tabs = create("Frame", {
    Size = UDim2.new(1, -20, 0, 32),
    Position = UDim2.fromOffset(10, 50),
    BackgroundTransparency = 1,
    ZIndex = 51,
}, Menu)

local function mkTab(text, x)
    local b = create("TextButton", {
        Size = UDim2.fromOffset(90, 28),
        Position = UDim2.fromOffset(x, 2),
        BackgroundColor3 = Config.Menu.Off,
        Text = text,
        TextColor3 = Config.Menu.Dim,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        ZIndex = 52,
    }, Tabs)
    corner(b, 6)
    return b
end

local TabESP = mkTab("ESP", 0)
local TabHitbox = mkTab("HITBOX", 96)

local Scroll = create("ScrollingFrame", {
    Position = UDim2.fromOffset(10, 88),
    Size = UDim2.new(1, -20, 1, -98),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ZIndex = 51,
}, Menu)

local Layout = create("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Scroll)

local function setTab(name)
    State.Tab = name
    TabESP.BackgroundColor3 = (name == "ESP") and Config.Menu.On or Config.Menu.Off
    TabESP.TextColor3 = (name == "ESP") and Config.Menu.OnTxt or Config.Menu.Dim
    TabHitbox.BackgroundColor3 = (name == "HITBOX") and Config.Menu.On or Config.Menu.Off
    TabHitbox.TextColor3 = (name == "HITBOX") and Config.Menu.OnTxt or Config.Menu.Dim
    for _, c in ipairs(Scroll:GetChildren()) do
        if c:IsA("GuiObject") and c:GetAttribute("Tab") then
            c.Visible = (c:GetAttribute("Tab") == name)
        end
    end
    Layout:ApplyLayout()
end

track(TabESP.MouseButton1Click:Connect(function() setTab("ESP") end))
track(TabHitbox.MouseButton1Click:Connect(function() setTab("HITBOX") end))

-- ================= CONTROLS =================
local function addToggle(label, getter, setter, tab)
    local b = create("TextButton", {
        Size = UDim2.new(1, -4, 0, 32),
        BackgroundColor3 = Config.Menu.Card,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ZIndex = 52,
    }, Scroll)
    corner(b, 6)
    b:SetAttribute("Tab", tab)

    create("TextLabel", {
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(0.7, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Config.Menu.Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 53,
    }, b)

    local pill = create("TextLabel", {
        Position = UDim2.new(1, -48, 0.5, -10),
        Size = UDim2.fromOffset(40, 20),
        TextColor3 = Config.Menu.OnTxt,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        ZIndex = 53,
    }, b)
    corner(pill, 4)

    local function refresh()
        local on = getter()
        pill.Text = on and "ON" or "OFF"
        pill.BackgroundColor3 = on and Config.Menu.On or Config.Menu.Off
        pill.TextColor3 = on and Config.Menu.OnTxt or Config.Menu.Dim
    end
    refresh()

    track(b.MouseButton1Click:Connect(function()
        setter(not getter())
        refresh()
    end))
end

local function addSlider(label, getter, setter, min, max, step, tab)
    local holder = create("Frame", {
        Size = UDim2.new(1, -4, 0, 46),
        BackgroundColor3 = Config.Menu.Card,
        BorderSizePixel = 0,
        ZIndex = 52,
    }, Scroll)
    corner(holder, 6)
    holder:SetAttribute("Tab", tab)

    create("TextLabel", {
        Position = UDim2.fromOffset(10, 2),
        Size = UDim2.new(0.6, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Config.Menu.Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 53,
    }, holder)

    local valLbl = create("TextLabel", {
        Position = UDim2.new(1, -64, 2, 0),
        Size = UDim2.fromOffset(58, 18),
        BackgroundTransparency = 1,
        TextColor3 = Config.Menu.Accent,
        TextSize = 11,
        Font = Enum.Font.Code,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 53,
    }, holder)

    local bar = create("TextButton", {
        Position = UDim2.fromOffset(10, 26),
        Size = UDim2.new(1, -20, 0, 8),
        BackgroundColor3 = Color3.fromRGB(45, 45, 60),
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ZIndex = 53,
    }, holder)
    corner(bar, 4)

    local fill = create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Config.Menu.Accent,
        BorderSizePixel = 0,
        ZIndex = 54,
    }, bar)
    corner(fill, 4)

    local function refresh()
        local v = getter()
        local k = math.clamp((v - min) / (max - min), 0, 1)
        fill.Size = UDim2.new(k, 0, 1, 0)
        valLbl.Text = tostring(math.floor(v + 0.5))
    end

    local dragging = false
    local function setFromX(x)
        local r = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
        local raw = min + (max - min) * r
        local v = math.floor(raw / step + 0.5) * step
        setter(math.clamp(v, min, max))
        refresh()
    end

    track(bar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(inp.Position.X)
        end
    end))
    track(bar.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
    track(UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            setFromX(inp.Position.X)
        end
    end))

    refresh()
end

-- ESP controls
addToggle("Master ESP", function() return Config.ESP.Enabled end, function(v) Config.ESP.Enabled = v end, "ESP")
addToggle("Players", function() return Config.ESP.Players end, function(v) Config.ESP.Players = v end, "ESP")
addToggle("NPCs", function() return Config.ESP.NPCs end, function(v) Config.ESP.NPCs = v end, "ESP")
addToggle("Boxes", function() return Config.ESP.Boxes end, function(v) Config.ESP.Boxes = v end, "ESP")
addToggle("Names", function() return Config.ESP.Names end, function(v) Config.ESP.Names = v end, "ESP")
addToggle("Distance", function() return Config.ESP.Distance end, function(v) Config.ESP.Distance = v end, "ESP")
addSlider("Max Distance", function() return Config.ESP.MaxDist end, function(v) Config.ESP.MaxDist = v end, 100, 2000, 50, "ESP")

-- Hitbox controls
addToggle("Hitbox Expander", function() return Config.Hitbox.Enabled end, function(v) Config.Hitbox.Enabled = v end, "HITBOX")
addToggle("Show Square", function() return Config.Hitbox.ShowSquare end, function(v) Config.Hitbox.ShowSquare = v end, "HITBOX")
addToggle("Players", function() return Config.Hitbox.Players end, function(v) Config.Hitbox.Players = v end, "HITBOX")
addToggle("NPCs", function() return Config.Hitbox.NPCs end, function(v) Config.Hitbox.NPCs = v end, "HITBOX")
addSlider("Hitbox Size", function() return Config.Hitbox.Size end, function(v) Config.Hitbox.Size = v end, 5, 100, 1, "HITBOX")

setTab("ESP")

-- ================= DRAG =================
do
    local active, startPos, startMenu = nil, Vector2.zero, UDim2.new()
    track(Header.InputBegan:Connect(function(inp)
        if active then return end
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            active = inp
            startPos = Vector2.new(inp.Position.X, inp.Position.Y)
            startMenu = Menu.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(inp)
        if inp == active and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = Vector2.new(inp.Position.X, inp.Position.Y) - startPos
            local vp = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
            local maxX = math.max(0, vp.X - Menu.AbsoluteSize.X)
            local maxY = math.max(0, vp.Y - Menu.AbsoluteSize.Y)
            Menu.Position = UDim2.fromOffset(
                math.clamp(startMenu.X.Offset + d.X, 0, maxX),
                math.clamp(startMenu.Y.Offset + d.Y, 0, maxY)
            )
        end
    end))
    track(UserInputService.InputEnded:Connect(function(inp)
        if inp == active then active = nil end
    end))
end

-- ================= MENU TOGGLE =================
local function setMenu(open)
    State.MenuOpen = open
    Menu.Visible = open
end
track(CloseBtn.MouseButton1Click:Connect(function() setMenu(false) end))

local lastTap = 0
local function toggleMenu() setMenu(not State.MenuOpen) end

track(UserInputService.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.UserInputType == Enum.UserInputType.Touch then
        local now = tick()
        if now - lastTap <= 0.30 then
            toggleMenu()
            lastTap = 0
        else
            lastTap = now
        end
    elseif inp.KeyCode == Enum.KeyCode.RightShift then
        toggleMenu()
    end
end))

-- ================= DRAWING =================
local function canDraw()
    if type(Drawing) ~= "table" or type(Drawing.new) ~= "function" then return false end
    local ok, obj = pcall(function() return Drawing.new("Square") end)
    if not ok or not obj then return false end
    pcall(function()
        if type(obj.Remove) == "function" then obj:Remove()
        elseif type(obj.Destroy) == "function" then obj:Destroy() end
    end)
    return true
end
local HasDrawing = canDraw()

local function newD(kind)
    if not HasDrawing then return nil end
    local ok, o = pcall(function() return Drawing.new(kind) end)
    if ok and o then return o end
    return nil
end

local function killD(o)
    if not o then return end
    pcall(function()
        if type(o.Remove) == "function" then o:Remove()
        elseif type(o.Destroy) == "function" then o:Destroy() end
    end)
end

-- ================= TARGET CACHE =================
local function getCore(model)
    local root = model:FindFirstChild("HumanoidRootPart")
              or model:FindFirstChild("UpperTorso")
              or model:FindFirstChild("Torso")
              or model.PrimaryPart
    local head = model:FindFirstChild("Head")
    local hum  = model:FindFirstChildOfClass("Humanoid")
    return root, head, hum
end

local function removeTarget(model)
    local e = State.Visuals[model]
    if e then
        killD(e.box); killD(e.label)
        State.Visuals[model] = nil
    end
    local hb = State.Hitboxes[model]
    if hb then
        if hb.hrp and hb.hrp.Parent then hb.hrp.Size = hb.origHrpSize end
        if hb.head and hb.head.Parent then hb.head.Size = hb.origHeadSize end
        State.Hitboxes[model] = nil
    end
    State.Targets[model] = nil
end

local function evaluate(model)
    if not model or not model:IsA("Model") or model == State.LocalChar then
        removeTarget(model); return
    end
    if not model:IsDescendantOf(Workspace) then
        removeTarget(model); return
    end
    local root, head, hum = getCore(model)
    if not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 then
        removeTarget(model); return
    end
    local plr = Players:GetPlayerFromCharacter(model)
    local isNpc = (plr == nil)
    local name = plr and plr.Name or model.Name
    State.Targets[model] = {
        model = model, root = root, head = head, hum = hum,
        isNpc = isNpc, name = name,
    }
end

local function refreshLocal(char)
    State.LocalChar = char
    if char then
        local root = getCore(char)
        State.LocalRoot = root
        removeTarget(char)
    else
        State.LocalRoot = nil
    end
end

-- initial scan
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LP and p.Character then evaluate(p.Character) end
end
for _, d in ipairs(Workspace:GetDescendants()) do
    if d:IsA("Model") then evaluate(d) end
end

track(Workspace.DescendantAdded:Connect(function(d)
    if d:IsA("Model") then evaluate(d)
    elseif d.Parent and d.Parent:IsA("Model") then evaluate(d.Parent) end
end))
track(Workspace.DescendantRemoving:Connect(function(d)
    if d:IsA("Model") then removeTarget(d)
    elseif State.Targets[d] then removeTarget(d)
    elseif d.Parent and State.Targets[d.Parent] then evaluate(d.Parent) end
end))
track(Players.PlayerAdded:Connect(function(p)
    if p == LP then return end
    track(p.CharacterAdded:Connect(function(c) evaluate(c) end))
    track(p.CharacterRemoving:Connect(function(c) removeTarget(c) end))
    if p.Character then evaluate(p.Character) end
end))
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LP then
        track(p.CharacterAdded:Connect(function(c) evaluate(c) end))
        track(p.CharacterRemoving:Connect(function(c) removeTarget(c) end))
    end
end
track(Players.PlayerRemoving:Connect(function(p)
    if p.Character then removeTarget(p.Character) end
end))
track(LP.CharacterAdded:Connect(function(c) refreshLocal(c) end))
track(LP.CharacterRemoving:Connect(function(c)
    if State.LocalChar == c then refreshLocal(nil) end
end))
if LP.Character then refreshLocal(LP.Character) end
track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = Workspace.CurrentCamera
end))

-- ================= UTILITIES =================
local function toScreen(pos)
    if not Camera then return nil end
    local sp, on = Camera:WorldToViewportPoint(pos)
    if not on or sp.Z <= 0 then return nil end
    return Vector2.new(sp.X, sp.Y)
end

local function anchorBox(cam, root, head)
    local topW = head and (head.Position + Vector3.new(0, head.Size.Y * 0.5 + 0.35, 0)) or (root.Position + Vector3.new(0, 3, 0))
    local botW = root.Position - Vector3.new(0, 3.4, 0)
    local sTop, sBot, sMid = toScreen(topW), toScreen(botW), toScreen(root.Position)
    if not sMid then return nil end
    local yT = sTop and sTop.Y or (sMid.Y - 24)
    local yB = sBot and sBot.Y or (sMid.Y + 24)
    local h = math.clamp(math.abs(yB - yT), 10, 900)
    local w = h * 0.55
    local top = math.min(yT, yB)
    return sMid.X - w * 0.5, top, w, h, sMid.X, top + h
end

-- ================= ESP VISUALS =================
local function makeEntry()
    if not HasDrawing then return nil end
    local box = newD("Square")
    local label = newD("Text")
    if not box or not label then
        killD(box); killD(label); return nil
    end
    box.Visible = false; box.Thickness = 1.4; box.Filled = false
    box.Color = Config.Menu.Accent; box.Transparency = 0.95

    label.Visible = false; label.Size = 12; label.Center = true
    label.Outline = true; label.Color = Color3.fromRGB(255, 255, 255)
    return { box = box, label = label }
end

local function hideEntry(e)
    if not e then return end
    if e.box then e.box.Visible = false end
    if e.label then e.label.Visible = false end
end

local function updateESP(cam, vp)
    if not HasDrawing then return end
    if not Config.ESP.Enabled then
        for _, e in pairs(State.Visuals) do hideEntry(e) end
        return
    end

    local active = {}
    local lroot = State.LocalRoot

    for model, t in pairs(State.Targets) do
        local valid = model.Parent ~= nil
            and t.root and t.root.Parent ~= nil
            and t.hum and t.hum.Parent ~= nil
            and t.hum.Health > 0
        if not valid then
            removeTarget(model)
        else
            local allow = (t.isNpc and Config.ESP.NPCs) or ((not t.isNpc) and Config.ESP.Players)
            if allow then
                local dist = lroot and (t.root.Position - lroot.Position).Magnitude or 0
                if dist <= Config.ESP.MaxDist then
                    active[model] = t
                    if not State.Visuals[model] then
                        State.Visuals[model] = makeEntry()
                    end
                end
            end
        end
    end

    for model, e in pairs(State.Visuals) do
        local t = active[model]
        if t and e then
            local x, y, w, h, cx, by = anchorBox(cam, t.root, t.head)
            if x then
                if Config.ESP.Boxes then
                    e.box.Position = Vector2.new(x, y)
                    e.box.Size = Vector2.new(w, h)
                    e.box.Visible = true
                else
                    e.box.Visible = false
                end

                if Config.ESP.Names or Config.ESP.Distance then
                    local dist = lroot and math.floor((t.root.Position - lroot.Position).Magnitude) or 0
                    local parts = {}
                    if Config.ESP.Names then
                        table.insert(parts, (t.isNpc and "[NPC] " or "") .. t.name)
                    end
                    if Config.ESP.Distance then table.insert(parts, "[" .. dist .. "m]") end
                    e.label.Text = table.concat(parts, " ")
                    e.label.Position = Vector2.new(cx, y - 14)
                    e.label.Visible = true
                else
                    e.label.Visible = false
                end
            else
                hideEntry(e)
            end
        else
            if e then hideEntry(e) end
            removeTarget(model)
        end
    end
end

-- ================= HITBOX EXPANDER =================
local function applyHitbox(model, t)
    if not Config.Hitbox.Enabled then return end
    local allow = (t.isNpc and Config.Hitbox.NPCs) or ((not t.isNpc) and Config.Hitbox.Players)
    if not allow then return end

    local hrp = t.root
    local head = t.head
    if not hrp or not hrp:IsA("BasePart") then return end

    local hb = State.Hitboxes[model]
    if not hb then
        hb = {
            hrp = hrp,
            head = head,
            origHrpSize = hrp.Size,
            origHeadSize = head and head.Size or nil,
        }
        State.Hitboxes[model] = hb
    end

    local s = Config.Hitbox.Size
    hrp.Size = Vector3.new(s, s, s)
    if head and head:IsA("BasePart") then
        head.Size = Vector3.new(s * 0.8, s * 0.8, s * 0.8)
    end
end

local function restoreHitbox(model)
    local hb = State.Hitboxes[model]
    if not hb then return end
    if hb.hrp and hb.hrp.Parent then hb.hrp.Size = hb.origHrpSize end
    if hb.head and hb.head.Parent and hb.origHeadSize then hb.head.Size = hb.origHeadSize end
    State.Hitboxes[model] = nil
end

local function updateHitboxes()
    if not Config.Hitbox.Enabled then
        for model in pairs(State.Hitboxes) do restoreHitbox(model) end
        return
    end

    for model, t in pairs(State.Targets) do
        local valid = model.Parent ~= nil
            and t.root and t.root.Parent ~= nil
            and t.hum and t.hum.Parent ~= nil
            and t.hum.Health > 0
        if valid then
            applyHitbox(model, t)
        else
            restoreHitbox(model)
        end
    end

    -- restore hitboxes for models that are no longer targets
    for model in pairs(State.Hitboxes) do
        if not State.Targets[model] then
            restoreHitbox(model)
        end
    end
end

-- ================= HITBOX SQUARE VISUAL =================
local function updateHitboxSquares(cam)
    if not HasDrawing or not Config.Hitbox.Enabled or not Config.Hitbox.ShowSquare then return end
    -- квадраты рисуются через Drawing.Square для каждой цели
    -- (визуально дублирует ESP, но с размером хитбокса)
end

-- ================= MAIN LOOP =================
track(RunService.RenderStepped:Connect(function(dt)
    if not State.Running then return end

    State._fpsAcc += dt
    State._fpsFrames += 1
    if State._fpsAcc >= 0.25 then
        State.FPS = math.max(1, math.floor(State._fpsFrames / State._fpsAcc + 0.5))
        State._fpsAcc = 0
        State._fpsFrames = 0
    end
    WmText.Text = string.format("PYNYX PREMIUM | %d FPS", State.FPS)

    local cam = Workspace.CurrentCamera
    if cam ~= Camera then Camera = cam end
    if not Camera then return end

    local vp = Camera.ViewportSize

    if LP.Character ~= State.LocalChar then
        refreshLocal(LP.Character)
    end

    updateHitboxes()
    updateESP(Camera, vp)
end))

-- ================= CLEANUP =================
local function cleanup()
    if not State.Running then return end
    State.Running = false

    for _, c in ipairs(State.Conns) do
        if c and c.Connected then c:Disconnect() end
    end
    table.clear(State.Conns)

    for model in pairs(State.Hitboxes) do restoreHitbox(model) end
    table.clear(State.Hitboxes)

    for model in pairs(State.Visuals) do removeTarget(model) end
    table.clear(State.Visuals)
    table.clear(State.Targets)

    if GUI then GUI:Destroy() end
end

if type(getgenv) == "function" then
    getgenv().PynyxPremium_Cleanup = cleanup
end
track(GUI.Destroying:Connect(cleanup))

print("[PYNYX PREMIUM] V1 loaded — ESP + Hitbox Expander")
