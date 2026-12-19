--[[
    ==================  PAID SCRIPT  ==================
    ██████╗ ██████╗ ███████╗████████╗ ██████╗     ██████╗ ███████╗██╗  ██╗
    ██╔═══██╗██╔══██╗██╔════╝╚══██╔══╝██╔═══██╗    ██╔══██╗██╔════╝╚██╗██╔╝
    ██║   ██║██████╔╝█████╗     ██║   ██║   ██║    ██║  ██║█████╗   ╚███╔╝
    ██║   ██║██╔══██╗██╔══╝     ██║   ██║   ██║    ██║  ██║██╔══╝   ██╔██╗
    ╚██████╔╝██████╔╝███████╗   ██║   ╚██████╔╝    ██████╔╝███████╗██╔╝ ██╗
     ╚═════╝ ╚═════╝ ╚══════╝   ╚═╝    ╚═════╝     ╚═════╝ ╚══════╝╚═╝  ╚═╝
                    obito dev  |  obeto dex  |  SAB RNG  |  v6.1
    ==================================================
]]

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local StarterGui        = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting          = game:GetService("Lighting")
local TextChatService   = game:GetService("TextChatService")
local Stats             = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

-- ================= ڕێکخستن =================
local CONFIG = {
    autoBat       = true,
    batAura       = false,
    autoDuel      = false,
    rangeAutoWin  = false,
    spinPaid      = false,
    fpsBoost      = false,
    codeRedeemer  = true,
    boardReader   = true,
    auraRange     = 8,
    attackDelay   = 0.06,
    auraDelay     = 0.07,
    duelDelay     = 0.04,
    spinDelay     = 0.03,
    spinSpeed     = 55,
    spinRadius    = 4.2,
    dashHold      = 0.32,
    backDelay     = 0.18,
    codeWindow    = 8,
    boardDelay    = 0.35,
    refreshDelay  = 8,
}
local AURA_MIN, AURA_MAX = 3, 30
local ATTACK_PATTERN = "hit|attack|swing|damage|bat|slash|punch"
local CODE_PREFIXES = {
    "code is", "cod is", "codes is", "code:", "cod:", "code =", "cod =", "code", "cod"
}
local ADMIN_KEYWORDS = { "admin", "owner", "host", "mod", "jump", "code" }
local BLOCK = {
    codes = true, code = true, submit = true, redeem = true, luck = true, cash = true,
    duel = true, claim = true, close = true, open = true, play = true, info = true,
    stats = true, shop = true, rebirth = true, upgrade = true, max = true, level = true,
    free = true, sale = true, here = true, from = true, your = true, you = true,
    hi = true, ok = true, wait = true, lol = true, yes = true, no = true, gg = true,
}
-- ==============================================

pcall(function()
    for _, n in ipairs({ "obeto_dex", "obito_splash", "obito_key" }) do
        local old = PlayerGui:FindFirstChild(n)
        if old then old:Destroy() end
    end
end)

-- ================= PAID SCRIPT — کلیل =================
local THE_KEY = "obitodev100"
local KEY_FILE = "obito_key.txt"
local KEY_TTL = 86400
local verified = false

pcall(function()
    if isfile and isfile(KEY_FILE) then
        local data = readfile(KEY_FILE)
        local savedKey, stamp = data:match("^([^|]+)|(%d+)$")
        if savedKey == THE_KEY and stamp and (os.time() - tonumber(stamp)) < KEY_TTL then
            verified = true
        end
    end
end)

