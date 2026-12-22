--[[ ══════════════════════════════════════════════════════════════════
     OBITO HUB  •  SAB RNG (Duels)   •  v10
     ══════════════════════════════════════════════════════════════════ ]]

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInput  = game:GetService("UserInputService")
local CoreGui    = game:GetService("CoreGui")
local Tween      = game:GetService("TweenService")
local Http       = game:GetService("HttpService")
local Lighting   = game:GetService("Lighting")

local LP = Players.LocalPlayer
local FILE = "ObitoHub_SAB.json"

local CFG = {
    Enabled = false, AntiHit = false, Spin = false, Potato = false,
    Offset = 3.2, Height = 0.0, SwingRate = 0.01, SpinSpeed = 25,
    MaxDist = 300, AutoSave = true, Keybind = Enum.KeyCode.RightControl,
    Mode = "Instant", MultiHit = 15, Smoothness = 0.5,
    Snap = true, Predict = true, Anchor = false, Pos = "Front",
    AntiBat = false, Reach = 14, SafeDist = 20,
    TagOn = false, TagName = "obito_fav1", TagTik = "@obito_fav1",
    TagColor = "Purple", TagScale = 1, TagOffset = 2.4,
}

local ACCENT  = Color3.fromRGB(150, 70, 255)
local ACCENT2 = Color3.fromRGB(90, 170, 255)
local ACCENT3 = Color3.fromRGB(120, 235, 150)
local BG      = Color3.fromRGB(15, 13, 19)
local PANEL   = Color3.fromRGB(22, 19, 29)
local TEXT    = Color3.fromRGB(232, 228, 240)
local MUTED   = Color3.fromRGB(130, 125, 145)

local POSMAP = {
    Front = Vector3.new(0, 0, -1),
    Back  = Vector3.new(0, 0, 1),
    Left  = Vector3.new(-1, 0, 0),
    Right = Vector3.new(1, 0, 0),
}

local TAGCOLORS = {
    Purple = Color3.fromRGB(175, 95, 255),
    Blue   = Color3.fromRGB(85, 165, 255),
    Green  = Color3.fromRGB(110, 235, 155),
    Gold   = Color3.fromRGB(255, 205, 100),
    Pink   = Color3.fromRGB(255, 115, 185),
}

local loading, ready, isOpen = false, false, false

------------------------------------------------------------------
local function corner(o, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = o; return c
end
local function stroke(o, col, th, tr)
    local s = Instance.new("UIStroke"); s.Color = col; s.Thickness = th
    s.Transparency = tr or 0; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = o; return s
end
local function pad(o, n)
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, n); p.PaddingRight = UDim.new(0, n)
    p.PaddingTop = UDim.new(0, n); p.PaddingBottom = UDim.new(0, n); p.Parent = o
end
local function label(parent, text, size, col, bold, align)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Size = UDim2.new(1, 0, 0, size + 6)
    l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    l.TextSize = size; l.TextColor3 = col or TEXT
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.Text = text; l.Parent = parent
    return l
end
local function row(parent, order, bg, st)
    local r = Instance.new("Frame")
    r.Size = UDim2.new(1, 0, 0, 32)
    r.BackgroundColor3 = bg
    r.BorderSizePixel = 0
    r.LayoutOrder = order
    r.Parent = parent
    corner(r, 8)
    stroke(r, st, 1, 0.5)
    return r
end
local function attachToggle(r)
    task.defer(function()
        for _, c in ipairs(r:GetChildren()) do
            if c:IsA("Frame") and c:FindFirstChildOfClass("Frame") then
                c.Position = UDim2.new(1, -42, 0.5, -8.5)
            end
        end
    end)
end
local function mkBtn(parent, text, order, col, txtCol, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 30)
    b.BackgroundColor3 = col
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.TextColor3 = txtCol
    b.Text = text
    b.LayoutOrder = order
    b.Parent = parent
    corner(b, 7)
    b.MouseButton1Click:Connect(cb)
    return b
end

------------------------------------------------------------------
local function newToggle(parent, default, cb)
    local track = Instance.new("Frame")
    track.Size = UDim2.fromOffset(32, 17)
    track.BackgroundColor3 = Color3.fromRGB(46, 42, 56)
    track.BorderSizePixel = 0
    track.Parent = parent
    corner(track, 9)
    stroke(track, Color3.fromRGB(70, 64, 84), 1, 0.3)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(13, 13)
    knob.Position = UDim2.fromOffset(2, 2)
    knob.BackgroundColor3 = Color3.fromRGB(215, 210, 225)
    knob.BorderSizePixel = 0
    knob.Parent = track
    corner(knob, 7)

    local state = default or false
    local function apply(anim)
        local goal = state and UDim2.new(1, -15, 0, 2) or UDim2.new(0, 2, 0, 2)
        local ti = TweenInfo.new(anim and 0.15 or 0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        if anim then
            Tween:Create(knob, ti, { Position = goal }):Play()
            Tween:Create(track, ti, { BackgroundColor3 = state and ACCENT or Color3.fromRGB(46, 42, 56) }):Play()
        else
            knob.Position = goal
            track.BackgroundColor3 = state and ACCENT or Color3.fromRGB(46, 42, 56)
        end
    end
    apply(false)

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.fromScale(1, 1); hit.BackgroundTransparency = 1; hit.Text = ""; hit.Parent = track
    hit.MouseButton1Click:Connect(function()
        state = not state; apply(true)
        if cb then cb(state) end
    end)

    return {
        get = function() return state end,
        set = function(v) state = v; apply(true); if cb then cb(v) end end,
        silentSet = function(v) state = v; apply(true) end,
    }
end

------------------------------------------------------------------
local function newSlider(parent, min, max, default, title, suffix, cb)
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.new(1, 0, 0, 40)
    wrap.BackgroundTransparency = 1
    wrap.Parent = parent

    local l = label(wrap, title, 10, MUTED); l.Size = UDim2.new(1, 0, 0, 13)
    local val = label(wrap, "", 10, ACCENT2, true, Enum.TextXAlignment.Right); val.Size = UDim2.new(1, 0, 0, 13)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, 5)
    bar.Position = UDim2.fromOffset(0, 22)
    bar.BackgroundColor3 = Color3.fromRGB(40, 36, 50)
    bar.BorderSizePixel = 0
    bar.Parent = wrap
    corner(bar, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale((default - min) / (max - min), 1)
    fill.BackgroundColor3 = ACCENT
    fill.BorderSizePixel = 0
    fill.Parent = bar
    corner(fill, 3)

    local function paint(a, v)
        fill.Size = UDim2.fromScale(a, 1)
        val.Text = string.format("%.2f%s", v, suffix or "")
    end
    paint((default - min) / (max - min), default)

    local function set(v)
        v = math.clamp(v, min, max)
        paint((v - min) / (max - min), v)
        if cb then cb(v) end
    end

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1, 0, 0, 18); hit.Position = UDim2.fromOffset(0, 15)
    hit.BackgroundTransparency = 1; hit.Text = ""; hit.Parent = wrap

    local dragging = false
    local function fromX(x)
        local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        set(min + (max - min) * a)
    end
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; fromX(i.Position.X)
        end
    end)
    UserInput.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            fromX(i.Position.X)
        end
    end)
    UserInput.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    return {
        set = set,
        silentSet = function(v)
            v = math.clamp(v, min, max)
            paint((v - min) / (max - min), v)
        end,
    }
end

------------------------------------------------------------------
local function newTextbox(parent, default, placeholder, cb)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, 0, 0, 30)
    box.BackgroundColor3 = Color3.fromRGB(28, 24, 38)
    box.BorderSizePixel = 0
    box.Font = Enum.Font.GothamBold
    box.TextSize = 11
    box.TextColor3 = TEXT
    box.PlaceholderText = placeholder
    box.PlaceholderColor3 = MUTED
    box.ClearTextOnFocus = false
    box.Text = default
    box.Parent = parent
    corner(box, 7)
    stroke(box, Color3.fromRGB(58, 50, 74), 1, 0.5)
    box.FocusLost:Connect(function() cb(box.Text) end)
    return box
end

------------------------------------------------------------------
local function segmented(parent, opts, default, cb)
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.new(1, 0, 0, 26)
    wrap.BackgroundColor3 = Color3.fromRGB(24, 21, 32)
    wrap.BorderSizePixel = 0
    wrap.Parent = parent
    corner(wrap, 7)
    local lay = Instance.new("UIListLayout")
    lay.FillDirection = Enum.FillDirection.Horizontal
    lay.Padding = UDim.new(0, 4)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = wrap
    pad(wrap, 4)

    local btns, cur = {}, default
    local function paint()
        for k, b in pairs(btns) do
            local on = (k == cur)
            b.BackgroundColor3 = on and ACCENT or Color3.fromRGB(34, 30, 44)
            b.TextColor3 = on and Color3.fromRGB(245, 240, 255) or MUTED
        end
    end
    for i, o in ipairs(opts) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1 / #opts, -3, 1, 0)
        b.BackgroundColor3 = Color3.fromRGB(34, 30, 44)
        b.BorderSizePixel = 0
        b.Font = Enum.Font.GothamBold
        b.TextSize = 9
        b.TextColor3 = MUTED
        b.Text = o.label
        b.LayoutOrder = i
        b.Parent = wrap
        corner(b, 5)
        btns[o.key] = b
        b.MouseButton1Click:Connect(function()
            cur = o.key; paint()
            if cb then cb(o.key) end
        end)
    end
    paint()
    return { set = function(k) cur = k; paint(); if cb then cb(k) end end }
end

------------------------------------------------------------------
local function getChar()
    local c = LP.Character
    if not c then return nil, nil, nil end
    local h = c:FindFirstChildOfClass("Humanoid")
    local hrp = c:FindFirstChild("HumanoidRootPart")
    if not h or not hrp or h.Health <= 0 then return nil, nil, nil end
    return c, h, hrp
end

local function findTarget()
    local _, _, myHRP = getChar()
    if not myHRP then return nil end
    local best, bd = nil, CFG.MaxDist
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local ch = p.Character
            local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local d = (hrp.Position - myHRP.Position).Magnitude
                if d < bd then best, bd = p, d end
            end
        end
    end
    return best
end

local WEAPON_HINTS = { "bat", "sword", "blade", "katana", "saber", "axe", "hammer", "stick", "club" }

