-- HE Menu (Blox Fruits), v3
-- RightShift ou o botão "HE" abre e fecha. O X desliga tudo e descarrega.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G

-- Executar de novo substitui a instância anterior em vez de duplicar.
if env.HEMenuUnload then env.HEMenuUnload() end

local Config = {
    Hotkey = Enum.KeyCode.RightShift,
    Width = 520,
    Height = 320,
    EspInterval = 0.2,
    DefaultExtraSpeed = 40,
    MaxExtraSpeed = 200,
}

local Theme = {
    Bg = Color3.fromRGB(11, 18, 32),
    Panel = Color3.fromRGB(16, 27, 46),
    Item = Color3.fromRGB(22, 36, 60),
    Hover = Color3.fromRGB(30, 48, 78),
    Line = Color3.fromRGB(42, 63, 96),
    Accent = Color3.fromRGB(255, 196, 77),
    Text = Color3.fromRGB(236, 242, 252),
    Muted = Color3.fromRGB(138, 158, 190),
    Off = Color3.fromRGB(52, 68, 98),
    Danger = Color3.fromRGB(240, 96, 96),
    Good = Color3.fromRGB(82, 214, 160),
}

local connections, cleanups = {}, {}

local function connect(signal, fn)
    local connection = signal:Connect(fn)
    table.insert(connections, connection)
    return connection
end

local function new(class, props, parent)
    local object = Instance.new(class)
    for key, value in pairs(props) do object[key] = value end
    object.Parent = parent
    return object
end

local function corner(object, radius)
    new("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, object)
end

local function newText(class, props, parent)
    props.Font = props.Font or Enum.Font.GothamMedium
    props.TextSize = props.TextSize or 14
    props.TextColor3 = props.TextColor3 or Theme.Text
    props.BorderSizePixel = 0
    return new(class, props, parent)
end

local gui = new("ScreenGui", {
    Name = "HEMenu",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999,
})
local parented = pcall(function()
    gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not parented then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

---------------------------------------------------------------- arrastar (mouse e toque)
local drag

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function onDrag(handle, begin)
    connect(handle.InputBegan, function(input)
        if drag or not isPress(input) then return end
        local move, stop = begin(input.Position)
        drag = { input = input, move = move, stop = stop }
    end)
end

local function endDrag()
    if drag and drag.stop then drag.stop() end
    drag = nil
end

connect(UserInputService.InputChanged, function(input)
    if not drag then return end
    local mouse = drag.input.UserInputType == Enum.UserInputType.MouseButton1
    if input == drag.input or (mouse and input.UserInputType == Enum.UserInputType.MouseMovement) then
        drag.move(input.Position)
    end
end)

connect(UserInputService.InputEnded, function(input)
    if not drag then return end
    local mouse = drag.input.UserInputType == Enum.UserInputType.MouseButton1
    if input == drag.input or (mouse and input.UserInputType == Enum.UserInputType.MouseButton1) then
        endDrag()
    end
end)

connect(UserInputService.WindowFocusReleased, endDrag)

local function movable(handle, frame, onMoved)
    onDrag(handle, function(start)
        local origin = frame.Position
        return function(position)
            local delta = position - start
            frame.Position = UDim2.new(origin.X.Scale, origin.X.Offset + delta.X,
                origin.Y.Scale, origin.Y.Offset + delta.Y)
            if onMoved then onMoved(delta.Magnitude) end
        end
    end)
end

---------------------------------------------------------------- desenho
local function tween(object, props, duration, style)
    TweenService:Create(object, TweenInfo.new(duration or 0.18, style or Enum.EasingStyle.Quad), props):Play()
end

-- Forma desenhada, posicionada pelo centro. Não usa imagens nem asset IDs.
local function shape(parent, x, y, w, h, radius, rotation, outline)
    local frame = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, h),
        Rotation = rotation or 0,
        BackgroundColor3 = Theme.Muted,
        BackgroundTransparency = outline and 1 or 0,
        BorderSizePixel = 0,
    }, parent)
    corner(frame, radius or 1)
    if outline then new("UIStroke", { Color = Theme.Muted, Thickness = 1.6 }, frame) end
    return frame
end

local function paint(holder, color)
    for _, part in ipairs(holder:GetDescendants()) do
        if part:IsA("UIStroke") then
            part.Color = color
        elseif part:IsA("Frame") and part.BackgroundTransparency < 1 then
            part.BackgroundColor3 = color
        end
    end
end

local Icons = {
    Jogador = function(b) shape(b, 9, 5, 8, 8, 4) shape(b, 9, 14, 15, 7, 4) end,
    Visual = function(b) shape(b, 9, 9, 17, 11, 6, 0, true) shape(b, 9, 9, 5, 5, 3) end,
    Farm = function(b)
        shape(b, 9, 9, 2, 18, 1, 45) shape(b, 9, 9, 2, 18, 1, -45)
        shape(b, 5, 13, 7, 2, 1, 45) shape(b, 13, 13, 7, 2, 1, -45)
    end,
    Frutas = function(b) shape(b, 9, 11, 12, 12, 6, 0, true) shape(b, 12, 3, 7, 4, 2, -35) shape(b, 9, 4, 2, 5) end,
    Quests = function(b)
        shape(b, 9, 9, 13, 16, 3, 0, true)
        shape(b, 9, 6, 7, 2) shape(b, 9, 9, 7, 2) shape(b, 8, 12, 5, 2)
    end,
}