if not verified then
    local keyGui = Instance.new("ScreenGui")
    keyGui.Name = "obito_key"
    keyGui.IgnoreGuiInset = true
    keyGui.DisplayOrder = 1000
    keyGui.ResetOnSpawn = false
    keyGui.Parent = PlayerGui

    local keyVeil = Instance.new("Frame")
    keyVeil.Size = UDim2.fromScale(1, 1)
    keyVeil.BackgroundColor3 = Color3.fromRGB(9, 7, 16)
    keyVeil.BackgroundTransparency = 0.08
    keyVeil.BorderSizePixel = 0
    keyVeil.Parent = keyGui

    local keyCard = Instance.new("Frame")
    keyCard.Size = UDim2.fromOffset(300, 218)
    keyCard.Position = UDim2.new(0.5, -150, 0.5, -109)
    keyCard.BackgroundColor3 = Color3.fromRGB(18, 15, 26)
    keyCard.BorderSizePixel = 0
    keyCard.Parent = keyGui

    local keyCardC = Instance.new("UICorner")
    keyCardC.CornerRadius = UDim.new(0, 16)
    keyCardC.Parent = keyCard

    local keyCardS = Instance.new("UIStroke")
    keyCardS.Color = Color3.fromRGB(140, 90, 230)
    keyCardS.Thickness = 1.5
    keyCardS.Transparency = 0.2
    keyCardS.Parent = keyCard

    local paidBadge = Instance.new("TextLabel")
    paidBadge.Size = UDim2.fromOffset(104, 20)
    paidBadge.Position = UDim2.new(0.5, -52, 0, 16)
    paidBadge.BackgroundColor3 = Color3.fromRGB(70, 35, 130)
    paidBadge.Font = Enum.Font.GothamBlack
    paidBadge.TextSize = 10
    paidBadge.TextColor3 = Color3.fromRGB(235, 220, 255)
    paidBadge.Text = "PAID SCRIPT"
    paidBadge.Parent = keyCard

    local paidC = Instance.new("UICorner")
    paidC.CornerRadius = UDim.new(1, 0)
    paidC.Parent = paidBadge

    local keyTitle = Instance.new("TextLabel")
    keyTitle.Size = UDim2.new(1, 0, 0, 30)
    keyTitle.Position = UDim2.fromOffset(0, 44)
    keyTitle.BackgroundTransparency = 1
    keyTitle.Font = Enum.Font.GothamBlack
    keyTitle.TextSize = 23
    keyTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    keyTitle.Text = "obito dev"
    keyTitle.Parent = keyCard

    local keyGrad = Instance.new("UIGradient")
    keyGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 130, 255)),
    })
    keyGrad.Parent = keyTitle

    local keySub = Instance.new("TextLabel")
    keySub.Size = UDim2.new(1, 0, 0, 18)
    keySub.Position = UDim2.fromOffset(0, 74)
    keySub.BackgroundTransparency = 1
    keySub.Font = Enum.Font.GothamMedium
    keySub.TextSize = 12
    keySub.TextColor3 = Color3.fromRGB(180, 168, 210)
    keySub.Text = "کلیلەکە بنووسە بۆ بەکارهێنان"
    keySub.Parent = keyCard

    local keyBox = Instance.new("TextBox")
    keyBox.Size = UDim2.fromOffset(230, 34)
    keyBox.Position = UDim2.new(0.5, -115, 0, 104)
    keyBox.BackgroundColor3 = Color3.fromRGB(33, 28, 44)
    keyBox.BorderSizePixel = 0
    keyBox.Font = Enum.Font.Code
    keyBox.TextSize = 14
    keyBox.PlaceholderText = "کلیل..."
    keyBox.PlaceholderColor3 = Color3.fromRGB(115, 108, 135)
    keyBox.TextColor3 = Color3.fromRGB(240, 236, 250)
    keyBox.Text = ""
    keyBox.ClearTextOnFocus = false
    keyBox.Parent = keyCard

    local keyBoxC = Instance.new("UICorner")
    keyBoxC.CornerRadius = UDim.new(0, 8)
    keyBoxC.Parent = keyBox

    local keyBtn = Instance.new("TextButton")
    keyBtn.Size = UDim2.fromOffset(230, 34)
    keyBtn.Position = UDim2.new(0.5, -115, 0, 148)
    keyBtn.BackgroundColor3 = Color3.fromRGB(120, 62, 230)
    keyBtn.Font = Enum.Font.GothamBold
    keyBtn.TextSize = 13
    keyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    keyBtn.Text = "Verify"
    keyBtn.AutoButtonColor = false
    keyBtn.Parent = keyCard

    local keyBtnC = Instance.new("UICorner")
    keyBtnC.CornerRadius = UDim.new(0, 8)
    keyBtnC.Parent = keyBtn

    local keyMsg = Instance.new("TextLabel")
    keyMsg.Size = UDim2.new(1, -20, 0, 16)
    keyMsg.Position = UDim2.new(0, 10, 1, -22)
    keyMsg.BackgroundTransparency = 1
    keyMsg.Font = Enum.Font.GothamMedium
    keyMsg.TextSize = 11
    keyMsg.TextColor3 = Color3.fromRGB(235, 120, 120)
    keyMsg.Text = ""
    keyMsg.Parent = keyCard

    local function shake()
        local base = keyCard.Position
        for _, off in ipairs({ 12, -12, 8, -8, 0 }) do
            keyCard.Position = UDim2.new(base.X.Scale, base.X.Offset + off, base.Y.Scale, base.Y.Offset)
            task.wait(0.045)
        end
    end

    local function verify()
        if verified then return end
        local entered = keyBox.Text:gsub("%s", "")

        if entered:lower() == THE_KEY then
            verified = true
            pcall(function()
                if writefile then writefile(KEY_FILE, THE_KEY .. "|" .. tostring(os.time())) end
            end)
            keyMsg.TextColor3 = Color3.fromRGB(140, 220, 160)
            keyMsg.Text = "کلیل ڕاستە — ٢٤ کاتژمێر لە بیر دەمێنێت"
            TweenService:Create(keyCard, TweenInfo.new(0.25), { BackgroundColor3 = Color3.fromRGB(26, 46, 34) }):Play()
            task.wait(0.4)
            for _, d in ipairs(keyGui:GetDescendants()) do
                if d:IsA("TextLabel") or d:IsA("TextBox") then
                    TweenService:Create(d, TweenInfo.new(0.3), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
                elseif d:IsA("Frame") then
                    TweenService:Create(d, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
                elseif d:IsA("UIStroke") then
                    TweenService:Create(d, TweenInfo.new(0.3), { Transparency = 1 }):Play()
                end
            end
            task.wait(0.32)
            keyGui:Destroy()
        else
            keyMsg.TextColor3 = Color3.fromRGB(235, 120, 120)
            keyMsg.Text = "کلیلەکە هەڵەیە"
            task.spawn(shake)
        end
    end

    keyBtn.MouseButton1Click:Connect(verify)
    keyBox.FocusLost:Connect(function(enter)
        if enter then verify() end
    end)

    repeat task.wait(0.05) until verified
end
-- ==================================================

local inDuel = false
local attackRemotes = {}
local promptCache = {}
local codeBuffer = ""
local lastCodeAt = 0
local lastChat, lastChatAt = "", 0
local seenBoard, submitted, trusted = {}, {}, {}
local boardLabels = {}
local CodeLbl, CodeStatus, ManualBox, DuelStatus
local autoTarget = nil
local spinAngle = 0

local function getChar()
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    return char, hrp, hum
end

local function toast(txt)
    pcall(function()
        StarterGui:SetCore("SendNotification", { Title = "obito dev", Text = txt, Duration = 2 })
    end)
end

local function status(txt)
    if CodeStatus then CodeStatus.Text = txt end
end

local function getEnemies()
    local list = {}
    local _, hrp = getChar()
    if not hrp then return list end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local ihrp = plr.Character:FindFirstChild("HumanoidRootPart")
            local ihum = plr.Character:FindFirstChildOfClass("Humanoid")
            if ihrp and ihum and ihum.Health > 0 and ihrp.Position.Y > -100 then
                table.insert(list, { player = plr, hrp = ihrp, dist = (hrp.Position - ihrp.Position).Magnitude })
            end
        end
    end
    table.sort(list, function(a, b) return a.dist < b.dist end)
    return list
end

local function getDuelOpponent()
    for _, v in ipairs(LocalPlayer:GetDescendants()) do
        if v:IsA("ObjectValue") and v.Value then
            local n = v.Name:lower()
            if n:find("opponent") or n:find("duel") or n:find("enemy") or n:find("target") then
                local p = Players:GetPlayerFromCharacter(v.Value.Parent) or Players:GetPlayerFromCharacter(v.Value)
                if p and p ~= LocalPlayer and p.Character then
                    local ihrp = p.Character:FindFirstChild("HumanoidRootPart")
                    if ihrp then return p, ihrp end
                end
            end
        end
    end
    local list = getEnemies()
    if list[1] then return list[1].player, list[1].hrp end
end

local function equipTool(char)
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then return tool end
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not backpack then return end
    local newTool = backpack:FindFirstChildOfClass("Tool")
    if newTool then
        pcall(function() char.Humanoid:EquipTool(newTool) end)
        return newTool
    end
end

local function attack(targetChar)
    local char = getChar()
    if not char then return end

    local tool = equipTool(char)
    if tool then
        pcall(function() tool:Activate() end)
        for _, ev in ipairs(tool:GetChildren()) do
            if ev:IsA("RemoteEvent") and ev.Name:lower():find(ATTACK_PATTERN) then
                pcall(function() ev:FireServer() end)
                if targetChar then pcall(function() ev:FireServer(targetChar) end) end
            end
        end
    end

    for _, ev in ipairs(attackRemotes) do
        pcall(function() ev:FireServer() end)
        if targetChar then pcall(function() ev:FireServer(targetChar) end) end
    end

    for _, prompt in ipairs(promptCache) do
        if prompt.Parent and prompt.Enabled then
            pcall(function() fireproximityprompt(prompt) end)
        end
    end
end

pcall(function()
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") and obj.Name:lower():find(ATTACK_PATTERN) then
            table.insert(attackRemotes, obj)
        end
    end
end)

task.spawn(function()
    while task.wait(1.5) do
        promptCache = {}
        local _, hrp = getChar()
        if not hrp then continue end
        for _, obj in ipairs(game.Workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") then
                local part = obj.Parent
                if part and part:IsA("BasePart") and (hrp.Position - part.Position).Magnitude < 20 then
                    table.insert(promptCache, obj)
                end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(0.4) do
        local found = false
        for _, d in ipairs(PlayerGui:GetDescendants()) do
            if d:IsA("GuiObject") and d.Visible and d.Name:lower():find("duel") then
                found = true
                break
            end
        end
        inDuel = found
    end
end)

-- ============ AUTO BAT ============
task.spawn(function()
    while task.wait(CONFIG.attackDelay) do
        if not CONFIG.autoBat or CONFIG.autoDuel or CONFIG.rangeAutoWin or CONFIG.spinPaid then continue end

        local char, hrp = getChar()
        if not char or not hrp then continue end

        local thrp
        if autoTarget and autoTarget.Parent then
            local ihrp = autoTarget.Parent:FindFirstChild("HumanoidRootPart")
            local ihum = autoTarget.Parent:FindFirstChildOfClass("Humanoid")
            if ihrp and ihum and ihum.Health > 0 and ihrp.Position.Y > -100 then
                thrp = ihrp
            end
        end

        if not thrp then
            local list = getEnemies()
            autoTarget = list[1] and list[1].player
            thrp = list[1] and list[1].hrp
        end
        if not thrp then continue end

        if (hrp.Position - thrp.Position).Magnitude > 7 then
            local dir = hrp.Position - thrp.Position
            dir = Vector3.new(dir.X, 0, dir.Z)
            if dir.Magnitude < 0.1 then dir = Vector3.new(0, 0, 1) end
            pcall(function()
                hrp.CFrame = CFrame.lookAt(thrp.Position + dir.Unit * 3.5 + Vector3.new(0, 2.5, 0), thrp.Position)
            end)
        end

        attack(thrp.Parent)
    end
end)

-- ============ SPIN PAID x📸 ============
task.spawn(function()
    while task.wait(CONFIG.spinDelay) do
        if not CONFIG.spinPaid then continue end

        local char, hrp = getChar()
        if not char or not hrp then return end

        local thrp
        if inDuel then
            local _, t = getDuelOpponent()
            thrp = t
        end
        if not thrp then
            local list = getEnemies()
            thrp = list[1] and list[1].hrp
        end
        if not thrp then continue end

        hrp.Anchored = true
        spinAngle += math.rad(CONFIG.spinSpeed)

        -- پشتی زەلامەکە
        local back = thrp.CFrame * CFrame.new(0, 0, CONFIG.spinRadius)
        local rel = back.Position - thrp.Position
        local rotated = CFrame.Angles(0, spinAngle, 0):VectorToWorldSpace(rel)
        local goal = thrp.Position + rotated + Vector3.new(0, 2.6, 0)

        pcall(function()
            hrp.CFrame = CFrame.lookAt(goal, thrp.Position)
        end)

        attack(thrp.Parent)
    end
end)

-- ============ BAT AURA ============
task.spawn(function()
    while task.wait(CONFIG.auraDelay) do
        if not CONFIG.batAura then continue end

        local char, hrp = getChar()
        if not char or not hrp then continue end

        local targetChar
        if inDuel then
            local p, thrp = getDuelOpponent()
            if thrp and (hrp.Position - thrp.Position).Magnitude <= CONFIG.auraRange then
                targetChar = p and p.Character or thrp.Parent
            end
        end

        if not targetChar then
            for _, e in ipairs(getEnemies()) do
                if e.dist <= CONFIG.auraRange then
                    targetChar = e.player and e.player.Character
                    break
                end
            end
        end

        if targetChar then attack(targetChar) end
    end
end)

-- ============ RANGE AUTO WIN ============
task.spawn(function()
    while task.wait(0.05) do
        if not CONFIG.rangeAutoWin then continue end

        local char, hrp = getChar()
        if not char or not hrp then continue end

        local thrp
        if inDuel then
            local _, t = getDuelOpponent()
            thrp = t
        else
            local list = getEnemies()
            thrp = list[1] and list[1].hrp
        end
        if not thrp then continue end

        local home = hrp.CFrame
        hrp.Anchored = true

        local base = thrp.Position
        local dir = home.Position - base
        dir = Vector3.new(dir.X, 0, dir.Z)
        if dir.Magnitude < 0.1 then dir = Vector3.new(0, 0, 1) end

        pcall(function()
            hrp.CFrame = CFrame.lookAt(base + dir.Unit * 4 + Vector3.new(0, 3, 0), base)
        end)

        local t0 = os.clock()
        while os.clock() - t0 < CONFIG.dashHold and CONFIG.rangeAutoWin do
            attack(thrp.Parent)
            task.wait(0.04)
        end

        pcall(function() hrp.CFrame = home end)
        task.wait(CONFIG.backDelay)
    end
end)

-- ============ AUTO DUEL (لە تەنیشت دەمێنێتەوە) ============
task.spawn(function()
    while task.wait(CONFIG.duelDelay) do
        if not CONFIG.autoDuel or CONFIG.rangeAutoWin or CONFIG.spinPaid then continue end

        local char, hrp = getChar()
        if not char or not hrp then continue end

        local _, thrp = getDuelOpponent()
        if not thrp then continue end

        hrp.Anchored = true

        local dir = hrp.Position - thrp.Position
        dir = Vector3.new(dir.X, 0, dir.Z)
        if dir.Magnitude < 0.1 then dir = Vector3.new(0, 0, 1) end

        pcall(function()
            hrp.CFrame = CFrame.lookAt(thrp.Position + dir.Unit * 3.6 + Vector3.new(0, 2.5, 0), thrp.Position)
        end)

        attack(thrp.Parent)
    end
end)

-- ============ FPS BOOST ============
local fpsSaved = nil

local function fpsOn()
    if fpsSaved then return end
    fpsSaved = {
        shadows = Lighting.GlobalShadows,
        diffuse = Lighting.EnvironmentDiffuseScale,
        specular = Lighting.EnvironmentSpecularScale,
        fog = Lighting.FogEnd,
        effects = {},
        particles = {},
    }
    Lighting.GlobalShadows = false
    Lighting.EnvironmentDiffuseScale = 0
    Lighting.EnvironmentSpecularScale = 0
    Lighting.FogEnd = 320
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)

    for _, e in ipairs(Lighting:GetChildren()) do
        if e:IsA("BlurEffect") or e:IsA("DepthOfFieldEffect")
            or e:IsA("SunRaysEffect") or e:IsA("BloomEffect") then
            table.insert(fpsSaved.effects, { obj = e, enabled = e.Enabled })
            e.Enabled = false
        end
    end
    for _, d in ipairs(game.Workspace:GetDescendants()) do
        if d:IsA("ParticleEmitter") and d.Rate > 12 then
            table.insert(fpsSaved.particles, { obj = d, rate = d.Rate })
            d.Rate = 6
        end
    end
    toast("FPS Boost — ON")
end

local function fpsOff()
    if not fpsSaved then return end
    Lighting.GlobalShadows = fpsSaved.shadows
    Lighting.EnvironmentDiffuseScale = fpsSaved.diffuse
    Lighting.EnvironmentSpecularScale = fpsSaved.specular
    Lighting.FogEnd = fpsSaved.fog
    for _, e in ipairs(fpsSaved.effects) do
        if e.obj.Parent then e.obj.Enabled = e.enabled end
    end
    for _, p in ipairs(fpsSaved.particles) do
        if p.obj.Parent then p.obj.Rate = p.rate end
    end
    fpsSaved = nil
    toast("FPS Boost — OFF")
end

-- ============ CODE REDEEMER ============
local function inMyGui(obj)
    local sg = obj:FindFirstAncestorOfClass("ScreenGui")
    return sg and (sg.Name == "obeto_dex" or sg.Name == "obito_splash" or sg.Name == "obito_key")
end

local function findCodeBox()
    local fallback
    for _, d in ipairs(PlayerGui:GetDescendants()) do
        if d:IsA("TextBox") and d.Visible and d.AbsoluteSize.Magnitude > 0 and not inMyGui(d) then
            local ph = (d.PlaceholderText or ""):lower()
            if ph:find("code") or d.Name:lower():find("code") then return d end
            fallback = fallback or d
        end
    end
    return fallback
end

local function findSubmitButton(box)
    for _, d in ipairs(PlayerGui:GetDescendants()) do
        if d:IsA("TextButton") and d.Visible and d.Active and not inMyGui(d) then
            local t = d.Text:lower()
            if t:find("redeem") or t:find("submit") or t:find("claim")
                or t:find("enter") or t:find("confirm") then
                local dx = math.abs(d.AbsolutePosition.X - box.AbsolutePosition.X)
                local dy = math.abs(d.AbsolutePosition.Y - box.AbsolutePosition.Y)
                if dx < 360 and dy < 200 then return d end
            end
        end
    end
end

local function openCodePanel()
    for _, d in ipairs(PlayerGui:GetDescendants()) do
        if d:IsA("TextButton") and d.Visible and d.Active and not inMyGui(d) then
            local t = d.Text:lower()
            if t == "codes" or t == "code" or t:find("redeem code") or t:find("codes") then
                if typeof(firesignal) == "function" then pcall(firesignal, d.MouseButton1Click) end
                return true
            end
        end
    end
    return false
end

local function tryRedeem(code)
    code = tostring(code):gsub("%s", "")
    if code == "" then return end
    if submitted[code] and os.clock() - submitted[code] < 60 then return end
    submitted[code] = os.clock()

    task.spawn(function()
        local box = findCodeBox()
        if not box then
            openCodePanel()
            task.wait(0.25)
            box = findCodeBox()
        end
        if not box then
            status("سندوقی کۆد نەدۆزرایەوە")
            return
        end

        pcall(function() box:CaptureFocus() end)
        box.Text = code
        task.wait(0.01)
        pcall(function() box:ReleaseFocus(true) end)

        local btn = findSubmitButton(box)
        if btn and typeof(firesignal) == "function" then
            pcall(firesignal, btn.MouseButton1Click)
        end
        status("نێردرا: " .. code)
    end)
end

local function markTrusted(p)
    if not p or trusted[p.UserId] then return end
    trusted[p.UserId] = true
    toast("ئەدمین تۆمارکرا: " .. p.DisplayName)
end

local function inDarkFrame(label)
    local a = label.Parent
    local depth = 0
    while a and depth < 5 do
        if a:IsA("GuiObject") then
            local c = a.BackgroundColor3
            if a.BackgroundTransparency < 0.5 and (c.R + c.G + c.B) / 3 < 0.45 then
                return true
            end
        end
        a = a.Parent
        depth += 1
    end
    return false
end

local function nearCodeFrame(label)
    local a = label.Parent
    local depth = 0
    while a and depth < 5 do
        if a.Name:lower():find("code") then return true end
        if a:IsA("TextLabel") and a.Text:lower():find("code") then return true end
        a = a.Parent
        depth += 1
    end
    return false
end

local function scanLabels(list, now)
    for _, d in ipairs(list) do
        if d.Parent and d.Visible and d.Text ~= "" and not inMyGui(d) then
            local t = d.Text:gsub("%s", "")
            if #t >= 4 and #t <= 24 and t:match("^[%w]+$") then
                local c = d.TextColor3
                local green = c.G > 0.4 and c.G > c.R + 0.05 and c.G > c.B + 0.05
                local low = t:lower()

                if not BLOCK[low] and ((green and inDarkFrame(d)) or nearCodeFrame(d)) then
                    if not seenBoard[low] or now - seenBoard[low] > 45 then
                        seenBoard[low] = now
                        tryRedeem(t)
                    end
                end
            end
        end
    end
end

local function refreshBoards()
    local list = {}
    for _, gui in ipairs(game.Workspace:GetDescendants()) do
        if gui:IsA("SurfaceGui") or gui:IsA("BillboardGui") then
            for _, d in ipairs(gui:GetDescendants()) do
                if d:IsA("TextLabel") then table.insert(list, d) end
            end
        end
    end
    boardLabels = list
end

task.spawn(function()
    task.wait(1)
    pcall(refreshBoards)
    while task.wait(CONFIG.refreshDelay) do
        pcall(refreshBoards)
    end
end)

local function scanBoards()
    if not CONFIG.boardReader or not CONFIG.codeRedeemer then return end
    local now = os.clock()

    scanLabels(boardLabels, now)

    local guiLabels = {}
    for _, d in ipairs(PlayerGui:GetDescendants()) do
        if d:IsA("TextLabel") and not inMyGui(d) then
            table.insert(guiLabels, d)
        end
    end
    scanLabels(guiLabels, now)
end

task.spawn(function()
    while task.wait(CONFIG.boardDelay) do
        pcall(scanBoards)
    end
end)

local function handleChat(player, text)
    if not CONFIG.codeRedeemer then return end
    if player == LocalPlayer then return end
    if type(text) ~= "string" then return end

    local now = os.clock()
    if text == lastChat and now - lastChatAt < 0.25 then return end
    lastChat, lastChatAt = text, now

    local lower = text:lower()
    local rest, hasPrefix = text, false

    for _, p in ipairs(CODE_PREFIXES) do
        local s, e = lower:find(p, 1, true)
        if s then
            rest = text:sub(e + 1)
            hasPrefix = true
            break
        end
    end

    if hasPrefix then
        markTrusted(player)
    elseif not trusted[player.UserId] then
        return
    end

    local cleaned = rest:gsub("^[%s%-_:=>]+", "")
    local part = cleaned:gsub("[^%w]", "")
    if #part < 2 or #part > 24 then return end
    if BLOCK[part:lower()] then return end

    if not hasPrefix then
        local words = 0
        for _ in cleaned:gmatch("%S+") do words += 1 end
        if words > 1 or #part > 12 then return end
        if now - lastCodeAt > CONFIG.codeWindow then return end
    end

    if hasPrefix and now - lastCodeAt > CONFIG.codeWindow then codeBuffer = "" end
    codeBuffer = hasPrefix and part or (codeBuffer .. part)
    if #codeBuffer > 24 then codeBuffer = codeBuffer:sub(1, 24) end
    lastCodeAt = now

    if CodeLbl then CodeLbl.Text = codeBuffer end
    tryRedeem(codeBuffer)
end

pcall(function()
    TextChatService.MessageReceived:Connect(function(msg)
        local plr = msg.TextSource and Players:GetPlayerByUserId(msg.TextSource.UserId)
        handleChat(plr, msg.Text)
    end)
end)

local function hookPlayer(p)
    local n = (p.Name .. " " .. p.DisplayName):lower()
    for _, kw in ipairs(ADMIN_KEYWORDS) do
        if n:find(kw) then
            markTrusted(p)
            break
        end
    end
    pcall(function() p.Chatted:Connect(function(text) handleChat(p, text) end) end)
end
for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
Players.PlayerAdded:Connect(hookPlayer)

-- ================= SPLASH =================
local splash = Instance.new("ScreenGui")
splash.Name = "obito_splash"
splash.IgnoreGuiInset = true
splash.DisplayOrder = 999
splash.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
splash.Parent = PlayerGui

local veil = Instance.new("Frame")
veil.Size = UDim2.fromScale(1, 1)
veil.BackgroundColor3 = Color3.fromRGB(10, 7, 18)
veil.BackgroundTransparency = 1
veil.BorderSizePixel = 0
veil.ZIndex = 1
veil.Parent = splash

local veilGrad = Instance.new("UIGradient")
veilGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 13, 50)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 6, 14)),
})
veilGrad.Rotation = 90
veilGrad.Parent = veil

