-- ============================================================
-- MOQ 全功能全服同步版（完整语法修复）
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local LocalizationService = game:GetService("LocalizationService")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local HttpService = game:GetService("HttpService")

local plr = Players.LocalPlayer
local pg = plr:WaitForChild("PlayerGui")

-- Supabase 配置
local SUPA_URL = "https://pzaztfmnmxyjaofjixnf.supabase.co"
local SUPA_KEY = "sb_publishable_XfmWX_bdRp7UDjhmO9ZTbA_psOChCcQ"
local SUPA_TABLES = { "users", "moq", "whitelist", "profiles" }
local SUPA_UID_COLS = { "uid", "user_id", "id" }

for _, n in ipairs({"MOQDock","MOQ_NDS_Dock","MOQCloseConfirm","MOQ_GlassError","MOQFloat"}) do
    local o = pg:FindFirstChild(n)
    if o then o:Destroy() end
end
local oldBlur = Lighting:FindFirstChild("MOQ_Blur")
if oldBlur then oldBlur:Destroy() end

local function notify(text)
    pcall(function()
        StarterGui:SetCore("SendNotification", { Title = "MOQ", Text = tostring(text), Duration = 1.6 })
    end)
end

local function showGlassError(title, sub, detail)
    local old = pg:FindFirstChild("MOQ_GlassError")
    if old then old:Destroy() end
    local ob = Lighting:FindFirstChild("MOQ_Blur")
    if ob then ob:Destroy() end

    local blur = Instance.new("BlurEffect")
    blur.Name = "MOQ_Blur"
    blur.Size = 16
    blur.Parent = Lighting

    local gui = Instance.new("ScreenGui")
    gui.Name = "MOQ_GlassError"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999998
    gui.Parent = pg

    local bg = Instance.new("Frame")
    bg.Size = UDim2.fromScale(1, 1)
    bg.BackgroundColor3 = Color3.new(0, 0, 0)
    bg.BackgroundTransparency = 0.42
    bg.BorderSizePixel = 0
    bg.Active = true
    bg.Parent = gui

    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.Size = UDim2.fromOffset(350, 236)
    card.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
    card.BackgroundTransparency = 0.12
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.Parent = bg

    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 26)
    cc.Parent = card

    local cs = Instance.new("UIStroke")
    cs.Color = Color3.new(1, 1, 1)
    cs.Transparency = 0.65
    cs.Thickness = 1.5
    cs.Parent = card

    local tl = Instance.new("TextLabel")
    tl.BackgroundTransparency = 1
    tl.Position = UDim2.fromOffset(20, 16)
    tl.Size = UDim2.new(1, -40, 0, 26)
    tl.Text = title or "MOQ 运行异常"
    tl.TextColor3 = Color3.new(1, 1, 1)
    tl.TextSize = 18
    tl.Font = Enum.Font.GothamBold
    tl.TextXAlignment = Enum.TextXAlignment.Left
    tl.Parent = card

    local sl = Instance.new("TextLabel")
    sl.BackgroundTransparency = 1
    sl.Position = UDim2.fromOffset(20, 44)
    sl.Size = UDim2.new(1, -40, 0, 20)
    sl.Text = sub or "脚本遇到错误"
    sl.TextColor3 = Color3.fromRGB(190, 198, 212)
    sl.TextSize = 12
    sl.Font = Enum.Font.Gotham
    sl.TextXAlignment = Enum.TextXAlignment.Left
    sl.Parent = card

    local box = Instance.new("Frame")
    box.Position = UDim2.fromOffset(20, 74)
    box.Size = UDim2.new(1, -40, 0, 100)
    box.BackgroundColor3 = Color3.fromRGB(10, 13, 20)
    box.BackgroundTransparency = 0.25
    box.BorderSizePixel = 0
    box.Parent = card

    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 12)
    bc.Parent = box

    local dt = Instance.new("TextLabel")
    dt.BackgroundTransparency = 1
    dt.Position = UDim2.fromOffset(8, 6)
    dt.Size = UDim2.new(1, -16, 1, -12)
    dt.Text = string.sub(tostring(detail or "未知错误"), 1, 700)
    dt.TextColor3 = Color3.fromRGB(255, 170, 180)
    dt.TextSize = 11
    dt.Font = Enum.Font.Code
    dt.TextWrapped = true
    dt.TextXAlignment = Enum.TextXAlignment.Left
    dt.TextYAlignment = Enum.TextYAlignment.Top
    dt.Parent = box

    local btn = Instance.new("TextButton")
    btn.Position = UDim2.fromOffset(20, 190)
    btn.Size = UDim2.new(1, -40, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(150, 45, 45)
    btn.BorderSizePixel = 0
    btn.Text = "关闭"
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold
    btn.AutoButtonColor = false
    btn.Active = true
    btn.Parent = card

    local btnC = Instance.new("UICorner")
    btnC.CornerRadius = UDim.new(0, 12)
    btnC.Parent = btn

    btn.MouseButton1Click:Connect(function()
        if blur.Parent then blur:Destroy() end
        if gui.Parent then gui:Destroy() end
    end)
end

local S = {
    moqStarted = false,
    verified = false,
    closed = false,

    driveSpeed = 30,
    currentSpeed = 30,
    turnIntervalSec = 12,
    turnAngleDeg = 15,
    turnDurationSec = 1,
    turnPulseMs = 20,
    forwardDir = true,
    turnRight = true,
    autoTurn = true,
    smartSpeed = true,
    ufoCompat = true,
    smartAvoid = true,
    autoSweep = true,
    boostAmount = 20,
    boostDuration = 2,
    boostTimer = 0,
    cycleTimer = 0,
    isTurning = false,
    turnPhaseRemaining = 0,
    driving = false,
    goClicked = false,

    lastSweep = 0,
    lastRayCheck = 0,
    rayAvoidSteer = 0,
    rayAvoidThrottleScale = 1,

    cachedRoot = nil,
    cachedSeat = nil,
    cachedModel = nil,
    cachedConstraints = nil,

    cachedKeys = {},
    cachedGuiButtons = {},
    lastGuiScan = 0,

    playerFly = false,
    playerFlySpeed = 80,
    pfPart = nil,
    pfTarget = Vector3.zero,
    pfRot = nil,
    pfBV = nil,
    pfBG = nil,
    pfUpHeld = false,
    pfDownHeld = false,
    pfSaved = {},

    teleActive = false,
    teleSpeed = 80,
    teleTarget = Vector3.zero,
    telePart = nil,
    teleRot = nil,
    teleBV = nil,
    teleBG = nil,
    teleUpHeld = false,
    teleDownHeld = false,
    lastJumpRequest = 0,

    infHealth = false,
    noclip = false,

    autoChat = false,
    chatText = "MOQ 自动发言",
    chatInterval = 5,
    lastChat = 0,

    timePaused = false,
    savedClockTime = 14,

    aimbotEnabled = false,
    aimRange = 120,
    aimSpeed = 0.25,

    esp1 = false,
    esp2 = false,
    espFolder = nil,
    espHl = {},
    espBox = {},

    bhOn = false,
    bhRadius = 14,
    bhSize = 4,
    bhSpeed = 2,
    bhPull = true,
    bhPullForce = 180,
    bhAngle = 0,
    bhFolder = nil,
    lastBhPull = 0,
    bhSaved = nil,
    bhOtherBodies = {},
}

local CN = {}
local HB = {}
local CSRef = nil
local PF1, PF2, TC1, TC2

local playerModule, controls
pcall(function()
    local ps = plr:WaitForChild("PlayerScripts", 5)
    if ps then
        local pm = ps:WaitForChild("PlayerModule", 5)
        if pm then
            playerModule = require(pm)
            if playerModule and playerModule.GetControls then
                controls = playerModule:GetControls()
            end
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    S.lastJumpRequest = os.clock()
end)

local function getChar()
    return plr.Character
end

local function getHum()
    local c = getChar()
    if c then return c:FindFirstChildOfClass("Humanoid") end
    return nil
end

local function getRoot()
    local c = getChar()
    if c then return c:FindFirstChild("HumanoidRootPart") end
    return nil
end

local function getSeat()
    local h = getHum()
    if h then return h.SeatPart end
    return nil
end

local function getVehicle()
    local seat = getSeat()
    if not seat then
        S.cachedRoot = nil
        S.cachedSeat = nil
        S.cachedModel = nil
        S.cachedConstraints = nil
        return nil, nil, nil
    end

    if S.cachedSeat == seat and S.cachedRoot and S.cachedRoot.Parent then
        return S.cachedRoot, seat, S.cachedModel
    end

    local model = seat:FindFirstAncestorOfClass("Model") or seat
    local root = model.PrimaryPart
        or model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChildWhichIsA("BasePart")
        or seat

    S.cachedSeat = seat
    S.cachedModel = model
    S.cachedRoot = root

    local cons = { linear = {}, bodyV = {}, bodyG = {}, alignO = {} }
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("LinearVelocity") then
            table.insert(cons.linear, d)
        elseif d:IsA("BodyVelocity") then
            table.insert(cons.bodyV, d)
        elseif d:IsA("BodyGyro") then
            table.insert(cons.bodyG, d)
        elseif d:IsA("AlignOrientation") then
            table.insert(cons.alignO, d)
        end
    end
    S.cachedConstraints = cons

    pcall(function()
        if root:CanSetNetworkOwnership() then
            root:SetNetworkOwner(plr)
        end
    end)

    return root, seat, model
end

local function supabaseGet(url)
    local headers = {
        ["apikey"] = SUPA_KEY,
        ["Authorization"] = "Bearer " .. SUPA_KEY,
        ["Accept"] = "application/json",
    }
    local ok, res = pcall(function()
        if type(request) == "function" then
            return request({ Url = url, Method = "GET", Headers = headers })
        elseif type(http_request) == "function" then
            return http_request({ Url = url, Method = "GET", Headers = headers })
        elseif type(syn) == "table" and type(syn.request) == "function" then
            return syn.request({ Url = url, Method = "GET", Headers = headers })
        elseif type(http) == "table" and type(http.request) == "function" then
            return http.request({ Url = url, Method = "GET", Headers = headers })
        else
            error("当前执行器缺少自定义请求函数")
        end
    end)
    if not ok or type(res) ~= "table" then
        return nil, 0, tostring(res)
    end
    return res.Body, tonumber(res.StatusCode) or 0, nil
end

local function validateMoqRow(row)
    if type(row) ~= "table" then
        return false, "数据库行格式异常"
    end
    local moqKey, moqVal = nil, nil
    for k, v in pairs(row) do
        if tostring(k):lower():find("moq", 1, true) then
            moqKey = tostring(k)
            moqVal = v
            break
        end
    end
    if not moqKey then
        return false, "该真实UID记录中未找到moq字段"
    end
    if moqVal == nil then
        return false, "moq字段为空"
    end
    local sv = tostring(moqVal)
    local low = sv:lower()
    if sv == "" or low == "nil" or low == "null" or low == "false"
        or low == "0" or low == "moq" or low == "none" or low == "no" then
        return false, "检测到占位/伪造moq值，必须不是moq/false/空"
    end
    if type(moqVal) == "boolean" and moqVal == false then
        return false, "moq授权为false"
    end
    if type(moqVal) == "number" and moqVal <= 0 then
        return false, "moq数值无效"
    end
    return true, "通过"
end

local function verifySupabase(cb)
    local uid = tostring(plr.UserId)
    local lastErr = "Supabase 未返回有效数据"

    for _, tb in ipairs(SUPA_TABLES) do
        for _, col in ipairs(SUPA_UID_COLS) do
            local url = string.format("%s/rest/v1/%s?%s=eq.%s&select=*", SUPA_URL, tb, col, uid)
            local body, code, err = supabaseGet(url)
            if not body then
                lastErr = "请求失败: " .. tostring(err)
            elseif code == 200 and #body >= 2 then
                local okD, data = pcall(function()
                    return HttpService:JSONDecode(body)
                end)
                if okD and type(data) == "table" and #data > 0 then
                    local okR, msgR = validateMoqRow(data[1])
                    if not okR then
                        return cb(false, "真实UID已找到，但" .. msgR)
                    end
                    S.verified = true
                    return cb(true, "Supabase 真实UID与MOQ值校验通过")
                else
                    lastErr = "未找到真实UID: " .. uid
                end
            else
                lastErr = "HTTP " .. tostring(code) .. " / 表或字段不匹配"
            end
        end
    end

    return cb(false, lastErr)
end

local function getNativeMoveInput()
    local x, z = 0, 0
    local vy = 0

    if controls then
        local ok, v = pcall(function()
            return controls:GetMoveVector()
        end)
        if ok and typeof(v) == "Vector3" then
            x = v.X
            z = v.Z
        end
    end

    local kx, kz = 0, 0
    if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then kz -= 1 end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then kz += 1 end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then kx -= 1 end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then kx += 1 end
    if math.abs(x) < 0.05 and math.abs(z) < 0.05 and (kx ~= 0 or kz ~= 0) then
        x, z = kx, kz
    end

    local st = getSeat()
    if st and st:IsA("VehicleSeat") then
        if math.abs(x) < 0.05 and math.abs(st.SteerFloat) > 0.05 then
            x = st.SteerFloat
        end
        if math.abs(z) < 0.05 and math.abs(st.ThrottleFloat) > 0.05 then
            z = -st.ThrottleFloat
        end
    end

    local worldMove = Vector3.zero
    local hum = getHum()
    local usedWorld = false
    if math.abs(x) < 0.05 and math.abs(z) < 0.05 and hum then
        local md = hum.MoveDirection
        if md and md.Magnitude > 0.05 then
            worldMove = Vector3.new(md.X, 0, md.Z)
            usedWorld = true
        end
    end

    if not usedWorld and (math.abs(x) > 0.05 or math.abs(z) > 0.05) then
        local cam = workspace.CurrentCamera
        if cam then
            worldMove = cam.CFrame:VectorToWorldSpace(Vector3.new(x, 0, z))
            worldMove = Vector3.new(worldMove.X, 0, worldMove.Z)
        else
            worldMove = Vector3.new(x, 0, z)
        end
    end

    if UserInputService:IsKeyDown(Enum.KeyCode.Space)
        or UserInputService:IsKeyDown(Enum.KeyCode.E)
        or (hum and hum.Jump)
        or (os.clock() - S.lastJumpRequest < 0.25)
        or S.teleUpHeld or S.pfUpHeld then
        vy += 1
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
        or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
        or UserInputService:IsKeyDown(Enum.KeyCode.Q)
        or UserInputService:IsKeyDown(Enum.KeyCode.C)
        or S.teleDownHeld or S.pfDownHeld then
        vy -= 1
    end

    return worldMove, vy
end

-- 全服可见：角色部件发光/黑洞化
local function saveAndStyleChar(style)
    local c = getChar()
    if not c then return end
    if not S.pfSaved then S.pfSaved = {} end

    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
            if not S.pfSaved[p] then
                S.pfSaved[p] = {
                    Size = p.Size,
                    Color = p.Color,
                    Material = p.Material,
                    Transparency = p.Transparency,
                    CanCollide = p.CanCollide,
                    Shape = p:IsA("Part") and p.Shape or nil,
                }
            end
            if style == "fly" then
                pcall(function()
                    p.Color = Color3.fromRGB(120, 220, 255)
                    p.Material = Enum.Material.Neon
                    p.Transparency = 0.15
                end)
            end
        end
    end
end

local function restoreCharStyle()
    if not S.pfSaved then return end
    for p, st in pairs(S.pfSaved) do
        if p and p.Parent then
            pcall(function()
                p.Size = st.Size
                p.Color = st.Color
                p.Material = st.Material
                p.Transparency = st.Transparency
                p.CanCollide = st.CanCollide
                if st.Shape and p:IsA("Part") then
                    p.Shape = st.Shape
                end
            end)
        end
    end
    S.pfSaved = {}
end

-- 玩家飞行
local function stopPlayerFly()
    if not S.playerFly then return end
    S.playerFly = false
    S.pfUpHeld = false
    S.pfDownHeld = false

    if PF1 then pcall(function() PF1:Disconnect() end); PF1 = nil end
    if PF2 then pcall(function() PF2:Disconnect() end); PF2 = nil end
    if S.pfBV and S.pfBV.Parent then pcall(function() S.pfBV:Destroy() end) end
    if S.pfBG and S.pfBG.Parent then pcall(function() S.pfBG:Destroy() end) end
    S.pfBV = nil
    S.pfBG = nil
    S.pfPart = nil
    S.pfRot = nil

    restoreCharStyle()

    local h = getHum()
    if h then
        pcall(function()
            h.PlatformStand = false
            h.Jump = false
        end)
    end
end

local function startPlayerFly()
    if S.closed or not S.moqStarted then
        notify("请先启动 MOQ")
        return
    end
    if S.teleActive then stopTeleportFly() end

    local root = getRoot()
    if not root or root.Anchored then
        notify("没有可飞行角色")
        return
    end
    local hum = getHum()

    S.pfPart = root
    S.pfTarget = root.Position
    S.pfRot = root.CFrame - root.Position
    S.playerFly = true

    saveAndStyleChar("fly")

    pcall(function()
        if controls and controls.Enable then controls:Enable() end
    end)
    pcall(function()
        if root:CanSetNetworkOwnership() then root:SetNetworkOwner(plr) end
    end)
    if hum then
        pcall(function()
            hum.PlatformStand = true
            hum:ChangeState(Enum.HumanoidStateType.Physics)
        end)
    end

    local bv = Instance.new("BodyVelocity")
    bv.Name = "MOQ_PlayerFlyBV"
    bv.MaxForce = Vector3.new(1e7, 1e7, 1e7)
    bv.Velocity = Vector3.zero
    bv.P = 12500
    bv.Parent = root
    S.pfBV = bv

    local bg = Instance.new("BodyGyro")
    bg.Name = "MOQ_PlayerFlyBG"
    bg.MaxTorque = Vector3.new(1e7, 1e7, 1e7)
    bg.P = 10000
    bg.D = 500
    bg.CFrame = root.CFrame
    bg.Parent = root
    S.pfBG = bg

    local function step(dt)
        if not S.playerFly or S.closed or not S.moqStarted then
            if S.playerFly then stopPlayerFly() end
            return
        end
        local p = S.pfPart
        if not p or not p.Parent or p.Anchored then
            stopPlayerFly()
            return
        end

        local wm, vy = getNativeMoveInput()
        if wm.Magnitude > 0.05 then
            S.pfTarget += wm.Unit * S.playerFlySpeed * dt
        end
        if vy ~= 0 then
            S.pfTarget += Vector3.new(0, vy * S.playerFlySpeed * dt, 0)
        end

        local rot = S.pfRot or (p.CFrame - p.Position)
        local tcf = CFrame.new(S.pfTarget) * rot
        pcall(function()
            p.CFrame = tcf
            p.AssemblyLinearVelocity = Vector3.zero
            p.Velocity = Vector3.zero
            p.AssemblyAngularVelocity = Vector3.zero
        end)
        if S.pfBV and S.pfBV.Parent then
            pcall(function()
                S.pfBV.Velocity = (S.pfTarget - p.Position) * 8
            end)
        end
        if S.pfBG and S.pfBG.Parent then
            pcall(function()
                S.pfBG.CFrame = tcf
            end)
        end
    end

    PF1 = RunService.RenderStepped:Connect(function(dt)
        if not S.closed then step(dt) end
    end)
    PF2 = RunService.Heartbeat:Connect(function(dt)
        if not S.closed then step(dt) end
    end)
end

local function togglePlayerFly()
    if S.playerFly then
        stopPlayerFly()
        notify("玩家飞行已关闭")
    else
        startPlayerFly()
        if S.playerFly then
            notify("玩家飞行已开启（全服可见发光）")
        end
    end
end

-- 传送飞行
local function getTelePart()
    local vr = getVehicle()
    if vr and S.ufoCompat then
        return vr
    end
    return getRoot()
end

local function stopTeleportFly()
    if not S.teleActive then return end
    S.teleActive = false
    S.teleUpHeld = false
    S.teleDownHeld = false

    if TC1 then pcall(function() TC1:Disconnect() end); TC1 = nil end
    if TC2 then pcall(function() TC2:Disconnect() end); TC2 = nil end
    if S.teleBV and S.teleBV.Parent then pcall(function() S.teleBV:Destroy() end) end
    if S.teleBG and S.teleBG.Parent then pcall(function() S.teleBG:Destroy() end) end
    S.teleBV = nil
    S.teleBG = nil
    S.telePart = nil
    S.teleRot = nil

    local h = getHum()
    if h then
        pcall(function()
            h.PlatformStand = false
            h.Jump = false
        end)
    end
end

local function startTeleportFly()
    if S.closed or not S.moqStarted then
        notify("请先启动 MOQ")
        return
    end
    if S.playerFly then stopPlayerFly() end

    local pt = getTelePart()
    if not pt or pt.Anchored then
        notify("没有可起飞载具/角色")
        return
    end

    S.telePart = pt
    S.teleTarget = pt.Position
    S.teleRot = pt.CFrame - pt.Position
    S.teleActive = true

    pcall(function()
        if controls and controls.Enable then controls:Enable() end
    end)
    pcall(function()
        if pt:CanSetNetworkOwnership() then pt:SetNetworkOwner(plr) end
    end)

    local hum = getHum()
    if hum and pt == getRoot() then
        pcall(function()
            hum.PlatformStand = true
            hum:ChangeState(Enum.HumanoidStateType.Physics)
        end)
    end

    local bv = Instance.new("BodyVelocity")
    bv.Name = "MOQ_TeleBV"
    bv.MaxForce = Vector3.new(1e7, 1e7, 1e7)
    bv.Velocity = Vector3.zero
    bv.P = 12500
    bv.Parent = pt
    S.teleBV = bv

    local bg = Instance.new("BodyGyro")
    bg.Name = "MOQ_TeleBG"
    bg.MaxTorque = Vector3.new(1e7, 1e7, 1e7)
    bg.P = 10000
    bg.D = 500
    bg.CFrame = pt.CFrame
    bg.Parent = pt
    S.teleBG = bg

    local function lm(dt)
        if not S.teleActive or S.closed or not S.moqStarted then
            if S.teleActive then stopTeleportFly() end
            return
        end
        local p = S.telePart
        if not p or not p.Parent or p.Anchored then
            stopTeleportFly()
            return
        end

        local wm, vy = getNativeMoveInput()
        if wm.Magnitude > 0.05 then
            S.teleTarget += wm.Unit * S.teleSpeed * dt
        end
        if vy ~= 0 then
            S.teleTarget += Vector3.new(0, vy * S.teleSpeed * dt, 0)
        end

        local rot = S.teleRot or (p.CFrame - p.Position)
        local tcf = CFrame.new(S.teleTarget) * rot
        pcall(function()
            p.CFrame = tcf
            p.AssemblyLinearVelocity = Vector3.zero
            p.Velocity = Vector3.zero
            p.AssemblyAngularVelocity = Vector3.zero
        end)
        if S.teleBV and S.teleBV.Parent then
            pcall(function()
                S.teleBV.Velocity = (S.teleTarget - p.Position) * 8
            end)
        end
        if S.teleBG and S.teleBG.Parent then
            pcall(function()
                S.teleBG.CFrame = tcf
            end)
        end
    end

    TC1 = RunService.RenderStepped:Connect(function(dt)
        if not S.closed then lm(dt) end
    end)
    TC2 = RunService.Heartbeat:Connect(function(dt)
        if not S.closed then lm(dt) end
    end)
end

local function toggleTeleportFly()
    if S.teleActive then
        stopTeleportFly()
        notify("传送飞行已关闭")
    else
        startTeleportFly()
        if S.teleActive then
            notify("传送飞行已开启")
        end
    end
end

-- 本地与全服同步功能
local function applyLocalPlayer()
    local h = getHum()
    if h and S.infHealth then
        pcall(function()
            h.MaxHealth = 9e9
            h.Health = 9e9
        end)
    end
    local c = getChar()
    if c and S.noclip then
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") then
                pcall(function() d.CanCollide = false end)
            end
        end
    end
end

local function sendChatMessage(text)
    pcall(function()
        local ce = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
        if ce and ce:FindFirstChild("SayMessageRequest") then
            ce.SayMessageRequest:FireServer(text, "All")
            return
        end
        if TextChatService and TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
            local ch = TextChatService:FindFirstChild("TextChannels")
            if ch and ch:FindFirstChild("RBXGeneral") then
                ch.RBXGeneral:SendAsync(text)
            end
        end
    end)
    pcall(function()
        StarterGui:SetCore("ChatSend", text, "All")
    end)
end

local function flingNearbyPlayers()
    local rt = getRoot()
    if not rt then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= plr and p.Character then
            local tr = p.Character:FindFirstChild("HumanoidRootPart")
            if tr and (tr.Position - rt.Position).Magnitude < 80 then
                pcall(function()
                    if tr:CanSetNetworkOwnership() then
                        tr:SetNetworkOwner(plr)
                    end
                end)
                pcall(function()
                    local bv = Instance.new("BodyVelocity")
                    bv.MaxForce = Vector3.new(1e7, 1e7, 1e7)
                    bv.Velocity = Vector3.new(math.random(-200, 200), 300, math.random(-200, 200))
                    bv.Parent = tr
                    task.delay(0.5, function()
                        if bv and bv.Parent then bv:Destroy() end
                    end)
                end)
            end
        end
    end
    notify("已甩飞附近玩家")
end

local function getAimTarget()
    local rt = getRoot()
    local cam = workspace.CurrentCamera
    if not rt or not cam then return nil end

    local best, ba = nil, math.rad(60)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= plr and p.Character then
            local tr = p.Character:FindFirstChild("HumanoidRootPart")
            local th = p.Character:FindFirstChildOfClass("Humanoid")
            if tr and th and th.Health > 0 then
                local dist = (tr.Position - rt.Position).Magnitude
                if dist <= S.aimRange then
                    local dir = tr.Position - cam.CFrame.Position
                    if dir.Magnitude > 0.1 then
                        local ag = cam.CFrame.LookVector:Angle(dir.Unit)
                        if ag < ba then
                            ba = ag
                            best = tr
                        end
                    end
                end
            end
        end
    end
    return best
end

-- 两种透视
local function updateESP()
    if not S.espFolder or not S.espFolder.Parent then
        local f = Instance.new("Folder")
        f.Name = "MOQ_ESP_Folder"
        f.Parent = pg
        S.espFolder = f
    end

    local alive = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= plr and p.Character then
            alive[p] = true
            local char = p.Character
            local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
            local root = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")

            if S.esp1 then
                local hl = S.espHl[p]
                if not hl or not hl.Parent then
                    hl = Instance.new("Highlight")
                    hl.FillColor = Color3.fromRGB(255, 60, 80)
                    hl.OutlineColor = Color3.new(1, 1, 1)
                    hl.FillTransparency = 0.5
                    hl.Adornee = char
                    hl.Parent = S.espFolder
                    S.espHl[p] = hl
                else
                    hl.Adornee = char
                    hl.Enabled = true
                end
            elseif S.espHl[p] then
                S.espHl[p]:Destroy()
                S.espHl[p] = nil
            end

            if S.esp2 and head and root then
                local ent = S.espBox[p]
                if not ent or not ent.gui or not ent.gui.Parent then
                    local bg = Instance.new("BillboardGui")
                    bg.Adornee = head
                    bg.AlwaysOnTop = true
                    bg.Size = UDim2.fromOffset(64, 78)
                    bg.StudsOffset = Vector3.new(0, 3, 0)
                    bg.Parent = S.espFolder

                    local box = Instance.new("Frame")
                    box.BackgroundTransparency = 1
                    box.AnchorPoint = Vector2.new(0.5, 0.5)
                    box.Position = UDim2.fromScale(0.5, 0.58)
                    box.Size = UDim2.fromOffset(40, 54)
                    box.Parent = bg

                    local st = Instance.new("UIStroke")
                    st.Color = Color3.fromRGB(255, 80, 80)
                    st.Thickness = 1.5
                    st.Parent = box

                    local nm = Instance.new("TextLabel")
                    nm.BackgroundTransparency = 1
                    nm.Size = UDim2.new(1, 0, 0, 14)
                    nm.Position = UDim2.fromOffset(0, -16)
                    nm.Text = p.Name
                    nm.TextColor3 = Color3.new(1, 1, 1)
                    nm.TextSize = 10
                    nm.Font = Enum.Font.GothamBold
                    nm.Parent = bg

                    local ds = Instance.new("TextLabel")
                    ds.BackgroundTransparency = 1
                    ds.Size = UDim2.new(1, 0, 0, 14)
                    ds.Position = UDim2.fromOffset(0, 66)
                    ds.TextColor3 = Color3.fromRGB(180, 240, 255)
                    ds.TextSize = 10
                    ds.Font = Enum.Font.GothamMedium
                    ds.Parent = bg

                    local hb = Instance.new("Frame")
                    hb.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                    hb.BorderSizePixel = 0
                    hb.Size = UDim2.fromOffset(40, 4)
                    hb.Position = UDim2.fromOffset(12, 0)
                    hb.Parent = bg

                    local hbf = Instance.new("Frame")
                    hbf.BackgroundColor3 = Color3.fromRGB(60, 220, 100)
                    hbf.BorderSizePixel = 0
                    hbf.Size = UDim2.fromScale(1, 1)
                    hbf.Parent = hb

                    ent = { gui = bg, dist = ds, hp = hbf }
                    S.espBox[p] = ent
                else
                    ent.gui.Adornee = head
                    ent.gui.Enabled = true
                end

                local cam = workspace.CurrentCamera
                local dist = root and (root.Position - (cam and cam.CFrame.Position or Vector3.zero)).Magnitude or 0
                ent.dist.Text = string.format("%.0fm", dist)
                if hum then
                    ent.hp.Size = UDim2.fromScale(math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1), 1)
                end
            elseif S.espBox[p] then
                if S.espBox[p].gui and S.espBox[p].gui.Parent then
                    S.espBox[p].gui:Destroy()
                end
                S.espBox[p] = nil
            end
        end
    end

    for p, hl in pairs(S.espHl) do
        if not alive[p] or not S.esp1 then
            if hl and hl.Parent then hl:Destroy() end
            S.espHl[p] = nil
        end
    end

    for p, ent in pairs(S.espBox) do
        if not alive[p] or not S.esp2 then
            if ent and ent.gui and ent.gui.Parent then ent.gui:Destroy() end
            S.espBox[p] = nil
        end
    end

    if not S.esp1 and not S.esp2 then
        if S.espFolder then
            S.espFolder:Destroy()
            S.espFolder = nil
        end
    end
