--[[═══════════════════════════════════════════════════════════════
   ██████╗ ██████╗ ██╗████████╗ ██████╗
  ██╔═══██╗██╔══██╗██║╚══██╔══╝██╔═══██╗
  ██║   ██║██████╔╝██║   ██║   ██║   ██║
  ██║   ██║██╔══██╗██║   ██║   ██║   ██║
  ╚██████╔╝██████╔╝██║   ██║   ╚██████╔╝
   ╚═════╝ ╚═════╝ ╚═╝   ╚═╝    ╚═════╝
     P A I D   D I C E  •  S A B   R N G
           v1.2  locked call edition
═══════════════════════════════════════════════════════════════]]

local Players  = game:GetService("Players")
local Tween    = game:GetService("TweenService")
local UIS      = game:GetService("UserInputService")
local CoreGui  = game:GetService("CoreGui")
local SoundSvc = game:GetService("SoundService")
local Http     = game:GetService("HttpService")

local LP = Players.LocalPlayer
local LOCK_TIME = 40

local function getParent()
    local ok, cg = pcall(function() return CoreGui end)
    if ok and cg then
        local ok2 = pcall(function()
            local f = Instance.new("Folder"); f.Parent = cg; f:Destroy()
        end)
        if ok2 then return cg end
    end
    return LP:WaitForChild("PlayerGui")
end

local PARENT = getParent()
for _, n in ipairs({"ObitoPaidDice", "ObitoOverlay"}) do
    local o = PARENT:FindFirstChild(n)
    if o then o:Destroy() end
end

print("[Obito Hub] loading data ...")

--===================== THEME =====================--
local COLORS = {"Orange", "Blue", "Purple", "Yellow", "Red", "Green"}
local HEX = {
    Orange = Color3.fromRGB(255, 145, 45),
    Blue   = Color3.fromRGB(75, 155, 255),
    Purple = Color3.fromRGB(182, 96, 255),
    Yellow = Color3.fromRGB(255, 220, 65),
    Red    = Color3.fromRGB(255, 78, 78),
    Green  = Color3.fromRGB(76, 222, 126),
}
local COLOR_MAP = {}
for _, c in ipairs(COLORS) do
    COLOR_MAP[c] = c
    COLOR_MAP[string.lower(c)] = c
end

local T = {
    bg      = Color3.fromRGB(12, 9, 18),
    panel   = Color3.fromRGB(20, 16, 29),
    panel2  = Color3.fromRGB(28, 22, 39),
    accent  = Color3.fromRGB(158, 82, 255),
    accent2 = Color3.fromRGB(70, 150, 255),
    warn    = Color3.fromRGB(226, 52, 58),
    text    = Color3.fromRGB(240, 236, 250),
    dim     = Color3.fromRGB(148, 140, 168),
    good    = Color3.fromRGB(76, 222, 126),
}