local splashCard = Instance.new("Frame")
splashCard.Size = UDim2.fromOffset(320, 210)
splashCard.Position = UDim2.new(0.5, -160, 0.5, -105)
splashCard.BackgroundTransparency = 1
splashCard.ZIndex = 2
splashCard.Parent = splash

local glow = Instance.new("Frame")
glow.Size = UDim2.fromOffset(150, 150)
glow.AnchorPoint = Vector2.new(0.5, 0.5)
glow.Position = UDim2.new(0.5, 0, 0, 62)
glow.BackgroundColor3 = Color3.fromRGB(120, 70, 230)
glow.BackgroundTransparency = 0.75
glow.BorderSizePixel = 0
glow.ZIndex = 2
glow.Parent = splashCard

local glowC = Instance.new("UICorner")
glowC.CornerRadius = UDim.new(1, 0)
glowC.Parent = glow

local badge = Instance.new("Frame")
badge.Size = UDim2.fromOffset(96, 96)
badge.AnchorPoint = Vector2.new(0.5, 0.5)
badge.Position = UDim2.new(0.5, 0, 0, 62)
badge.BackgroundColor3 = Color3.fromRGB(40, 20, 80)
badge.BorderSizePixel = 0
badge.ZIndex = 3
badge.Parent = splashCard