end

-- 全服黑洞
local function restoreBlackHole()
    for p, bv in pairs(S.bhOtherBodies) do
        if bv and bv.Parent then
            pcall(function() bv:Destroy() end)
        end
    end
    table.clear(S.bhOtherBodies)

    if S.bhFolder and S.bhFolder.Parent then
        pcall(function() S.bhFolder:Destroy() end)
    end
    S.bhFolder = nil

    if S.bhSaved then
        local saved = S.bhSaved
        for part, st in pairs(saved.parts) do
            if part and part.Parent then
                pcall(function()
                    part.Size = st.Size
                    part.Color = st.Color
                    part.Material = st.Material
                    part.Transparency = st.Transparency
                    part.CanCollide = st.CanCollide
                    if st.Shape and part:IsA("Part") then
                        part.Shape = st.Shape
                    end
                    part.TopSurface = st.TopSurface
                    part.BottomSurface = st.BottomSurface
                    part.CastShadow = st.CastShadow
                end)
            end
        end
        local hum = getHum()
        if hum then
            pcall(function()
                hum.PlatformStand = saved.platform
            end)
        end
        S.bhSaved = nil
    end
end

local function applyBlackHoleLook()
    local c = getChar()
    local root = getRoot()
    local hum = getHum()
    if not c or not root then return end

    if not S.bhSaved then
        S.bhSaved = { parts = {}, platform = hum and hum.PlatformStand or false }
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then
                S.bhSaved.parts[p] = {
                    Size = p.Size,
                    Color = p.Color,
                    Material = p.Material,
                    Transparency = p.Transparency,
                    CanCollide = p.CanCollide,
                    Shape = p:IsA("Part") and p.Shape or nil,
                    TopSurface = p.TopSurface,
                    BottomSurface = p.BottomSurface,
                    CastShadow = p.CastShadow,
                }
            end
        end
    end

    local sz = S.bhSize
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
            local mul = 1
            if p == root then
                mul = 3
            elseif p.Name == "Head" then
                mul = 1.6
            elseif p.Name:find("Torso") then
                mul = 2.2
            else
                mul = 1.2
            end

            pcall(function()
                if p:IsA("Part") then
                    p.Shape = Enum.PartType.Ball
                end
                p.Size = Vector3.new(sz * mul, sz * mul, sz * mul)
                p.Color = Color3.fromRGB(0, 0, 0)
                p.Material = Enum.Material.Neon
                p.Transparency = 0.05
                p.CanCollide = (p == root)
                p.CastShadow = false
            end)
        end
    end

    if hum then
        pcall(function()
            hum.PlatformStand = true
            hum:ChangeState(Enum.HumanoidStateType.Physics)
        end)
    end
    pcall(function()
        if root:CanSetNetworkOwnership() then
            root:SetNetworkOwner(plr)
        end
    end)
    pcall(function()
        root.CustomPhysicalProperties = PhysicalProperties.new(50, 1, 0, 1, 1)
    end)