-- Log pose: a agulha gira quando o status muda.
local function compass(parent, x, y, size)
    local ring = shape(parent, x, y, size, size, size / 2, 0, true)
    ring.UIStroke.Color, ring.UIStroke.Thickness = Theme.Accent, 2
    for _, mark in ipairs({ { 0, -1 }, { 1, 0 }, { 0, 1 }, { -1, 0 } }) do
        local r = size / 2 - 4
        shape(parent, x + mark[1] * r, y + mark[2] * r, 2, 2, 1).BackgroundColor3 = Theme.Accent
    end
    local needle = shape(parent, x, y, 6, size - 12, 3, 35)
    needle.BackgroundColor3 = Color3.new(1, 1, 1)
    new("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Danger),
            ColorSequenceKeypoint.new(0.49, Theme.Danger),
            ColorSequenceKeypoint.new(0.51, Theme.Text),
            ColorSequenceKeypoint.new(1, Theme.Text),
        }),
    }, needle)
    shape(parent, x, y, 6, 6, 3).BackgroundColor3 = Theme.Accent
    return needle
end

---------------------------------------------------------------- janela
local window = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(Config.Width, Config.Height),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BorderSizePixel = 0,
    Active = true,
}, gui)
corner(window, 16)
new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Theme.Panel, Theme.Bg) }, window)
local border = new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.8 }, window)
new("UIGradient", {
    Rotation = 35,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Accent),
        ColorSequenceKeypoint.new(0.45, Theme.Line),
        ColorSequenceKeypoint.new(1, Theme.Line),
    }),
}, border)

local scale = new("UIScale", {}, window)
local fitScale = 1
local function fit()
    local viewport = gui.AbsoluteSize
    if viewport.X > 0 and viewport.Y > 0 then
        fitScale = math.min(1, (viewport.X - 20) / Config.Width, (viewport.Y - 20) / Config.Height)
        scale.Scale = fitScale
    end