local function isWeapon(t)
    if not t:IsA("Tool") or not t:FindFirstChild("Handle") then return false end
    local n = t.Name:lower()
    for _, h in ipairs(WEAPON_HINTS) do
        if n:find(h, 1, true) then return true end
    end
    return false
end

local function equipBat()
    local char, hum = getChar()
    if not char or not hum then return nil end

    local held = char:FindFirstChildOfClass("Tool")
    if held and isWeapon(held) then return held end

    local bp = LP:FindFirstChildOfClass("Backpack")
    if not bp then return held end

    local pick
    for _, t in ipairs(bp:GetChildren()) do
        if isWeapon(t) then pick = t; break end
    end
    if not pick then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and t:FindFirstChild("Handle") then pick = t; break end
        end
    end
    if not pick then return held end

    if held then pcall(function() hum:UnequipTools() end) end
    pcall(function() hum:EquipTool(pick) end)
    return pick
end

local function swing(tool)
    if not tool or not tool.Parent then return end
    pcall(function() tool:Activate() end)
    for _, d in ipairs(tool:GetDescendants()) do
        if d:IsA("RemoteEvent") then
            pcall(function() d:FireServer() end)
        end
    end
end

------------------------------------------------------------------
-- ▓▓ TAG
------------------------------------------------------------------
local tagShimmer = nil

local function destroyTag()
    if tagShimmer then tagShimmer:Cancel(); tagShimmer = nil end
    local char = LP.Character
    if not char then return end
    for _, n in ipairs({ "Head", "HumanoidRootPart" }) do
        local part = char:FindFirstChild(n)
        local old = part and part:FindFirstChild("ObitoTag")
        if old then old:Destroy() end
    end
end

local function applyTagLive()
    local char = LP.Character
    local head = char and char:FindFirstChild("Head")
    local bb = head and head:FindFirstChild("ObitoTag")
    if bb then
        bb.StudsOffset = Vector3.new(0, CFG.TagOffset, 0)
        bb.Size = UDim2.fromOffset(240 * CFG.TagScale, 74 * CFG.TagScale)
    end
end

local function refreshTag()
    destroyTag()
    if not CFG.TagOn then return end
    local char = LP.Character
    if not char then return end
    local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    if not head then return end

    local col = TAGCOLORS[CFG.TagColor] or TAGCOLORS.Purple

    local bb = Instance.new("BillboardGui")
    bb.Name = "ObitoTag"
    bb.Size = UDim2.fromOffset(240 * CFG.TagScale, 74 * CFG.TagScale)
    bb.StudsOffset = Vector3.new(0, CFG.TagOffset, 0)
    bb.AlwaysOnTop = true
    bb.LightInfluence = 0
    bb.MaxDistance = 500
    bb.Adornee = head
    bb.Parent = head

    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 1, 0)
    f.BackgroundColor3 = Color3.fromRGB(19, 15, 27)
    f.BorderSizePixel = 0
    f.Parent = bb
    corner(f, 14)
    stroke(f, col, 1.5, 0.05)

    local bg = Instance.new("UIGradient")
    bg.Color = ColorSequence.new(Color3.fromRGB(34, 22, 52), Color3.fromRGB(15, 13, 23))
    bg.Rotation = 90
    bg.Parent = f

    local topLine = Instance.new("Frame")
    topLine.Size = UDim2.new(1, -20, 0, 2)
    topLine.Position = UDim2.new(0, 10, 0, 6)
    topLine.BackgroundColor3 = col
    topLine.BorderSizePixel = 0
    topLine.Parent = f
    corner(topLine, 2)
    local tlGrad = Instance.new("UIGradient")
    tlGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.1),
        NumberSequenceKeypoint.new(1, 1),
    })
    tlGrad.Parent = topLine

    local star = Instance.new("TextLabel")
    star.BackgroundTransparency = 1
    star.Size = UDim2.fromOffset(20, 20)
    star.Position = UDim2.new(0, 9, 0, 10)
    star.Font = Enum.Font.GothamBlack
    star.TextSize = 13
    star.TextColor3 = col
    star.Text = "✦"
    star.Parent = f

    local nm = Instance.new("TextLabel")
    nm.BackgroundTransparency = 1
    nm.Size = UDim2.new(1, -34, 0, 28)
    nm.Position = UDim2.new(0, 26, 0, 12)
    nm.Font = Enum.Font.GothamBlack
    nm.TextColor3 = Color3.fromRGB(255, 255, 255)
    nm.TextStrokeTransparency = 0.45
    nm.TextXAlignment = Enum.TextXAlignment.Left
    nm.Text = CFG.TagName
    nm.TextScaled = true
    nm.Parent = f
    local cons = Instance.new("UITextSizeConstraint")
    cons.MaxTextSize = 22
    cons.MinTextSize = 9
    cons.Parent = nm

    local ng = Instance.new("UIGradient")
    ng.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.35, col),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.65, col),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
    })
    ng.Offset = Vector2.new(-1, 0)
    ng.Parent = nm

    tagShimmer = Tween:Create(ng, TweenInfo.new(2.6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Offset = Vector2.new(1, 0) })
    tagShimmer:Play()

    local tk = Instance.new("TextLabel")
    tk.BackgroundTransparency = 1
    tk.Size = UDim2.new(1, -34, 0, 16)
    tk.Position = UDim2.new(0, 26, 1, -25)
    tk.Font = Enum.Font.GothamBold
    tk.TextColor3 = col
    tk.TextXAlignment = Enum.TextXAlignment.Left
    tk.Text = "♪ " .. CFG.TagTik
    tk.TextScaled = true
    tk.Parent = f
    local cons2 = Instance.new("UITextSizeConstraint")
    cons2.MaxTextSize = 12
    cons2.MinTextSize = 7
    cons2.Parent = tk
end

------------------------------------------------------------------
local potatoOrig = nil
local function setPotato(on)
    CFG.Potato = on
    if on then
        potatoOrig = {
            shadows = Lighting.GlobalShadows,
            diffuse = Lighting.EnvironmentDiffuseScale,
            specular = Lighting.EnvironmentSpecularScale,
            fogEnd = Lighting.FogEnd,
            brightness = Lighting.Brightness,
            fx = {},
        }
        pcall(function() Lighting.GlobalShadows = false end)
        pcall(function() Lighting.EnvironmentDiffuseScale = 0 end)
        pcall(function() Lighting.EnvironmentSpecularScale = 0 end)
        pcall(function() Lighting.FogEnd = 200000 end)
        pcall(function() Lighting.Brightness = 2 end)
        for _, e in ipairs(Lighting:GetChildren()) do
            if e:IsA("PostEffect") then
                potatoOrig.fx[e] = e.Enabled
                pcall(function() e.Enabled = false end)
            end
        end
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        task.spawn(function()
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("BasePart") then pcall(function() d.CastShadow = false end) end
            end
        end)
    else
        if potatoOrig then
            pcall(function() Lighting.GlobalShadows = potatoOrig.shadows end)
            pcall(function() Lighting.EnvironmentDiffuseScale = potatoOrig.diffuse end)
            pcall(function() Lighting.EnvironmentSpecularScale = potatoOrig.specular end)
            pcall(function() Lighting.FogEnd = potatoOrig.fogEnd end)
            pcall(function() Lighting.Brightness = potatoOrig.brightness end)
            for e, en in pairs(potatoOrig.fx) do
                if e.Parent then pcall(function() e.Enabled = en end) end
            end
            potatoOrig = nil
        end
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level21 end)
    end
end

------------------------------------------------------------------
local function hasFS() return typeof(writefile) == "function" and typeof(readfile) == "function" end

local function snapshot()
    return {
        Enabled = CFG.Enabled, AntiHit = CFG.AntiHit, Spin = CFG.Spin, Potato = CFG.Potato,
        Offset = CFG.Offset, SwingRate = CFG.SwingRate, SpinSpeed = CFG.SpinSpeed,
        AutoSave = CFG.AutoSave, Mode = CFG.Mode, MultiHit = CFG.MultiHit,
        Smoothness = CFG.Smoothness, Snap = CFG.Snap, Predict = CFG.Predict,
        Anchor = CFG.Anchor, Pos = CFG.Pos,
        AntiBat = CFG.AntiBat, Reach = CFG.Reach, SafeDist = CFG.SafeDist,
        TagOn = CFG.TagOn, TagName = CFG.TagName, TagTik = CFG.TagTik,
        TagColor = CFG.TagColor, TagScale = CFG.TagScale, TagOffset = CFG.TagOffset,
    }
end

local function saveNow()
    if not hasFS() then return false end
    return (pcall(function() writefile(FILE, Http:JSONEncode(snapshot())) end))
end

local function autoSave()
    if loading then return end
    if CFG.AutoSave then saveNow() end
end

------------------------------------------------------------------
-- ▓▓ LICENSE GATE
------------------------------------------------------------------
local LIC_FILE     = "ObitoHub_License.json"
local KEY_TTL      = 5 * 24 * 60 * 60
local REASK_HOURS  = 24