local badgeGrad = Instance.new("UIGradient")
badgeGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(180, 110, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 22, 96)),
})
badgeGrad.Rotation = 45
badgeGrad.Parent = badge

local badgeC = Instance.new("UICorner")
badgeC.CornerRadius = UDim.new(1, 0)
badgeC.Parent = badge

local badgeStroke = Instance.new("UIStroke")
badgeStroke.Color = Color3.fromRGB(210, 175, 255)
badgeStroke.Thickness = 2
badgeStroke.Parent = badge

local badgeTxt = Instance.new("TextLabel")
badgeTxt.Size = UDim2.fromScale(1, 1)
badgeTxt.BackgroundTransparency = 1
badgeTxt.Font = Enum.Font.GothamBlack
badgeTxt.TextSize = 32
badgeTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
badgeTxt.Text = "OD"
badgeTxt.ZIndex = 4
badgeTxt.Parent = badge

local welcome = Instance.new("TextLabel")
welcome.Size = UDim2.new(1, 0, 0, 34)
welcome.Position = UDim2.new(0, 0, 0, 118)
welcome.BackgroundTransparency = 1
welcome.Font = Enum.Font.GothamBlack
welcome.TextSize = 22
welcome.TextColor3 = Color3.fromRGB(255, 255, 255)
welcome.Text = "Welcome to obito dev"
welcome.ZIndex = 3
welcome.Parent = splashCard