end
connect(gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
fit()

local function setOpen(value)
    window.Visible = value
    if value then
        scale.Scale = fitScale * 0.9
        tween(scale, { Scale = fitScale }, 0.22, Enum.EasingStyle.Back)
    end
end

local header = new("Frame", { Size = UDim2.new(1, -84, 0, 50), BackgroundTransparency = 1, Active = true }, window)
movable(header, window)
local needle = compass(header, 28, 25, 34)
newText("TextLabel", {
    Position = UDim2.fromOffset(54, 8), Size = UDim2.fromOffset(200, 20), BackgroundTransparency = 1,
    Text = "HE Menu", Font = Enum.Font.GothamBlack, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
}, header)
newText("TextLabel", {
    Position = UDim2.fromOffset(54, 28), Size = UDim2.fromOffset(200, 14), BackgroundTransparency = 1,
    Text = "Blox Fruits", TextSize = 11, TextColor3 = Theme.Accent, TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local function headerButton(offset, color)
    local button = new("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, offset, 0, 11),
        Size = UDim2.fromOffset(28, 28), BackgroundColor3 = Theme.Item, Text = "", BorderSizePixel = 0,
    }, window)
    corner(button, 14)
    connect(button.MouseEnter, function() tween(button, { BackgroundColor3 = color }) end)
    connect(button.MouseLeave, function() tween(button, { BackgroundColor3 = Theme.Item }) end)
    return button
end
local close = headerButton(-10, Theme.Danger)
shape(close, 14, 14, 13, 2, 1, 45).BackgroundColor3 = Theme.Text
shape(close, 14, 14, 13, 2, 1, -45).BackgroundColor3 = Theme.Text
local minimize = headerButton(-44, Theme.Hover)
shape(minimize, 14, 14, 12, 2).BackgroundColor3 = Theme.Text
connect(minimize.Activated, function() setOpen(false) end)

new("Frame", {
    Position = UDim2.fromOffset(12, 50), Size = UDim2.new(1, -24, 0, 1),
    BackgroundColor3 = Theme.Line, BorderSizePixel = 0,
}, window)

local sidebar = new("Frame", {
    Position = UDim2.fromOffset(8, 58), Size = UDim2.new(0, 128, 1, -66),
    BackgroundColor3 = Theme.Bg, BorderSizePixel = 0,
}, window)
corner(sidebar, 12)
new("UIListLayout", {
    Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, sidebar)
new("UIPadding", { PaddingTop = UDim.new(0, 8) }, sidebar)

local statusBar = new("Frame", {
    Position = UDim2.new(0, 146, 1, -30), Size = UDim2.new(1, -156, 0, 22),
    BackgroundColor3 = Theme.Bg, BorderSizePixel = 0,
}, window)
corner(statusBar, 11)
local dot = shape(statusBar, 12, 11, 8, 8, 4)
dot.BackgroundColor3 = Theme.Good
local statusText = newText("TextLabel", {
    Position = UDim2.fromOffset(23, 0), Size = UDim2.new(1, -30, 1, 0), BackgroundTransparency = 1,
    Text = "Pronto", TextSize = 11, TextColor3 = Theme.Muted, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
}, statusBar)

local lastStatus
local function setStatus(message)
    if message == lastStatus then return end
    lastStatus = message
    statusText.Text = message
    local bad = message:find("erro") or message:find("não") or message:find("falhou")
        or message:find("recusado") or message:find("sem ")
    dot.BackgroundColor3 = bad and Theme.Danger or Theme.Good
    tween(needle, { Rotation = needle.Rotation + 90 }, 0.45, Enum.EasingStyle.Back)
end

---------------------------------------------------------------- componentes
local Hints = {
    ["Velocidade"] = "Anda mais rápido",
    ["Noclip"] = "Atravessa paredes",
    ["Pulo infinito"] = "Pula quantas vezes quiser",
    ["Anti-AFK"] = "Evita a desconexão por inatividade",
    ["ESP de jogadores"] = "Nome, distância e vida",
    ["Auto farm de nível"] = "Pega a quest, voa e ataca",
    ["Auto Haki (Buso)"] = "Religa o Buso sozinho",
    ["ESP de frutas"] = "Marca as frutas no mapa",
    ["Coletar frutas"] = "Voa até a fruta",
    ["Guardar frutas"] = "Envia para o inventário",
    ["Rengoku (chave e baú)"] = "Farma a chave no Sea 2",
}

local tabs, order = {}, 0

local function addTab(name)
    local page = new("ScrollingFrame", {
        Position = UDim2.fromOffset(144, 58), Size = UDim2.new(1, -150, 1, -94),
        BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
        ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, window)
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
    new("UIPadding", {
        PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2),
    }, page)

    local button = new("TextButton", {
        Size = UDim2.new(1, -12, 0, 40), BackgroundColor3 = Theme.Item, BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = #tabs + 1,
    }, sidebar)
    corner(button, 10)
    local icon = new("Frame", {
        Position = UDim2.fromOffset(11, 11), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1,
    }, button)
    Icons[name](icon)
    local label = newText("TextLabel", {
        Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -40, 1, 0), BackgroundTransparency = 1,
        Text = name, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Theme.Muted,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, button)
    local marker = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(3, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0,
    }, button)
    corner(marker, 2)

    local tab = { page = page, button = button, icon = icon, label = label, marker = marker }
    table.insert(tabs, tab)

    local function show()
        for _, other in ipairs(tabs) do
            local active = other == tab
            other.page.Visible = active
            tween(other.button, { BackgroundTransparency = active and 0 or 1 })
            tween(other.marker, { Size = UDim2.fromOffset(3, active and 22 or 0) })
            other.label.TextColor3 = active and Theme.Text or Theme.Muted
            paint(other.icon, active and Theme.Accent or Theme.Muted)
        end
        page.Position = UDim2.fromOffset(156, 58)
        tween(page, { Position = UDim2.fromOffset(144, 58) })
    end
    connect(button.Activated, show)
    if #tabs == 1 then show() end
    return tab
end

local function row(tab, height)
    order = order + 1
    local frame = new("Frame", {
        Size = UDim2.new(1, -10, 0, height), BackgroundColor3 = Theme.Item,
        BorderSizePixel = 0, LayoutOrder = order,
    }, tab.page)
    corner(frame, 10)
    local stroke = new("UIStroke", { Color = Theme.Line, Thickness = 1 }, frame)
    return frame, stroke
end

local function overlay(frame)
    local button = new("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
    }, frame)
    connect(button.MouseEnter, function() tween(frame, { BackgroundColor3 = Theme.Hover }) end)
    connect(button.MouseLeave, function() tween(frame, { BackgroundColor3 = Theme.Item }) end)
    return button
end

local function rowTitle(frame, text, y, rightSpace)
    return newText("TextLabel", {
        Position = UDim2.fromOffset(12, y), Size = UDim2.new(1, -rightSpace, 0, 18),
        BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamBold, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    }, frame)
end

local function addToggle(tab, name, callback)
    local frame, stroke = row(tab, 48)
    local button = overlay(frame)
    rowTitle(frame, name, Hints[name] and 7 or 15, 76)
    newText("TextLabel", {
        Position = UDim2.fromOffset(12, 26), Size = UDim2.new(1, -76, 0, 14), BackgroundTransparency = 1,
        Text = Hints[name] or "", TextSize = 11, TextColor3 = Theme.Muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    }, frame)
    local pill = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(42, 22), BackgroundColor3 = Theme.Off, BorderSizePixel = 0,
    }, frame)
    corner(pill, 11)
    local knob = new("Frame", {
        Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = Theme.Text, BorderSizePixel = 0,
    }, pill)
    corner(knob, 8)

    local enabled = false
    local function set(value)
        enabled = value
        tween(knob, {
            Position = UDim2.fromOffset(enabled and 23 or 3, 3),
            BackgroundColor3 = enabled and Theme.Bg or Theme.Text,
        }, 0.2, Enum.EasingStyle.Back)
        tween(pill, { BackgroundColor3 = enabled and Theme.Accent or Theme.Off })
        tween(stroke, { Color = enabled and Theme.Accent or Theme.Line })
        callback(enabled)
    end
    connect(button.Activated, function() set(not enabled) end)
    table.insert(cleanups, function()
        if enabled then
            enabled = false
            callback(false)
        end
    end)
    return set