local KEY_POOL_RAW = [[
OB2-N4QZ-4PWK|OB2-N4QZ-7HZX|OB2-N4QZ-2MND|OB2-N4QZ-9CLR|OB2-N4QZ-5TVB|OB2-N4QZ-8JQF|OB2-N4QZ-3SGX|OB2-N4QZ-6BDP|OB2-N4QZ-4YNK|OB2-N4QZ-1WZR
OB2-B7LK-4PWK|OB2-B7LK-7HZX|OB2-B7LK-2MND|OB2-B7LK-9CLR|OB2-B7LK-5TVB|OB2-B7LK-8JQF|OB2-B7LK-3SGX|OB2-B7LK-6BDP|OB2-B7LK-4YNK|OB2-B7LK-1WZR
OB2-F2VX-4PWK|OB2-F2VX-7HZX|OB2-F2VX-2MND|OB2-F2VX-9CLR|OB2-F2VX-5TVB|OB2-F2VX-8JQF|OB2-F2VX-3SGX|OB2-F2VX-6BDP|OB2-F2VX-4YNK|OB2-F2VX-1WZR
OB2-J9WM-4PWK|OB2-J9WM-7HZX|OB2-J9WM-2MND|OB2-J9WM-9CLR|OB2-J9WM-5TVB|OB2-J9WM-8JQF|OB2-J9WM-3SGX|OB2-J9WM-6BDP|OB2-J9WM-4YNK|OB2-J9WM-1WZR
OB2-D5RH-4PWK|OB2-D5RH-7HZX|OB2-D5RH-2MND|OB2-D5RH-9CLR|OB2-D5RH-5TVB|OB2-D5RH-8JQF|OB2-D5RH-3SGX|OB2-D5RH-6BDP|OB2-D5RH-4YNK|OB2-D5RH-1WZR
OB2-G8PC-4PWK|OB2-G8PC-7HZX|OB2-G8PC-2MND|OB2-G8PC-9CLR|OB2-G8PC-5TVB|OB2-G8PC-8JQF|OB2-G8PC-3SGX|OB2-G8PC-6BDP|OB2-G8PC-4YNK|OB2-G8PC-1WZR
OB2-Y3KN-4PWK|OB2-Y3KN-7HZX|OB2-Y3KN-2MND|OB2-Y3KN-9CLR|OB2-Y3KN-5TVB|OB2-Y3KN-8JQF|OB2-Y3KN-3SGX|OB2-Y3KN-6BDP|OB2-Y3KN-4YNK|OB2-Y3KN-1WZR
OB2-S6TB-4PWK|OB2-S6TB-7HZX|OB2-S6TB-2MND|OB2-S6TB-9CLR|OB2-S6TB-5TVB|OB2-S6TB-8JQF|OB2-S6TB-3SGX|OB2-S6TB-6BDP|OB2-S6TB-4YNK|OB2-S6TB-1WZR
OB2-U2MD-4PWK|OB2-U2MD-7HZX|OB2-U2MD-2MND|OB2-U2MD-9CLR|OB2-U2MD-5TVB|OB2-U2MD-8JQF|OB2-U2MD-3SGX|OB2-U2MD-6BDP|OB2-U2MD-4YNK|OB2-U2MD-1WZR
OB2-H7GV-4PWK|OB2-H7GV-7HZX|OB2-H7GV-2MND|OB2-H7GV-9CLR|OB2-H7GV-5TVB|OB2-H7GV-8JQF|OB2-H7GV-3SGX|OB2-H7GV-6BDP|OB2-H7GV-4YNK|OB2-H7GV-1WZR
OB2-A9XS-4PWK|OB2-A9XS-7HZX|OB2-A9XS-2MND|OB2-A9XS-9CLR|OB2-A9XS-5TVB|OB2-A9XS-8JQF|OB2-A9XS-3SGX|OB2-A9XS-6BDP|OB2-A9XS-4YNK|OB2-A9XS-1WZR
OB2-C4ZN-4PWK|OB2-C4ZN-7HZX|OB2-C4ZN-2MND|OB2-C4ZN-9CLR|OB2-C4ZN-5TVB|OB2-C4ZN-8JQF|OB2-C4ZN-3SGX|OB2-C4ZN-6BDP|OB2-C4ZN-4YNK|OB2-C4ZN-1WZR
OB2-E8QT-4PWK|OB2-E8QT-7HZX|OB2-E8QT-2MND|OB2-E8QT-9CLR|OB2-E8QT-5TVB|OB2-E8QT-8JQF|OB2-E8QT-3SGX|OB2-E8QT-6BDP|OB2-E8QT-4YNK|OB2-E8QT-1WZR
]]

local KEY_POOL = {}
for k in string.gmatch(KEY_POOL_RAW, "[^|%s]+") do KEY_POOL[k] = true end

local license = { key = nil, expires = 0, lastCheck = 0, used = {} }

local function maskKey(k)
    if not k then return "—" end
    return string.sub(k, 1, 9) .. "•••"
end

local function licenseLeft()
    return math.max(0, license.expires - os.time())
end

local function loadLicense()
    if not hasFS() then return end
    local ok, data = pcall(function()
        if isfile and not isfile(LIC_FILE) then return nil end
        return readfile(LIC_FILE)
    end)
    if not ok or not data then return end
    local ok2, t = pcall(function() return Http:JSONDecode(data) end)
    if not ok2 or type(t) ~= "table" then return end
    if type(t.key) == "string" then license.key = t.key end
    if type(t.expires) == "number" then license.expires = t.expires end
    if type(t.lastCheck) == "number" then license.lastCheck = t.lastCheck end
    if type(t.used) == "table" then
        for _, k in ipairs(t.used) do
            if type(k) == "string" then license.used[k] = true end
        end
    end
    if license.key then license.used[license.key] = true end
end

local function saveLicense()
    if not hasFS() then return end
    local used = {}
    for k in pairs(license.used) do table.insert(used, k) end
    pcall(function()
        writefile(LIC_FILE, Http:JSONEncode({
            key = license.key, expires = license.expires,
            lastCheck = license.lastCheck, used = used,
        }))
    end)
end

local function keyIsNew(k)
    return (k ~= nil and KEY_POOL[k] == true)
end

local function isLicensed()
    if not license.key then return false end
    if not keyIsNew(license.key) then return false end
    if os.time() >= license.expires then return false end
    if REASK_HOURS > 0 and (os.time() - license.lastCheck) >= REASK_HOURS * 3600 then return false end
    return true
end

loadLicense()

local gateDone = isLicensed()
if gateDone then
    license.lastCheck = os.time()
    saveLicense()
end

local oldGate = CoreGui:FindFirstChild("ObitoKeyGate")
if oldGate then oldGate:Destroy() end