local function hex(c)
    return string.format("%02X%02X%02X",
        math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do
        if k ~= "Parent" then o[k] = v end
    end
    if parent then o.Parent = parent end
    return o
end

local function corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = obj
    return c
end

local function stroke(obj, color, trans, thick)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(255, 255, 255)
    s.Transparency = trans or 0.86
    s.Thickness = thick or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

local function grad(obj, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 0
    g.Parent = obj
    return g
end

local function click()
    pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = "rbxassetid://6895079853"
        s.Volume = 0.25
        s.Parent = SoundSvc
        s:Play()
        task.delay(1, function() if s then s:Destroy() end end)
    end)
end

local function drag(frame, handle)
    local dragging, startPos, startInput
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = i.Position
            startPos = frame.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if not dragging then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch then
            local d = i.Position - startInput
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

--===================== STATE =====================--
local Settings = {Overlay = true, AutoDetect = true, AutoDuel = true, ManualDuel = false}
local History = {}
local Session = {preds = 0, hits = 0}
local LastPrediction = nil
local duelActive = false
local open = false
local lockUntil = 0

local refreshUI = function() end
local requestPrediction = function() end
local renderOverlay = function() end
local updateButtons = function() end

local SAVE = "ObitoPaidDice.json"
local function canFile()
    return typeof(writefile) == "function" and typeof(readfile) == "function" and typeof(isfile) == "function"
end

local function save()
    if not canFile() then return end
    pcall(function()
        writefile(SAVE, Http:JSONEncode({history = History, settings = Settings}))
    end)
end

local function load()
    if not canFile() then return end
    pcall(function()
        if isfile(SAVE) then
            local d = Http:JSONDecode(readfile(SAVE))
            if type(d) == "table" then
                if type(d.history) == "table" then
                    for i = 1, math.min(#d.history, 200) do
                        local c = d.history[i]
                        if COLOR_MAP[c] then table.insert(History, COLOR_MAP[c]) end
                    end
                end
                if type(d.settings) == "table" then
                    for k, v in pairs(d.settings) do
                        if Settings[k] ~= nil then Settings[k] = v end
                    end
                end
            end
        end
    end)
end

local function locked()
    return os.clock() < lockUntil
end

local function lockLeft()
    return math.max(0, math.ceil(lockUntil - os.clock()))
end

--===================== PREDICTOR =====================--
local function computeScores()
    local s = {}
    for _, c in ipairs(COLORS) do s[c] = 0.6 end
    local n = #History

    for i = 1, math.min(n, 45) do
        s[History[i]] += 1.0 * (0.9 ^ (i - 1))
    end

    if n >= 2 then
        local last = History[1]
        for j = 2, math.min(n, 140) do
            if History[j] == last and History[j - 1] then
                s[History[j - 1]] += 1.6 * (0.93 ^ (j - 2))
            end
        end
    end

    for len = 2, 5 do
        if n >= len + 1 then
            for j = len + 1, math.min(n, 180) do
                local ok = true
                for k = 1, len do
                    if History[j + k - 1] ~= History[k] then ok = false break end
                end
                if ok and History[j - 1] then
                    s[History[j - 1]] += (1.8 * len) * (0.95 ^ (j - len))
                end
            end
        end
    end

    if n >= 3 and History[1] == History[2] and History[3] == History[1] then
        s[History[1]] *= 0.92
    end

    -- sharpen so the top two carry real weight (~60% target)
    local sharp = 1 + math.min(n / 22, 2.4)
    for _, c in ipairs(COLORS) do s[c] = s[c] ^ sharp end

    return s
end

local function predict()
    local s = computeScores()
    local total = 0
    for _, c in ipairs(COLORS) do total += s[c] end
    local list = {}
    for idx, c in ipairs(COLORS) do
        list[#list + 1] = {c = c, p = s[c] / total, i = idx}
    end
    table.sort(list, function(a, b)
        if math.abs(a.p - b.p) < 1e-6 then return a.i < b.i end
        return a.p > b.p
    end)
    return list
end

--===================== ROOT GUI =====================--
local gui = mk("ScreenGui", {
    Name = "ObitoPaidDice",
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PARENT)

--===================== OVERLAY =====================--
local ogui = mk("ScreenGui", {
    Name = "ObitoOverlay",
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    DisplayOrder = 1000,
}, PARENT)

local oframe = mk("Frame", {
    Size = UDim2.new(0, 320, 0, 54),
    Position = UDim2.new(0.5, -160, 0, 14),
    BackgroundColor3 = Color3.fromRGB(9, 7, 14),
    BackgroundTransparency = 0.12,
    Visible = false,
}, ogui)
corner(oframe, 10)
stroke(oframe, T.warn, 0.3)

local OverlayTop = mk("TextLabel", {
    Size = UDim2.new(1, -20, 0, 13),
    Position = UDim2.new(0, 10, 0, 5),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = T.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "PICK",
}, oframe)

local OverlayText = mk("TextLabel", {
    Size = UDim2.new(1, -20, 0, 30),
    Position = UDim2.new(0, 10, 0, 19),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    TextSize = 20,
    TextXAlignment = Enum.TextXAlignment.Left,
    RichText = true,
    Text = "",
}, oframe)

--===================== TOGGLE =====================--
local toggle = mk("TextButton", {
    Size = UDim2.new(0, 0, 0, 0),
    Position = UDim2.new(0, 18, 0, 18),
    BackgroundColor3 = T.accent,
    Text = "O",
    Font = Enum.Font.GothamBlack,
    TextSize = 19,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    AutoButtonColor = false,
    TextTransparency = 1,
}, gui)
corner(toggle, 999)
stroke(toggle, Color3.fromRGB(255, 255, 255), 0.75)
grad(toggle, T.accent, T.accent2, 45)
drag(toggle, toggle)

Tween:Create(toggle, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Size = UDim2.new(0, 46, 0, 46),
    TextTransparency = 0,
}):Play()

--===================== RED PREDICT BUTTON =====================--
local redBtn = mk("TextButton", {
    Size = UDim2.new(0, 168, 0, 40),
    Position = UDim2.new(0, 18, 0, 74),
    BackgroundColor3 = Color3.fromRGB(150, 26, 32),
    Text = "",
    AutoButtonColor = false,
}, gui)
corner(redBtn, 9)
local redStroke = stroke(redBtn, T.warn, 0.25, 1.5)

local redTitle = mk("TextLabel", {
    Size = UDim2.new(1, -16, 0, 16),
    Position = UDim2.new(0, 8, 0, 6),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    TextSize = 11,
    TextColor3 = Color3.fromRGB(255, 210, 210),
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "PREDICT IN DUEL",
}, redBtn)

local redSub = mk("TextLabel", {
    Size = UDim2.new(1, -16, 0, 13),
    Position = UDim2.new(0, 8, 0, 22),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = Color3.fromRGB(255, 170, 170),
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "waiting for duel",
}, redBtn)

drag(redBtn, redBtn)

--===================== WINDOW =====================--
local win = mk("Frame", {
    Size = UDim2.new(0, 500, 0, 330),
    Position = UDim2.new(0.5, -250, 0.5, -165),
    BackgroundColor3 = T.bg,
    Visible = false,
    ClipsDescendants = true,
}, gui)
corner(win, 12)
stroke(win, T.accent, 0.72)
grad(win, Color3.fromRGB(24, 18, 36), T.bg, 90)

local winShadow = mk("Frame", {
    Size = UDim2.new(1, 10, 1, 12),
    Position = UDim2.new(0, -5, 0, 6),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 0.55,
    ZIndex = 0,
    Visible = false,
}, gui)

local header = mk("Frame", {Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1}, win)

local badge = mk("Frame", {
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(0, 14, 0, 11),
    BackgroundColor3 = T.accent,
}, header)
corner(badge, 7)
grad(badge, T.accent, T.accent2, 45)
mk("TextLabel", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    TextSize = 13,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Text = "O",
}, badge)

mk("TextLabel", {
    Size = UDim2.new(0, 200, 0, 15),
    Position = UDim2.new(0, 48, 0, 10),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    TextSize = 13,
    TextColor3 = T.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "OBITO PAID DICE",
}, header)

mk("TextLabel", {
    Size = UDim2.new(0, 220, 0, 12),
    Position = UDim2.new(0, 48, 0, 25),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 9,
    TextColor3 = T.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "SAB RNG  •  COLOR PREDICTOR  •  v1.2",
}, header)

local minBtn = mk("TextButton", {
    Size = UDim2.new(0, 22, 0, 22),
    Position = UDim2.new(1, -60, 0, 13),
    BackgroundColor3 = T.panel2,
    Text = "—",
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = T.dim,
    AutoButtonColor = false,
}, header)
corner(minBtn, 6)

local closeBtn = mk("TextButton", {
    Size = UDim2.new(0, 22, 0, 22),
    Position = UDim2.new(1, -34, 0, 13),
    BackgroundColor3 = T.panel2,
    Text = "✕",
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = T.dim,
    AutoButtonColor = false,
}, header)
corner(closeBtn, 6)

local line = mk("Frame", {
    Size = UDim2.new(1, -28, 0, 1),
    Position = UDim2.new(0, 14, 0, 47),
    BackgroundColor3 = T.accent,
    BackgroundTransparency = 0.55,
}, win)
grad(line, T.accent, T.accent2, 0)

drag(win, header)

local side = mk("Frame", {
    Size = UDim2.new(0, 118, 0, 282),
    Position = UDim2.new(0, 0, 0, 48),
    BackgroundTransparency = 1,
}, win)

local content = mk("Frame", {
    Size = UDim2.new(1, -130, 0, 274),
    Position = UDim2.new(0, 122, 0, 52),
    BackgroundTransparency = 1,
}, win)

local pages, tabButtons, activeTab = {}, {}, nil

local function setTab(name)
    for k, p in pairs(pages) do p.Visible = (k == name) end
    for k, b in pairs(tabButtons) do
        Tween:Create(b, TweenInfo.new(0.15), {
            BackgroundColor3 = (k == name) and T.accent or T.panel2,
            TextColor3 = (k == name) and Color3.fromRGB(255, 255, 255) or T.dim,
        }):Play()
    end
    activeTab = name
end

local function addTab(name, label)
    local b = mk("TextButton", {
        Size = UDim2.new(0, 100, 0, 28),
        Position = UDim2.new(0, 12, 0, 8 + (#tabButtons * 33)),
        BackgroundColor3 = T.panel2,
        Text = label,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = T.dim,
        AutoButtonColor = false,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, side)
    corner(b, 7)
    local pd = Instance.new("UIPadding")
    pd.PaddingLeft = UDim.new(0, 10)
    pd.Parent = b

    b.MouseEnter:Connect(function()
        if activeTab ~= name then
            Tween:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = T.panel}):Play()
        end
    end)
    b.MouseLeave:Connect(function()
        if activeTab ~= name then
            Tween:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = T.panel2}):Play()
        end
    end)
    b.MouseButton1Click:Connect(function() click(); setTab(name) end)

    tabButtons[name] = b
    local p = mk("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false}, content)
    pages[name] = p
    return p
end

--===================== PAGE: PREDICTOR =====================--
local pagePred = addTab("predict", "PREDICTOR")

local card = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 108),
    BackgroundColor3 = T.panel,
}, pagePred)
corner(card, 10)
stroke(card, T.warn, 0.7)