local welcomeGrad = Instance.new("UIGradient")
welcomeGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 150, 255)),
})
welcomeGrad.Parent = welcome

local splashSub = Instance.new("TextLabel")
splashSub.Size = UDim2.new(1, 0, 0, 20)
splashSub.Position = UDim2.new(0, 0, 0, 150)
splashSub.BackgroundTransparency = 1
splashSub.Font = Enum.Font.GothamMedium
splashSub.TextSize = 12
splashSub.TextColor3 = Color3.fromRGB(190, 175, 220)
splashSub.Text = "obeto dex  •  SAB RNG"
splashSub.ZIndex = 3
splashSub.Parent = splashCard

local barBg = Instance.new("Frame")
barBg.Size = UDim2.fromOffset(190, 4)
barBg.Position = UDim2.new(0.5, -95, 0, 178)
barBg.BackgroundColor3 = Color3.fromRGB(55, 45, 78)
barBg.BorderSizePixel = 0
barBg.ZIndex = 3
barBg.Parent = splashCard

local barBgC = Instance.new("UICorner")
barBgC.CornerRadius = UDim.new(1, 0)
barBgC.Parent = barBg

local barFill = Instance.new("Frame")
barFill.Size = UDim2.fromScale(0, 1)
barFill.BackgroundColor3 = Color3.fromRGB(170, 105, 255)
barFill.BorderSizePixel = 0
barFill.ZIndex = 4
barFill.Parent = barBg

local barFillC = Instance.new("UICorner")
barFillC.CornerRadius = UDim.new(1, 0)
barFillC.Parent = barFill

local cardScale = Instance.new("UIScale")
cardScale.Scale = 0.82
cardScale.Parent = splashCard

local function fadeSplashOut()
    local t = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    for _, d in ipairs(splash:GetDescendants()) do
        if d:IsA("Frame") or d:IsA("TextLabel") then
            TweenService:Create(d, t, { BackgroundTransparency = 1 }):Play()
        end
        if d:IsA("TextLabel") then
            TweenService:Create(d, t, { TextTransparency = 1 }):Play()
        end
        if d:IsA("UIStroke") then
            TweenService:Create(d, t, { Transparency = 1 }):Play()
        end
    end
    TweenService:Create(veil, t, { BackgroundTransparency = 1 }):Play()
    TweenService:Create(cardScale, TweenInfo.new(0.5), { Scale = 0.94 }):Play()
end