if not gateDone then
    local staleKey = (license.key ~= nil and not keyIsNew(license.key))
    local reCheck = (license.key ~= nil and keyIsNew(license.key) and os.time() < license.expires)

    local gsg = Instance.new("ScreenGui")
    gsg.Name = "ObitoKeyGate"
    gsg.ResetOnSpawn = false
    gsg.IgnoreGuiInset = true
    gsg.DisplayOrder = 2000
    pcall(function() gsg.Parent = CoreGui end)
    if not gsg.Parent then gsg.Parent = LP:WaitForChild("PlayerGui") end

    local shade = Instance.new("Frame")
    shade.Size = UDim2.fromScale(1, 1)
    shade.BackgroundColor3 = Color3.fromRGB(6, 5, 9)
    shade.BackgroundTransparency = 0.08
    shade.BorderSizePixel = 0
    shade.Parent = gsg

    local card = Instance.new("Frame")
    card.Size = UDim2.fromOffset(370, 286)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.BackgroundColor3 = Color3.fromRGB(17, 14, 23)
    card.BorderSizePixel = 0
    card.Parent = gsg
    corner(card, 14)
    stroke(card, ACCENT, 1.4, 0.1)

    local cardGrad = Instance.new("UIGradient")
    cardGrad.Color = ColorSequence.new(Color3.fromRGB(30, 22, 46), Color3.fromRGB(13, 11, 18))
    cardGrad.Rotation = 90
    cardGrad.Parent = card

    local topGlow = Instance.new("Frame")
    topGlow.Size = UDim2.new(1, 0, 0, 2)
    topGlow.BackgroundColor3 = ACCENT
    topGlow.BorderSizePixel = 0
    topGlow.Parent = card
    local tgGrad = Instance.new("UIGradient")
    tgGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.1),
        NumberSequenceKeypoint.new(1, 1),
    })
    tgGrad.Parent = topGlow

    local kTitle = label(card, "LICENSE KEY", 16, Color3.fromRGB(235, 220, 255), true, Enum.TextXAlignment.Center)
    kTitle.Size = UDim2.new(1, 0, 0, 24); kTitle.Position = UDim2.fromOffset(0, 20)
    kTitle.Font = Enum.Font.GothamBlack

    local kSub = label(card, "One key • one device • 5 days", 10, MUTED, false, Enum.TextXAlignment.Center)
    kSub.Size = UDim2.new(1, 0, 0, 14); kSub.Position = UDim2.fromOffset(0, 46)

    local kHint = label(card, "", 9, ACCENT2, true, Enum.TextXAlignment.Center)
    kHint.Size = UDim2.new(1, -48, 0, 14); kHint.Position = UDim2.fromOffset(24, 62)
    if staleKey then
        kHint.Text = "New key required after this update"
        kHint.TextColor3 = Color3.fromRGB(245, 175, 190)
    elseif reCheck then
        kHint.Text = "24h re-check — your key: " .. maskKey(license.key)
    end

    local kBox = Instance.new("TextBox")
    kBox.Size = UDim2.new(1, -48, 0, 38)
    kBox.Position = UDim2.fromOffset(24, 84)
    kBox.BackgroundColor3 = Color3.fromRGB(24, 20, 33)
    kBox.BorderSizePixel = 0
    kBox.Font = Enum.Font.GothamBold
    kBox.TextSize = 13
    kBox.TextColor3 = Color3.fromRGB(240, 232, 255)
    kBox.PlaceholderText = "OB2-XXXX-XXXX"
    kBox.PlaceholderColor3 = MUTED
    kBox.ClearTextOnFocus = false
    kBox.Text = ""
    kBox.Parent = card
    corner(kBox, 9)
    stroke(kBox, Color3.fromRGB(62, 52, 84), 1, 0.3)

    local kStatus = label(card, "", 10, MUTED, true, Enum.TextXAlignment.Center)
    kStatus.Size = UDim2.new(1, -48, 0, 14); kStatus.Position = UDim2.fromOffset(24, 128)

    local kBtn = Instance.new("TextButton")
    kBtn.Size = UDim2.new(1, -48, 0, 36)
    kBtn.Position = UDim2.fromOffset(24, 152)
    kBtn.BackgroundColor3 = ACCENT
    kBtn.BorderSizePixel = 0
    kBtn.Font = Enum.Font.GothamBlack
    kBtn.TextSize = 12
    kBtn.TextColor3 = Color3.fromRGB(250, 245, 255)
    kBtn.Text = reCheck and "VERIFY" or "ACTIVATE"
    kBtn.Parent = card
    corner(kBtn, 9)

    local kFoot = label(card, "Key works 5 days from first activation, then stops.", 9, Color3.fromRGB(105, 100, 120), false, Enum.TextXAlignment.Center)
    kFoot.Size = UDim2.new(1, 0, 0, 14); kFoot.Position = UDim2.fromOffset(0, 200)

    local kFoot2 = label(card, "Asked again every 24 hours.", 9, Color3.fromRGB(105, 100, 120), false, Enum.TextXAlignment.Center)
    kFoot2.Size = UDim2.new(1, 0, 0, 14); kFoot2.Position = UDim2.fromOffset(0, 216)

    local kFoot3 = label(card, "Old OBT- keys no longer work.", 9, Color3.fromRGB(105, 100, 120), false, Enum.TextXAlignment.Center)
    kFoot3.Size = UDim2.new(1, 0, 0, 14); kFoot3.Position = UDim2.fromOffset(0, 232)

    if not hasFS() then
        local kNo = label(card, "No file system — key asked every run.", 9, Color3.fromRGB(235, 165, 165), false, Enum.TextXAlignment.Center)
        kNo.Size = UDim2.new(1, 0, 0, 14); kNo.Position = UDim2.fromOffset(0, 252)
    end

    local busy = false
    local function submit()
        if busy then return end
        local k = string.upper((string.gsub(kBox.Text or "", "%s", "")))
        if k == "" then
            kStatus.Text = "Enter a key"
            kStatus.TextColor3 = Color3.fromRGB(235, 175, 175)
            return
        end
        if not keyIsNew(k) then
            kStatus.Text = "✗ Invalid or old key"
            kStatus.TextColor3 = Color3.fromRGB(240, 150, 150)
            return
        end
        if k == license.key and os.time() >= license.expires then
            kStatus.Text = "✗ This key has expired"
            kStatus.TextColor3 = Color3.fromRGB(240, 150, 150)
            return
        end
        if k ~= license.key and license.used[k] then
            kStatus.Text = "✗ Key already used"
            kStatus.TextColor3 = Color3.fromRGB(240, 150, 150)
            return
        end

        busy = true
        if k ~= license.key then
            license.key = k
            license.used[k] = true
            license.expires = os.time() + KEY_TTL
        end
        license.lastCheck = os.time()
        saveLicense()

        local days = math.max(1, math.ceil(licenseLeft() / 86400))
        kStatus.Text = string.format("✓ Active — %d day(s) left", days)
        kStatus.TextColor3 = Color3.fromRGB(140, 235, 165)
        task.wait(0.7)

        local fi = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        Tween:Create(card, fi, { BackgroundTransparency = 1, Position = UDim2.fromScale(0.5, 0.56) }):Play()
        for _, o in ipairs(card:GetDescendants()) do
            if o:IsA("TextLabel") or o:IsA("TextBox") then
                Tween:Create(o, fi, { TextTransparency = 1 }):Play()
            elseif o:IsA("TextButton") then
                Tween:Create(o, fi, { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
            elseif o:IsA("Frame") then
                Tween:Create(o, fi, { BackgroundTransparency = 1 }):Play()
            elseif o:IsA("UIStroke") then
                Tween:Create(o, fi, { Transparency = 1 }):Play()
            end
        end
        Tween:Create(shade, fi, { BackgroundTransparency = 1 }):Play()
        task.wait(0.4)
        gsg:Destroy()
        gateDone = true
    end

    kBtn.MouseButton1Click:Connect(submit)
    kBox.FocusLost:Connect(function(enter) if enter then submit() end end)
    task.delay(0.3, function() pcall(function() kBox:CaptureFocus() end) end)

    repeat task.wait(0.05) until gateDone
end

------------------------------------------------------------------
local old = CoreGui:FindFirstChild("ObitoHub")
if old then old:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "ObitoHub"; sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true; sg.DisplayOrder = 999
pcall(function() sg.Parent = CoreGui end)
if not sg.Parent then sg.Parent = LP:WaitForChild("PlayerGui") end

local vp0 = workspace.CurrentCamera.ViewportSize

local openBtn = Instance.new("TextButton")
openBtn.Name = "Launcher"
openBtn.Size = UDim2.fromOffset(62, 62)
openBtn.Position = UDim2.new(0, 18, 0, math.floor(vp0.Y * 0.5) - 31)
openBtn.BackgroundColor3 = Color3.fromRGB(19, 15, 28)
openBtn.BackgroundTransparency = 0.08
openBtn.BorderSizePixel = 0
openBtn.AutoButtonColor = false
openBtn.Text = ""
openBtn.Visible = false
openBtn.Parent = sg
corner(openBtn, 31)
local obStroke = stroke(openBtn, ACCENT, 1.6, 0.2)

local obGrad = Instance.new("UIGradient")
obGrad.Color = ColorSequence.new(Color3.fromRGB(72, 46, 130), Color3.fromRGB(22, 18, 34))
obGrad.Rotation = 135
obGrad.Parent = openBtn

local obGlow = Instance.new("Frame")
obGlow.Size = UDim2.fromOffset(84, 84)
obGlow.Position = UDim2.fromScale(0.5, 0.5)
obGlow.AnchorPoint = Vector2.new(0.5, 0.5)
obGlow.BackgroundColor3 = ACCENT
obGlow.BackgroundTransparency = 0.82
obGlow.BorderSizePixel = 0
obGlow.ZIndex = 0
obGlow.Parent = openBtn
corner(obGlow, 42)

Tween:Create(obGlow, TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
    Size = UDim2.fromOffset(102, 102),
    BackgroundTransparency = 0.93,
}):Play()

local orbit = Instance.new("Frame")
orbit.Size = UDim2.fromScale(1, 1)
orbit.BackgroundTransparency = 1
orbit.Parent = openBtn

local function orbitDot(px, py)
    local d = Instance.new("Frame")
    d.Size = UDim2.fromOffset(5, 5)
    d.AnchorPoint = Vector2.new(0.5, 0.5)
    d.Position = UDim2.fromScale(px, py)
    d.BackgroundColor3 = Color3.fromRGB(205, 165, 255)
    d.BorderSizePixel = 0
    d.Parent = orbit
    corner(d, 3)
end
orbitDot(0.5, 0.03)
orbitDot(0.5, 0.97)
orbitDot(0.03, 0.5)

Tween:Create(orbit, TweenInfo.new(4.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 }):Play()

local icon = Instance.new("ImageLabel")
icon.Size = UDim2.fromScale(0.6, 0.6)
icon.Position = UDim2.fromScale(0.5, 0.5)
icon.AnchorPoint = Vector2.new(0.5, 0.5)
icon.BackgroundTransparency = 1
icon.Image = "rbxassetid://112833754496212"
icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
icon.ScaleType = Enum.ScaleType.Fit
icon.Parent = openBtn

local iconGrad = Instance.new("UIGradient")
iconGrad.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(222, 205, 255))
iconGrad.Rotation = 45
iconGrad.Parent = icon

local tip = Instance.new("TextLabel")
tip.Size = UDim2.fromOffset(90, 16)
tip.Position = UDim2.new(1, 12, 0.5, -8)
tip.BackgroundTransparency = 1
tip.Font = Enum.Font.GothamBold
tip.TextSize = 9
tip.TextColor3 = Color3.fromRGB(215, 200, 240)
tip.TextXAlignment = Enum.TextXAlignment.Left
tip.Text = "MENU"
tip.TextTransparency = 1
tip.Parent = openBtn

openBtn.MouseEnter:Connect(function()
    Tween:Create(openBtn, TweenInfo.new(0.15), { Size = UDim2.fromOffset(68, 68) }):Play()
    Tween:Create(obStroke, TweenInfo.new(0.15), { Transparency = 0 }):Play()
    Tween:Create(tip, TweenInfo.new(0.15), { TextTransparency = 0 }):Play()
end)
openBtn.MouseLeave:Connect(function()
    Tween:Create(openBtn, TweenInfo.new(0.15), { Size = UDim2.fromOffset(62, 62) }):Play()
    Tween:Create(obStroke, TweenInfo.new(0.15), { Transparency = 0.2 }):Play()
    Tween:Create(tip, TweenInfo.new(0.15), { TextTransparency = 1 }):Play()
end)

local launcherDragging, launcherMoved = false, 0
local launcherStart, launcherPos = nil, nil

openBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        launcherDragging = true
        launcherMoved = 0
        launcherStart = i.Position
        launcherPos = openBtn.Position
    end
end)
UserInput.InputChanged:Connect(function(i)
    if launcherDragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - launcherStart
        launcherMoved = math.max(launcherMoved, math.abs(d.X) + math.abs(d.Y))
        local vp = workspace.CurrentCamera.ViewportSize
        openBtn.Position = UDim2.new(
            0,
            math.clamp(launcherPos.X.Offset + d.X, 4, vp.X - 74),
            0,
            math.clamp(launcherPos.Y.Offset + d.Y, 4, vp.Y - 74)
        )
    end
end)
UserInput.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        launcherDragging = false
    end
end)

------------------------------------------------------------------
local win = Instance.new("Frame")
win.Size = UDim2.fromOffset(520, 372)
win.Position = UDim2.new(0.5, 0, 0.5, 0)
win.AnchorPoint = Vector2.new(0.5, 0.5)
win.BackgroundColor3 = BG
win.BorderSizePixel = 0
win.ClipsDescendants = true
win.Visible = false
win.Parent = sg
corner(win, 13)
stroke(win, ACCENT, 1.3, 0.25)

local scale = Instance.new("UIScale")
scale.Scale = 0.88; scale.Parent = win

local bgGrad = Instance.new("UIGradient")
bgGrad.Color = ColorSequence.new(Color3.fromRGB(24, 19, 34), Color3.fromRGB(12, 11, 16))
bgGrad.Rotation = 90; bgGrad.Parent = win

local glow = Instance.new("Frame")
glow.Size = UDim2.new(1, 0, 0, 1)
glow.BackgroundColor3 = ACCENT
glow.BorderSizePixel = 0
glow.Parent = win
local gg = Instance.new("UIGradient")
gg.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.15), NumberSequenceKeypoint.new(1, 1),
})
gg.Parent = glow

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 40)
bar.BackgroundColor3 = Color3.fromRGB(26, 21, 38)
bar.BorderSizePixel = 0
bar.Active = true
bar.Parent = win
local barGrad = Instance.new("UIGradient")
barGrad.Color = ColorSequence.new(Color3.fromRGB(46, 32, 78), Color3.fromRGB(20, 17, 30))
barGrad.Parent = bar

local dot = Instance.new("Frame")
dot.Size = UDim2.fromOffset(7, 7); dot.Position = UDim2.new(0, 14, 0, 16)
dot.BackgroundColor3 = ACCENT; dot.BorderSizePixel = 0; dot.Parent = bar
corner(dot, 4)