mk("TextLabel", {
    Size = UDim2.new(1, -100, 0, 14),
    Position = UDim2.new(0, 12, 0, 9),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = T.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "NEXT PICK  (BEST TWO)",
}, card)

local LockTag = mk("TextLabel", {
    Size = UDim2.new(0, 90, 0, 14),
    Position = UDim2.new(1, -102, 0, 9),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = T.dim,
    TextXAlignment = Enum.TextXAlignment.Right,
    Text = "",
}, card)

local PredPrimary = mk("TextLabel", {
    Size = UDim2.new(1, -24, 0, 30),
    Position = UDim2.new(0, 12, 0, 25),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    TextSize = 24,
    TextColor3 = T.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "—",
}, card)

local PredSecondary = mk("TextLabel", {
    Size = UDim2.new(1, -24, 0, 20),
    Position = UDim2.new(0, 12, 0, 55),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = T.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "waiting for data",
}, card)

local confTrack = mk("Frame", {
    Size = UDim2.new(1, -24, 0, 5),
    Position = UDim2.new(0, 12, 0, 82),
    BackgroundColor3 = T.panel2,
}, card)
corner(confTrack, 999)

local confFill = mk("Frame", {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = T.warn,
}, confTrack)
corner(confFill, 999)

local confLabel = mk("TextLabel", {
    Size = UDim2.new(1, -24, 0, 12),
    Position = UDim2.new(0, 12, 0, 91),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 9,
    TextColor3 = T.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "CONFIDENCE  —",
}, card)