end

local function addSlider(tab, name, min, max, default, callback)
    local frame = row(tab, 56)
    rowTitle(frame, name, 7, 80)
    local chip = newText("TextLabel", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 7), Size = UDim2.fromOffset(46, 18),
        BackgroundColor3 = Theme.Bg, TextColor3 = Theme.Accent, Font = Enum.Font.GothamBold, TextSize = 12,
    }, frame)
    corner(chip, 6)
    local hit = new("Frame", {
        Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -24, 0, 24),
        BackgroundTransparency = 1, Active = true,
    }, frame)
    local track = new("Frame", {
        Position = UDim2.new(0, 0, 0.5, -3), Size = UDim2.new(1, 0, 0, 6),
        BackgroundColor3 = Theme.Off, BorderSizePixel = 0,
    }, hit)
    corner(track, 3)
    local fill = new("Frame", { BackgroundColor3 = Theme.Accent, BorderSizePixel = 0 }, track)
    corner(fill, 3)
    local knob = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = Theme.Text, BorderSizePixel = 0,
    }, hit)
    corner(knob, 7)
    new("UIStroke", { Color = Theme.Accent, Thickness = 2 }, knob)

    local function set(value)
        value = math.clamp(math.floor(value + 0.5), min, max)
        local alpha = (value - min) / (max - min)
        chip.Text = tostring(value)
        fill.Size = UDim2.fromScale(alpha, 1)
        knob.Position = UDim2.fromScale(alpha, 0.5)
        callback(value)
    end
    onDrag(hit, function(start)
        local function move(position)
            local alpha = (position.X - hit.AbsolutePosition.X) / math.max(hit.AbsoluteSize.X, 1)
            set(min + (max - min) * math.clamp(alpha, 0, 1))
        end
        tab.page.ScrollingEnabled = false
        move(start)
        return move, function() tab.page.ScrollingEnabled = true end
    end)
    set(default)
end

local function addButton(tab, name, callback)
    local frame = row(tab, 40)
    local button = overlay(frame)
    local label = rowTitle(frame, name, 11, 44)
    local arrow = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(10, 12), BackgroundTransparency = 1,
    }, frame)
    shape(arrow, 5, 4, 8, 2, 1, 45).BackgroundColor3 = Theme.Accent
    shape(arrow, 5, 8, 8, 2, 1, -45).BackgroundColor3 = Theme.Accent
    connect(button.Activated, function()
        frame.BackgroundColor3 = Theme.Line
        tween(frame, { BackgroundColor3 = Theme.Item }, 0.35)
        callback()
    end)
    return label -- quem chamar pode trocar o texto
end

local opener = new("TextButton", {
    Position = UDim2.new(0, 10, 0.4, 0), Size = UDim2.fromOffset(48, 48),
    BackgroundColor3 = Theme.Bg, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
}, gui)
corner(opener, 24)
compass(opener, 24, 24, 38)

local moved = 0
movable(opener, opener, function(distance) moved = math.max(moved, distance) end)
connect(opener.InputBegan, function(input) if isPress(input) then moved = 0 end end)
connect(opener.Activated, function()
    if moved < 8 then setOpen(not window.Visible) end
end)
connect(UserInputService.InputBegan, function(input, processed)
    if not processed and input.KeyCode == Config.Hotkey then setOpen(not window.Visible) end
end)

---------------------------------------------------------------- funções
local function character()
    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if humanoid and root and humanoid.Health > 0 then return char, humanoid, root end
end

local playerTab = addTab("Jogador")
local visualTab = addTab("Visual")

local speedOn, extraSpeed = false, Config.DefaultExtraSpeed
addToggle(playerTab, "Velocidade", function(value) speedOn = value end)
addSlider(playerTab, "Velocidade extra", 0, Config.MaxExtraSpeed, extraSpeed,
    function(value) extraSpeed = value end)

connect(RunService.Heartbeat, function(dt)
    if not speedOn then return end
    local _, humanoid, root = character()
    if root then root.CFrame = root.CFrame + humanoid.MoveDirection * extraSpeed * dt end
end)

local noclipReasons, noclipped = {}, {}
local function setNoclip(reason, value)
    noclipReasons[reason] = value or nil
    if next(noclipReasons) then return end
    for part in pairs(noclipped) do
        if part.Parent then part.CanCollide = true end
    end
    table.clear(noclipped)
