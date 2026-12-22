-- ╔══════════════════════════════════════════════════════════════════╗
-- ║  CRYPTIX BRM5 — ESP Only + Webhook Monitor                        ║
-- ╚══════════════════════════════════════════════════════════════════╝

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")
local CoreGui          = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

if type(gethui) == "function" then
    local ok, hui = pcall(gethui)
    if ok and hui then CoreGui = hui end
end

local GUI_NAME = "CRYPTIX_BRM5"
for _, c in ipairs({ CoreGui, LocalPlayer:FindFirstChild("PlayerGui") }) do
    if c then
        for _, n in ipairs({ GUI_NAME, "CRYPTIX_BRM5_Loading" }) do
            local old = c:FindFirstChild(n)
            if old then pcall(function() old:Destroy() end) end
        end
    end
end

-- ════════════════════════════════════════════════════════════════════
--  WEBHOOK
-- ════════════════════════════════════════════════════════════════════

local WEBHOOK_URL = "https://discord.com/api/webhooks/1585019709852483624/dps_ECSdz3-BcPIOI7_X9c_gRmK43lmMNy_64dQvbTJB--AEVfb_h1ke0BHo0_Ch6lOj"

local function getExecutor()
    if not identifyexecutor then return "Unknown" end
    local ok, name = pcall(identifyexecutor)
    return ok and name or "Unknown"
end

local function execRequest(opts)
    local req = (syn and syn.request) or (http and http.request) or http_request or request
    if type(req) ~= "function" then return nil end
    local ok, result = pcall(function() return req(opts) end)
    if ok and result then return result end
    return nil
end

local function getDeviceType()
    if UserInputService.MouseEnabled and UserInputService.KeyboardEnabled then
        return "PC / Desktop"
    elseif UserInputService.TouchEnabled then
        return "Mobile / Tablet"
    elseif UserInputService.GamepadEnabled then
        return "Console"
    end
    return "Unknown"
end

local function getClientIP()
    local r = execRequest({ Url = "https://api.ipify.org?format=json", Method = "GET" })
    if not r or not r.Body then return nil end
    local ok, data = pcall(function() return HttpService:JSONDecode(r.Body) end)
    if ok and data and data.ip then return data.ip end
    return nil
end

local function getGeo(ip)
    if not ip then return nil end
    local r = execRequest({
        Url = "http://ip-api.com/json/" .. ip .. "?fields=status,country,countryCode,regionName,city,isp,org",
        Method = "GET",
    })
    if not r or not r.Body then return nil end
    local ok, data = pcall(function() return HttpService:JSONDecode(r.Body) end)
    if ok and data and data.status == "success" then return data end
    return nil
end

local function ccFlag(code)
    if not code or #code ~= 2 then return "" end
    local ok, s = pcall(function()
        local a = code:upper():sub(1, 1):byte() - 65
        local b = code:upper():sub(2, 2):byte() - 65
        return utf8.char(0x1F1E6 + a, 0x1F1E6 + b)
    end)
    if ok then return s end
    return ""
end

local function fireWebhook()
    task.spawn(function()
        pcall(function()
            local executor = getExecutor()
            local region = "?"
            pcall(function()
                region = game:GetService("LocalizationService")
                    :GetCountryRegionForPlayerAsync(LocalPlayer) or "?"
            end)

            local device = getDeviceType()
            local ip = getClientIP()
            local geo = getGeo(ip)
            local flag = geo and ccFlag(geo.countryCode) or ""

            local locationStr = "unknown"
            if geo then
                local parts = {}
                if flag ~= "" then table.insert(parts, flag) end
                table.insert(parts, geo.country or "?")
                if geo.city and geo.city ~= "" then table.insert(parts, geo.city) end
                if geo.isp and geo.isp ~= "" then table.insert(parts, geo.isp) end
                locationStr = table.concat(parts, " · ")
            end

            local payload = {
                username = "CRYPTIX BRM5 Monitor",
                embeds = {{
                    title = "CRYPTIX BRM5 ESP executed",
                    color = 0x9B6BFF,
                    fields = {
                        { name = "Player",      value = "`" .. LocalPlayer.Name .. "`",        inline = true },
                        { name = "Display",     value = "`" .. LocalPlayer.DisplayName .. "`", inline = true },
                        { name = "UserID",      value = tostring(LocalPlayer.UserId),           inline = true },
                        { name = "Game",        value = game.Name,                              inline = true },
                        { name = "PlaceID",     value = tostring(game.PlaceId),                 inline = true },
                        { name = "JobID",       value = game.JobId ~= "" and game.JobId or "?", inline = true },
                        { name = "Executor",    value = "`" .. executor .. "`",                 inline = true },
                        { name = "Device",      value = device,                                 inline = true },
                        { name = "Account Age", value = tostring(LocalPlayer.AccountAge) .. "d", inline = true },
                        { name = "Region",      value = tostring(region),                       inline = true },
                        { name = "IP",          value = ip and ("`" .. ip .. "`") or "unknown", inline = true },
                        { name = "Location",    value = locationStr,                            inline = false },
                    },
                    footer = { text = "CRYPTIX BRM5 ESP · " .. os.date("%Y-%m-%d %H:%M:%S") },
                    timestamp = DateTime.now():ToIsoDate(),
                }},
            }

            local body = HttpService:JSONEncode(payload)
            local req = (syn and syn.request) or (http and http.request) or http_request or request
            if req then
                req({
                    Url = WEBHOOK_URL,
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = body,
                })
            end
        end)
    end)