local statusRow = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 16),
    Position = UDim2.new(0, 0, 0, 116),
    BackgroundTransparency = 1,
}, pagePred)

local DuelLabel = mk("TextLabel", {
    Size = UDim2.new(0, 110, 1, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = T.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "DUEL: WAITING",
}, statusRow)

local DataLabel = mk("TextLabel", {
    Size = UDim2.new(0, 90, 1, 0),
    Position = UDim2.new(0, 118, 0, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = T.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "DATA: 0",
}, statusRow)

local AccLabel = mk("TextLabel", {
    Size = UDim2.new(0, 130, 1, 0),
    Position = UDim2.new(0, 210, 0, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = T.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "ACCURACY: —",
}, statusRow)

mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 14),
    Position = UDim2.new(0, 0, 0, 138),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = T.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "LOG THE RESULT THAT CAME OUT",
}, pagePred)

local logGrid = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 56),
    Position = UDim2.new(0, 0, 0, 154),
    BackgroundTransparency = 1,
}, pagePred)

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.new(0, 86, 0, 25)
grid.CellPadding = UDim2.new(0, 6, 0, 6)
grid.Parent = logGrid

for idx, c in ipairs(COLORS) do
    local b = mk("TextButton", {
        BackgroundColor3 = T.panel2,
        Text = string.upper(c),
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextColor3 = HEX[c],
        AutoButtonColor = false,
        LayoutOrder = idx,
    }, logGrid)
    corner(b, 7)
    stroke(b, HEX[c], 0.8)
    b.MouseButton1Click:Connect(function() click(); addResult(c) end)