local title = label(bar, "OBITO HUB", 13, Color3.fromRGB(228, 214, 255), true)
title.Size = UDim2.new(1, -70, 0, 16); title.Position = UDim2.fromOffset(26, 7)
title.Font = Enum.Font.GothamBlack

local sub = label(bar, "SAB RNG  •  DUELS", 9, MUTED)
sub.Size = UDim2.new(1, -70, 0, 13); sub.Position = UDim2.fromOffset(26, 22)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(22, 22)
closeBtn.Position = UDim2.new(1, -32, 0, 9)
closeBtn.BackgroundColor3 = Color3.fromRGB(48, 30, 40)
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.TextColor3 = Color3.fromRGB(240, 190, 200)
closeBtn.Text = "✕"
closeBtn.Parent = bar
corner(closeBtn, 6)

local side = Instance.new("Frame")
side.Size = UDim2.new(0, 138, 1, -40)
side.Position = UDim2.fromOffset(0, 40)
side.BackgroundColor3 = PANEL
side.BorderSizePixel = 0
side.Parent = win
local sideGrad = Instance.new("UIGradient")
sideGrad.Color = ColorSequence.new(Color3.fromRGB(26, 21, 37), Color3.fromRGB(16, 14, 22))
sideGrad.Rotation = 90; sideGrad.Parent = side

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 4)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = side
pad(side, 9)

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -138, 1, -40)
content.Position = UDim2.fromOffset(138, 40)
content.BackgroundTransparency = 1
content.Parent = win

local pages, tabBtns = {}, {}

local function makePage(name, order)
    local f = Instance.new("ScrollingFrame")
    f.Size = UDim2.new(1, 0, 1, 0)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.Visible = false
    f.CanvasSize = UDim2.new(0, 0, 0, 0)
    f.AutomaticCanvasSize = Enum.AutomaticSize.Y
    f.ScrollingDirection = Enum.ScrollingDirection.Y
    f.ScrollBarThickness = 3
    f.ScrollBarImageColor3 = ACCENT
    f.ScrollBarImageTransparency = 0.35
    f.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
    f.Parent = content

    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, 15); p.PaddingRight = UDim.new(0, 12)
    p.PaddingTop = UDim.new(0, 15); p.PaddingBottom = UDim.new(0, 22)
    p.Parent = f

    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, 7)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Parent = f
    pages[name] = f

    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 30)
    b.BackgroundColor3 = Color3.fromRGB(34, 28, 46)
    b.BackgroundTransparency = 0.4
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.TextColor3 = MUTED
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Text = "   " .. name:upper()
    b.LayoutOrder = order
    b.Parent = side
    corner(b, 7)

    local ab = Instance.new("Frame")
    ab.Size = UDim2.new(0, 3, 0, 13)
    ab.Position = UDim2.new(0, 7, 0.5, -6.5)
    ab.BackgroundColor3 = ACCENT
    ab.BorderSizePixel = 0
    ab.Visible = false
    ab.Parent = b
    corner(ab, 2)

    tabBtns[name] = { btn = b, bar = ab }
    return f
end

local function showPage(name)
    for n, f in pairs(pages) do f.Visible = (n == name) end
    for n, t in pairs(tabBtns) do
        local on = (n == name)
        t.bar.Visible = on
        t.btn.TextColor3 = on and Color3.fromRGB(235, 225, 255) or MUTED
        Tween:Create(t.btn, TweenInfo.new(0.15), { BackgroundTransparency = on and 0.05 or 0.4 }):Play()
    end
end

------------------------------------------------------------------
local combat = makePage("Combat", 1)
label(combat, "COMBAT", 14, Color3.fromRGB(235, 225, 255), true).Size = UDim2.new(1, 0, 0, 18)

local row1 = row(combat, 2, Color3.fromRGB(28, 24, 38), Color3.fromRGB(58, 50, 74))
local r1 = label(row1, "  Master Auto Batter", 11, TEXT, true)
r1.Size = UDim2.new(1, -55, 1, 0); r1.Position = UDim2.fromOffset(4, 0)

local status = label(combat, "Status: OFF", 9, MUTED)
status.LayoutOrder = 3

local batToggle = newToggle(row1, false, function(s)
    CFG.Enabled = s
    local ch = LP.Character
    if ch then
        for _, d in ipairs(ch:GetDescendants()) do
            if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
                d.CanCollide = not s
            end
        end
    end
    status.Text = s and "Status: ON" or "Status: OFF"
    status.TextColor3 = s and Color3.fromRGB(130, 230, 160) or MUTED
    if s then equipBat() end
    autoSave()
end)
attachToggle(row1)

local rowAnti = row(combat, 4, Color3.fromRGB(32, 24, 34), Color3.fromRGB(72, 52, 66))
local rAnti = label(rowAnti, "  Anti Bat", 11, TEXT, true)
rAnti.Size = UDim2.new(1, -55, 1, 0); rAnti.Position = UDim2.fromOffset(4, 0)

local antiBatStatus = label(combat, "Anti Bat: OFF", 9, MUTED)
antiBatStatus.LayoutOrder = 5

local antiBatToggle = newToggle(rowAnti, false, function(s)
    CFG.AntiBat = s
    antiBatStatus.Text = s and "Anti Bat: ON — hits won't land" or "Anti Bat: OFF"
    antiBatStatus.TextColor3 = s and Color3.fromRGB(245, 175, 190) or MUTED
    if s and CFG.Reach >= CFG.SafeDist then
        CFG.SafeDist = CFG.Reach + 6
        safeSlider.silentSet(CFG.SafeDist)
    end
    autoSave()
end)
attachToggle(rowAnti)

local rowSpin = row(combat, 6, Color3.fromRGB(30, 25, 40), Color3.fromRGB(64, 52, 82))
local rs = label(rowSpin, "  Spin (fast)", 11, TEXT, true)
rs.Size = UDim2.new(1, -55, 1, 0); rs.Position = UDim2.fromOffset(4, 0)

local spinToggle = newToggle(rowSpin, false, function(s)
    CFG.Spin = s
    autoSave()
end)
attachToggle(rowSpin)

newSlider(combat, 5, 60, 25, "Spin Speed", " rad/s", function(v) CFG.SpinSpeed = v; autoSave() end)
newSlider(combat, 2, 6, 3.2, "Normal Offset", " studs", function(v) CFG.Offset = v; autoSave() end)
newSlider(combat, 0.01, 0.25, 0.01, "Swing Rate", " s", function(v) CFG.SwingRate = v; autoSave() end)

local reachSlider = newSlider(combat, 2, 14, 14, "Max Range (hit range)", " studs", function(v) CFG.Reach = v; autoSave() end)
local safeSlider = newSlider(combat, 6, 30, 20, "Safe Distance", " studs", function(v) CFG.SafeDist = v; autoSave() end)

mkBtn(combat, "MAX RANGE — FULL REACH", 11, Color3.fromRGB(44, 30, 56), Color3.fromRGB(220, 195, 250), function()
    CFG.Reach = 14
    reachSlider.silentSet(14)
    antiBatToggle.silentSet(true)
    CFG.AntiBat = true
    antiBatStatus.Text = "Anti Bat: ON — hits won't land"
    antiBatStatus.TextColor3 = Color3.fromRGB(245, 175, 190)
    autoSave()
end)

local tgt = label(combat, "Target: —", 9, ACCENT2)
tgt.LayoutOrder = 12
_G.ObitoStatus = tgt

------------------------------------------------------------------
local play = makePage("UI Play", 2)
label(play, "UI PLAY", 14, Color3.fromRGB(220, 200, 255), true).Size = UDim2.new(1, 0, 0, 18)
label(play, "Best teleport and hit configuration.", 9, MUTED).Size = UDim2.new(1, 0, 0, 14)

local presetBtn = Instance.new("TextButton")
presetBtn.Size = UDim2.new(1, 0, 0, 34)
presetBtn.BackgroundColor3 = Color3.fromRGB(52, 30, 74)
presetBtn.BorderSizePixel = 0
presetBtn.Font = Enum.Font.GothamBlack
presetBtn.TextSize = 11
presetBtn.TextColor3 = Color3.fromRGB(240, 220, 255)
presetBtn.Text = "⚡  100/100 — FULL HIT"
presetBtn.LayoutOrder = 2
presetBtn.Parent = play
corner(presetBtn, 8)
stroke(presetBtn, ACCENT, 1.2, 0.2)
local presetGrad = Instance.new("UIGradient")
presetGrad.Color = ColorSequence.new(Color3.fromRGB(70, 36, 110), Color3.fromRGB(34, 26, 60))
presetGrad.Rotation = 60; presetGrad.Parent = presetBtn

label(play, "Character Position", 10, MUTED).LayoutOrder = 3

local posSeg = segmented(play, {
    { key = "Front", label = "Front" },
    { key = "Back",  label = "Back" },
    { key = "Left",  label = "Left" },
    { key = "Right", label = "Right" },
}, "Front", function(k) CFG.Pos = k; autoSave() end)

label(play, "Movement Mode", 10, MUTED).LayoutOrder = 5

local modeSeg = segmented(play, {
    { key = "Instant",  label = "Instant" },
    { key = "Smooth",   label = "Smooth" },
    { key = "Velocity", label = "Velocity" },
}, "Instant", function(k) CFG.Mode = k; autoSave() end)

local hitSlider = newSlider(play, 1, 15, 15, "Hits per frame", " x", function(v) CFG.MultiHit = v; autoSave() end)
local smoothSlider = newSlider(play, 0.05, 1, 0.5, "Smoothness", "", function(v) CFG.Smoothness = v; autoSave() end)

local rowSnap = row(play, 8, Color3.fromRGB(28, 24, 38), Color3.fromRGB(58, 50, 74))
local rSnap = label(rowSnap, "  Snap on hit", 11, TEXT, true)
rSnap.Size = UDim2.new(1, -55, 1, 0); rSnap.Position = UDim2.fromOffset(4, 0)
local snapToggle = newToggle(rowSnap, true, function(s) CFG.Snap = s; autoSave() end)
attachToggle(rowSnap)

local rowPred = row(play, 9, Color3.fromRGB(28, 24, 38), Color3.fromRGB(58, 50, 74))
local rPred = label(rowPred, "  Predict target movement", 11, TEXT, true)
rPred.Size = UDim2.new(1, -55, 1, 0); rPred.Position = UDim2.fromOffset(4, 0)
local predToggle = newToggle(rowPred, true, function(s) CFG.Predict = s; autoSave() end)
attachToggle(rowPred)