end

local function updateBlackHole(dt, now)
    if not S.bhOn or not S.moqStarted or S.closed then
        if S.bhSaved then restoreBlackHole() end
        return
    end

    local rt = getRoot()
    if not rt then return end

    applyBlackHoleLook()
    local center = rt.Position
    S.bhAngle += S.bhSpeed * dt

    if S.bhPull and now - S.lastBhPull >= 0.08 then
        S.lastBhPull = now
        local radius = S.bhRadius * 3
        local op = OverlapParams.new()
        op.FilterType = Enum.RaycastFilterType.Exclude
        op.FilterDescendantsInstances = { getChar() }

        local parts = {}
        pcall(function()
            parts = workspace:GetPartBoundsInRadius(center, radius, op)
        end)

        for _, p in ipairs(parts) do
            if p and p.Parent and p ~= rt and not p.Anchored then
                local diff = center - p.Position
                local dist = diff.Magnitude
                if dist > 0.5 and dist < radius then
                    local dir = diff.Unit
                    local tan = center:Cross(diff)
                    if tan.Magnitude > 0.01 then
                        tan = tan.Unit
                    else
                        tan = Vector3.zero
                    end
                    local fd = (dir + tan * 0.35).Unit
                    local vel = fd * math.clamp(S.bhPullForce * (1 - dist / radius * 0.5), 40, 600)

                    pcall(function()
                        if p:CanSetNetworkOwnership() then
                            p:SetNetworkOwner(plr)
                        end
                    end)
                    pcall(function()
                        p.AssemblyLinearVelocity = vel
                    end)
                    pcall(function()
                        p:ApplyImpulse(fd * p.AssemblyMass * S.bhPullForce * 0.25)
                    end)
                end
            end
        end

        local nearest = nil
        local nd = radius
        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= plr and other.Character then
                local tr = other.Character:FindFirstChild("HumanoidRootPart")
                if tr and not tr.Anchored then
                    local diff = center - tr.Position
                    local d = diff.Magnitude
                    if d > 1 and d < nd then
                        nd = d
                        nearest = tr
                    end
                end
            end
        end

        if nearest then
            local dir = (nearest.Position - center).Unit
            pcall(function()
                rt.AssemblyLinearVelocity = dir * math.min(220, S.bhPullForce * 1.2)
            end)
        end
    end