end

local duelBtn = mk("TextButton", {
    Size = UDim2.new(0, 140, 0, 28),
    Position = UDim2.new(0, 0, 0, 220),
    BackgroundColor3 = T.panel2,
    Text = "DUEL MODE: AUTO",
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = T.dim,
    AutoButtonColor = false,
}, pagePred)
corner(duelBtn, 8)

local forceBtn = mk("TextButton", {
    Size = UDim2.new(0, 128, 0, 28),
    Position = UDim2.new(0, 148, 0, 220),
    BackgroundColor3 = T.warn,
    Text = "PREDICT IN DUEL",
    Font = Enum.Font.GothamBlack,
    TextSize = 9,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    AutoButtonColor = false,
}, pagePred)
corner(forceBtn, 8)

--===================== PAGE: DATA =====================--
local pageData = addTab("data", "DATA")

local statCard = mk("Frame", {Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = T.panel}, pageData)
corner(statCard, 8)

local StatsLabel = mk("TextLabel", {
    Size = UDim2.new(1, -16, 1, 0),
    Position = UDim2.new(0, 10, 0, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 10,
    TextColor3 = T.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "no rounds logged yet",
}, statCard)

local histScroll = mk("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 150),
    Position = UDim2.new(0, 0, 0, 48),
    BackgroundTransparency = 1,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = T.accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    BorderSizePixel = 0,
}, pageData)

local histList = Instance.new("UIListLayout")
histList.Padding = UDim.new(0, 4)
histList.Parent = histScroll

local function resetBtn(text, x, fn)
    local b = mk("TextButton", {
        Size = UDim2.new(0, 126, 0, 26),
        Position = UDim2.new(0, x, 0, 206),
        BackgroundColor3 = T.panel2,
        Text = text,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextColor3 = T.text,
        AutoButtonColor = false,
    }, pageData)
    corner(b, 7)
    b.MouseButton1Click:Connect(function() click(); fn() end)
end

resetBtn("CLEAR HISTORY", 0, function()
    History = {}
    LastPrediction = nil
    save()
    refreshUI()
end)

resetBtn("RESET SESSION", 134, function()
    Session = {preds = 0, hits = 0}
    refreshUI()
end)

--===================== PAGE: SETTINGS =====================--
local pageSet = addTab("settings", "SETTINGS")

local function makeToggle(text, key, y)
    local row = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        Position = UDim2.new(0, 0, 0, y),
        BackgroundColor3 = T.panel,
    }, pageSet)
    corner(row, 7)

    mk("TextLabel", {
        Size = UDim2.new(1, -56, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextColor3 = T.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = text,
    }, row)

    local track = mk("Frame", {
        Size = UDim2.new(0, 34, 0, 17),
        Position = UDim2.new(1, -44, 0.5, -8),
        BackgroundColor3 = Settings[key] and T.accent or T.panel2,
    }, row)
    corner(track, 999)

    local knob = mk("Frame", {
        Size = UDim2.new(0, 13, 0, 13),
        Position = Settings[key] and UDim2.new(1, -15, 0.5, -6.5) or UDim2.new(0, 2, 0.5, -6.5),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    }, track)
    corner(knob, 999)

    local btn = mk("TextButton", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = ""}, row)
    btn.MouseButton1Click:Connect(function()
        click()
        Settings[key] = not Settings[key]
        Tween:Create(track, TweenInfo.new(0.18), {
            BackgroundColor3 = Settings[key] and T.accent or T.panel2,
        }):Play()
        Tween:Create(knob, TweenInfo.new(0.18), {
            Position = Settings[key] and UDim2.new(1, -15, 0.5, -6.5) or UDim2.new(0, 2, 0.5, -6.5),
        }):Play()
        save()
        if key == "Overlay" then renderOverlay() end
    end)
end