local rowAnchor = row(play, 10, Color3.fromRGB(30, 26, 36), Color3.fromRGB(60, 54, 70))
local rAnchor = label(rowAnchor, "  Anchor (no movement)", 11, TEXT, true)
rAnchor.Size = UDim2.new(1, -55, 1, 0); rAnchor.Position = UDim2.fromOffset(4, 0)
local anchorToggle = newToggle(rowAnchor, false, function(s) CFG.Anchor = s; autoSave() end)
attachToggle(rowAnchor)

local playInfo = label(play, "Weapon: —   Dist: —", 9, ACCENT2)
playInfo.LayoutOrder = 11
_G.ObitoPlay = playInfo

presetBtn.MouseButton1Click:Connect(function()
    CFG.Mode, CFG.MultiHit, CFG.SwingRate = "Instant", 15, 0.01
    CFG.Offset, CFG.Snap, CFG.Predict, CFG.Pos = 3.2, true, true, "Front"
    CFG.Reach, CFG.AntiBat = 14, false
    CFG.SafeDist = 20
    modeSeg.set("Instant"); posSeg.set("Front")
    hitSlider.silentSet(15)
    reachSlider.silentSet(14); safeSlider.silentSet(20)
    snapToggle.silentSet(true); predToggle.silentSet(true)
    antiBatToggle.silentSet(false)
    antiBatStatus.Text = "Anti Bat: OFF"
    antiBatStatus.TextColor3 = MUTED
    playInfo.Text = "✓ Preset applied"
    playInfo.TextColor3 = Color3.fromRGB(140, 235, 165)
    autoSave()
end)

------------------------------------------------------------------
local tagPage = makePage("Tag", 3)
label(tagPage, "TAG", 14, Color3.fromRGB(225, 205, 255), true).Size = UDim2.new(1, 0, 0, 18)
label(tagPage, "A nice name above your head.", 9, MUTED).Size = UDim2.new(1, 0, 0, 15)

local rowTag = row(tagPage, 3, Color3.fromRGB(30, 24, 40), Color3.fromRGB(64, 52, 84))
local rTag = label(rowTag, "  Enable Tag", 11, TEXT, true)
rTag.Size = UDim2.new(1, -55, 1, 0); rTag.Position = UDim2.fromOffset(4, 0)
local tagToggle = newToggle(rowTag, false, function(s)
    CFG.TagOn = s
    refreshTag()
    autoSave()
end)
attachToggle(rowTag)

label(tagPage, "Main name", 10, MUTED).LayoutOrder = 4
newTextbox(tagPage, CFG.TagName, "obito_fav1", function(txt)
    CFG.TagName = (txt ~= "" and txt) or "obito_fav1"
    refreshTag()
    autoSave()
end).LayoutOrder = 5

label(tagPage, "TikTok name", 10, MUTED).LayoutOrder = 6
newTextbox(tagPage, CFG.TagTik, "@obito_fav1", function(txt)
    CFG.TagTik = (txt ~= "" and txt) or "@obito_fav1"
    refreshTag()
    autoSave()
end).LayoutOrder = 7

label(tagPage, "Color", 10, MUTED).LayoutOrder = 8

local tagColorSeg = segmented(tagPage, {
    { key = "Purple", label = "Purple" },
    { key = "Blue",   label = "Blue" },
    { key = "Green",  label = "Green" },
    { key = "Gold",   label = "Gold" },
    { key = "Pink",   label = "Pink" },
}, "Purple", function(k)
    CFG.TagColor = k
    refreshTag()
    autoSave()
end)

newSlider(tagPage, 0.6, 1.6, 1, "Scale", "x", function(v)
    CFG.TagScale = v
    applyTagLive()
    autoSave()
end)

newSlider(tagPage, 1.5, 6, 2.4, "Height above head", " studs", function(v)
    CFG.TagOffset = v
    applyTagLive()
    autoSave()
end)

mkBtn(tagPage, "SHOW / HIDE TAG", 12, Color3.fromRGB(44, 30, 56), Color3.fromRGB(220, 195, 250), function()
    tagToggle.set(not CFG.TagOn)
end)

------------------------------------------------------------------
local anti = makePage("Anti Hit", 4)
label(anti, "ANTI HIT", 14, Color3.fromRGB(200, 225, 255), true).Size = UDim2.new(1, 0, 0, 18)

local icoWrap = Instance.new("Frame")
icoWrap.Size = UDim2.new(1, 0, 0, 66)
icoWrap.BackgroundColor3 = Color3.fromRGB(24, 24, 40)
icoWrap.BorderSizePixel = 0
icoWrap.LayoutOrder = 2
icoWrap.Parent = anti
corner(icoWrap, 9)
stroke(icoWrap, ACCENT2, 1, 0.4)
local icoGrad = Instance.new("UIGradient")
icoGrad.Color = ColorSequence.new(Color3.fromRGB(40, 60, 110), Color3.fromRGB(20, 22, 40))
icoGrad.Rotation = 45; icoGrad.Parent = icoWrap

local ico = label(icoWrap, "⛨", 26, Color3.fromRGB(160, 210, 255), true, Enum.TextXAlignment.Center)
ico.Size = UDim2.fromOffset(62, 66)

local icoTxt = label(icoWrap, "NO KNOCKBACK", 10, Color3.fromRGB(180, 215, 255), true)
icoTxt.Size = UDim2.new(1, -78, 0, 14); icoTxt.Position = UDim2.fromOffset(66, 20)

local icoSub = label(icoWrap, "Anti knockback", 9, MUTED)
icoSub.Size = UDim2.new(1, -78, 0, 12); icoSub.Position = UDim2.fromOffset(66, 36)

local row2 = row(anti, 3, Color3.fromRGB(26, 30, 42), Color3.fromRGB(52, 62, 84))
local r2 = label(row2, "  Anti Hit", 11, TEXT, true)
r2.Size = UDim2.new(1, -55, 1, 0); r2.Position = UDim2.fromOffset(4, 0)

local antiStatus = label(anti, "Status: OFF", 9, MUTED)

local antiToggle = newToggle(row2, false, function(s)
    CFG.AntiHit = s
    antiStatus.Text = s and "Status: ON" or "Status: OFF"
    antiStatus.TextColor3 = s and Color3.fromRGB(130, 210, 255) or MUTED
    local _, _, hrp = getChar()
    if hrp then
        if s and not CFG.Enabled then hrp.Anchored = true end
        if s then hrp.AssemblyLinearVelocity = Vector3.zero end
    end
    autoSave()
end)
attachToggle(row2)

label(anti, "Hits won't knock you around.", 9, MUTED)

------------------------------------------------------------------
local fps = makePage("FPS Boost", 5)
label(fps, "FPS BOOST", 14, Color3.fromRGB(180, 245, 200), true).Size = UDim2.new(1, 0, 0, 18)

local pWrap = Instance.new("Frame")
pWrap.Size = UDim2.new(1, 0, 0, 62)
pWrap.BackgroundColor3 = Color3.fromRGB(22, 32, 26)
pWrap.BorderSizePixel = 0
pWrap.LayoutOrder = 2
pWrap.Parent = fps
corner(pWrap, 9)
stroke(pWrap, ACCENT3, 1, 0.45)
local pGrad = Instance.new("UIGradient")
pGrad.Color = ColorSequence.new(Color3.fromRGB(34, 60, 44), Color3.fromRGB(18, 26, 22))
pGrad.Rotation = 45; pGrad.Parent = pWrap

local pIco = label(pWrap, "▚", 24, Color3.fromRGB(170, 240, 190), true, Enum.TextXAlignment.Center)
pIco.Size = UDim2.fromOffset(58, 62)

local pTxt = label(pWrap, "POTATO GRAPHICS", 10, Color3.fromRGB(190, 245, 205), true)
pTxt.Size = UDim2.new(1, -70, 0, 14); pTxt.Position = UDim2.fromOffset(60, 18)

local pSub = label(pWrap, "Very low graphics — for FPS", 9, MUTED)
pSub.Size = UDim2.new(1, -70, 0, 12); pSub.Position = UDim2.fromOffset(60, 34)

local row3 = row(fps, 3, Color3.fromRGB(26, 34, 28), Color3.fromRGB(50, 70, 58))
local r3 = label(row3, "  Potato Graphics", 11, TEXT, true)
r3.Size = UDim2.new(1, -55, 1, 0); r3.Position = UDim2.fromOffset(4, 0)

local potStatus = label(fps, "Status: OFF", 9, MUTED)

local potToggle = newToggle(row3, false, function(s)
    setPotato(s)
    potStatus.Text = s and "Status: ON — low graphics" or "Status: OFF"
    potStatus.TextColor3 = s and Color3.fromRGB(140, 235, 165) or MUTED
    autoSave()
end)
attachToggle(row3)

label(fps, "Removes shadows, effects and quality.", 9, MUTED)

------------------------------------------------------------------
local savePage = makePage("Save", 6)
label(savePage, "SAVE", 14, Color3.fromRGB(255, 235, 190), true).Size = UDim2.new(1, 0, 0, 18)
label(savePage, "Settings are saved and reloaded.", 9, MUTED).Size = UDim2.new(1, 0, 0, 24)

local row4 = row(savePage, 3, Color3.fromRGB(32, 28, 22), Color3.fromRGB(72, 62, 44))
local r4 = label(row4, "  Auto Save", 11, TEXT, true)
r4.Size = UDim2.new(1, -55, 1, 0); r4.Position = UDim2.fromOffset(4, 0)

local autoToggle = newToggle(row4, true, function(s)
    CFG.AutoSave = s
    if s then saveNow() end
end)
attachToggle(row4)

local saveStatus = label(savePage, "", 9, MUTED)