end

local function toggleBlackHole()
    S.bhOn = not S.bhOn
    if S.bhOn then
        applyBlackHoleLook()
        notify("全服黑洞已开启（角色变黑洞+全服可见）")
    else
        restoreBlackHole()
        notify("全服黑洞已关闭")
    end
end

-- 飞碟按钮/清扫/驱动
local function btnText(b)
    local ps = { b.Name or "", b.Text or "" }
    for _, d in ipairs(b:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then
            table.insert(ps, d.Name or "")
            table.insert(ps, d.Text or "")
        end
    end
    return table.concat(ps, " ")
end

local function isOwnUI(d)
    local p = d
    while p do
        if p.Name == "MOQDock" or p.Name == "MOQ_NDS_Dock" then
            return true
        end
        p = p.Parent
    end
    return false
end

local function scanButtons()
    local now = os.clock()
    if now - S.lastGuiScan < 1 then return end
    S.lastGuiScan = now
    local list = {}
    for _, d in ipairs(pg:GetDescendants()) do
        if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible and not isOwnUI(d) then
            local t = btnText(d)
            if t:find("出发") or t:find("加速") or t:find("返回")
                or t:find("←") or t:find("→") or t:find("左") or t:find("右")
                or t:find("Go") or t:find("Boost") then
                table.insert(list, d)
            end
        end
    end
    S.cachedGuiButtons = list
end

local function findBtn(...)
    local ks = { ... }
    scanButtons()
    for _, b in ipairs(S.cachedGuiButtons) do
        if b and b.Parent and b.Visible then
            local t = btnText(b)
            for _, k in ipairs(ks) do
                if t:find(k) then
                    return b
                end
            end
        end
    end
    return nil
end

local function fireBtn(b, down)
    if not b or not b.Parent then return end
    HB[b] = down and true or nil
    pcall(function()
        if type(firesignal) == "function" then
            firesignal(down and b.MouseButton1Down or b.MouseButton1Up)
            if down then firesignal(b.Activated) end
        end
    end)
    pcall(function()
        local VIM = game:GetService("VirtualInputManager")
        if VIM then
            local p = b.AbsolutePosition + b.AbsoluteSize * 0.5
            VIM:SendMouseButtonEvent(p.X, p.Y, 0, down, game, 0)
        end
    end)
end

local function clearHeldBtns()
    for b in pairs(HB) do
        fireBtn(b, false)
    end
    table.clear(HB)
end

local function setKey(kc, down)
    if S.cachedKeys[kc] == down then return end
    S.cachedKeys[kc] = down
    pcall(function()
        local VIM = game:GetService("VirtualInputManager")
        if VIM then
            VIM:SendKeyEvent(down, kc, false, game)
        end
    end)
end

local function clearKeys()
    for kc, down in pairs(S.cachedKeys) do
        if down then
            pcall(function()
                local VIM = game:GetService("VirtualInputManager")
                if VIM then
                    VIM:SendKeyEvent(false, kc, false, game)
                end
            end)
        end
        S.cachedKeys[kc] = false
    end
end

local function getSweepTool()
    local c = getChar()
    if not c then return nil end
    local function match(n)
        local l = n:lower()
        return n:find("扫") or n:find("刷")
            or l:find("broom") or l:find("brush")
            or l:find("sweep") or l:find("vacuum")
    end
    local bp = plr:FindFirstChildOfClass("Backpack")
    if bp then
        for _, it in ipairs(bp:GetChildren()) do
            if it:IsA("Tool") and match(it.Name) then
                return it
            end
        end
    end
    for _, it in ipairs(c:GetChildren()) do
        if it:IsA("Tool") and match(it.Name) then
            return it
        end
    end
    if bp then
        for _, it in ipairs(bp:GetChildren()) do
            if it:IsA("Tool") then return it end
        end
    end
    for _, it in ipairs(c:GetChildren()) do
        if it:IsA("Tool") then return it end
    end
    return nil
end

local function doSweep()
    if not S.autoSweep or not S.moqStarted then return end
    local h = getHum()
    local tl = getSweepTool()
    if tl and h then
        if tl.Parent ~= getChar() then
            pcall(function() h:EquipTool(tl) end)
        end
        pcall(function() tl:Activate() end)
    end
end

local function applyDrive(th, st, dt, yd)
    local rt, seat = getVehicle()
    if not rt or rt.Anchored then return false end

    if S.ufoCompat then
        local gb = findBtn("出发", "Go")
        local bb = findBtn("加速", "Boost")
        local lb = findBtn("←", "左")
        local rb = findBtn("→", "右")

        if gb and S.forwardDir and not S.goClicked then
            S.goClicked = true
            fireBtn(gb, true)
            task.delay(0.08, function()
                if gb and gb.Parent then
                    fireBtn(gb, false)
                end
            end)
        end

        if bb then
            if S.forwardDir and math.abs(th) > 0.1 then
                if not HB[bb] then fireBtn(bb, true) end
            elseif HB[bb] then
                fireBtn(bb, false)
            end
        end

        if st > 0.1 then
            if rb and not HB[rb] then fireBtn(rb, true) end
            if lb and HB[lb] then fireBtn(lb, false) end
        elseif st < -0.1 then
            if lb and not HB[lb] then fireBtn(lb, true) end
            if rb and HB[rb] then fireBtn(rb, false) end
        else
            if lb and HB[lb] then fireBtn(lb, false) end
            if rb and HB[rb] then fireBtn(rb, false) end
        end
    end

    if seat and seat:IsA("VehicleSeat") then
        pcall(function()
            seat.ThrottleFloat = th
            seat.SteerFloat = st
        end)
    end

    if S.ufoCompat then
        local fw = rt.CFrame.LookVector
        local ff = Vector3.new(fw.X, 0, fw.Z)
        if ff.Magnitude < 0.01 then
            ff = Vector3.new(0, 0, -1)
        end
        ff = ff.Unit

        if S.smartSpeed then
            S.boostTimer += dt
            if S.boostTimer >= math.max(0.2, S.boostDuration) then
                S.boostTimer = 0
                S.currentSpeed = math.clamp(S.currentSpeed + S.boostAmount, 1, 300)
            end
        end

        local ds = ff * S.currentSpeed * math.abs(th) * (th >= 0 and 1 or -1)
        local cs = S.cachedConstraints
        if cs then
            for _, lv in ipairs(cs.linear) do
                pcall(function()
                    lv.VectorVelocity = ds
                    lv.Enabled = true
                end)
            end
            for _, bv in ipairs(cs.bodyV) do
                pcall(function()
                    bv.Velocity = ds
                end)
            end
        end
        pcall(function()
            rt.AssemblyLinearVelocity = ds
            rt.Velocity = ds
        end)

        if st ~= 0 and math.abs(yd) > 0.01 then
            local yr = math.rad(yd) * (st >= 0 and -1 or 1)
            pcall(function()
                rt.AssemblyAngularVelocity = Vector3.new(0, yr, 0)
            end)
        else
            pcall(function()
                rt.AssemblyAngularVelocity = Vector3.zero
            end)
        end

        setKey(Enum.KeyCode.W, S.forwardDir and th > 0.1)
        setKey(Enum.KeyCode.S, (not S.forwardDir) and math.abs(th) > 0.1)
        setKey(Enum.KeyCode.D, st > 0.1)
        setKey(Enum.KeyCode.A, st < -0.1)
    end

    return true
end

local function checkAvoid()
    local rt, _, md = getVehicle()
    if not rt then
        rt = getRoot()
        md = getChar()
    end
    if not rt then return 0, 1 end

    local now = os.clock()
    if now - S.lastRayCheck < 0.15 then
        return S.rayAvoidSteer, S.rayAvoidThrottleScale
    end
    S.lastRayCheck = now

    local og = rt.Position + Vector3.new(0, 2, 0)
    local lk = rt.CFrame.LookVector
    local fl = Vector3.new(lk.X, 0, lk.Z)
    if fl.Magnitude < 0.01 then
        S.rayAvoidSteer = 0
        S.rayAvoidThrottleScale = 1
        return 0, 1
    end
    fl = fl.Unit

    local pr = RaycastParams.new()
    pr.FilterType = Enum.RaycastFilterType.Exclude
    local ex = {}
    if md then table.insert(ex, md) end
    if getChar() then table.insert(ex, getChar()) end
    pr.FilterDescendantsInstances = ex

    local hit = workspace:Raycast(og, fl * 32, pr)
    if hit then
        local hl = workspace:Raycast(og, (CFrame.Angles(0, math.rad(30), 0) * fl) * 32, pr)
        local hr = workspace:Raycast(og, (CFrame.Angles(0, -math.rad(30), 0) * fl) * 32, pr)
        local ld = hl and hl.Distance or 32
        local rd = hr and hr.Distance or 32
        S.rayAvoidSteer = ld > rd and -1 or 1
        S.rayAvoidThrottleScale = math.clamp(hit.Distance / 32, 0.35, 1)
    else
        S.rayAvoidSteer = 0
        S.rayAvoidThrottleScale = 1
    end

    return S.rayAvoidSteer, S.rayAvoidThrottleScale
end

-- 主界面
local uiOk, uiErr = pcall(function()
    local sg = Instance.new("ScreenGui")
    sg.Name = "MOQDock"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999999
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.Parent = pg

    local mf = Instance.new("Frame")
    mf.Name = "MOQFrame"
    mf.AnchorPoint = Vector2.new(0.5, 0)
    mf.Position = UDim2.new(0.5, 0, 0, 60)
    mf.Size = UDim2.fromOffset(120, 44)
    mf.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
    mf.BackgroundTransparency = 0.12
    mf.BorderSizePixel = 0
    mf.Active = true
    mf.ClipsDescendants = true
    mf.Parent = sg

    local cr = Instance.new("UICorner")
    cr.CornerRadius = UDim.new(1, 0)
    cr.Parent = mf

    local sr = Instance.new("UIStroke")
    sr.Color = Color3.fromRGB(210, 220, 255)
    sr.Transparency = 0.5
    sr.Thickness = 1.8
    sr.Parent = mf

    local tb = Instance.new("TextButton")
    tb.Size = UDim2.fromScale(1, 1)
    tb.BackgroundTransparency = 1
    tb.BorderSizePixel = 0
    tb.Text = "MOQ"
    tb.TextColor3 = Color3.new(1, 1, 1)
    tb.TextSize = 20
    tb.Font = Enum.Font.GothamBold
    tb.AutoButtonColor = false
    tb.Active = true
    tb.Parent = mf

    local hd = Instance.new("Frame")
    hd.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
    hd.BackgroundTransparency = 0.2
    hd.Size = UDim2.new(1, 0, 0, 30)
    hd.Visible = false
    hd.Active = true
    hd.Parent = mf

    local hl = Instance.new("TextLabel")
    hl.BackgroundTransparency = 1
    hl.Size = UDim2.new(1, -110, 1, 0)
    hl.Position = UDim2.fromOffset(10, 0)
    hl.Text = "MOQ 控制面板"
    hl.TextColor3 = Color3.new(1, 1, 1)
    hl.TextSize = 12
    hl.Font = Enum.Font.GothamBold
    hl.TextXAlignment = Enum.TextXAlignment.Left
    hl.Active = true
    hl.Parent = hd

    local function topBtn(text, x, w, color)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(w, 22)
        b.Position = UDim2.fromOffset(x, 4)
        b.BackgroundColor3 = color
        b.BorderSizePixel = 0
        b.Text = text
        b.TextColor3 = Color3.new(1, 1, 1)
        b.TextSize = 11
        b.Font = Enum.Font.GothamBold
        b.AutoButtonColor = false
        b.Parent = hd
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = b
        return b
    end

    local colTop = topBtn("收起", 386, 38, Color3.fromRGB(60, 65, 78))
    local clsTop = topBtn("×", 428, 24, Color3.fromRGB(150, 45, 45))

    -- 公告区：是否启动MOQ
    local bn = Instance.new("Frame")
    bn.BackgroundColor3 = Color3.fromRGB(24, 32, 44)
    bn.BackgroundTransparency = 0.15
    bn.BorderSizePixel = 0
    bn.Size = UDim2.new(1, -10, 0, 32)
    bn.Position = UDim2.fromOffset(5, 32)
    bn.Visible = false
    bn.Parent = mf

    local bnc = Instance.new("UICorner")
    bnc.CornerRadius = UDim.new(0, 8)
    bnc.Parent = bn

    local bnl = Instance.new("TextLabel")
    bnl.BackgroundTransparency = 1
    bnl.Size = UDim2.new(1, -110, 1, 0)
    bnl.Position = UDim2.fromOffset(8, 0)
    bnl.Text = "公告：是否启动MOQ？"
    bnl.TextColor3 = Color3.fromRGB(220, 240, 255)
    bnl.TextSize = 11
    bnl.Font = Enum.Font.GothamBold
    bnl.TextXAlignment = Enum.TextXAlignment.Left
    bnl.Parent = bn

    local sy = Instance.new("TextButton")
    sy.Size = UDim2.fromOffset(48, 22)
    sy.Position = UDim2.new(1, -104, 0, 5)
    sy.BackgroundColor3 = Color3.fromRGB(40, 135, 85)
    sy.BorderSizePixel = 0
    sy.Text = "启动"
    sy.TextColor3 = Color3.new(1, 1, 1)
    sy.TextSize = 11
    sy.Font = Enum.Font.GothamBold
    sy.AutoButtonColor = false
    sy.Parent = bn

    local syc = Instance.new("UICorner")
    syc.CornerRadius = UDim.new(0, 6)
    syc.Parent = sy

    local sn = Instance.new("TextButton")
    sn.Size = UDim2.fromOffset(48, 22)
    sn.Position = UDim2.new(1, -52, 0, 5)
    sn.BackgroundColor3 = Color3.fromRGB(130, 45, 45)
    sn.BorderSizePixel = 0
    sn.Text = "停止"
    sn.TextColor3 = Color3.new(1, 1, 1)
    sn.TextSize = 11
    sn.Font = Enum.Font.GothamBold
    sn.AutoButtonColor = false
    sn.Parent = bn

    local snc = Instance.new("UICorner")
    snc.CornerRadius = UDim.new(0, 6)
    snc.Parent = sn

    local bd = Instance.new("Frame")
    bd.BackgroundTransparency = 1
    bd.Size = UDim2.new(1, -10, 1, -70)
    bd.Position = UDim2.fromOffset(5, 68)
    bd.Visible = false
    bd.Parent = mf

    local sb = Instance.new("ScrollingFrame")
    sb.BackgroundColor3 = Color3.fromRGB(16, 18, 25)
    sb.BackgroundTransparency = 0.25
    sb.BorderSizePixel = 0
    sb.Size = UDim2.new(0, 96, 1, 0)
    sb.CanvasSize = UDim2.new(0, 0, 0, 0)
    sb.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sb.ScrollBarThickness = 2
    sb.Parent = bd

    local sbc = Instance.new("UICorner")
    sbc.CornerRadius = UDim.new(0, 10)
    sbc.Parent = sb

    local ph = Instance.new("Frame")
    ph.BackgroundColor3 = Color3.fromRGB(16, 18, 25)
    ph.BackgroundTransparency = 0.25
    ph.BorderSizePixel = 0
    ph.Size = UDim2.new(1, -102, 1, 0)
    ph.Position = UDim2.fromOffset(102, 0)
    ph.ClipsDescendants = true
    ph.Parent = bd

    local phc = Instance.new("UICorner")
    phc.CornerRadius = UDim.new(0, 10)
    phc.Parent = ph

    local tabs = {
        {"用户信息", "userinfo"},
        {"本地玩家", "local"},
        {"通用", "general"},
        {"旋转与范围", "rotate"},
        {"玩家飞行", "pfly"},
        {"传送与甩飞", "tele"},
        {"全服黑洞", "bh"},
        {"自动发言", "chat"},
        {"透视", "esp"},
        {"时间与自瞄", "misc"},
    }

    local pages = {}
    local tbs = {}

    local function mkPage(n)
        local p = Instance.new("ScrollingFrame")
        p.Name = n
        p.BackgroundTransparency = 1
        p.BorderSizePixel = 0
        p.Size = UDim2.new(1, -8, 1, -8)
        p.Position = UDim2.fromOffset(4, 4)
        p.CanvasSize = UDim2.new(0, 0, 0, 0)
        p.AutomaticCanvasSize = Enum.AutomaticSize.Y
        p.ScrollBarThickness = 2
        p.Visible = false
        p.Parent = ph
        return p
    end

    local function lab(pa, t, y)
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Size = UDim2.new(1, -8, 0, 16)
        l.Position = UDim2.fromOffset(4, y)
        l.Text = t
        l.TextColor3 = Color3.fromRGB(180, 195, 215)
        l.TextSize = 11
        l.Font = Enum.Font.Gotham
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = pa
        return l
    end

    local function inp(pa, def, y, h)
        local b = Instance.new("TextBox")
        b.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
        b.BorderSizePixel = 0
        b.Size = UDim2.new(1, -8, 0, h or 22)
        b.Position = UDim2.fromOffset(4, y)
        b.Text = tostring(def)
        b.TextColor3 = Color3.new(1, 1, 1)
        b.TextSize = 11
        b.Font = Enum.Font.GothamMedium
        b.ClearTextOnFocus = false
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.Parent = pa
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = b
        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 6)
        pad.Parent = b
        return b
    end

    local function btn(pa, text, y, col, h)
        local b = Instance.new("TextButton")
        b.BackgroundColor3 = col or Color3.fromRGB(42, 105, 75)
        b.BorderSizePixel = 0
        b.Size = UDim2.new(1, -8, 0, h or 22)
        b.Position = UDim2.fromOffset(4, y)
        b.Text = text
        b.TextColor3 = Color3.new(1, 1, 1)
        b.TextSize = 11
        b.Font = Enum.Font.GothamMedium
        b.AutoButtonColor = false
        b.Parent = pa
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = b
        return b
    end

    local function half(pa, lt, rt, y)
        local l = Instance.new("TextButton")
        l.BackgroundColor3 = Color3.fromRGB(45, 88, 145)
        l.BorderSizePixel = 0
        l.Size = UDim2.new(0.5, -6, 0, 22)
        l.Position = UDim2.fromOffset(4, y)
        l.Text = lt
        l.TextColor3 = Color3.new(1, 1, 1)
        l.TextSize = 11
        l.Font = Enum.Font.GothamMedium
        l.AutoButtonColor = false
        l.Parent = pa
        local c1 = Instance.new("UICorner")
        c1.CornerRadius = UDim.new(0, 6)
        c1.Parent = l

        local r = Instance.new("TextButton")
        r.BackgroundColor3 = Color3.fromRGB(45, 88, 145)
        r.BorderSizePixel = 0
        r.Size = UDim2.new(0.5, -6, 0, 22)
        r.Position = UDim2.new(0.5, 2, 0, y)
        r.Text = rt
        r.TextColor3 = Color3.new(1, 1, 1)
        r.TextSize = 11
        r.Font = Enum.Font.GothamMedium
        r.AutoButtonColor = false
        r.Parent = pa
        local c2 = Instance.new("UICorner")
        c2.CornerRadius = UDim.new(0, 6)
        c2.Parent = r
        return l, r
    end

    local function info(pa, k, v, y)
        local bx = Instance.new("Frame")
        bx.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
        bx.BackgroundTransparency = 0.25
        bx.BorderSizePixel = 0
        bx.Size = UDim2.new(1, -8, 0, 20)
        bx.Position = UDim2.fromOffset(4, y)
        bx.Parent = pa
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 5)
        c.Parent = bx
        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Size = UDim2.fromScale(1, 1)
        t.Text = "  " .. k .. ": " .. tostring(v)
        t.TextColor3 = Color3.fromRGB(160, 230, 240)
        t.TextSize = 10
        t.Font = Enum.Font.GothamMedium
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.Parent = bx
    end

    for _, tab in ipairs(tabs) do
        pages[tab[2]] = mkPage(tab[2])
    end

    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 4)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = sb

    local sp = Instance.new("UIPadding")
    sp.PaddingLeft = UDim.new(0, 4)
    sp.PaddingRight = UDim.new(0, 4)
    sp.PaddingTop = UDim.new(0, 4)
    sp.Parent = sb

    local function selTab(k)
        for kk, pp in pairs(pages) do
            pp.Visible = (kk == k)
        end
        for kk, bb in pairs(tbs) do
            bb.BackgroundColor3 = (kk == k) and Color3.fromRGB(60, 110, 180) or Color3.fromRGB(30, 34, 45)
        end
    end

    for i, tab in ipairs(tabs) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 22)
        b.BackgroundColor3 = Color3.fromRGB(30, 34, 45)
        b.BorderSizePixel = 0
        b.Text = tab[1]
        b.TextColor3 = Color3.fromRGB(220, 230, 245)
        b.TextSize = 10
        b.Font = Enum.Font.GothamMedium
        b.AutoButtonColor = false
        b.LayoutOrder = i
        b.Parent = sb
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = b
        b.MouseButton1Click:Connect(function()
            if not S.closed then selTab(tab[2]) end
        end)
        tbs[tab[2]] = b
    end

    -- 1 用户信息
    do
        local p = pages["userinfo"]
        local cid = "N/A"
        pcall(function()
            cid = game:GetService("RbxAnalyticsService"):GetClientId() or "N/A"
        end)
        local rg = "HK"
        pcall(function()
            local ok, r = pcall(function()
                return LocalizationService:GetCountryRegionId()
            end)
            if ok and r then rg = tostring(r) end
        end)
        local lc = tostring(LocalizationService.RobloxLocaleId or "zh-cn")
        local ex = "Delta"
        pcall(function()
            if type(identifyexecutor) == "function" then
                ex = identifyexecutor()
            end
        end)
        local jid = game.JobId
        if jid == "" then jid = tostring(game.GameId) end

        local y = 4
        local function ai(k, v)
            info(p, k, v, y)
            y += 24
        end
        ai("您的用户昵称", plr.DisplayName)
        ai("您的用户名", plr.Name)
        ai("您的用户ID", tostring(plr.UserId))
        ai("您的客户端ID", cid)
        ai("您的地区", rg)
        ai("您的语言", lc)
        ai("您的账户年龄(天)", tostring(plr.AccountAge))
        ai("您的账户年龄(年)", string.format("%.2f", plr.AccountAge / 365))
        ai("您使用的注入器", ex)
        ai("您当前服务器的ID", jid)
        ai("您当前的服务器位置ID", tostring(game.PlaceId))
    end

    -- 2 本地玩家
    do
        local p = pages["local"]
        lab(p, "行走速度", 4)
        local wi = inp(p, 20, 20)
        local wb = btn(p, "应用行走速度", 46)
        lab(p, "跳跃力", 72)
        local ji = inp(p, 60, 88)
        local jb = btn(p, "应用跳跃力", 114)
        local ib = btn(p, "无限血量：关", 140, Color3.fromRGB(65, 65, 72))
        local nb = btn(p, "穿墙：关", 166, Color3.fromRGB(65, 65, 72))

        wb.MouseButton1Click:Connect(function()
            local n = tonumber(wi.Text)
            if n then
                local h = getHum()
                if h then
                    h.WalkSpeed = math.clamp(n, 1, 500)
                end
            end
        end)
        jb.MouseButton1Click:Connect(function()
            local n = tonumber(ji.Text)
            if n then
                local h = getHum()
                if h then
                    pcall(function()
                        h.UseJumpPower = true
                        h.JumpPower = math.clamp(n, 10, 500)
                    end)
                end
            end
        end)
        ib.MouseButton1Click:Connect(function()
            S.infHealth = not S.infHealth
            ib.Text = S.infHealth and "无限血量：开" or "无限血量：关"
            ib.BackgroundColor3 = S.infHealth and Color3.fromRGB(40, 130, 80) or Color3.fromRGB(65, 65, 72)
            if S.infHealth then applyLocalPlayer() end
        end)
        nb.MouseButton1Click:Connect(function()
            S.noclip = not S.noclip
            nb.Text = S.noclip and "穿墙：开" or "穿墙：关"
            nb.BackgroundColor3 = S.noclip and Color3.fromRGB(40, 130, 80) or Color3.fromRGB(65, 65, 72)
            if S.noclip then applyLocalPlayer() end
        end)
    end

    -- 3 通用
    do
        local p = pages["general"]
        local y = 4
        local function tg(a, b, def, cb)
            local bt3 = btn(p, def and a or b, y, def and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72))
            y += 26
            bt3.MouseButton1Click:Connect(function()
                local on = cb()
                bt3.Text = on and a or b
                bt3.BackgroundColor3 = on and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
            end)
            return bt3
        end
        tg("自动清扫：开", "自动清扫：关", S.autoSweep, function()
            S.autoSweep = not S.autoSweep
            return S.autoSweep
        end)
        tg("飞碟兼容：开", "飞碟兼容：关", S.ufoCompat, function()
            S.ufoCompat = not S.ufoCompat
            return S.ufoCompat
        end)
        tg("智能避障：开", "智能避障：关", S.smartAvoid, function()
            S.smartAvoid = not S.smartAvoid
            return S.smartAvoid
        end)
        tg("自动驾驶：关", "自动驾驶：开", S.driving, function()
            S.driving = not S.driving
            return S.driving
        end)
        local cbb = btn(p, "关闭脚本（需二次确认）", y + 4, Color3.fromRGB(155, 45, 45))
        cbb.MouseButton1Click:Connect(function()
            if CSRef then CSRef() end
        end)
    end

    -- 4 旋转与范围
    do
        local p = pages["rotate"]
        lab(p, "驾驶速度", 4)
        local si = inp(p, S.driveSpeed, 20)
        lab(p, "转向间隔(秒)", 46)
        local tii = inp(p, S.turnIntervalSec, 62)
        lab(p, "每次转向角度(0-50°)", 88)
        local tai = inp(p, S.turnAngleDeg, 104)
        lab(p, "转向持续时间(秒)", 130)
        local tdi = inp(p, S.turnDurationSec, 146)
        lab(p, "脉冲间隔(10-50ms)", 172)
        local pi = inp(p, S.turnPulseMs, 188)
        local db, tdb = half(p, "行驶方向：前进", "转向方向：右转", 214)
        local atb = btn(p, "自动转向：开", 240, Color3.fromRGB(40, 125, 80))
        local smb = btn(p, "速度智能调节：开", 266, Color3.fromRGB(40, 125, 80))
        lab(p, "自动增加速度 / 持续时间(秒)", 292)
        local bi = inp(p, S.boostAmount, 310)
        local bdi = inp(p, S.boostDuration, 336)

        si.FocusLost:Connect(function()
            local n = tonumber(si.Text)
            if n and n > 0 then
                S.driveSpeed = math.clamp(n, 5, 300)
                S.currentSpeed = S.driveSpeed
                si.Text = tostring(S.driveSpeed)
            end
        end)
        tii.FocusLost:Connect(function()
            local n = tonumber(tii.Text)
            if n and n > 0 then
                S.turnIntervalSec = math.clamp(n, 0.1, 120)
                tii.Text = tostring(S.turnIntervalSec)
            end
        end)
        tai.FocusLost:Connect(function()
            local n = tonumber(tai.Text)
            if n then
                S.turnAngleDeg = math.clamp(math.floor(n), 0, 50)
                tai.Text = tostring(S.turnAngleDeg)
            end
        end)
        tdi.FocusLost:Connect(function()
            local n = tonumber(tdi.Text)
            if n and n > 0 then
                S.turnDurationSec = math.clamp(n, 0.05, 30)
                tdi.Text = tostring(S.turnDurationSec)
            end
        end)
        pi.FocusLost:Connect(function()
            local n = tonumber(pi.Text)
            if n then
                S.turnPulseMs = math.clamp(math.floor(n), 10, 50)
                pi.Text = tostring(S.turnPulseMs)
            end
        end)
        bi.FocusLost:Connect(function()
            local n = tonumber(bi.Text)
            if n then
                S.boostAmount = math.clamp(math.floor(n), 1, 100)
                bi.Text = tostring(S.boostAmount)
            end
        end)
        bdi.FocusLost:Connect(function()
            local n = tonumber(bdi.Text)
            if n and n > 0 then
                S.boostDuration = math.clamp(n, 0.2, 30)
                bdi.Text = tostring(S.boostDuration)
            end
        end)
        db.MouseButton1Click:Connect(function()
            S.forwardDir = not S.forwardDir
            db.Text = S.forwardDir and "行驶方向：前进" or "行驶方向：后退"
        end)
        tdb.MouseButton1Click:Connect(function()
            S.turnRight = not S.turnRight
            tdb.Text = S.turnRight and "转向方向：右转" or "转向方向：左转"
        end)
        atb.MouseButton1Click:Connect(function()
            S.autoTurn = not S.autoTurn
            atb.Text = S.autoTurn and "自动转向：开" or "自动转向：关"
            atb.BackgroundColor3 = S.autoTurn and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
        end)
        smb.MouseButton1Click:Connect(function()
            S.smartSpeed = not S.smartSpeed
            smb.Text = S.smartSpeed and "速度智能调节：开" or "速度智能调节：关"
            smb.BackgroundColor3 = S.smartSpeed and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
        end)
    end

    -- 5 玩家飞行
    do
        local p = pages["pfly"]
        lab(p, "玩家飞行速度", 4)
        local fsi = inp(p, S.playerFlySpeed, 20)
        local fb = btn(p, "玩家飞行：关", 46, Color3.fromRGB(65, 65, 72), 26)
        local ub, db = half(p, "▲ 上升(按住)", "▼ 下降(按住)", 78)
        lab(p, "WASD/摇杆移动，Space/E升，Shift/Ctrl降；开启后角色发光全服可见", 106)

        fsi.FocusLost:Connect(function()
            local n = tonumber(fsi.Text)
            if n and n > 0 then
                S.playerFlySpeed = math.clamp(n, 5, 2000)
                fsi.Text = tostring(S.playerFlySpeed)
            end
        end)
        fb.MouseButton1Click:Connect(function()
            togglePlayerFly()
            fb.Text = S.playerFly and "玩家飞行：开" or "玩家飞行：关"
            fb.BackgroundColor3 = S.playerFly and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
        end)
        ub.MouseButton1Down:Connect(function() S.pfUpHeld = true end)
        ub.MouseButton1Up:Connect(function() S.pfUpHeld = false end)
        ub.MouseLeave:Connect(function() S.pfUpHeld = false end)
        db.MouseButton1Down:Connect(function() S.pfDownHeld = true end)
        db.MouseButton1Up:Connect(function() S.pfDownHeld = false end)
        db.MouseLeave:Connect(function() S.pfDownHeld = false end)
    end

    -- 6 传送与甩飞
    do
        local p = pages["tele"]
        lab(p, "传送飞行速度", 4)
        local tsi = inp(p, S.teleSpeed, 20)
        local tbt = btn(p, "传送飞行：关", 46, Color3.fromRGB(65, 65, 72), 24)
        local ub, db = half(p, "▲ 上升(按住)", "▼ 下降(按住)", 74)
        lab(p, "坐标传送 X / Y / Z", 100)
        local xi = inp(p, "0", 118)
        xi.Size = UDim2.new(0.33, -4, 0, 22)
        local yi = inp(p, "50", 118)
        yi.Size = UDim2.new(0.33, -4, 0, 22)
        yi.Position = UDim2.new(0.33, 0, 0, 118)
        local zi = inp(p, "0", 118)
        zi.Size = UDim2.new(0.33, -4, 0, 22)
        zi.Position = UDim2.new(0.66, 0, 0, 118)
        local tpb = btn(p, "传送到坐标", 144)
        local tpab = btn(p, "传送到准星/前方", 170, Color3.fromRGB(55, 95, 150))
        local flb = btn(p, "甩飞附近玩家", 196, Color3.fromRGB(140, 60, 60))

        tsi.FocusLost:Connect(function()
            local n = tonumber(tsi.Text)
            if n and n > 0 then
                S.teleSpeed = math.clamp(n, 5, 2000)
                tsi.Text = tostring(S.teleSpeed)
            end
        end)
        tbt.MouseButton1Click:Connect(function()
            toggleTeleportFly()
            tbt.Text = S.teleActive and "传送飞行：开" or "传送飞行：关"
            tbt.BackgroundColor3 =