makeToggle("Text overlay on screen", "Overlay", 0)
makeToggle("Auto detect results", "AutoDetect", 36)
makeToggle("Auto detect duel", "AutoDuel", 72)

mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 44),
    Position = UDim2.new(0, 0, 0, 112),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextColor3 = T.dim,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Text = "RightShift = open / close menu\none prediction is locked for 40s, then you can call again\ndata is saved between sessions when the executor allows files",
}, pageSet)

--===================== PAGE: INFO =====================--
local pageInfo = addTab("info", "INFO")

local infoBox = mk("Frame", {Size = UDim2.new(1, 0, 0, 150), BackgroundColor3 = T.panel}, pageInfo)
corner(infoBox, 8)
stroke(infoBox, T.accent, 0.85)

mk("TextLabel", {
    Size = UDim2.new(1, -20, 1, -20),
    Position = UDim2.new(0, 12, 0, 10),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = T.dim,
    TextWrapped = true,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "OBITO PAID DICE  v1.2\nbuilt for Sab RNG\n\nengine: recency weight + markov 1-5 + pattern match + sharpening\noutput: best two colors, text only\n\npress PREDICT IN DUEL, the two colors lock for 40 seconds. log every result — the more data, the sharper the call.",
}, infoBox)

--===================== RENDER =====================--
renderOverlay = function()
    if not Settings.Overlay or not LastPrediction then
        oframe.Visible = false
        return
    end
    local a, b = LastPrediction[1], LastPrediction[2]
    OverlayText.Text = string.format('<font color="#%s">%s</font>   <font color="#%s">%s</font>',
        hex(HEX[a.c]), string.upper(a.c), hex(HEX[b.c]), string.upper(b.c))
    OverlayTop.Text = locked() and ("PICK  •  LOCKED " .. lockLeft() .. "s") or "PICK"
    oframe.Visible = true
end

local function renderPrediction()
    if not LastPrediction then return end
    local a, b = LastPrediction[1], LastPrediction[2]

    PredPrimary.Text = string.upper(a.c)
    PredPrimary.TextColor3 = HEX[a.c]
    PredSecondary.Text = string.upper(b.c) .. "   (backup)"
    PredSecondary.TextColor3 = HEX[b.c]

    local comb = a.p + b.p
    Tween:Create(confFill, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
        Size = UDim2.new(math.clamp(comb, 0, 1), 0, 1, 0),
    }):Play()
    confLabel.Text = string.format("CONFIDENCE  %d%%   •   TOP1 %d%%",
        math.floor(comb * 100 + 0.5), math.floor(a.p * 100 + 0.5))

    renderOverlay()
end