local function applyLoaded(t)
    loading = true
    if type(t) ~= "table" then loading = false; return end
    if type(t.Offset) == "number" then CFG.Offset = t.Offset end
    if type(t.SwingRate) == "number" then CFG.SwingRate = t.SwingRate end
    if type(t.SpinSpeed) == "number" then CFG.SpinSpeed = t.SpinSpeed end
    if type(t.MultiHit) == "number" then CFG.MultiHit = t.MultiHit; hitSlider.silentSet(t.MultiHit) end
    if type(t.Smoothness) == "number" then CFG.Smoothness = t.Smoothness; smoothSlider.silentSet(t.Smoothness) end
    if type(t.Reach) == "number" then CFG.Reach = t.Reach; reachSlider.silentSet(t.Reach) end
    if type(t.SafeDist) == "number" then CFG.SafeDist = t.SafeDist; safeSlider.silentSet(t.SafeDist) end
    if t.Mode == "Instant" or t.Mode == "Smooth" or t.Mode == "Velocity" then CFG.Mode = t.Mode; modeSeg.set(t.Mode) end
    if type(t.Pos) == "string" and POSMAP[t.Pos] then CFG.Pos = t.Pos; posSeg.set(t.Pos) end
    if type(t.Snap) == "boolean" then CFG.Snap = t.Snap; snapToggle.silentSet(t.Snap) end
    if type(t.Predict) == "boolean" then CFG.Predict = t.Predict; predToggle.silentSet(t.Predict) end
    if type(t.Anchor) == "boolean" then CFG.Anchor = t.Anchor; anchorToggle.silentSet(t.Anchor) end
    if type(t.AntiBat) == "boolean" then CFG.AntiBat = t.AntiBat; antiBatToggle.silentSet(t.AntiBat) end
    if type(t.TagName) == "string" then CFG.TagName = t.TagName end
    if type(t.TagTik) == "string" then CFG.TagTik = t.TagTik end
    if type(t.TagColor) == "string" and TAGCOLORS[t.TagColor] then CFG.TagColor = t.TagColor; tagColorSeg.set(t.TagColor) end
    if type(t.TagScale) == "number" then CFG.TagScale = t.TagScale end
    if type(t.TagOffset) == "number" then CFG.TagOffset = t.TagOffset end
    if type(t.TagOn) == "boolean" then CFG.TagOn = t.TagOn; tagToggle.silentSet(t.TagOn); refreshTag() end
    if type(t.AutoSave) == "boolean" then autoToggle.silentSet(t.AutoSave); CFG.AutoSave = t.AutoSave end
    if type(t.Spin) == "boolean" then spinToggle.silentSet(t.Spin); CFG.Spin = t.Spin end
    if type(t.AntiHit) == "boolean" then antiToggle.silentSet(t.AntiHit); CFG.AntiHit = t.AntiHit end
    if type(t.Potato) == "boolean" and t.Potato then potToggle.silentSet(true); setPotato(true) end
    if type(t.Enabled) == "boolean" and t.Enabled then batToggle.silentSet(true); CFG.Enabled = true; equipBat() end
    loading = false
end

mkBtn(savePage, "SAVE SETTINGS", 5, Color3.fromRGB(38, 48, 32), Color3.fromRGB(180, 240, 190), function()
    local ok = saveNow()
    saveStatus.Text = ok and "✓ Saved" or "✗ writefile unavailable"
    saveStatus.TextColor3 = ok and Color3.fromRGB(140, 235, 165) or Color3.fromRGB(240, 160, 160)
end)

mkBtn(savePage, "LOAD SETTINGS", 6, Color3.fromRGB(32, 36, 48), Color3.fromRGB(180, 210, 240), function()
    if not hasFS() then
        saveStatus.Text = "✗ readfile unavailable"
        saveStatus.TextColor3 = Color3.fromRGB(240, 160, 160)
        return
    end
    local ok, data = pcall(function()
        if isfile and not isfile(FILE) then return nil end
        return readfile(FILE)
    end)
    if not ok or not data then
        saveStatus.Text = "✗ No save found"
        saveStatus.TextColor3 = Color3.fromRGB(240, 160, 160)
        return
    end
    local ok2, t = pcall(function() return Http:JSONDecode(data) end)
    if ok2 then
        applyLoaded(t)
        saveStatus.Text = "✓ Loaded"
        saveStatus.TextColor3 = Color3.fromRGB(140, 235, 165)
    end
end)

mkBtn(savePage, "RESET ALL", 7, Color3.fromRGB(48, 30, 34), Color3.fromRGB(245, 180, 185), function()
    batToggle.set(false)
    spinToggle.set(false)
    antiToggle.set(false)
    if CFG.Potato then potToggle.set(false) end
    CFG.Offset, CFG.SwingRate, CFG.SpinSpeed = 3.2, 0.01, 25
    CFG.MultiHit, CFG.Smoothness, CFG.Mode, CFG.Pos = 15, 0.5, "Instant", "Front"
    CFG.Snap, CFG.Predict, CFG.Anchor = true, true, false
    CFG.AntiBat, CFG.Reach, CFG.SafeDist = false, 14, 20
    CFG.TagName, CFG.TagTik, CFG.TagColor, CFG.TagScale, CFG.TagOffset = "obito_fav1", "@obito_fav1", "Purple", 1, 2.4
    hitSlider.silentSet(15); smoothSlider.silentSet(0.5)
    reachSlider.silentSet(14); safeSlider.silentSet(20)
    modeSeg.set("Instant"); posSeg.set("Front")
    snapToggle.silentSet(true); predToggle.silentSet(true); anchorToggle.silentSet(false)
    antiBatToggle.silentSet(false)
    antiBatStatus.Text = "Anti Bat: OFF"
    antiBatStatus.TextColor3 = MUTED
    tagToggle.silentSet(false)
    tagColorSeg.set("Purple")
    refreshTag()
    autoToggle.set(true)
    saveStatus.Text = "Reset done"
    saveStatus.TextColor3 = MUTED
end)

------------------------------------------------------------------
local setts = makePage("Settings", 7)
label(setts, "SETTINGS", 14, TEXT, true).Size = UDim2.new(1, 0, 0, 18)
label(setts, "Key: RightControl to open / close.", 9, MUTED)

local licLine = label(setts, "", 9, ACCENT2, true)
if license.key and keyIsNew(license.key) then
    local days = math.ceil(licenseLeft() / 86400)
    licLine.Text = string.format("License: %s  •  %d day(s) left", maskKey(license.key), days)
elseif license.key then
    licLine.Text = "License: old key — new key required"
    licLine.TextColor3 = Color3.fromRGB(235, 165, 165)
else
    licLine.Text = "License: not saved on this device"
end
if not hasFS() then
    label(setts, "No file system — key is asked every run.", 9, Color3.fromRGB(235, 165, 165))
end

label(setts, "OBITO HUB • Venice", 9, ACCENT, true, Enum.TextXAlignment.Center)

------------------------------------------------------------------
local dragging, dragStart, startPos = false, nil, nil
bar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = i.Position; startPos = win.Position
    end
end)
UserInput.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInput.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local function openMenu()
    if not ready or isOpen then return end
    isOpen = true
    win.Visible = true
    scale.Scale = 0.88
    win.Position = UDim2.new(0.5, 0, 0.5, 0)
    Tween:Create(scale, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
    showPage("Combat")
end
local function closeMenu()
    if not isOpen then return end
    isOpen = false
    Tween:Create(scale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.88 }):Play()
    task.delay(0.16, function() if not isOpen then win.Visible = false end end)
end

openBtn.MouseButton1Click:Connect(function()
    if launcherMoved > 8 then return end
    if isOpen then closeMenu() else openMenu() end
end)
closeBtn.MouseButton1Click:Connect(closeMenu)
for name, t in pairs(tabBtns) do
    t.btn.MouseButton1Click:Connect(function() showPage(name) end)
end
UserInput.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == CFG.Keybind then
        if isOpen then closeMenu() else openMenu() end
    end
end)

showPage("Combat")

------------------------------------------------------------------
local clock, spinAngle, target = 0, 0, nil

local function aliveTarget(p)
    local c = p and p.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    return (h and hrp and h.Health > 0) and hrp or nil
end

local function posCFrame(tHRP, dist, dt)
    local off = POSMAP[CFG.Pos] or POSMAP.Front
    local base = tHRP.CFrame * CFrame.new(off * dist + Vector3.new(0, CFG.Height, 0))
    local look = Vector3.new(tHRP.Position.X, base.Position.Y, tHRP.Position.Z)
    local cf = CFrame.lookAt(base.Position, look)
    if CFG.Predict then
        local v = tHRP.AssemblyLinearVelocity
        if v.Magnitude > 0.5 then
            cf = cf + v * (dt * 1.6)
        end
    end
    if CFG.Spin then
        spinAngle = (spinAngle + dt * CFG.SpinSpeed) % (math.pi * 2)
        cf = cf * CFrame.Angles(0, spinAngle, 0)
    end
    return cf
end

RunService.RenderStepped:Connect(function(dt)
    local _, _, myHRP = getChar()
    if not myHRP then return end

    local wantAnchor = (CFG.AntiHit and not CFG.Enabled) or (CFG.Enabled and CFG.Anchor)
    if wantAnchor then
        if not myHRP.Anchored then myHRP.Anchored = true end
    elseif myHRP.Anchored then
        myHRP.Anchored = false
    end

    if not CFG.Enabled then
        if _G.ObitoStatus then _G.ObitoStatus.Text = "Target: —" end
        return
    end

    local tHRP = aliveTarget(target)
    if tHRP and (tHRP.Position - myHRP.Position).Magnitude > CFG.MaxDist then tHRP = nil end
    if not tHRP then
        target = findTarget()
        tHRP = aliveTarget(target)
    end
    if not tHRP then
        if _G.ObitoStatus then _G.ObitoStatus.Text = "Target: —" end
        return
    end

    if _G.ObitoStatus then _G.ObitoStatus.Text = "Target: " .. target.Name end

    local hitDist = CFG.AntiBat and CFG.Reach or CFG.Offset
    local hitGoal = posCFrame(tHRP, hitDist, dt)
    local base
    if CFG.AntiBat then
        base = posCFrame(tHRP, math.max(CFG.SafeDist, CFG.Reach + 1), dt)
    else
        base = posCFrame(tHRP, CFG.Offset, dt)
    end

    local a = math.clamp(CFG.Smoothness, 0.05, 1)

    if CFG.Mode == "Instant" or wantAnchor then
        myHRP.CFrame = base
        myHRP.AssemblyLinearVelocity = Vector3.zero
    elseif CFG.Mode == "Smooth" then
        local pos = myHRP.Position:Lerp(base.Position, a)
        myHRP.CFrame = CFrame.new(pos) * base.Rotation
        myHRP.AssemblyLinearVelocity = Vector3.zero
    else
        local d = base.Position - myHRP.Position
        myHRP.AssemblyLinearVelocity = d * (a * 45)
        myHRP.CFrame = CFrame.new(myHRP.Position) * base.Rotation
    end

    local tool = equipBat()

    if _G.ObitoPlay then
        local dist = math.floor((tHRP.Position - myHRP.Position).Magnitude)
        _G.ObitoPlay.Text = string.format("Weapon: %s   Dist: %d", tool and tool.Name or "—", dist)
    end

    if not tool then return end

    clock += dt
    local swings = 0
    while clock >= CFG.SwingRate and swings < CFG.MultiHit do
        clock -= CFG.SwingRate
        swings += 1
        if CFG.Snap or CFG.AntiBat then myHRP.CFrame = hitGoal end
        swing(tool)
    end
    if swings >= CFG.MultiHit then clock = 0 end

    if CFG.AntiBat and swings > 0 then
        myHRP.CFrame = base
    end
end)