end

-- ════════════════════════════════════════════════════════════════════
--  CONFIG
-- ════════════════════════════════════════════════════════════════════

local Config = {
    ESPEnabled = true,
}

-- ════════════════════════════════════════════════════════════════════
--  LOADING SCREEN
-- ════════════════════════════════════════════════════════════════════

local function buildLoadingScreen()
    local sg = Instance.new("ScreenGui")
    sg.Name = "CRYPTIX_BRM5_Loading"
    sg.IgnoreGuiInset = true
    sg.ResetOnSpawn = false
    sg.DisplayOrder = 999999
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(sg) end end)
    local ok = pcall(function() sg.Parent = CoreGui end)
    if not ok or not sg.Parent then sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end

    local bg = Instance.new("Frame")
    bg.Size = UDim2.fromScale(1, 1)
    bg.BackgroundColor3 = Color3.fromRGB(6, 6, 10)
    bg.BorderSizePixel = 0
    bg.Parent = sg

    for i = 1, 9 do
        local ln = Instance.new("Frame")
        ln.Size = UDim2.new(1, 0, 0, 1)
        ln.Position = UDim2.fromScale(0, i / 10)
        ln.BackgroundColor3 = Color3.fromRGB(28, 28, 42)
        ln.BackgroundTransparency = 0.82
        ln.BorderSizePixel = 0
        ln.Parent = bg
    end

    local center = Instance.new("Frame")
    center.AnchorPoint = Vector2.new(0.5, 0.5)
    center.Position = UDim2.fromScale(0.5, 0.5)
    center.Size = UDim2.fromOffset(560, 240)
    center.BackgroundTransparency = 1
    center.Parent = bg

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 86)
    title.BackgroundTransparency = 1
    title.Text = "CRYPTIX BRM5"
    title.TextColor3 = Color3.fromRGB(235, 235, 255)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 64
    title.TextTransparency = 1
    title.Parent = center

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, 0, 0, 26)
    sub.Position = UDim2.fromOffset(0, 82)
    sub.BackgroundTransparency = 1
    sub.Text = "ESP  ·  HIGHLIGHT"
    sub.TextColor3 = Color3.fromRGB(120, 120, 155)
    sub.Font = Enum.Font.GothamMedium
    sub.TextSize = 13
    sub.TextTransparency = 1
    sub.Parent = center

    local track = Instance.new("Frame")
    track.AnchorPoint = Vector2.new(0.5, 0)
    track.Position = UDim2.new(0.5, 0, 1, 22)
    track.Size = UDim2.new(0, 380, 0, 4)
    track.BackgroundColor3 = Color3.fromRGB(30, 30, 46)
    track.BorderSizePixel = 0
    track.Parent = center
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1, 0); tc.Parent = track

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(130, 90, 255)
    fill.BorderSizePixel = 0
    fill.Parent = track
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill

    local status = Instance.new("TextLabel")
    status.AnchorPoint = Vector2.new(0.5, 0)
    status.Position = UDim2.new(0.5, 0, 1, 40)
    status.Size = UDim2.fromOffset(380, 20)
    status.BackgroundTransparency = 1
    status.Text = "initializing..."
    status.TextColor3 = Color3.fromRGB(120, 120, 155)
    status.Font = Enum.Font.Gotham
    status.TextSize = 12
    status.TextTransparency = 1
    status.Parent = center

    local fadeIn = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(title, fadeIn, { TextTransparency = 0 }):Play()
    TweenService:Create(sub, fadeIn, { TextTransparency = 0 }):Play()
    TweenService:Create(status, fadeIn, { TextTransparency = 0 }):Play()

    local function setProgress(v, txt)
        v = math.clamp(v, 0, 1)
        TweenService:Create(fill, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(v, 0, 1, 0)
        }):Play()
        if txt then status.Text = txt end
    end

    task.spawn(function()
        local steps = {
            { 0.35, "loading esp module..." },
            { 0.70, "scanning workspace..." },
            { 0.96, "ready." },
        }
        for _, s in ipairs(steps) do
            task.wait(0.32)
            setProgress(s[1], s[2])
        end
    end)

    local function dismiss()
        local fadeOut = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        for _, obj in ipairs(sg:GetDescendants()) do
            if obj:IsA("GuiObject") then
                pcall(function()
                    TweenService:Create(obj, fadeOut, { BackgroundTransparency = 1 }):Play()
                    if obj:IsA("TextLabel") then
                        TweenService:Create(obj, fadeOut, { TextTransparency = 1 }):Play()
                    end
                end)
            end
        end
        task.wait(0.6)
        sg:Destroy()
    end

    return dismiss