local function renderHistory()
    for _, c in ipairs(histScroll:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    for i = 1, math.min(#History, 40) do
        local c = History[i]
        local row = mk("Frame", {
            Size = UDim2.new(1, -6, 0, 22),
            BackgroundColor3 = T.panel2,
            BackgroundTransparency = 0.3,
        }, histScroll)
        corner(row, 6)
        local dot = mk("Frame", {
            Size = UDim2.new(0, 8, 0, 8),
            Position = UDim2.new(0, 8, 0.5, -4),
            BackgroundColor3 = HEX[c],
        }, row)
        corner(dot, 4)
        mk("TextLabel", {
            Size = UDim2.new(1, -50, 1, 0),
            Position = UDim2.new(0, 24, 0, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextColor3 = HEX[c],
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = string.upper(c),
        }, row)
        mk("TextLabel", {
            Size = UDim2.new(0, 32, 1, 0),
            Position = UDim2.new(1, -36, 0, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextColor3 = T.dim,
            TextXAlignment = Enum.TextXAlignment.Right,
            Text = "#" .. i,
        }, row)
    end
    histScroll.CanvasSize = UDim2.new(0, 0, 0, histList.AbsoluteContentSize.Y + 8)
end

updateButtons = function()
    local l = lockLeft()
    if locked() then
        redBtn.BackgroundColor3 = Color3.fromRGB(52, 24, 28)
        redStroke.Transparency = 0.55
        redTitle.Text = "LOCKED"
        redSub.Text = l .. "s remaining"
        redTitle.TextColor3 = Color3.fromRGB(255, 170, 170)
        redSub.TextColor3 = Color3.fromRGB(230, 130, 130)
        LockTag.Text = "LOCKED " .. l .. "s"
        LockTag.TextColor3 = T.warn
        forceBtn.Text = "LOCKED " .. l .. "s"
        forceBtn.BackgroundColor3 = Color3.fromRGB(120, 34, 40)
    else
        redStroke.Transparency = 0.25
        LockTag.Text = ""
        forceBtn.Text = "PREDICT IN DUEL"
        forceBtn.BackgroundColor3 = T.warn
        if duelActive then
            redBtn.BackgroundColor3 = Color3.fromRGB(150, 26, 32)
            redTitle.Text = "PREDICT IN DUEL"
            redSub.Text = "tap to call"
            redTitle.TextColor3 = Color3.fromRGB(255, 210, 210)
            redSub.TextColor3 = Color3.fromRGB(255, 170, 170)
        else
            redBtn.BackgroundColor3 = Color3.fromRGB(44, 20, 24)
            redTitle.Text = "PREDICT IN DUEL"
            redSub.Text = "waiting for duel"
            redTitle.TextColor3 = Color3.fromRGB(200, 120, 120)
            redSub.TextColor3 = Color3.fromRGB(170, 95, 95)
        end
    end
end

refreshUI = function()
    DataLabel.Text = "DATA: " .. #History
    DuelLabel.Text = duelActive and "DUEL: ACTIVE" or "DUEL: WAITING"
    DuelLabel.TextColor3 = duelActive and T.good or T.dim
    duelBtn.Text = "DUEL MODE: " .. (Settings.AutoDuel and "AUTO" or (Settings.ManualDuel and "ON" or "OFF"))
    duelBtn.TextColor3 = (Settings.AutoDuel or Settings.ManualDuel) and T.good or T.dim

    if Session.preds > 0 then
        local acc = math.floor((Session.hits / Session.preds) * 100 + 0.5)
        AccLabel.Text = string.format("ACCURACY: %d%% (%d/%d)", acc, Session.hits, Session.preds)
        AccLabel.TextColor3 = acc >= 55 and T.good
            or (acc >= 40 and Color3.fromRGB(255, 220, 65) or Color3.fromRGB(255, 78, 78))
    else
        AccLabel.Text = "ACCURACY: —"
        AccLabel.TextColor3 = T.dim
    end

    StatsLabel.Text = string.format("%d rounds stored  •  %d predictions  •  %d correct",
        #History, Session.preds, Session.hits)

    renderHistory()
    updateButtons()
end

function addResult(color)
    if not COLOR_MAP[color] then return end
    table.insert(History, 1, COLOR_MAP[color])
    if #History > 250 then table.remove(History) end

    if LastPrediction then
        Session.preds += 1
        if color == LastPrediction[1].c or color == LastPrediction[2].c then
            Session.hits += 1
        end
    end

    if not locked() then LastPrediction = nil end

    save()
    refreshUI()

    if duelActive and not locked() then
        task.delay(0.15, function() requestPrediction(true) end)
    end
end

requestPrediction = function(force)
    if locked() and not force then
        refreshUI()
        return
    end
    local list = predict()
    LastPrediction = {list[1], list[2]}
    lockUntil = os.clock() + LOCK_TIME
    renderPrediction()
    refreshUI()
end

--===================== TOAST =====================--
local function showToast(text)
    local t = mk("TextLabel", {
        Size = UDim2.new(0, 168, 0, 24),
        Position = UDim2.new(0, 18, 0, 120),
        BackgroundColor3 = Color3.fromRGB(30, 16, 20),
        BackgroundTransparency = 0.15,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextColor3 = Color3.fromRGB(255, 150, 150),
        Text = text,
    }, gui)
    corner(t, 6)
    stroke(t, T.warn, 0.6)
    task.delay(1.8, function()
        if t and t.Parent then
            Tween:Create(t, TweenInfo.new(0.3), {BackgroundTransparency = 1, TextTransparency = 1}):Play()
            task.wait(0.32)
            t:Destroy()
        end
    end)
end

--===================== OPEN / CLOSE =====================--
local function setOpen(state)
    open = state
    if open then
        win.Visible = true
        winShadow.Visible = true
        win.Size = UDim2.new(0, 460, 0, 300)
        win.Position = UDim2.new(0.5, -230, 0.5, -150)
        Tween:Create(win, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 500, 0, 330),
            Position = UDim2.new(0.5, -250, 0.5, -165),
        }):Play()
        Tween:Create(winShadow, TweenInfo.new(0.28), {
            Size = UDim2.new(1, 10, 1, 12),
            Position = UDim2.new(0, -5, 0, 6),
        }):Play()
    else
        local t = Tween:Create(win, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
            Size = UDim2.new(0, 460, 0, 300),
            Position = UDim2.new(0.5, -230, 0.5, -150),
        })
        t:Play()
        t.Completed:Connect(function()
            if not open then
                win.Visible = false
                winShadow.Visible = false
            end
        end)
    end
end

toggle.MouseButton1Click:Connect(function() click(); setOpen(not open) end)
minBtn.MouseButton1Click:Connect(function() click(); setOpen(false) end)
closeBtn.MouseButton1Click:Connect(function() click(); setOpen(false) end)

redBtn.MouseButton1Click:Connect(function()
    click()
    if not duelActive then
        showToast("NOT IN DUEL")
        return
    end
    if locked() then
        showToast("LOCKED  " .. lockLeft() .. "s")
        return
    end
    requestPrediction()
end)

forceBtn.MouseButton1Click:Connect(function()
    click()
    if not duelActive then
        showToast("NOT IN DUEL")
        return
    end
    if locked() then
        showToast("LOCKED  " .. lockLeft() .. "s")
        return
    end
    requestPrediction()
end)

duelBtn.MouseButton1Click:Connect(function()
    click()
    if Settings.AutoDuel then
        Settings.AutoDuel = false
        Settings.ManualDuel = true
    else
        Settings.ManualDuel = not Settings.ManualDuel
    end
    duelActive = Settings.ManualDuel
    save()
    refreshUI()
    if duelActive and not LastPrediction then requestPrediction() end
    if not duelActive then renderOverlay() end
end)

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then setOpen(not open) end
end)

--===================== DETECTION =====================--
local function isMine(obj)
    local p = obj
    while p and p ~= PARENT do
        if p.Name == "ObitoPaidDice" or p.Name == "ObitoOverlay" then return true end
        p = p.Parent
    end
    return false
end

local function gameLabels()
    local out = {}
    for _, root in ipairs({LP:FindFirstChild("PlayerGui"), CoreGui}) do
        if root then
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("TextLabel") and d.Visible and not isMine(d) then
                    out[#out + 1] = d
                end
            end
        end
    end
    return out
end

local function detectDuel()
    local hits = 0
    for _, l in ipairs(gameLabels()) do
        if COLOR_MAP[l.Text] then
            hits += 1
            if hits >= 2 then return true end
        end
    end
    return false
end

task.spawn(function()
    while true do
        task.wait(0.35)
        if Settings.AutoDuel then
            local now = detectDuel()
            if now ~= duelActive then
                duelActive = now
                refreshUI()
                if duelActive and not LastPrediction then requestPrediction() end
                if not duelActive then renderOverlay() end
            end
        elseif duelActive ~= Settings.ManualDuel then
            duelActive = Settings.ManualDuel
            refreshUI()
            if not duelActive then renderOverlay() end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.25)
        if locked() then
            updateButtons()
            if oframe.Visible then renderOverlay() end
        end
    end
end)

local seen = {}
local cooldown = {}

task.spawn(function()
    while true do
        task.wait(0.2)
        if Settings.AutoDetect then
            local labels = gameLabels()
            local present = {}
            for _, l in ipairs(labels) do
                present[l] = true
                local txt = l.Text
                if COLOR_MAP[txt] then
                    if seen[l] ~= txt then
                        seen[l] = txt
                        local now = os.clock()
                        if not cooldown[l] or now - cooldown[l] > 0.7 then
                            cooldown[l] = now
                            addResult(txt)
                        end
                    end
                else
                    seen[l] = txt
                end
            end
            for l in pairs(seen) do
                if not present[l] then
                    seen[l] = nil
                    cooldown[l] = nil
                end
            end
        end
    end
end)

--===================== BOOT =====================--
load()
setTab("predict")
refreshUI()
if #History > 0 then
    local l = predict()
    LastPrediction = {l[1], l[2]}
    renderPrediction()
end

print(string.format("[Obito Hub] ready  •  %d stored rounds  •  menu closed", #History))