task.spawn(function()
    local inTween = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(veil, inTween, { BackgroundTransparency = 0.05 }):Play()
    TweenService:Create(cardScale, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
    TweenService:Create(barFill, TweenInfo.new(2.3, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(1, 1) }):Play()

    task.wait(2.35)
    fadeSplashOut()
    task.wait(0.6)
    splash:Destroy()
end)
-- ==========================================

-- ================= GUI =================
local gui = Instance.new("ScreenGui")
gui.Name = "obeto_dex"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = PlayerGui

local hud = Instance.new("Frame")
hud.Size = UDim2.new(1, 0, 0, 20)
hud.Position = UDim2.fromOffset(0, 0)
hud.BackgroundColor3 = Color3.fromRGB(10, 8, 16)
hud.BackgroundTransparency = 0.4
hud.BorderSizePixel = 0
hud.ZIndex = 5
hud.Parent = gui

local hudTxt = Instance.new("TextLabel")
hudTxt.Size = UDim2.fromScale(1, 1)
hudTxt.BackgroundTransparency = 1
hudTxt.Font = Enum.Font.GothamBold
hudTxt.TextSize = 12
hudTxt.TextColor3 = Color3.fromRGB(200, 200, 215)
hudTxt.Text = "FPS —  •  PING —"
hudTxt.ZIndex = 6
hudTxt.Parent = hud

local frames = 0
RunService.RenderStepped:Connect(function()
    frames += 1
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        local fps = math.floor(frames / 0.5 + 0.5)
        frames = 0

        local ping = 0
        pcall(function()
            ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)

        hudTxt.Text = ("FPS %d  •  PING %d ms"):format(fps, ping)
        hudTxt.TextColor3 = fps >= 45 and Color3.fromRGB(130, 220, 150)
            or (fps >= 25 and Color3.fromRGB(230, 205, 110) or Color3.fromRGB(235, 120, 120))
    end
end)

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.fromOffset(62, 62)
openBtn.Position = UDim2.new(0, 24, 0.5, -31)
openBtn.BackgroundColor3 = Color3.fromRGB(28, 20, 45)
openBtn.Text = "OD"
openBtn.Font = Enum.Font.GothamBlack
openBtn.TextSize = 20
openBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
openBtn.AutoButtonColor = false
openBtn.Parent = gui

local og = Instance.new("UIGradient")
og.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(165, 100, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(36, 16, 76)),
})
og.Rotation = 45
og.Parent = openBtn

local oc = Instance.new("UICorner")
oc.CornerRadius = UDim.new(1, 0)
oc.Parent = openBtn

local ost = Instance.new("UIStroke")
ost.Color = Color3.fromRGB(200, 160, 255)
ost.Thickness = 2
ost.Transparency = 0.25
ost.Parent = openBtn

local menu = Instance.new("Frame")
menu.Size = UDim2.fromOffset(420, 366)
menu.Position = UDim2.new(0.5, -210, 0.5, -183)
menu.BackgroundColor3 = Color3.fromRGB(16, 14, 23)
menu.BorderSizePixel = 0
menu.Visible = false
menu.Parent = gui

local mc = Instance.new("UICorner")
mc.CornerRadius = UDim.new(0, 16)
mc.Parent = menu

local mst = Instance.new("UIStroke")
mst.Color = Color3.fromRGB(125, 92, 205)
mst.Thickness = 1.5
mst.Transparency = 0.3
mst.Parent = menu

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 58)
header.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
header.BackgroundTransparency = 1
header.Parent = menu

local hg = Instance.new("UIGradient")
hg.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(132, 64, 245)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 16, 74)),
})
hg.Rotation = 15
hg.Parent = header

local hcm = Instance.new("Frame")
hcm.Size = UDim2.fromScale(1, 1)
hcm.BackgroundTransparency = 1
hcm.Parent = header

local hcc = Instance.new("UICorner")
hcc.CornerRadius = UDim.new(0, 16)
hcc.Parent = hcm

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -70, 0, 24)
titleLbl.Position = UDim2.fromOffset(18, 10)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = Enum.Font.GothamBlack
titleLbl.TextSize = 20
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLbl.Text = "obito dev"
titleLbl.Parent = header

local subLbl = Instance.new("TextLabel")
subLbl.Size = UDim2.new(1, -70, 0, 16)
subLbl.Position = UDim2.fromOffset(18, 34)
subLbl.BackgroundTransparency = 1
subLbl.Font = Enum.Font.GothamMedium
subLbl.TextSize = 11
subLbl.TextXAlignment = Enum.TextXAlignment.Left
subLbl.TextColor3 = Color3.fromRGB(216, 202, 255)
subLbl.Text = "obeto dex  •  SAB RNG  •  v6.1"
subLbl.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(32, 32)
closeBtn.Position = UDim2.new(1, -44, 0, 13)
closeBtn.BackgroundColor3 = Color3.fromRGB(40, 30, 60)
closeBtn.Text = "X"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Color3.fromRGB(240, 235, 255)
closeBtn.AutoButtonColor = false
closeBtn.Parent = menu

local clc = Instance.new("UICorner")
clc.CornerRadius = UDim.new(1, 0)
clc.Parent = closeBtn

local function makeCard(text, desc, key, xPos, yPos, onChange)
    local card = Instance.new("Frame")
    card.Size = UDim2.fromOffset(128, 58)
    card.Position = UDim2.fromOffset(xPos, yPos)
    card.BackgroundColor3 = Color3.fromRGB(25, 22, 34)
    card.BorderSizePixel = 0
    card.Parent = menu

    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 12)
    cc.Parent = card

    local cs = Instance.new("UIStroke")
    cs.Color = CONFIG[key] and Color3.fromRGB(122, 70, 210) or Color3.fromRGB(58, 48, 82)
    cs.Thickness = 1
    cs.Parent = card

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -58, 0, 16)
    lbl.Position = UDim2.fromOffset(10, 7)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Color3.fromRGB(245, 242, 255)
    lbl.Text = text
    lbl.Parent = card

    local dsc = Instance.new("TextLabel")
    dsc.Size = UDim2.new(1, -20, 0, 24)
    dsc.Position = UDim2.fromOffset(10, 24)
    dsc.BackgroundTransparency = 1
    dsc.Font = Enum.Font.Gotham
    dsc.TextSize = 9
    dsc.TextWrapped = true
    dsc.TextXAlignment = Enum.TextXAlignment.Left
    dsc.TextYAlignment = Enum.TextYAlignment.Top
    dsc.TextColor3 = Color3.fromRGB(142, 134, 162)
    dsc.Text = desc
    dsc.Parent = card

    local track = Instance.new("Frame")
    track.Size = UDim2.fromOffset(38, 20)
    track.Position = UDim2.new(1, -48, 0, 7)
    track.BackgroundColor3 = CONFIG[key] and Color3.fromRGB(132, 72, 242) or Color3.fromRGB(46, 42, 58)
    track.BorderSizePixel = 0
    track.Parent = card

    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(1, 0)
    tc.Parent = track

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(15, 15)
    knob.Position = CONFIG[key] and UDim2.new(1, -18, 0.5, -7.5) or UDim2.fromOffset(3, 2.5)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = track

    local knc = Instance.new("UICorner")
    knc.CornerRadius = UDim.new(1, 0)
    knc.Parent = knob

    local tap = Instance.new("TextButton")
    tap.Size = UDim2.fromScale(1, 1)
    tap.BackgroundTransparency = 1
    tap.Text = ""
    tap.Parent = track

    tap.MouseButton1Click:Connect(function()
        CONFIG[key] = not CONFIG[key]
        local on = CONFIG[key]

        TweenService:Create(track, TweenInfo.new(0.15), {
            BackgroundColor3 = on and Color3.fromRGB(132, 72, 242) or Color3.fromRGB(46, 42, 58)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = on and UDim2.new(1, -18, 0.5, -7.5) or UDim2.fromOffset(3, 2.5)
        }):Play()
        TweenService:Create(cs, TweenInfo.new(0.15), {
            Color = on and Color3.fromRGB(122, 70, 210) or Color3.fromRGB(58, 48, 82)
        }):Play()

        if onChange then onChange(on) else toast(text .. (on and " — ON" or " — OFF")) end
    end)