LP.CharacterAdded:Connect(function()
    target = nil
    task.wait(1)
    local ch, _, hrp = getChar()
    if ch and CFG.Enabled then
        for _, d in ipairs(ch:GetDescendants()) do
            if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
                d.CanCollide = false
            end
        end
    end
    if hrp and (CFG.AntiHit and not CFG.Enabled) then hrp.Anchored = true end
    if CFG.Enabled then equipBat() end
    refreshTag()
end)

------------------------------------------------------------------
if hasFS() then
    task.spawn(function()
        local ok, data = pcall(function()
            if isfile and not isfile(FILE) then return nil end
            return readfile(FILE)
        end)
        if ok and data then
            local ok2, t = pcall(function() return Http:JSONDecode(data) end)
            if ok2 then applyLoaded(t) end
        end
    end)
end

------------------------------------------------------------------
-- ▓▓ LOADING SPLASH
------------------------------------------------------------------
local splash = Instance.new("Frame")
splash.Size = UDim2.fromScale(1, 1)
splash.BackgroundColor3 = Color3.fromRGB(7, 6, 10)
splash.BorderSizePixel = 0
splash.ZIndex = 100
splash.Parent = sg

local splashGrad = Instance.new("UIGradient")
splashGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 8, 16)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(28, 16, 48)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 8, 14)),
})
splashGrad.Rotation = 135
splashGrad.Parent = splash

local halo = Instance.new("Frame")
halo.Size = UDim2.fromOffset(520, 520)
halo.Position = UDim2.new(0.5, 0, 0.5, -30)
halo.AnchorPoint = Vector2.new(0.5, 0.5)
halo.BackgroundColor3 = ACCENT
halo.BackgroundTransparency = 0.93
halo.BorderSizePixel = 0
halo.ZIndex = 101
halo.Parent = splash
corner(halo, 260)

local halo2 = Instance.new("Frame")
halo2.Size = UDim2.fromOffset(300, 300)
halo2.Position = UDim2.new(0.5, 0, 0.5, -30)
halo2.AnchorPoint = Vector2.new(0.5, 0.5)
halo2.BackgroundColor3 = ACCENT2
halo2.BackgroundTransparency = 0.95
halo2.BorderSizePixel = 0
halo2.ZIndex = 101
halo2.Parent = splash
corner(halo2, 150)

local holder = Instance.new("Frame")
holder.Size = UDim2.fromOffset(440, 250)
holder.Position = UDim2.new(0.5, 0, 0.5, -10)
holder.AnchorPoint = Vector2.new(0.5, 0.5)
holder.BackgroundTransparency = 1
holder.ZIndex = 105
holder.Parent = splash

local ring = Instance.new("Frame")
ring.Size = UDim2.fromOffset(72, 72)
ring.Position = UDim2.new(0.5, 0, 0, 0)
ring.AnchorPoint = Vector2.new(0.5, 0)
ring.BackgroundTransparency = 1
ring.ZIndex = 106
ring.Parent = holder
corner(ring, 36)
stroke(ring, ACCENT, 2, 0.25)

local ringDot = Instance.new("Frame")
ringDot.Size = UDim2.fromOffset(9, 9)
ringDot.Position = UDim2.new(0.5, 0, 0, -4)
ringDot.AnchorPoint = Vector2.new(0.5, 0.5)
ringDot.BackgroundColor3 = Color3.fromRGB(230, 210, 255)
ringDot.BorderSizePixel = 0
ringDot.ZIndex = 107
ringDot.Parent = ring
corner(ringDot, 5)
stroke(ringDot, ACCENT, 2, 0)

local ringInner = Instance.new("Frame")
ringInner.Size = UDim2.fromOffset(38, 38)
ringInner.Position = UDim2.new(0.5, 0, 0.5, 0)
ringInner.AnchorPoint = Vector2.new(0.5, 0.5)
ringInner.BackgroundColor3 = ACCENT
ringInner.BackgroundTransparency = 0.8
ringInner.BorderSizePixel = 0
ringInner.ZIndex = 106
ringInner.Parent = ring
corner(ringInner, 19)

local bigTitle = Instance.new("TextLabel")
bigTitle.Size = UDim2.new(1, 0, 0, 62)
bigTitle.Position = UDim2.fromOffset(0, 88)
bigTitle.BackgroundTransparency = 1
bigTitle.Font = Enum.Font.GothamBlack
bigTitle.TextSize = 44
bigTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
bigTitle.Text = "OBITO HUB"
bigTitle.ZIndex = 108
bigTitle.Parent = holder

local titleGrad = Instance.new("UIGradient")
titleGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 90, 255)),
    ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 170, 255)),
})
titleGrad.Offset = Vector2.new(-1, 0)
titleGrad.Parent = bigTitle

local titleShadow = bigTitle:Clone()
titleShadow.TextColor3 = Color3.fromRGB(120, 60, 200)
titleShadow.TextTransparency = 0.6
titleShadow.Position = UDim2.fromOffset(0, 91)
titleShadow.ZIndex = 107
titleShadow.Parent = holder
local tsGrad = titleShadow:FindFirstChildOfClass("UIGradient")
if tsGrad then tsGrad:Destroy() end

local tagline = Instance.new("TextLabel")
tagline.Size = UDim2.new(1, 0, 0, 18)
tagline.Position = UDim2.fromOffset(0, 152)
tagline.BackgroundTransparency = 1
tagline.Font = Enum.Font.GothamBold
tagline.TextSize = 11
tagline.TextColor3 = Color3.fromRGB(150, 140, 175)
tagline.Text = "S A B   R N G   •   D U E L S"
tagline.ZIndex = 108
tagline.Parent = holder

local track = Instance.new("Frame")
track.Size = UDim2.fromOffset(300, 5)
track.Position = UDim2.fromOffset(70, 192)
track.BackgroundColor3 = Color3.fromRGB(32, 27, 44)
track.BorderSizePixel = 0
track.ZIndex = 108
track.Parent = holder
corner(track, 3)

local fillBar = Instance.new("Frame")
fillBar.Size = UDim2.fromScale(0, 1)
fillBar.BackgroundColor3 = ACCENT
fillBar.BorderSizePixel = 0
fillBar.ZIndex = 109
fillBar.Parent = track
corner(fillBar, 3)

local fillGrad = Instance.new("UIGradient")
fillGrad.Color = ColorSequence.new(Color3.fromRGB(170, 90, 255), Color3.fromRGB(90, 180, 255))
fillGrad.Parent = fillBar

local pct = Instance.new("TextLabel")
pct.Size = UDim2.fromOffset(300, 16)
pct.Position = UDim2.fromOffset(70, 202)
pct.BackgroundTransparency = 1
pct.Font = Enum.Font.GothamBold
pct.TextSize = 10
pct.TextColor3 = Color3.fromRGB(190, 165, 240)
pct.Text = "LOADING   0%"
pct.ZIndex = 108
pct.Parent = holder

local foot = Instance.new("TextLabel")
foot.Size = UDim2.new(1, 0, 0, 16)
foot.Position = UDim2.fromOffset(0, 228)
foot.BackgroundTransparency = 1
foot.Font = Enum.Font.Gotham
foot.TextSize = 9
foot.TextColor3 = Color3.fromRGB(110, 105, 125)
foot.Text = "venice  •  v10"
foot.ZIndex = 108
foot.Parent = holder

local spinConn = RunService.RenderStepped:Connect(function(dt)
    ring.Rotation = (ring.Rotation + dt * 420) % 360
end)

Tween:Create(titleGrad, TweenInfo.new(2.4, Enum.EasingStyle.Linear), { Offset = Vector2.new(1, 0) }):Play()

local dotCount = 0
task.spawn(function()
    while true do
        task.wait(0.3)
        dotCount = (dotCount % 3) + 1
    end
end)

local pctConn = RunService.RenderStepped:Connect(function()
    local ratio = math.clamp(fillBar.AbsoluteSize.X / math.max(track.AbsoluteSize.X, 1), 0, 1)
    pct.Text = string.format("LOADING   %d%%", math.floor(ratio * 100)) .. string.rep(".", dotCount)
end)

local popIn = Instance.new("UIScale")
popIn.Scale = 0.7
popIn.Parent = holder
Tween:Create(popIn, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()

local progress = Tween:Create(
    fillBar,
    TweenInfo.new(2.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
    { Size = UDim2.fromScale(1, 1) }
)
progress:Play()

progress.Completed:Connect(function()
    pct.Text = "LOADING   100%"
    task.wait(0.35)

    local fi = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    for _, o in ipairs(splash:GetDescendants()) do
        if o:IsA("TextLabel") then
            Tween:Create(o, fi, { TextTransparency = 1 }):Play()
        elseif o:IsA("Frame") then
            Tween:Create(o, fi, { BackgroundTransparency = 1 }):Play()
        elseif o:IsA("UIStroke") then
            Tween:Create(o, fi, { Transparency = 1 }):Play()
        end
    end
    Tween:Create(splash, fi, { BackgroundTransparency = 1 }):Play()
    Tween:Create(popIn, fi, { Scale = 1.12 }):Play()

    task.wait(0.55)
    spinConn:Disconnect()
    pctConn:Disconnect()
    splash:Destroy()
    openBtn.Visible = true
    ready = true
    if CFG.TagOn then refreshTag() end
    openMenu()
end)