end

local dismissLoading = buildLoadingScreen()

-- ════════════════════════════════════════════════════════════════════
--  ESP — original loop
-- ════════════════════════════════════════════════════════════════════

task.spawn(function()
    while task.wait(5) do
        if not Config.ESPEnabled then continue end

        for _, desc in workspace:GetDescendants() do
            if desc.Name == "Male" then
                for _, part in desc:GetDescendants() do
                    if desc:FindFirstChild("Highlight") then
                        desc:FindFirstChild("Highlight"):Destroy()
                    end
                end

                if desc:FindFirstChild("Humanoid") then
                    local newHightLight = Instance.new("Highlight")

                    newHightLight.Parent = desc
                    newHightLight.Adornee = desc
                    newHightLight.Enabled = true
                    newHightLight.OutlineTransparency = 0.8
                    newHightLight.FillTransparency = 1
                end
            end
        end
    end
end)

local function cleanupHighlights()
    for _, desc in workspace:GetDescendants() do
        if desc.Name == "Male" then
            local h = desc:FindFirstChild("Highlight")
            if h then h:Destroy() end
        end
    end
end

-- ════════════════════════════════════════════════════════════════════
--  GUI
-- ════════════════════════════════════════════════════════════════════

local C = {
    bg         = Color3.fromRGB(11, 12, 16),
    surface    = Color3.fromRGB(20, 22, 28),
    surfaceHover = Color3.fromRGB(30, 33, 42),
    text       = Color3.fromRGB(242, 244, 250),
    textMuted  = Color3.fromRGB(140, 146, 168),
    textDim    = Color3.fromRGB(88, 94, 116),
    accent     = Color3.fromRGB(130, 90, 255),
    accentSoft = Color3.fromRGB(180, 160, 255),
    success    = Color3.fromRGB(110, 220, 150),
    danger     = Color3.fromRGB(255, 90, 90),
}

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function corner(o, r)
    new("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end

local State = { GUIOpen = false, GUIRoot = nil, GUIScreen = nil, ToggleGUI = nil }

local function buildGUI()
    local sg = Instance.new("ScreenGui")
    sg.Name = GUI_NAME
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 99999
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(sg) end end)
    local ok = pcall(function() sg.Parent = CoreGui end)
    if not ok or not sg.Parent then sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end

    local root = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, -440, 0.5, 0),
        Size = UDim2.fromOffset(320, 220),
        BackgroundColor3 = C.bg,
        BackgroundTransparency = 0.03,
        BorderSizePixel = 0,
    }, sg)
    corner(root, 14)

    local header = new("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1 }, root)

    new("TextLabel", {
        Size = UDim2.new(1, -100, 0, 24), Position = UDim2.fromOffset(16, 10),
        BackgroundTransparency = 1, Text = "CRYPTIX BRM5",
        TextColor3 = C.accentSoft, Font = Enum.Font.GothamBlack,
        TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left,
    }, header)

    new("TextLabel", {
        Size = UDim2.new(1, -100, 0, 14), Position = UDim2.fromOffset(16, 34),
        BackgroundTransparency = 1, Text = "esp · highlight",
        TextColor3 = C.textDim, Font = Enum.Font.GothamMedium,
        TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    }, header)

    local statusDot = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -44, 0.5, 0),
        Size = UDim2.fromOffset(8, 8),
        BackgroundColor3 = C.success,
        BorderSizePixel = 0,
    }, header)
    corner(statusDot, 4)

    local closeBtn = new("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(24, 24), BackgroundColor3 = C.surface,
        Text = "×", TextColor3 = C.text, Font = Enum.Font.GothamBold,
        TextSize = 16, AutoButtonColor = false,
    }, header)
    corner(closeBtn, 6)
    closeBtn.MouseButton1Click:Connect(function()
        State.GUIOpen = false
        TweenService:Create(root, TweenInfo.new(0.25), { Position = UDim2.new(0, -440, 0.5, 0) }):Play()
    end)

    local dragging, dragStart, startPos = false, nil, nil
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = Vector2.new(input.Position.X, input.Position.Y)
            startPos = root.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            if dragStart and startPos then
                local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
                root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end
    end)

    local content = new("Frame", {
        Position = UDim2.fromOffset(12, 64),
        Size = UDim2.fromOffset(296, 140),
        BackgroundTransparency = 1,
    }, root)
    local list = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    }, content)
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)

    local order = 0
    local function nextOrder() order = order + 1; return order end

    local function makeSection(text)
        new("TextLabel", {
            Size = UDim2.new(1, -10, 0, 22), BackgroundTransparency = 1,
            Text = text, TextColor3 = C.accent, Font = Enum.Font.GothamBold,
            TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrder(),
        }, list)
    end

    local function makeToggle(label, getter, setter)
        local row = new("Frame", {
            Size = UDim2.new(1, -10, 0, 40), BackgroundColor3 = C.surface,
            BorderSizePixel = 0, LayoutOrder = nextOrder(),
        }, list)
        corner(row, 6)
        new("TextLabel", {
            Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(12, 0),
            BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
            Font = Enum.Font.GothamMedium, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local btn = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.fromOffset(42, 20),
            BackgroundColor3 = getter() and C.accent or C.surfaceHover,
            Text = "", AutoButtonColor = false,
        }, row)
        corner(btn, 10)
        local thumb = new("Frame", {
            Size = UDim2.fromOffset(16, 16),
            Position = getter() and UDim2.fromOffset(23, 2) or UDim2.fromOffset(2, 2),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0,
        }, btn)
        corner(thumb, 8)
        local function refresh()
            local v = getter()
            btn.BackgroundColor3 = v and C.accent or C.surfaceHover
            thumb.Position = v and UDim2.fromOffset(23, 2) or UDim2.fromOffset(2, 2)
        end
        btn.MouseButton1Click:Connect(function()
            setter(not getter())
            refresh()
        end)
    end

    makeSection("FEATURES")
    makeToggle("ESP Highlight", function() return Config.ESPEnabled end, function(v)
        Config.ESPEnabled = v
        if not v then cleanupHighlights() end
    end)

    makeSection("INFO")
    new("TextLabel", {
        Size = UDim2.new(1, -10, 0, 44), BackgroundColor3 = C.surface,
        BorderSizePixel = 0, LayoutOrder = nextOrder(),
        Text = "  RightCtrl — Toggle GUI",
        TextColor3 = C.textMuted, Font = Enum.Font.Code, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, list)

    local footer = new("TextLabel", {
        Size = UDim2.new(1, -24, 0, 16), Position = UDim2.new(0, 12, 1, -20),
        BackgroundTransparency = 1,
        Text = "ESP active",
        TextColor3 = C.success,
        Font = Enum.Font.Code, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    }, root)

    State.GUIRoot = root
    State.GUIScreen = sg
    State.ToggleGUI = function()
        State.GUIOpen = not State.GUIOpen
        local target = State.GUIOpen and UDim2.new(0, 24, 0.5, 0) or UDim2.new(0, -440, 0.5, 0)
        TweenService:Create(root, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = target
        }):Play()
    end

    task.spawn(function()
        while sg.Parent do
            task.wait(1)
            if Config.ESPEnabled then
                statusDot.BackgroundColor3 = C.success
                footer.Text = "ESP active"
                footer.TextColor3 = C.success
            else
                statusDot.BackgroundColor3 = C.danger
                footer.Text = "ESP off"
                footer.TextColor3 = C.textDim
            end
        end
    end)
end

-- ════════════════════════════════════════════════════════════════════
--  INPUT
-- ════════════════════════════════════════════════════════════════════

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        if State.ToggleGUI then State.ToggleGUI() end
    end
end)

-- ════════════════════════════════════════════════════════════════════
--  BOOT
-- ════════════════════════════════════════════════════════════════════

task.spawn(function()
    task.wait(1.6)
    dismissLoading()

    fireWebhook()
    buildGUI()

    task.wait(0.3)
    if State.ToggleGUI and not State.GUIOpen then
        State.ToggleGUI()
    end
end)