end

local function duelToggle(on)
    local _, hrp = getChar()
    if hrp then hrp.Anchored = on end
    toast("Auto Duel — " .. (on and "ON" or "OFF"))
end

local function rangeToggle(on)
    local _, hrp = getChar()
    if hrp then hrp.Anchored = on end
    toast("Range Auto Win — " .. (on and "ON" or "OFF"))
end

local function spinToggle(on)
    local _, hrp = getChar()
    if hrp then hrp.Anchored = on end
    spinAngle = 0
    toast("Spin Paid x📸 — " .. (on and "ON" or "OFF"))
end

makeCard("Auto Bat", "بەردەوام لێی دەدات", "autoBat", 12, 64)
makeCard("Bat Aura", "لێدان لە مەودای دیاریکراو", "batAura", 146, 64)
makeCard("Auto Duel", "لە تەنیشتی دەمێنێتەوە", "autoDuel", 280, 64, duelToggle)
makeCard("Range Auto Win", "داش، سپام، گەڕانەوە", "rangeAutoWin", 12, 126, rangeToggle)
makeCard("Spin Paid x📸", "لە دەور دەسوڕێتەوە و لە پشتەوە", "spinPaid", 146, 126, spinToggle)
makeCard("FPS Boost", "یاری خێراتر دەکات", "fpsBoost", 280, 126, function(on)
    if on then fpsOn() else fpsOff() end
end)

-- پانێڵی کۆد
local codePanel = Instance.new("Frame")
codePanel.Size = UDim2.fromOffset(396, 58)
codePanel.Position = UDim2.fromOffset(12, 188)
codePanel.BackgroundColor3 = Color3.fromRGB(22, 19, 30)
codePanel.BorderSizePixel = 0
codePanel.Parent = menu

local cpc = Instance.new("UICorner")
cpc.CornerRadius = UDim.new(0, 12)
cpc.Parent = codePanel

local cpTitle = Instance.new("TextLabel")
cpTitle.Size = UDim2.fromOffset(120, 12)
cpTitle.Position = UDim2.fromOffset(10, 4)
cpTitle.BackgroundTransparency = 1
cpTitle.Font = Enum.Font.GothamMedium
cpTitle.TextSize = 9
cpTitle.TextXAlignment = Enum.TextXAlignment.Left
cpTitle.TextColor3 = Color3.fromRGB(130, 122, 150)
cpTitle.Text = "دوایین کۆد"
cpTitle.Parent = codePanel

CodeStatus = Instance.new("TextLabel")
CodeStatus.Size = UDim2.fromOffset(160, 12)
CodeStatus.Position = UDim2.new(1, -170, 0, 4)
CodeStatus.BackgroundTransparency = 1
CodeStatus.Font = Enum.Font.GothamMedium
CodeStatus.TextSize = 9
CodeStatus.TextXAlignment = Enum.TextXAlignment.Right
CodeStatus.TextColor3 = Color3.fromRGB(120, 190, 140)
CodeStatus.Text = "چاوەڕێی کۆدە"
CodeStatus.Parent = codePanel

CodeLbl = Instance.new("TextLabel")
CodeLbl.Size = UDim2.fromOffset(260, 18)
CodeLbl.Position = UDim2.fromOffset(10, 17)
CodeLbl.BackgroundTransparency = 1
CodeLbl.Font = Enum.Font.Code
CodeLbl.TextSize = 14
CodeLbl.TextXAlignment = Enum.TextXAlignment.Left
CodeLbl.TextColor3 = Color3.fromRGB(175, 135, 255)
CodeLbl.Text = "—"
CodeLbl.Parent = codePanel

ManualBox = Instance.new("TextBox")
ManualBox.Size = UDim2.fromOffset(310, 16)
ManualBox.Position = UDim2.fromOffset(10, 37)
ManualBox.BackgroundColor3 = Color3.fromRGB(35, 30, 46)
ManualBox.BorderSizePixel = 0
ManualBox.Font = Enum.Font.Code
ManualBox.TextSize = 11
ManualBox.PlaceholderText = "دەستی بنووسە..."
ManualBox.PlaceholderColor3 = Color3.fromRGB(110, 104, 128)
ManualBox.TextColor3 = Color3.fromRGB(230, 226, 245)
ManualBox.Text = ""
ManualBox.ClearTextOnFocus = false
ManualBox.Parent = codePanel

local mbc = Instance.new("UICorner")
mbc.CornerRadius = UDim.new(0, 5)
mbc.Parent = ManualBox

local sendBtn = Instance.new("TextButton")
sendBtn.Size = UDim2.fromOffset(62, 16)
sendBtn.Position = UDim2.new(1, -72, 0, 37)
sendBtn.BackgroundColor3 = Color3.fromRGB(70, 150, 95)
sendBtn.Font = Enum.Font.GothamBold
sendBtn.TextSize = 10
sendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
sendBtn.Text = "ناردن"
sendBtn.Parent = codePanel

local sbc = Instance.new("UICorner")
sbc.CornerRadius = UDim.new(0, 5)
sbc.Parent = sendBtn

sendBtn.MouseButton1Click:Connect(function()
    local txt = ManualBox.Text:gsub("%s", "")
    if txt ~= "" then
        if CodeLbl then CodeLbl.Text = txt end
        submitted[txt] = nil
        tryRedeem(txt)
    end
end)

CodeLbl.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        if setclipboard and codeBuffer ~= "" then
            pcall(setclipboard, codeBuffer)
            status("کۆپی کرا")
        end
    end
end)

-- پانێڵی دۆخی ئامانج
local duelPanel = Instance.new("Frame")
duelPanel.Size = UDim2.fromOffset(396, 34)
duelPanel.Position = UDim2.fromOffset(12, 252)
duelPanel.BackgroundColor3 = Color3.fromRGB(22, 19, 30)
duelPanel.BorderSizePixel = 0
duelPanel.Parent = menu