end
addToggle(playerTab, "Noclip", function(value) setNoclip("manual", value) end)

connect(RunService.Stepped, function()
    local char = LocalPlayer.Character
    if not next(noclipReasons) or not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.CanCollide then
            noclipped[part] = true
            part.CanCollide = false
        end
    end
end)

local jumpOn = false
addToggle(playerTab, "Pulo infinito", function(value) jumpOn = value end)
connect(UserInputService.JumpRequest, function()
    if not jumpOn then return end
    local _, humanoid = character()
    if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

local antiAfkOn = false
local setAntiAfk = addToggle(playerTab, "Anti-AFK", function(value) antiAfkOn = value end)
connect(LocalPlayer.Idled, function()
    if not antiAfkOn then return end
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)
setAntiAfk(true)

local espOn = false
local esp = {}

local function removeEsp(player)
    local entry = esp[player]
    if not entry then return end
    entry.highlight:Destroy()
    entry.board:Destroy()
    esp[player] = nil
end

local function updateEsp()
    local _, _, myRoot = character()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local char = player.Character
            local head = char and char:FindFirstChild("Head")
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")
            local entry = esp[player]

            if entry and (entry.char ~= char or not entry.board.Parent or not entry.highlight.Parent) then
                removeEsp(player)
                entry = nil
            end

            if head and humanoid and humanoid.Health > 0 then
                if not entry then
                    local highlight = new("Highlight", { FillColor = Theme.Accent, FillTransparency = 0.75 }, char)
                    local board = new("BillboardGui", {
                        AlwaysOnTop = true,
                        Size = UDim2.fromOffset(180, 34),
                        StudsOffset = Vector3.new(0, 2.5, 0),
                    }, head)
                    local label = newText("TextLabel", {
                        Size = UDim2.fromScale(1, 1),
                        BackgroundTransparency = 1,
                        TextSize = 13,
                        TextStrokeTransparency = 0.3,
                    }, board)
                    entry = { char = char, highlight = highlight, board = board, label = label }
                    esp[player] = entry
                end
                local distance = myRoot
                    and string.format("%d studs", math.floor((head.Position - myRoot.Position).Magnitude))
                    or "?"
                entry.label.Text = string.format("%s [%s]\nHP %d/%d", player.DisplayName, distance,
                    math.floor(humanoid.Health), math.floor(humanoid.MaxHealth))
            elseif entry then
                removeEsp(player)
            end
        end
    end
end

addToggle(visualTab, "ESP de jogadores", function(value)
    espOn = value
    if value then return end
    for player in pairs(esp) do removeEsp(player) end
end)

local espElapsed = 0
connect(RunService.Heartbeat, function(dt)
    if not espOn then return end
    espElapsed = espElapsed + dt
    if espElapsed >= Config.EspInterval then
        espElapsed = 0
        updateEsp()
    end
end)
connect(Players.PlayerRemoving, removeEsp)

---------------------------------------------------------------- jogo
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Nomes que dependem do Blox Fruits. Nenhum foi testado na sua build.
local Names = {
    -- Vistos em scripts públicos (consulta em 26/12/2026):
    CommF = { "Remotes", "CommF_" },                  -- ReplicatedStorage
    QuestsModule = "Quests",                           -- ReplicatedStorage
    GuideModule = "GuideModule",                       -- ReplicatedStorage
    Enemies = "Enemies",                               -- workspace
    Spawns = { "_WorldOrigin", "EnemySpawns" },        -- workspace
    Swords = { "Cutlass", "Katana", "Iron Mace", "Duel Katana", "Triple Katana" },
    -- Sem fonte confirmada (suposição):
    QuestGui = { "Main", "Quest" },                    -- PlayerGui
    AbandonQuest = "AbandonQuest",
    RengokuMobs = { "Snow Lurker", "Arctic Warrior" },
    RengokuKey = "Hidden Key",
}

local Farm = {
    FlySpeed = 250,      -- não calibrado
    CruiseHeight = 80,   -- altura extra em voos longos, para não tocar na água
    HoverHeight = 9,     -- não calibrado
    ClickDelay = 0.15,
    ClickAt = Vector2.new(0.75, 0.35), -- fração da tela onde o M1 é simulado
}

local alive = true
local farmOn, rengokuOn, hakiOn = false, false, false
local fruitEspOn, fruitCollectOn, fruitStoreOn = false, false, false
local current, pending, chestSpot
local savedSpots, badLines, failures = {}, {}, {}
local weaponTypes, weaponIndex = { "Melee", "Sword", "Blox Fruit" }, 1

local function path(root, names)
    for _, name in ipairs(names) do
        root = root and root:FindFirstChild(name)
    end
    return root
end

local function invoke(...)
    local remote = path(ReplicatedStorage, Names.CommF)
    if not remote then
        setStatus("CommF_ não encontrado")
        return false
    end
    local results = table.pack(pcall(remote.InvokeServer, remote, ...))
    if not results[1] then setStatus("remote falhou: " .. tostring(results[2])) end
    return table.unpack(results, 1, results.n)
end

local function requireModule(name)
    local module = ReplicatedStorage:FindFirstChild(name)
    if not module then return nil end
    local ok, result = pcall(require, module)
    return ok and result or nil
end

local function findTool(predicate)
    local containers = { LocalPlayer.Character or false, LocalPlayer:FindFirstChildOfClass("Backpack") or false }
    for _, container in ipairs(containers) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and predicate(item) then return item end
            end
        end
    end
end

local function equip(tool)
    local char, humanoid = character()
    if char and tool.Parent ~= char then humanoid:EquipTool(tool) end
end

---------------------------------------------------------------- movimento e combate
local function moveTo(goal, wanted)
    local _, _, start = character()
    if not start then return false end
    local legs = { goal }
    if ((goal - start.Position) * Vector3.new(1, 0, 1)).Magnitude > 150 then
        local height = math.max(start.Position.Y, goal.Y) + Farm.CruiseHeight
        legs = {
            Vector3.new(start.Position.X, height, start.Position.Z),
            Vector3.new(goal.X, height, goal.Z),
            goal,
        }
    end
    setNoclip("voo", true)
    local arrived = true
    for _, leg in ipairs(legs) do
        while arrived do
            local dt = RunService.Heartbeat:Wait()
            local _, _, root = character()
            if not (alive and root and wanted()) then
                arrived = false
                break
            end
            local delta = leg - root.Position
            local step = Farm.FlySpeed * dt
            root.AssemblyLinearVelocity = Vector3.zero
            if delta.Magnitude <= step then
                root.CFrame = CFrame.new(leg) * root.CFrame.Rotation
                break
            end
            root.CFrame = root.CFrame + delta.Unit * step
        end
    end
    setNoclip("voo", false)
    return arrived
end

local function isNamed(name, mob)
    return name == mob or name:sub(1, #mob + 2) == mob .. " ["
end

local function spawnPoints(mob)
    local points = {}
    local folder = path(workspace, Names.Spawns)
    for _, point in ipairs(folder and folder:GetChildren() or {}) do
        if point:IsA("PVInstance") and isNamed(point.Name, mob) then
            table.insert(points, point:GetPivot().Position)
        end
    end
    return points
end

local function nearestMob(mob)
    local _, _, root = character()
    local folder = workspace:FindFirstChild(Names.Enemies)
    if not root or not folder then return end
    local best, bestDistance
    for _, model in ipairs(folder:GetChildren()) do
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local part = model:FindFirstChild("HumanoidRootPart")
        if humanoid and part and humanoid.Health > 0 and isNamed(model.Name, mob) then
            local distance = (part.Position - root.Position).Magnitude
            if not bestDistance or distance < bestDistance then
                best, bestDistance = model, distance
            end
        end
    end
    return best
end

local function click()
    local camera = workspace.CurrentCamera
    local at = camera.ViewportSize * Farm.ClickAt
    local corner1, size = window.AbsolutePosition, window.AbsoluteSize
    if window.Visible and at.X >= corner1.X and at.X <= corner1.X + size.X
        and at.Y >= corner1.Y and at.Y <= corner1.Y + size.Y + 60 then -- 60: folga da barra superior
        setStatus("feche o menu para atacar")
        return
    end
    VirtualUser:CaptureController()
    VirtualUser:ClickButton1(at, camera.CFrame)
end

local function kill(model, wanted)
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local part = model:FindFirstChild("HumanoidRootPart")
    if not humanoid or not part then return end
    local offset = Vector3.new(0, Farm.HoverHeight, 0)
    if not moveTo(part.Position + offset, wanted) then return end
    local kind = weaponTypes[weaponIndex]
    local tool = findTool(function(item) return item.ToolTip == kind end)
    if not tool then
        setStatus("sem arma do tipo " .. kind)
        task.wait(1)
        return
    end
    local lastClick, lastHealth, lastDamage = 0, humanoid.Health, os.clock()
    while alive and wanted() and humanoid.Health > 0 and model.Parent and part.Parent do
        local _, _, root = character()
        if not root or not tool.Parent then return end
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = CFrame.new(part.Position + offset) * root.CFrame.Rotation
        equip(tool)
        if os.clock() - lastClick >= Farm.ClickDelay then
            lastClick = os.clock()
            click()
        end
        if humanoid.Health < lastHealth then
            lastHealth, lastDamage = humanoid.Health, os.clock()
        elseif os.clock() - lastDamage > 10 then
            setStatus("sem dano: ajuste ClickAt ou HoverHeight")
        end
        RunService.Heartbeat:Wait()
    end
end

local spawnCursor = 0
local function hunt(mob, wanted)
    local model = nearestMob(mob)
    if model then
        setStatus("atacando " .. mob)
        return kill(model, wanted)
    end
    local points = spawnPoints(mob)
    if #points == 0 then
        setStatus("sem spawn de " .. mob .. " neste Sea")
        task.wait(2)
        return
    end
    spawnCursor = spawnCursor % #points + 1
    setStatus("procurando " .. mob)
    if moveTo(points[spawnCursor] + Vector3.new(0, 20, 0), wanted) then task.wait(1) end
end

---------------------------------------------------------------- quests
-- Lê as quests do próprio jogo. O filtro por spawn descarta as de outros Seas.
local function pickQuest()
    local quests = requireModule(Names.QuestsModule)
    local level = path(LocalPlayer, { "Data", "Level" })
    if type(quests) ~= "table" or not level then
        setStatus("módulo Quests ou Data.Level não encontrado")
        return
    end
    local best
    for line, list in pairs(quests) do
        if not badLines[line] and type(list) == "table" then
            for index, quest in pairs(list) do
                if type(quest) == "table" and type(quest.LevelReq) == "number" and type(quest.Task) == "table"
                    and quest.LevelReq <= level.Value and (not best or quest.LevelReq > best.level) then
                    local mob, count = next(quest.Task)
                    -- count 1 é quest de boss
                    if type(count) == "number" and count > 1 and #spawnPoints(mob) > 0 then
                        best = { line = line, index = index, level = quest.LevelReq, mob = mob }
                    end
                end
            end
        end
    end
    if not best then setStatus("nenhuma quest elegível neste Sea") end
    return best
end

local function asPosition(value)
    local kind = typeof(value)
    if kind == "Vector3" then return value end
    if kind == "CFrame" then return value.Position end
    if kind == "Instance" and value:IsA("PVInstance") then return value:GetPivot().Position end
end

local function giverPosition(quest)
    if savedSpots[quest.line] then return savedSpots[quest.line] end
    local guide = requireModule(Names.GuideModule)
    local list = type(guide) == "table" and type(guide.Data) == "table" and guide.Data.NPCList
    for key, npc in pairs(type(list) == "table" and list or {}) do
        if type(npc) == "table" and type(npc.Levels) == "table" then
            for _, required in pairs(npc.Levels) do
                if required == quest.level then return asPosition(npc.Position) or asPosition(key) end
            end
        end
    end
end

local function farmStep()
    local function wanted() return farmOn end
    local frame = path(LocalPlayer:FindFirstChildOfClass("PlayerGui"), Names.QuestGui)
    if not frame then
        setStatus("GUI de quest não encontrada (Names.QuestGui)")
        task.wait(2)
        return
    end
    if not frame.Visible then
        current = nil
    elseif not current then
        invoke(Names.AbandonQuest) -- quest que este script não aceitou
        task.wait(1)
        return
    end
    if current then return hunt(current.mob, wanted) end

    local quest = pickQuest()
    if not quest then
        task.wait(2)
        return
    end
    pending = quest
    local spot = giverPosition(quest)
    if not spot then
        setStatus("chegue no NPC de " .. quest.line .. " e salve")
        task.wait(2)
        return
    end
    setStatus("pegando quest " .. quest.line)
    if not moveTo(spot + Vector3.new(0, 3, 0), wanted) then return end
    task.wait(0.5)
    if not farmOn then return end
    invoke("StartQuest", quest.line, quest.index)
    task.wait(1)
    if frame.Visible then
        current = quest
    else
        failures[quest.line] = (failures[quest.line] or 0) + 1
        setStatus("StartQuest recusado: " .. quest.line)
        if failures[quest.line] >= 3 then badLines[quest.line] = true end
    end
end

local rengokuCursor = 0
local function rengokuStep()
    local function wanted() return rengokuOn end
    local key = findTool(function(item) return item.Name == Names.RengokuKey end)
    if key then
        if not chestSpot then
            setStatus("chave obtida: chegue no baú e salve")
            task.wait(2)
        elseif moveTo(chestSpot, wanted) then
            equip(key)
            task.wait(2)
        end
        return
    end
    for _, mob in ipairs(Names.RengokuMobs) do
        if nearestMob(mob) then return hunt(mob, wanted) end
    end
    rengokuCursor = rengokuCursor % #Names.RengokuMobs + 1
    return hunt(Names.RengokuMobs[rengokuCursor], wanted)
end

---------------------------------------------------------------- frutas
local fruitTags = {}
local skipFruit = setmetatable({}, { __mode = "k" })
local storeTried = setmetatable({}, { __mode = "k" })

local function mapFruits()
    local found = {}
    for _, object in ipairs(workspace:GetChildren()) do
        if (object:IsA("Tool") or object:IsA("Model")) and not object:FindFirstChildOfClass("Humanoid")
            and (object.Name:find("Fruit") or object:GetAttribute("OriginalName")) then
            found[object] = object:FindFirstChild("Handle") or object:FindFirstChildWhichIsA("BasePart", true)
        end
    end
    return found
end

local function updateFruitTags()
    local found = fruitEspOn and mapFruits() or {}
    for object, tag in pairs(fruitTags) do
        if not found[object] or tag.Parent ~= found[object] then
            tag:Destroy()
            fruitTags[object] = nil
        end
    end
    local _, _, root = character()
    for object, part in pairs(found) do
        local tag = fruitTags[object]
        if not tag then
            tag = new("BillboardGui", { AlwaysOnTop = true, Size = UDim2.fromOffset(200, 22) }, part)
            newText("TextLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                TextColor3 = Color3.fromRGB(255, 215, 80),
                TextStrokeTransparency = 0.2,
            }, tag)
            fruitTags[object] = tag
        end
        local distance = root and math.floor((part.Position - root.Position).Magnitude) or 0
        tag.TextLabel.Text = string.format("%s [%d studs]", object.Name, distance)
    end
end

local function collectStep()
    local _, _, root = character()
    if not root then return false end
    local fruit, part, bestDistance
    for object, handle in pairs(mapFruits()) do
        local distance = (handle.Position - root.Position).Magnitude
        if not skipFruit[object] and (not bestDistance or distance < bestDistance) then
            fruit, part, bestDistance = object, handle, distance
        end
    end
    if not fruit then return false end
    setStatus("coletando " .. fruit.Name)
    local function wanted() return fruitCollectOn and fruit.Parent == workspace end
    if moveTo(part.Position, wanted) then
        local _, _, now = character()
        if now and firetouchinterest then
            firetouchinterest(now, part, 0)
            firetouchinterest(now, part, 1)
        end
        task.wait(1.5)
    end
    if fruitCollectOn and fruit.Parent == workspace then skipFruit[fruit] = true end
    return true
end

local function storeStep()
    local tool = findTool(function(item) return item.Name:find("Fruit") ~= nil and not storeTried[item] end)
    if not tool then return end
    storeTried[tool] = true
    local ok, reply = invoke("StoreFruit", tool:GetAttribute("OriginalName") or tool.Name, tool)
    if ok then setStatus("guardar " .. tool.Name .. ": " .. tostring(reply)) end
end

---------------------------------------------------------------- abas
local farmTab, fruitTab, questTab = addTab("Farm"), addTab("Frutas"), addTab("Quests")

addToggle(farmTab, "Auto farm de nível", function(value)
    farmOn, current = value, nil
    table.clear(badLines)
    table.clear(failures)
end)
local weaponButton
weaponButton = addButton(farmTab, "Arma: " .. weaponTypes[weaponIndex], function()
    weaponIndex = weaponIndex % #weaponTypes + 1
    weaponButton.Text = "Arma: " .. weaponTypes[weaponIndex]
end)
addToggle(farmTab, "Auto Haki (Buso)", function(value) hakiOn = value end)
addButton(farmTab, "Salvar NPC da quest", function()
    local _, _, root = character()
    if root and pending then
        savedSpots[pending.line] = root.Position
        badLines[pending.line], failures[pending.line] = nil, nil
        setStatus("NPC salvo: " .. pending.line)
    end
end)

addToggle(fruitTab, "ESP de frutas", function(value)
    fruitEspOn = value
    updateFruitTags()
end)
addToggle(fruitTab, "Coletar frutas", function(value) fruitCollectOn = value end)
addToggle(fruitTab, "Guardar frutas", function(value)
    fruitStoreOn = value
    table.clear(storeTried)
end)

local function buy(label, ...)
    local ok, reply = invoke(...)
    if ok then setStatus(label .. ": " .. tostring(reply)) end
end
addToggle(questTab, "Rengoku (chave e baú)", function(value) rengokuOn = value end)
addButton(questTab, "Salvar baú do Rengoku", function()
    local _, _, root = character()
    if root then
        chestSpot = root.Position
        setStatus("baú salvo")
    end
end)
addButton(questTab, "Comprar Haki (Buso)", function() buy("Buso", "BuyHaki", "Buso") end)
for _, sword in ipairs(Names.Swords) do
    addButton(questTab, "Comprar " .. sword, function() buy(sword, "BuyItem", sword) end)
end

-- Um único laço controla o personagem: frutas, depois Rengoku, depois farm.
local lastHaki = 0
task.spawn(function()
    while alive do
        local ok, err = pcall(function()
            local char = character()
            if hakiOn and char and not char:FindFirstChild("HasBuso") and os.clock() - lastHaki > 3 then
                lastHaki = os.clock()
                invoke("Buso")
            end
            if fruitStoreOn then storeStep() end
            if fruitCollectOn and collectStep() then return end
            if rengokuOn then
                rengokuStep()
            elseif farmOn then
                farmStep()
            end
        end)
        if not ok then
            setStatus("erro: " .. tostring(err))
            warn(err)
            task.wait(2)
        end
        task.wait(0.1)
    end
end)
task.spawn(function()
    while alive do
        pcall(updateFruitTags)
        task.wait(0.5)
    end
end)

---------------------------------------------------------------- descarregar
local function unload()
    alive = false
    for _, cleanup in ipairs(cleanups) do pcall(cleanup) end
    endDrag()
    for _, connection in ipairs(connections) do connection:Disconnect() end
    gui:Destroy()
    env.HEMenuUnload = nil
end
env.HEMenuUnload = unload
connect(close.Activated, unload)