local dpc = Instance.new("UICorner")
dpc.CornerRadius = UDim.new(0, 10)
dpc.Parent = duelPanel

DuelStatus = Instance.new("TextLabel")
DuelStatus.Size = UDim2.new(1, -20, 1, 0)
DuelStatus.Position = UDim2.fromOffset(10, 0)
DuelStatus.BackgroundTransparency = 1
DuelStatus.Font = Enum.Font.GothamBold
DuelStatus.TextSize = 12
DuelStatus.TextXAlignment = Enum.TextXAlignment.Left
DuelStatus.TextColor3 = Color3.fromRGB(150, 200, 160)
DuelStatus.Text = "ئامانج: —"
DuelStatus.Parent = duelPanel

task.spawn(function()
    while task.wait(0.3) do
        if not DuelStatus then continue end
        local _, hrp = getChar()
        local thrp, name
        if autoTarget and autoTarget.Parent then
            thrp = autoTarget.Parent:FindFirstChild("HumanoidRootPart")
            name = autoTarget.DisplayName
        end
        if thrp and hrp then
            local d = math.floor((hrp.Position - thrp.Position).Magnitude)
            DuelStatus.Text = ("ئامانج: %s • مەودا %d م"):format(name, d)
            DuelStatus.TextColor3 = Color3.fromRGB(150, 220, 165)
        elseif inDuel then
            DuelStatus.Text = "دوێل چالاکە • ئامانج نەدۆزرا"
            DuelStatus.TextColor3 = Color3.fromRGB(230, 200, 120)
        else
            DuelStatus.Text = "ئامانج: —"
            DuelStatus.TextColor3 = Color3.fromRGB(150, 150, 170)
        end
    end
end)

-- سلایدەر
local rangeBox = Instance.new("Frame")
rangeBox.Size = UDim2.new(1, -24, 0, 42)
rangeBox.Position = UDim2.fromOffset(12, 292)
rangeBox.BackgroundColor3 = Color3.fromRGB(22, 19, 30)
rangeBox.BorderSizePixel = 0
rangeBox.Parent = menu

local rbc = Instance.new("UICorner")
rbc.CornerRadius = UDim.new(0, 10)
rbc.Parent = rangeBox

local rangeTitle = Instance.new("TextLabel")
rangeTitle.Size = UDim2.fromOffset(160, 16)
rangeTitle.Position = UDim2.fromOffset(12, 5)
rangeTitle.BackgroundTransparency = 1
rangeTitle.Font = Enum.Font.GothamBold
rangeTitle.TextSize = 11
rangeTitle.TextXAlignment = Enum.TextXAlignment.Left
rangeTitle.TextColor3 = Color3.fromRGB(220, 212, 240)
rangeTitle.Text = "Aura Range (مەتر)"
rangeTitle.Parent = rangeBox

local valueLbl = Instance.new("TextLabel")
valueLbl.Size = UDim2.fromOffset(70, 16)
valueLbl.Position = UDim2.new(1, -82, 0, 5)
valueLbl.BackgroundTransparency = 1
valueLbl.Font = Enum.Font.GothamBold
valueLbl.TextSize = 11
valueLbl.TextXAlignment = Enum.TextXAlignment.Right
valueLbl.TextColor3 = Color3.fromRGB(162, 122, 255)
valueLbl.Text = CONFIG.auraRange .. " م"
valueLbl.Parent = rangeBox

local slider = Instance.new("Frame")
slider.Size = UDim2.new(1, -24, 0, 9)
slider.Position = UDim2.new(0, 12, 1, -18)
slider.BackgroundColor3 = Color3.fromRGB(45, 40, 58)
slider.BorderSizePixel = 0
slider.Parent = rangeBox

local slc = Instance.new("UICorner")
slc.CornerRadius = UDim.new(1, 0)
slc.Parent = slider

local fill = Instance.new("Frame")
fill.Size = UDim2.fromScale((CONFIG.auraRange - AURA_MIN) / (AURA_MAX - AURA_MIN), 1)
fill.BackgroundColor3 = Color3.fromRGB(148, 88, 255)
fill.BorderSizePixel = 0
fill.Parent = slider

local flc = Instance.new("UICorner")
flc.CornerRadius = UDim.new(1, 0)
flc.Parent = fill

local handle = Instance.new("Frame")
handle.Size = UDim2.fromOffset(15, 15)
handle.AnchorPoint = Vector2.new(0.5, 0.5)
handle.Position = UDim2.new(fill.Size.X.Scale, 0, 0.5, 0)
handle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
handle.BorderSizePixel = 0
handle.Parent = slider

local hdc = Instance.new("UICorner")
hdc.CornerRadius = UDim.new(1, 0)
hdc.Parent = handle

local function setRange(alpha)
    alpha = math.clamp(alpha, 0, 1)
    local val = math.floor(AURA_MIN + alpha * (AURA_MAX - AURA_MIN) + 0.5)
    CONFIG.auraRange = val
    fill.Size = UDim2.fromScale(alpha, 1)
    handle.Position = UDim2.new(alpha, 0, 0.5, 0)
    valueLbl.Text = val .. " م"
end

local sliding = false

slider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        sliding = true
        setRange((input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not sliding then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
    setRange((input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X)
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        sliding = false
    end
end)

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -24, 0, 16)
footer.Position = UDim2.fromOffset(12, 340)
footer.BackgroundTransparency = 1
footer.Font = Enum.Font.GothamMedium
footer.TextSize = 10
footer.TextXAlignment = Enum.TextXAlignment.Left
footer.TextColor3 = Color3.fromRGB(118, 110, 138)
footer.Text = "obito dev  •  obeto dex"
footer.Parent = menu

-- ============ ڕاکێشان ============
local function makeDraggable(obj, handleObj, onTap)
    local dragging, startPos, startInput, moved = false, nil, nil, false

    handleObj.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            startInput = input.Position
            startPos = obj.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then return end

        local delta = input.Position - startInput
        if delta.Magnitude > 6 then moved = true end

        obj.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end)

    UserInputService.InputEnded:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            if not moved and onTap then onTap() end
        end
    end)
end

local function toggleMenu()
    menu.Visible = not menu.Visible
    if menu.Visible then
        menu.Size = UDim2.fromOffset(390, 346)
        TweenService:Create(menu, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(420, 366)
        }):Play()
    end
end

makeDraggable(openBtn, openBtn, toggleMenu)
makeDraggable(menu, header, nil)

closeBtn.MouseButton1Click:Connect(function() menu.Visible = false end)
closeBtn.MouseEnter:Connect(function() closeBtn.BackgroundColor3 = Color3.fromRGB(205, 60, 72) end)
closeBtn.MouseLeave:Connect(function() closeBtn.BackgroundColor3 = Color3.fromRGB(40, 30, 60) end)

toast("obeto dex v6.1 لۆد بوو")
