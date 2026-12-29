-- ============================================================
-- MOQ 全功能版 + Supabase KEY校验 + 玩家飞行 + 双透视 + 自动发言 + 全服黑洞 + 自然灾害专属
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
    bg.Size = UDim2.fromScale(1,1)
    bg.BackgroundColor3 = Color3.new(0,0,0)
    bg.BackgroundTransparency = 0.42
    bg.BorderSizePixel = 0
    bg.Active = true
    bg.Parent = gui

    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(0.5,0.5)
    card.Position = UDim2.fromScale(0.5,0.5)
    card.Size = UDim2.fromOffset(350, 236)
    card.BackgroundColor3 = Color3.fromRGB(22,26,36)
    card.BackgroundTransparency = 0.12
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.Parent = bg

    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0,26)
    cc.Parent = card
    local cs = Instance.new("UIStroke")
    cs.Color = Color3.new(1,1,1)
    cs.Transparency = 0.65
    cs.Thickness = 1.5
    cs.Parent = card

    local shine = Instance.new("Frame")
    shine.Size = UDim2.new(1,0,0,70)
    shine.BackgroundColor3 = Color3.new(1,1,1)
    shine.BorderSizePixel = 0
    shine.Parent = card
    local gr = Instance.new("UIGradient")
    gr.Rotation = 90
    gr.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0,0.8),
        NumberSequenceKeypoint.new(0.6,0.95),
        NumberSequenceKeypoint.new(1,1)
    })
    gr.Parent = shine

    local tl = Instance.new("TextLabel")
    tl.BackgroundTransparency = 1
    tl.Position = UDim2.fromOffset(20,16)
    tl.Size = UDim2.new(1,-40,0,26)
    tl.Text = title or "MOQ 运行异常"
    tl.TextColor3 = Color3.new(1,1,1)
    tl.TextSize = 18
    tl.Font = Enum.Font.GothamBold
    tl.TextXAlignment = Enum.TextXAlignment.Left
    tl.Parent = card

    local sl = Instance.new("TextLabel")
    sl.BackgroundTransparency = 1
    sl.Position = UDim2.fromOffset(20,44)
    sl.Size = UDim2.new(1,-40,0,20)
    sl.Text = sub or "脚本遇到错误"
    sl.TextColor3 = Color3.fromRGB(190,198,212)
    sl.TextSize = 12
    sl.Font = Enum.Font.Gotham
    sl.TextXAlignment = Enum.TextXAlignment.Left
    sl.Parent = card

    local box = Instance.new("Frame")
    box.Position = UDim2.fromOffset(20,74)
    box.Size = UDim2.new(1,-40,0,100)
    box.BackgroundColor3 = Color3.fromRGB(10,13,20)
    box.BackgroundTransparency = 0.25
    box.BorderSizePixel = 0
    box.Parent = card
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0,12)
    bc.Parent = box

    local dt = Instance.new("TextLabel")
    dt.BackgroundTransparency = 1
    dt.Position = UDim2.fromOffset(8,6)
    dt.Size = UDim2.new(1,-16,1,-12)
    dt.Text = string.sub(tostring(detail or "未知错误"),1,700)
    dt.TextColor3 = Color3.fromRGB(255,170,180)
    dt.TextSize = 11
    dt.Font = Enum.Font.Code
    dt.TextWrapped = true
    dt.TextXAlignment = Enum.TextXAlignment.Left
    dt.TextYAlignment = Enum.TextYAlignment.Top
    dt.Parent = box

    local btn = Instance.new("TextButton")
    btn.Position = UDim2.fromOffset(20,190)
    btn.Size = UDim2.new(1,-40,0,32)
    btn.BackgroundColor3 = Color3.fromRGB(150,45,45)
    btn.BorderSizePixel = 0
    btn.Text = "关闭"
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold
    btn.AutoButtonColor = false
    btn.Active = true
    btn.Parent = card
    local btC = Instance.new("UICorner")
    btC.CornerRadius = UDim.new(0,12)
    btC.Parent = btn

    btn.MouseButton1Click:Connect(function()
        if blur.Parent then blur:Destroy() end
        if gui.Parent then gui:Destroy() end
    end)
end

local S = {
    moqStarted = false,
    verified = false,
    closed = false,

    driveSpeed = 30, currentSpeed = 30,
    turnIntervalSec = 12, turnAngleDeg = 15,
    turnDurationSec = 1, turnPulseMs = 20,
    forwardDir = true, turnRight = true,
    autoTurn = true, smartSpeed = true,
    ufoCompat = true, smartAvoid = true, autoSweep = true,
    boostAmount = 20, boostDuration = 2, boostTimer = 0,
    cycleTimer = 0, isTurning = false, turnPhaseRemaining = 0,
    driving = false, goClicked = false,

    lastSweep = 0, lastRayCheck = 0,
    rayAvoidSteer = 0, rayAvoidThrottleScale = 1,
    cachedRoot = nil, cachedSeat = nil, cachedModel = nil, cachedConstraints = nil,
    cachedKeys = {}, cachedGuiButtons = {}, lastGuiScan = 0,

    playerFly = false, playerFlySpeed = 80,
    pfPart = nil, pfTarget = Vector3.zero, pfRot = nil, pfBV = nil, pfBG = nil,
    pfUpHeld = false, pfDownHeld = false,

    teleActive = false, teleSpeed = 80,
    teleTarget = Vector3.zero, telePart = nil, teleRot = nil,
    teleBV = nil, teleBG = nil,
    teleUpHeld = false, teleDownHeld = false, lastJumpRequest = 0,

    infHealth = false, noclip = false,
    autoChat = false, chatText = "MOQ 自动发言", chatInterval = 5, lastChat = 0,
    timePaused = false, savedClockTime = 14,
    aimbotEnabled = false, aimRange = 120, aimSpeed = 0.25,

    esp1 = false, esp2 = false, espFolder = nil, espHl = {}, espBox = {},

    bhOn = false, bhRadius = 14, bhSize = 4, bhSpeed = 2,
    bhPull = true, bhPullForce = 180, bhAngle = 0,
    bhParts = {}, bhFolder = nil, lastBhPull = 0,
    bhSavedHRP = nil, bhOtherBodies = {}, bhAllSee = true,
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

local function getChar() return plr.Character end
local function getHum()
    local c = getChar()
    if not c then return nil end
    return c:FindFirstChildOfClass("Humanoid")
end
local function getRoot()
    local c = getChar()
    if not c then return nil end
    return c:FindFirstChild("HumanoidRootPart")
end
local function getSeat()
    local h = getHum()
    if not h then return nil end
    return h.SeatPart
end

local function getVehicle()
    local seat = getSeat()
    if not seat then
        S.cachedRoot = nil; S.cachedSeat = nil; S.cachedModel = nil; S.cachedConstraints = nil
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
    if model then
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("LinearVelocity") then table.insert(cons.linear, d)
            elseif d:IsA("BodyVelocity") then table.insert(cons.bodyV, d)
            elseif d:IsA("BodyGyro") then table.insert(cons.bodyG, d)
            elseif d:IsA("AlignOrientation") then table.insert(cons.alignO, d) end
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
    if type(row) ~= "table" then return false, "数据库行格式异常" end
    local moqKey, moqVal = nil, nil
    for k, v in pairs(row) do
        if tostring(k):lower():find("moq", 1, true) then
            moqKey = tostring(k)
            moqVal = v
            break
        end
    end
    if not moqKey then return false, "该真实UID记录中未找到moq字段" end
    if moqVal == nil then return false, "moq字段为空" end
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
                local okD, data = pcall(function() return HttpService:JSONDecode(body) end)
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
        local ok, v = pcall(function() return controls:GetMoveVector() end)
        if ok and typeof(v) == "Vector3" then
            x = v.X; z = v.Z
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
        if math.abs(x) < 0.05 and math.abs(st.SteerFloat) > 0.05 then x = st.SteerFloat end
        if math.abs(z) < 0.05 and math.abs(st.ThrottleFloat) > 0.05 then z = -st.ThrottleFloat end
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
    S.pfBV = nil; S.pfBG = nil; S.pfPart = nil; S.pfRot = nil
    local h = getHum()
    if h then
        pcall(function()
            h.PlatformStand = false
            h.Jump = false
        end)
    end
end

local function startPlayerFly()
    if S.closed or not S.moqStarted then notify("请先启动 MOQ"); return end
    if S.teleActive then stopTeleportFly() end
    local root = getRoot()
    if not root or root.Anchored then notify("没有可飞行的角色"); return end
    local hum = getHum()

    S.pfPart = root
    S.pfTarget = root.Position
    S.pfRot = root.CFrame - root.Position
    S.playerFly = true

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
    bv.MaxForce = Vector3.new(1e7,1e7,1e7)
    bv.Velocity = Vector3.zero
    bv.P = 12500
    bv.Parent = root
    S.pfBV = bv

    local bg = Instance.new("BodyGyro")
    bg.Name = "MOQ_PlayerFlyBG"
    bg.MaxTorque = Vector3.new(1e7,1e7,1e7)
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
        if not p or not p.Parent or p.Anchored then stopPlayerFly(); return end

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
            pcall(function() S.pfBV.Velocity = (S.pfTarget - p.Position) * 8 end)
        end
        if S.pfBG and S.pfBG.Parent then
            pcall(function() S.pfBG.CFrame = tcf end)
        end
    end

    PF1 = RunService.RenderStepped:Connect(function(dt) if not S.closed then step(dt) end end)
    PF2 = RunService.Heartbeat:Connect(function(dt) if not S.closed then step(dt) end end)
end

local function togglePlayerFly()
    if S.playerFly then
        stopPlayerFly()
        notify("玩家飞行已关闭")
    else
        startPlayerFly()
        if S.playerFly then notify("玩家飞行已开启") end
    end
end

-- 传送飞行
local function getTelePart()
    local vr = getVehicle()
    if vr and S.ufoCompat then return vr end
    return getRoot()
end

local function stopTeleportFly()
    if not S.teleActive then return end
    S.teleActive = false
    S.teleUpHeld = false; S.teleDownHeld = false
    if TC1 then pcall(function() TC1:Disconnect() end); TC1 = nil end
    if TC2 then pcall(function() TC2:Disconnect() end); TC2 = nil end
    if S.teleBV and S.teleBV.Parent then pcall(function() S.teleBV:Destroy() end) end
    if S.teleBG and S.teleBG.Parent then pcall(function() S.teleBG:Destroy() end) end
    S.teleBV = nil; S.teleBG = nil; S.telePart = nil; S.teleRot = nil
    local h = getHum()
    if h then pcall(function() h.PlatformStand = false; h.Jump = false end) end
    local rt = getRoot()
    if rt then
        pcall(function()
            rt.AssemblyLinearVelocity = Vector3.zero
            rt.Velocity = Vector3.zero
            rt.AssemblyAngularVelocity = Vector3.zero
        end)
    end
end

local function startTeleportFly()
    if S.closed or not S.moqStarted then notify("请先启动 MOQ"); return end
    if S.playerFly then stopPlayerFly() end
    local pt = getTelePart()
    if not pt or pt.Anchored then notify("没有可起飞的角色/载具"); return end

    S.telePart = pt
    S.teleTarget = pt.Position
    S.teleRot = pt.CFrame - pt.Position
    S.teleActive = true

    pcall(function() if controls and controls.Enable then controls:Enable() end end)
    pcall(function() if pt:CanSetNetworkOwnership() then pt:SetNetworkOwner(plr) end end)

    local hum = getHum()
    if hum and pt == getRoot() then
        pcall(function()
            hum.PlatformStand = true
            hum:ChangeState(Enum.HumanoidStateType.Physics)
        end)
    end

    local bv = Instance.new("BodyVelocity")
    bv.Name = "MOQ_TeleBV"
    bv.MaxForce = Vector3.new(1e7,1e7,1e7)
    bv.Velocity = Vector3.zero
    bv.P = 12500
    bv.Parent = pt
    S.teleBV = bv

    local bg = Instance.new("BodyGyro")
    bg.Name = "MOQ_TeleBG"
    bg.MaxTorque = Vector3.new(1e7,1e7,1e7)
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
        if not p or not p.Parent or p.Anchored then stopTeleportFly(); return end

        local wm, vy = getNativeMoveInput()
        if wm.Magnitude > 0.05 then S.teleTarget += wm.Unit * S.teleSpeed * dt end
        if vy ~= 0 then S.teleTarget += Vector3.new(0, vy * S.teleSpeed * dt, 0) end

        local rot = S.teleRot or (p.CFrame - p.Position)
        local tcf = CFrame.new(S.teleTarget) * rot
        pcall(function()
            p.CFrame = tcf
            p.AssemblyLinearVelocity = Vector3.zero
            p.Velocity = Vector3.zero
            p.AssemblyAngularVelocity = Vector3.zero
        end)
        if S.teleBV and S.teleBV.Parent then
            pcall(function() S.teleBV.Velocity = (S.teleTarget - p.Position) * 8 end)
        end
        if S.teleBG and S.teleBG.Parent then
            pcall(function() S.teleBG.CFrame = tcf end)
        end
    end

    TC1 = RunService.RenderStepped:Connect(function(dt) if not S.closed then lm(dt) end end)
    TC2 = RunService.Heartbeat:Connect(function(dt) if not S.closed then lm(dt) end end)
end

local function toggleTeleportFly()
    if S.teleActive then
        stopTeleportFly()
        notify("传送飞行已关闭")
    else
        startTeleportFly()
        if S.teleActive then notify("传送飞行已开启") end
    end
end

-- 本地 / 聊天 / 甩飞 / 自瞄
local function applyLocalPlayer()
    local h = getHum()
    if h and S.infHealth then
        pcall(function() h.MaxHealth = 9e9; h.Health = 9e9 end)
    end
    local c = getChar()
    if c and S.noclip then
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") then pcall(function() d.CanCollide = false end) end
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
    pcall(function() StarterGui:SetCore("ChatSend", text, "All") end)
end

local function flingNearbyPlayers()
    local rt = getRoot()
    if not rt then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= plr and p.Character then
            local tr = p.Character:FindFirstChild("HumanoidRootPart")
            if tr and (tr.Position - rt.Position).Magnitude < 80 then
                pcall(function()
                    local bv = Instance.new("BodyVelocity")
                    bv.MaxForce = Vector3.new(1e7,1e7,1e7)
                    bv.Velocity = Vector3.new(math.random(-200,200), 300, math.random(-200,200))
                    bv.Parent = tr
                    task.delay(0.5, function() if bv and bv.Parent then bv:Destroy() end end)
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
                        if ag < ba then ba = ag; best = tr end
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
                    hl.Name = "MOQ_HL_" .. p.Name
                    hl.FillColor = Color3.fromRGB(255,60,80)
                    hl.OutlineColor = Color3.new(1,1,1)
                    hl.FillTransparency = 0.5
                    hl.OutlineTransparency = 0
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
                    bg.Name = "MOQ_BOX_" .. p.Name
                    bg.Adornee = head
                    bg.AlwaysOnTop = true
                    bg.Size = UDim2.fromOffset(64,78)
                    bg.StudsOffset = Vector3.new(0, 3, 0)
                    bg.Parent = S.espFolder

                    local box = Instance.new("Frame")
                    box.BackgroundTransparency = 1
                    box.AnchorPoint = Vector2.new(0.5,0.5)
                    box.Position = UDim2.fromScale(0.5,0.58)
                    box.Size = UDim2.fromOffset(40,54)
                    box.Parent = bg
                    local st = Instance.new("UIStroke")
                    st.Color = Color3.fromRGB(255,80,80)
                    st.Thickness = 1.5
                    st.Parent = box

                    local nm = Instance.new("TextLabel")
                    nm.BackgroundTransparency = 1
                    nm.Size = UDim2.new(1,0,0,14)
                    nm.Position = UDim2.fromOffset(0,-16)
                    nm.Text = p.Name
                    nm.TextColor3 = Color3.new(1,1,1)
                    nm.TextSize = 10
                    nm.Font = Enum.Font.GothamBold
                    nm.TextStrokeTransparency = 0.4
                    nm.Parent = bg

                    local ds = Instance.new("TextLabel")
                    ds.BackgroundTransparency = 1
                    ds.Size = UDim2.new(1,0,0,14)
                    ds.Position = UDim2.fromOffset(0,66)
                    ds.TextColor3 = Color3.fromRGB(180,240,255)
                    ds.TextSize = 10
                    ds.Font = Enum.Font.GothamMedium
                    ds.TextStrokeTransparency = 0.4
                    ds.Parent = bg

                    local hb = Instance.new("Frame")
                    hb.BackgroundColor3 = Color3.fromRGB(25,25,25)
                    hb.BorderSizePixel = 0
                    hb.Size = UDim2.fromOffset(40,4)
                    hb.Position = UDim2.fromOffset(12,0)
                    hb.Parent = bg
                    local hbf = Instance.new("Frame")
                    hbf.BackgroundColor3 = Color3.fromRGB(60,220,100)
                    hbf.BorderSizePixel = 0
                    hbf.Size = UDim2.fromScale(1,1)
                    hbf.Parent = hb

                    ent = { gui = bg, stroke = st, dist = ds, hp = hbf, hpBack = hb }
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
        if S.espFolder then S.espFolder:Destroy(); S.espFolder = nil end
    end
end

-- 全服可见 + 吸取所有人的黑洞
local function clearBlackHole()
    for _, p in ipairs(S.bhParts) do
        if p and p.Parent then pcall(function() p:Destroy() end) end
    end
    table.clear(S.bhParts)

    for p, bv in pairs(S.bhOtherBodies) do
        if bv and bv.Parent then pcall(function() bv:Destroy() end) end
    end
    table.clear(S.bhOtherBodies)

    if S.bhFolder and S.bhFolder.Parent then
        S.bhFolder:Destroy()
    end
    S.bhFolder = nil

    if S.bhSavedHRP then
        local saved = S.bhSavedHRP
        local part = saved.part
        if part and part.Parent then
            pcall(function()
                if part:IsA("Part") then
                    part.Shape = saved.shape
                end
                part.Size = saved.size
                part.Color = saved.color
                part.Material = saved.material
                part.Transparency = saved.transparency
                part.CanCollide = saved.cancollide
                part.TopSurface = saved.topsurface
                part.BottomSurface = saved.bottomsurface
                part.CastShadow = saved.castshadow
            end)
        end
        local hum = getHum()
        if hum then
            pcall(function()
                hum.PlatformStand = saved.platform
            end)
        end
        S.bhSavedHRP = nil
    end
end

local function setupCopiedBlackHoleCore()
    if S.bhSavedHRP then
        local part = S.bhSavedHRP.part
        if part and part.Parent then
            pcall(function()
                part.Size = Vector3.new(S.bhSize * 2.2, S.bhSize * 2.2, S.bhSize * 2.2)
            end)
        end
        return
    end

    local root = getRoot()
    if not root then return end
    local hum = getHum()

    S.bhSavedHRP = {
        part = root,
        size = root.Size,
        color = root.Color,
        material = root.Material,
        transparency = root.Transparency,
        cancollide = root.CanCollide,
        shape = root:IsA("Part") and root.Shape or Enum.PartType.Block,
        topsurface = root.TopSurface,
        bottomsurface = root.BottomSurface,
        castshadow = root.CastShadow,
        platform = hum and hum.PlatformStand or false,
    }

    pcall(function()
        if root:IsA("Part") then
            root.Shape = Enum.PartType.Ball
        end
        root.Size = Vector3.new(S.bhSize * 2.2, S.bhSize * 2.2, S.bhSize * 2.2)
        root.Color = Color3.fromRGB(0, 0, 0)
        root.Material = Enum.Material.Neon
        root.Transparency = 0.12
        root.CanCollide = true
        root.TopSurface = Enum.SurfaceType.Smooth
        root.BottomSurface = Enum.SurfaceType.Smooth
        root.CastShadow = false
    end)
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
end

local function ensureBlackHoleParts()
    local count = 8
    if not S.bhFolder or not S.bhFolder.Parent then
        local f = Instance.new("Folder")
        f.Name = "MOQ_BlackHole_Local"
        f.Parent = workspace
        S.bhFolder = f
    end

    while #S.bhParts < count do
        local p = Instance.new("Part")
        p.Shape = Enum.PartType.Ball
        p.Anchored = true
        p.CanCollide = false
        p.CanQuery = false
        p.CanTouch = false
        p.Material = Enum.Material.Neon
        p.Color = Color3.fromRGB(0,0,0)
        p.Size = Vector3.new(S.bhSize, S.bhSize, S.bhSize)
        p.TopSurface = Enum.SurfaceType.Smooth
        p.BottomSurface = Enum.SurfaceType.Smooth
        p.Parent = S.bhFolder

        local light = Instance.new("PointLight")
        light.Color = Color3.fromRGB(140, 70, 255)
        light.Range = 22
        light.Brightness = 2.5
        light.Parent = p

        table.insert(S.bhParts, p)
    end
    while #S.bhParts > count do
        local p = table.remove(S.bhParts)
        if p and p.Parent then p:Destroy() end
    end
    for _, p in ipairs(S.bhParts) do
        p.Size = Vector3.new(S.bhSize, S.bhSize, S.bhSize)
    end
end

local function updateBlackHole(dt, now)
    if not S.bhOn or not S.moqStarted or S.closed then
        if S.bhFolder or S.bhSavedHRP then clearBlackHole() end
        return
    end
    local rt = getRoot() or getTelePart()
    if not rt then return end

    setupCopiedBlackHoleCore()
    ensureBlackHoleParts()

    local center = rt.Position
    S.bhAngle += S.bhSpeed * dt

    local n = #S.bhParts
    for i, p in ipairs(S.bhParts) do
        local ang = S.bhAngle + (i - 1) * (math.pi * 2 / n)
        local pos = center + Vector3.new(
            math.cos(ang) * S.bhRadius,
            math.sin(ang * 2) * (S.bhRadius * 0.28),
            math.sin(ang) * S.bhRadius
        )
        pcall(function()
            p.CFrame = CFrame.new(pos) * CFrame.Angles(ang, ang * 1.5, ang)
        end)
    end

    if S.bhPull and now - S.lastBhPull >= 0.08 then
        S.lastBhPull = now
        local radius = S.bhRadius * 3
        local myChar = getChar()
        local myPart = getRoot()

        local op = OverlapParams.new()
        op.FilterType = Enum.RaycastFilterType.Exclude
        op.FilterDescendantsInstances = { myChar, S.bhFolder }
        local parts = {}
        pcall(function()
            parts = workspace:GetPartBoundsInRadius(center, radius, op)
        end)

        for _, p in ipairs(parts) do
            if p and p.Parent and p ~= myPart and not p.Anchored then
                local diff = center - p.Position
                local dist = diff.Magnitude
                if dist > 0.5 and dist < radius then
                    local dir = diff.Unit
                    local tangent = center:Cross(diff)
                    if tangent.Magnitude > 0.01 then
                        tangent = tangent.Unit
                    else
                        tangent = Vector3.zero
                    end
                    local finalDir = (dir + tangent * 0.35).Unit
                    local pullVel = finalDir * math.clamp(S.bhPullForce * (1 - dist / radius * 0.5), 40, 600)

                    pcall(function()
                        if p:CanSetNetworkOwnership() then
                            p:SetNetworkOwner(plr)
                        end
                    end)

                    pcall(function()
                        p.AssemblyLinearVelocity = pullVel
                    end)
                    pcall(function()
                        p:ApplyImpulse(finalDir * p.AssemblyMass * S.bhPullForce * 0.25)
                    end)

                    local cons = p:FindFirstChildWhichIsA("LinearVelocity")
                    if cons then
                        pcall(function()
                            cons.VectorVelocity = pullVel
                            cons.Enabled = true
                        end)
                    end
                end
            end
        end

        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= plr and other.Character then
                local tr = other.Character:FindFirstChild("HumanoidRootPart")
                if tr and not tr.Anchored then
                    local diff = center - tr.Position
                    local dist = diff.Magnitude
                    if dist > 0.5 and dist < radius then
                        local dir = diff.Unit
                        local tangent = center:Cross(diff)
                        if tangent.Magnitude > 0.01 then tangent = tangent.Unit else tangent = Vector3.zero end
                        local finalDir = (dir + tangent * 0.25).Unit

                        pcall(function()
                            if tr:CanSetNetworkOwnership() then
                                tr:SetNetworkOwner(plr)
                            end
                        end)

                        local bv = S.bhOtherBodies[tr]
                        if not bv or not bv.Parent then
                            bv = Instance.new("BodyVelocity")
                            bv.Name = "MOQ_BH_Attract"
                            bv.MaxForce = Vector3.new(1e7,1e7,1e7)
                            bv.P = 15000
                            bv.Parent = tr
                            S.bhOtherBodies[tr] = bv
                        end
                        pcall(function()
                            bv.Velocity = finalDir * math.clamp(S.bhPullForce * 1.6, 80, 500)
                        end)

                        pcall(function()
                            tr:ApplyImpulse(finalDir * tr.AssemblyMass * S.bhPullForce * 0.45)
                        end)

                        if S.bhSavedHRP and S.bhSavedHRP.part == rt then
                            local targetPos = tr.Position - dir * math.max(2, S.bhSize)
                            if (rt.Position - targetPos).Magnitude < radius then
                                pcall(function()
                                    rt.AssemblyLinearVelocity = (targetPos - rt.Position).Unit * math.min(220, S.bhPullForce * 1.2)
                                end)
                            end
                        end
                    else
                        local bv = S.bhOtherBodies[tr]
                        if bv and bv.Parent then bv:Destroy() end
                        S.bhOtherBodies[tr] = nil
                    end
                end
            end
        end
    end
end

local function toggleBlackHole()
    S.bhOn = not S.bhOn
    if S.bhOn then
        setupCopiedBlackHoleCore()
        ensureBlackHoleParts()
        notify("全服黑洞已开启（所有人可见/吸取）")
    else
        clearBlackHole()
        notify("环绕黑洞已关闭")
    end
end

-- 飞碟按钮 / 清扫 / 驱动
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
        if p.Name == "MOQDock" or p.Name == "MOQ_NDS_Dock" then return true end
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
                if t:find(k) then return b end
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
    for b in pairs(HB) do fireBtn(b, false) end
    table.clear(HB)
end

local function setKey(kc, down)
    if S.cachedKeys[kc] == down then return end
    S.cachedKeys[kc] = down
    pcall(function()
        local VIM = game:GetService("VirtualInputManager")
        if VIM then VIM:SendKeyEvent(down, kc, false, game) end
    end)
end

local function clearKeys()
    for kc, down in pairs(S.cachedKeys) do
        if down then
            pcall(function()
                local VIM = game:GetService("VirtualInputManager")
                if VIM then VIM:SendKeyEvent(false, kc, false, game) end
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
            if it:IsA("Tool") and match(it.Name) then return it end
        end
    end
    for _, it in ipairs(c:GetChildren()) do
        if it:IsA("Tool") and match(it.Name) then return it end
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
    local tool = getSweepTool()
    if tool and h then
        if tool.Parent ~= getChar() then pcall(function() h:EquipTool(tool) end) end
        pcall(function() tool:Activate() end)
    end
end

local function applyDrive(th, st, dt, yd)
    local rt, seat = getVehicle()
    if not rt or rt.Anchored then return false end

    if S.ufoCompat then
        local gb = findBtn("出发","Go")
        local bb = findBtn("加速","Boost")
        local lb = findBtn("←","左")
        local rb = findBtn("→","右")

        if gb and S.forwardDir and not S.goClicked then
            S.goClicked = true
            fireBtn(gb, true)
            task.delay(0.08, function() if gb and gb.Parent then fireBtn(gb, false) end end)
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
        pcall(function()
            seat.Throttle = th > 0.1 and 1 or (th < -0.1 and -1 or 0)
            seat.Steer = st > 0.1 and 1 or (st < -0.1 and -1 or 0)
        end)
    end

    if S.ufoCompat then
        local fw = rt.CFrame.LookVector
        local ff = Vector3.new(fw.X, 0, fw.Z)
        if ff.Magnitude < 0.01 then ff = Vector3.new(0,0,-1) end
        ff = ff.Unit

        if S.smartSpeed then
            S.boostTimer += dt
            if S.boostTimer >= math.max(0.2, S.boostDuration) then
                S.boostTimer = 0
                S.currentSpeed = math.clamp(S.currentSpeed + S.boostAmount, 1, 300)
            end
        end

        local desired = ff * S.currentSpeed * math.abs(th) * (th >= 0 and 1 or -1)
        local cons = S.cachedConstraints
        if cons then
            for _, lv in ipairs(cons.linear) do
                pcall(function() lv.VectorVelocity = desired; lv.Enabled = true end)
            end
            for _, bv in ipairs(cons.bodyV) do
                pcall(function() bv.Velocity = desired end)
            end
        end
        pcall(function()
            rt.AssemblyLinearVelocity = desired
            rt.Velocity = desired
        end)

        if st ~= 0 and math.abs(yd) > 0.01 then
            local yr = math.rad(yd) * (st >= 0 and -1 or 1)
            pcall(function() rt.AssemblyAngularVelocity = Vector3.new(0, yr, 0) end)
        else
            pcall(function() rt.AssemblyAngularVelocity = Vector3.zero end)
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
    if not rt then rt = getRoot(); md = getChar() end
    if not rt then return 0, 1 end
    local now = os.clock()
    if now - S.lastRayCheck < 0.15 then return S.rayAvoidSteer, S.rayAvoidThrottleScale end
    S.lastRayCheck = now

    local og = rt.Position + Vector3.new(0, 2, 0)
    local lk = rt.CFrame.LookVector
    local fl = Vector3.new(lk.X, 0, lk.Z)
    if fl.Magnitude < 0.01 then
        S.rayAvoidSteer = 0; S.rayAvoidThrottleScale = 1; return 0,1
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

-- 主 UI（MOQ）
local mainUiOk, mainUiErr = pcall(function()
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

    local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(1,0); cr.Parent = mf
    local sr = Instance.new("UIStroke"); sr.Color = Color3.fromRGB(210,220,255)
    sr.Transparency = 0.5; sr.Thickness = 1.8; sr.Parent = mf

    local tb = Instance.new("TextButton")
    tb.Size = UDim2.fromScale(1,1)
    tb.BackgroundTransparency = 1
    tb.BorderSizePixel = 0
    tb.Text = "MOQ"
    tb.TextColor3 = Color3.new(1,1,1)
    tb.TextSize = 20
    tb.Font = Enum.Font.GothamBold
    tb.AutoButtonColor = false
    tb.Active = true
    tb.Parent = mf

    local hd = Instance.new("Frame")
    hd.BackgroundColor3 = Color3.fromRGB(18,20,28)
    hd.BackgroundTransparency = 0.2
    hd.Size = UDim2.new(1,0,0,30)
    hd.Visible = false
    hd.Active = true
    hd.Parent = mf

    local hl = Instance.new("TextLabel")
    hl.BackgroundTransparency = 1
    hl.Size = UDim2.new(1,-110,1,0)
    hl.Position = UDim2.fromOffset(10,0)
    hl.Text = "MOQ 控制面板"
    hl.TextColor3 = Color3.new(1,1,1)
    hl.TextSize = 12
    hl.Font = Enum.Font.GothamBold
    hl.TextXAlignment = Enum.TextXAlignment.Left
    hl.Active = true
    hl.Parent = hd

    local function topBtn(text, x, w, color)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(w,22)
        b.Position = UDim2.fromOffset(x,4)
        b.BackgroundColor3 = color
        b.BorderSizePixel = 0
        b.Text = text
        b.TextColor3 = Color3.new(1,1,1)
        b.TextSize = 11
        b.Font = Enum.Font.GothamBold
        b.AutoButtonColor = false
        b.Active = true
        b.Parent = hd
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,6); c.Parent = b
        return b
    end

    local colTop = topBtn("收起", 386, 38, Color3.fromRGB(60,65,78))
    local clsTop = topBtn("×", 428, 24, Color3.fromRGB(150,45,45))

    local bn = Instance.new("Frame")
    bn.BackgroundColor3 = Color3.fromRGB(24,32,44)
    bn.BackgroundTransparency = 0.15
    bn.BorderSizePixel = 0
    bn.Size = UDim2.new(1,-10,0,32)
    bn.Position = UDim2.fromOffset(5,32)
    bn.Visible = false
    bn.Parent = mf
    local bnc = Instance.new("UICorner"); bnc.CornerRadius = UDim.new(0,8); bnc.Parent = bn
    local bns = Instance.new("UIStroke"); bns.Color = Color3.fromRGB(100,180,255); bns.Transparency = 0.6; bns.Parent = bn

    local bnl = Instance.new("TextLabel")
    bnl.BackgroundTransparency = 1
    bnl.Size = UDim2.new(1,-110,1,0)
    bnl.Position = UDim2.fromOffset(8,0)
    bnl.Text = "公告：是否启动MOQ？"
    bnl.TextColor3 = Color3.fromRGB(220,240,255)
    bnl.TextSize = 11
    bnl.Font = Enum.Font.GothamBold
    bnl.TextXAlignment = Enum.TextXAlignment.Left
    bnl.Parent = bn

    local sy = Instance.new("TextButton")
    sy.Size = UDim2.fromOffset(48,22)
    sy.Position = UDim2.new(1,-104,0,5)
    sy.BackgroundColor3 = Color3.fromRGB(40,135,85)
    sy.BorderSizePixel = 0
    sy.Text = "启动"
    sy.TextColor3 = Color3.new(1,1,1)
    sy.TextSize = 11
    sy.Font = Enum.Font.GothamBold
    sy.AutoButtonColor = false
    sy.Parent = bn
    local syc = Instance.new("UICorner"); syc.CornerRadius = UDim.new(0,6); syc.Parent = sy

    local sn = Instance.new("TextButton")
    sn.Size = UDim2.fromOffset(48,22)
    sn.Position = UDim2.new(1,-52,0,5)
    sn.BackgroundColor3 = Color3.fromRGB(130,45,45)
    sn.BorderSizePixel = 0
    sn.Text = "停止"
    sn.TextColor3 = Color3.new(1,1,1)
    sn.TextSize = 11
    sn.Font = Enum.Font.GothamBold
    sn.AutoButtonColor = false
    sn.Parent = bn
    local snc = Instance.new("UICorner"); snc.CornerRadius = UDim.new(0,6); snc.Parent = sn

    local bd = Instance.new("Frame")
    bd.BackgroundTransparency = 1
    bd.Size = UDim2.new(1,-10,1,-70)
    bd.Position = UDim2.fromOffset(5,68)
    bd.Visible = false
    bd.Parent = mf

    local sb = Instance.new("ScrollingFrame")
    sb.BackgroundColor3 = Color3.fromRGB(16,18,25)
    sb.BackgroundTransparency = 0.25
    sb.BorderSizePixel = 0
    sb.Size = UDim2.new(0,96,1,0)
    sb.CanvasSize = UDim2.new(0,0,0,0)
    sb.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sb.ScrollBarThickness = 2
    sb.Parent = bd
    local sbc = Instance.new("UICorner"); sbc.CornerRadius = UDim.new(0,10); sbc.Parent = sb

    local ph = Instance.new("Frame")
    ph.BackgroundColor3 = Color3.fromRGB(16,18,25)
    ph.BackgroundTransparency = 0.25
    ph.BorderSizePixel = 0
    ph.Size = UDim2.new(1,-102,1,0)
    ph.Position = UDim2.fromOffset(102,0)
    ph.ClipsDescendants = true
    ph.Parent = bd
    local phc = Instance.new("UICorner"); phc.CornerRadius = UDim.new(0,10); phc.Parent = ph

    local tabs = {
        {"用户信息","userinfo"},
        {"本地玩家","local"},
        {"通用","general"},
        {"旋转与范围","rotate"},
        {"玩家飞行","pfly"},
        {"传送与甩飞","tele"},
        {"全服黑洞","bh"},
        {"自动发言","chat"},
        {"透视","esp"},
        {"时间与自瞄","misc"},
    }

    local pages, tbs = {}, {}

    local function mkPage(n)
        local p = Instance.new("ScrollingFrame")
        p.Name = n
        p.BackgroundTransparency = 1
        p.BorderSizePixel = 0
        p.Size = UDim2.new(1,-8,1,-8)
        p.Position = UDim2.fromOffset(4,4)
        p.CanvasSize = UDim2.new(0,0,0,0)
        p.AutomaticCanvasSize = Enum.AutomaticSize.Y
        p.ScrollBarThickness = 2
        p.Visible = false
        p.Parent = ph
        return p
    end

    local function lab(pa, t, y)
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Size = UDim2.new(1,-8,0,16)
        l.Position = UDim2.fromOffset(4,y)
        l.Text = t
        l.TextColor3 = Color3.fromRGB(180,195,215)
        l.TextSize = 11
        l.Font = Enum.Font.Gotham
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = pa
        return l
    end

    local function inp(pa, def, y, h)
        local b = Instance.new("TextBox")
        b.BackgroundColor3 = Color3.fromRGB(30,34,44)
        b.BorderSizePixel = 0
        b.Size = UDim2.new(1,-8,0,h or 22)
        b.Position = UDim2.fromOffset(4,y)
        b.Text = tostring(def)
        b.TextColor3 = Color3.new(1,1,1)
        b.TextSize = 11
        b.Font = Enum.Font.GothamMedium
        b.ClearTextOnFocus = false
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.Parent = pa
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,6); c.Parent = b
        local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0,6); pad.Parent = b
        return b
    end

    local function btn(pa, text, y, col, h)
        local b = Instance.new("TextButton")
        b.BackgroundColor3 = col or Color3.fromRGB(42,105,75)
        b.BorderSizePixel = 0
        b.Size = UDim2.new(1,-8,0,h or 22)
        b.Position = UDim2.fromOffset(4,y)
        b.Text = text
        b.TextColor3 = Color3.new(1,1,1)
        b.TextSize = 11
        b.Font = Enum.Font.GothamMedium
        b.AutoButtonColor = false
        b.Parent = pa
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,6); c.Parent = b
        return b
    end

    local function half(pa, lt, rt, y, lc, rc)
        local l = Instance.new("TextButton")
        l.BackgroundColor3 = lc or Color3.fromRGB(45,88,145)
        l.BorderSizePixel = 0
        l.Size = UDim2.new(0.5,-6,0,22)
        l.Position = UDim2.fromOffset(4,y)
        l.Text = lt
        l.TextColor3 = Color3.new(1,1,1)
        l.TextSize = 11
        l.Font = Enum.Font.GothamMedium
        l.AutoButtonColor = false
        l.Parent = pa
        local c1 = Instance.new("UICorner"); c1.CornerRadius = UDim.new(0,6); c1.Parent = l

        local r = Instance.new("TextButton")
        r.BackgroundColor3 = rc or Color3.fromRGB(45,88,145)
        r.BorderSizePixel = 0
        r.Size = UDim2.new(0.5,-6,0,22)
        r.Position = UDim2.new(0.5,2,0,y)
        r.Text = rt
        r.TextColor3 = Color3.new(1,1,1)
        r.TextSize = 11
        r.Font = Enum.Font.GothamMedium
        r.AutoButtonColor = false
        r.Parent = pa
        local c2 = Instance.new("UICorner"); c2.CornerRadius = UDim.new(0,6); c2.Parent = r
        return l,r
    end

    local function info(pa, k, v, y)
        local bx = Instance.new("Frame")
        bx.BackgroundColor3 = Color3.fromRGB(28,32,42)
        bx.BackgroundTransparency = 0.25
        bx.BorderSizePixel = 0
        bx.Size = UDim2.new(1,-8,0,20)
        bx.Position = UDim2.fromOffset(4,y)
        bx.Parent = pa
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,5); c.Parent = bx
        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Size = UDim2.fromScale(1,1)
        t.Text = "  "..k..": "..tostring(v)
        t.TextColor3 = Color3.fromRGB(160,230,240)
        t.TextSize = 10
        t.Font = Enum.Font.GothamMedium
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.TextTruncate = Enum.TextTruncate.AtEnd
        t.Parent = bx
    end

    for _, tab in ipairs(tabs) do pages[tab[2]] = mkPage(tab[2]) end

    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0,4)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = sb
    local sp = Instance.new("UIPadding")
    sp.PaddingLeft=UDim.new(0,4); sp.PaddingRight=UDim.new(0,4); sp.PaddingTop=UDim.new(0,4)
    sp.Parent = sb

    local function selTab(k)
        for kk, pp in pairs(pages) do pp.Visible = (kk==k) end
        for kk, bb in pairs(tbs) do
            bb.BackgroundColor3 = (kk==k) and Color3.fromRGB(60,110,180) or Color3.fromRGB(30,34,45)
        end
    end

    for i, tab in ipairs(tabs) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1,0,0,22)
        b.BackgroundColor3 = Color3.fromRGB(30,34,45)
        b.BorderSizePixel = 0
        b.Text = tab[1]
        b.TextColor3 = Color3.fromRGB(220,230,245)
        b.TextSize = 10
        b.Font = Enum.Font.GothamMedium
        b.AutoButtonColor = false
        b.LayoutOrder = i
        b.Parent = sb
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,6); c.Parent = b
        b.MouseButton1Click:Connect(function() if not S.closed then selTab(tab[2]) end end)
        tbs[tab[2]] = b
    end

    -- 1 用户信息
    do
        local p = pages["userinfo"]
        local cid = "N/A"
        pcall(function() cid = game:GetService("RbxAnalyticsService"):GetClientId() or "N/A" end)
        local rg = "HK"
        pcall(function()
            local ok, r = pcall(function() return LocalizationService:GetCountryRegionId() end)
            if ok and r then rg = tostring(r) end
        end)
        local lc = tostring(LocalizationService.RobloxLocaleId or "zh-cn")
        local ex = "Delta"
        pcall(function() if type(identifyexecutor)=="function" then ex=identifyexecutor() end end)
        local jid = game.JobId
        if jid == "" then jid = tostring(game.GameId) end

        local y = 4
        local function ai(k,v) info(p,k,v,y); y+=24 end
        ai("您的用户昵称", plr.DisplayName)
        ai("您的用户名", plr.Name)
        ai("您的用户ID", tostring(plr.UserId))
        ai("您的客户端ID", cid)
        ai("您的地区", rg)
        ai("您的语言", lc)
        ai("您的账户年龄(天)", tostring(plr.AccountAge))
        ai("您的账户年龄(年)", string.format("%.2f", plr.AccountAge/365))
        ai("您使用的注入器", ex)
        ai("您当前服务器的ID", jid)
        ai("您当前的服务器位置ID", tostring(game.PlaceId))
    end

    -- 2 本地玩家
    do
        local p = pages["local"]
        lab(p,"行走速度",4); local wi=inp(p,20,20); local wb=btn(p,"应用行走速度",46)
        lab(p,"跳跃力",72); local ji=inp(p,60,88); local jb=btn(p,"应用跳跃力",114)
        local ib=btn(p,"无限血量：关",140,Color3.fromRGB(65,65,72))
        local nb=btn(p,"穿墙：关",166,Color3.fromRGB(65,65,72))

        wb.MouseButton1Click:Connect(function()
            local n=tonumber(wi.Text)
            if n then local h=getHum(); if h then h.WalkSpeed=math.clamp(n,1,500) end end
        end)
        jb.MouseButton1Click:Connect(function()
            local n=tonumber(ji.Text)
            if n then local h=getHum(); if h then pcall(function() h.UseJumpPower=true; h.JumpPower=math.clamp(n,10,500) end) end end
        end)
        ib.MouseButton1Click:Connect(function()
            S.infHealth=not S.infHealth
            ib.Text=S.infHealth and "无限血量：开" or "无限血量：关"
            ib.BackgroundColor3=S.infHealth and Color3.fromRGB(40,130,80) or Color3.fromRGB(65,65,72)
            if S.infHealth then applyLocalPlayer() end
        end)
        nb.MouseButton1Click:Connect(function()
            S.noclip=not S.noclip
            nb.Text=S.noclip and "穿墙：开" or "穿墙：关"
            nb.BackgroundColor3=S.noclip and Color3.fromRGB(40,130,80) or Color3.fromRGB(65,65,72)
            if S.noclip then applyLocalPlayer() end
        end)
    end

    -- 3 通用
    do
        local p = pages["general"]
        local y = 4
        local function tg(onTxt, offTxt, def, cb)
            local b=btn(p, def and onTxt or offTxt, y, def and Color3.fromRGB(40,125,80) or Color3.fromRGB(65,65,72))
            y+=26
            b.MouseButton1Click:Connect(function()
                local on=cb()
                b.Text=on and onTxt or offTxt
                b.BackgroundColor3=on and Color3.fromRGB(40,125,80) or Color3.fromRGB(65,65,72)
            end)
            return b
        end
        tg("自动清扫：开","自动清扫：关",S.autoSweep,function() S.autoSweep=not S.autoSweep; return S.autoSweep end)
        tg("飞碟兼容：开","飞碟兼容：关",S.ufoCompat,function() S.ufoCompat=not S.ufoCompat; return S.ufoCompat end)
        tg("智能避障：开","智能避障：关",S.smartAvoid,function() S.smartAvoid=not S.smartAvoid; return S.smartAvoid end)
        tg("自动驾驶：关","自动驾驶：开",S.driving,function() S.driving=not S.driving; return S.driving end)
        local cbb=btn(p,"关闭脚本（需二次确认）",y+4,Color3.fromRGB(155,45,45))
        cbb.MouseButton1Click:Connect(function() if CSRef then CSRef() end end)
    end

    -- 4 旋转与范围
    do
        local p = pages["rotate"]
        lab(p,"驾驶速度",4); local si=inp(p,S.driveSpeed,20)
        lab(p,"转向间隔(秒)",46); local tii=inp(p,S.turnIntervalSec,62)
        lab(p,"每次转向角度(0-50°)",88); local tai=inp(p,S.turnAngleDeg,104)
        lab(p,"转向持续时间(秒)",130); local tdi=inp(p,S.turnDurationSec,146)
        lab(p,"脉冲间隔(10-50ms)",172); local pi=inp(p,S.turnPulseMs,188)
        local db,tdb=half(p,"行驶方向：前进","转向方向：右转",214)
        local atb=btn(p,"自动转向：开",240,Color3.fromRGB(40,125,80))
        local smb=btn(p,"速度智能调节：开",266,Color3.fromRGB(40,125,80))
        lab(p,"自动增加速度 / 持续时间(秒)",292)
        local bi=inp(p,S.boostAmount,310)
        local bdi=inp(p,S.boostDuration,336)

        si.FocusLost:Connect(function()
            local n=tonumber(si.Text)
            if n and n>0 then
                S.driveSpeed=math.clamp(n,5,300)
                S.currentSpeed=S.driveSpeed
                si.Text=tostring(S.driveSpeed)
            end
        end)
        tii.FocusLost:Connect(function()
            local n=tonumber(tii.Text)
            if n and n>0 then
                S.turnIntervalSec=math.clamp(n,0.1,120)
                tii.Text=tostring(S.turnIntervalSec)
            end
        end)
        tai.FocusLost:Connect(function()
            local n=tonumber(tai.Text)
            if n then
                S.turnAngleDeg=math.clamp(math.floor(n),0,50)
                tai.Text=tostring(S.turnAngleDeg)
            end
        end)
        tdi.FocusLost:Connect(function()
            local n=tonumber(tdi.Text)
            if n and n>0 then
                S.turnDurationSec=math.clamp(n,0.05,30)
                tdi.Text=tostring(S.turnDurationSec)
            end
        end)
        pi.FocusLost:Connect(function()
            local n=tonumber(pi.Text)
            if n then
                S.turnPulseMs=math.clamp(math.floor(n),10,50)
                pi.Text=tostring(S.turnPulseMs)
            end
        end)
        bi.FocusLost:Connect(function()
            local n=tonumber(bi.Text)
            if n then
                S.boostAmount=math.clamp(math.floor(n),1,100)
                bi.Text=tostring(S.boostAmount)
            end
        end)
        bdi.FocusLost:Connect(function()
            local n=tonumber(bdi.Text)
            if n and n>0 then
                S.boostDuration=math.clamp(n,0.2,30)
                bdi.Text=tostring(S.boostDuration)
            end
        end)
        db.MouseButton1Click:Connect(function() S.forwardDir=not S.forwardDir; db.Text=S.forwardDir and "行驶方向：前进" or "行驶方向：后退" end)
        tdb.MouseButton1Click:Connect(function() S.turnRight=not S.turnRight; tdb.Text=S.turnRight and "转向方向：右转" or "转向方向：左转" end)
        atb.MouseButton1Click:Connect(function() S.autoTurn=not S.autoTurn; atb.Text=S.autoTurn and "自动转向：开" or "自动转向：关"; atb.BackgroundColor3=S.autoTurn and Color3.fromRGB(40,125,80) or Color3.fromRGB(65,65,72) end)
        smb.MouseButton1Click:Connect(function() S.smartSpeed=not S.smartSpeed; smb.Text=S.smartSpeed and "速度智能调节：开" or "速度智能调节：关"; smb.BackgroundColor3=S.smartSpeed and Color3.fromRGB(40,125,80) or Color3.fromRGB(65,65,72) end)
    end

    -- 5 玩家飞行
    do
        local p = pages["pfly"]
        lab(p,"玩家飞行速度",4)
        local fsi = inp(p,S.playerFlySpeed,20)
        local fb = btn(p,"玩家飞行：关",46,Color3.fromRGB(65,65,72),26)
        local ub,db = half(p,"▲ 上升(按住)","▼ 下降(按住)",78)
        lab(p,"操作说明",106)
        local tip = Instance.new("TextLabel")
        tip.BackgroundTransparency=1
        tip.Position=UDim2.fromOffset(4,124)
        tip.Size=UDim2.new(1,-8,0,60)
        tip.Text="WASD/摇杆：前后左右\nSpace / E / 跳跃键：上升\nShift / Ctrl / Q / C：下降\n开启后 RenderStepped + Heartbeat 双锁防拉回"
        tip.TextColor3=Color3.fromRGB(170,205,230)
        tip.TextSize=10
        tip.Font=Enum.Font.Gotham
        tip.TextWrapped=true
        tip.TextXAlignment=Enum.TextXAlignment.Left
        tip.TextYAlignment=Enum.TextYAlignment.Top
        tip.Parent=p

        fsi.FocusLost:Connect(function()
            local n=tonumber(fsi.Text)
            if n and n>0 then S.playerFlySpeed=math.clamp(n,5,2000); fsi.Text=tostring(S.playerFlySpeed) end
        end)
        fb.MouseButton1Click:Connect(function()
            togglePlayerFly()
            fb.Text=S.playerFly and "玩家飞行：开" or "玩家飞行：关"
            fb.BackgroundColor3=S.playerFly and Color3.fromRGB(40,125,80) or Color3.fromRGB(65,65,72)
        end)
        ub.MouseButton1Down:Connect(function() S.pfUpHeld=true end)
        ub.MouseButton1Up:Connect(function() S.pfUpHeld=false end)
        ub.MouseLeave:Connect(function() S.pfUpHeld=false end)
        db.MouseButton1Down:Connect(function() S.pfDownHeld=true end)
        db.MouseButton1Up:Connect(function() S.pfDownHeld=false end)
        db.MouseLeave:Connect(function() S.pfDownHeld=false end)
    end

    -- 6 传送与甩飞
    do
        local p = pages["tele"]
        lab(p,"传送飞行速度",4); local tsi=inp(p,S.teleSpeed,20)
        local tbt=btn(p,"传送飞行：关",46,Color3.fromRGB(65,65,72),24)
        local ub,db=half(p,"▲ 上升(按住)","▼ 下降(按住)",74)
        lab(p,"坐标传送 X / Y / Z",100)
        local xi=inp(p,"0",118); xi.Size=UDim2.new(0.33,-4,0,22)
        local yi=inp(p,"50",118); yi.Size=UDim2.new(0.33,-4,0,22); yi.Position=UDim2.new(0.33,0,0,118)
        local zi=inp(p,"0",118); zi.Size=UDim2.new(0.33,-4,0,22); zi.Position=UDim2.new(0.66,0,0,118)
        local tpb=btn(p,"传送到坐标",144)
        local tpab=btn(p,"传送到准星/前方",170,Color3.fromRGB(55,95,150))
        local flb=btn(p,"甩飞附近玩家",196,Color3.fromRGB(140,60,60))

        tsi.FocusLost:Connect(function()
            local n=tonumber(tsi.Text)
            if n and n>0 then S.teleSpeed=math.clamp(n,5,2000); tsi.Text=tostring(S.teleSpeed) end
        end)
        tbt.MouseButton1Click:Connect(function()
            toggleTeleportFly()
            tbt.Text=S.teleActive and "传送飞行：开" or "传送飞行：关"
            tbt.BackgroundColor3=S.teleActive and Color3.fromRGB(40,125,80) or Color3.fromRGB(65,65,72)
        end)
        ub.MouseButton1Down:Connect(function() S.teleUpHeld=true end)
        ub.MouseButton1Up:Connect(function() S.teleUpHeld=false end)
        ub.MouseLeave:Connect(function() S.teleUpHeld=false end)
        db.MouseButton1Down:Connect(function() S.teleDownHeld=true end)
        db.MouseButton1Up:Connect(function() S.teleDownHeld=false end)
        db.MouseLeave:Connect(function() S.teleDownHeld=false end)
        tpb.MouseButton1Click:Connect(function()
            local pt=getTelePart(); if not pt then return end
            local tg=Vector3.new(tonumber(xi.Text) or pt.Position.X, tonumber(yi.Text) or pt.Position.Y, tonumber(zi.Text) or pt.Position.Z)
            if S.teleActive then S.teleTarget=tg else pcall(function() pt.CFrame=CFrame.new(tg)*(pt.CFrame-pt.Position) end) end
            notify("已传送至坐标")
        end)
        tpab.MouseButton1Click:Connect(function()
            local pt=getTelePart(); local cam=workspace.CurrentCamera
            if not pt or not cam then return end
            local pr=RaycastParams.new(); pr.FilterType=Enum.RaycastFilterType.Exclude
            if getChar() then pr.FilterDescendantsInstances={getChar()} end
            local hit=workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector*500, pr)
            local tp=hit and (hit.Position+Vector3.new(0,5,0)) or (cam.CFrame.Position+cam.CFrame.LookVector*50)
            if S.teleActive then S.teleTarget=tp else pcall(function() pt.CFrame=CFrame.new(tp)*(pt.CFrame-pt.Position) end) end
            notify("已传送到准星位置")
        end)
        flb.MouseButton1Click:Connect(flingNearbyPlayers)
    end

    -- 7 全服黑洞（已修复 szi 缺少 end 的语法错误）
    do
        local p = pages["bh"]
        lab(p,"环绕黑洞半径",4); local ri=inp(p,S.bhRadius,20)
        lab(p,"球体大小",46); local szi=inp(p,S.bhSize,62)
        lab(p,"旋转速度",88); local spi=inp(p,S.bhSpeed,104)
        lab(p,"引力强度",130); local fi=inp(p,S.bhPullForce,146)
        local bhBtn=btn(p,"全服黑洞：关",174,Color3.fromRGB(65,65,72),26)
        local pullBtn=btn(p,"引力吸取：开",204,Color3.fromRGB(40,125,80),24)
        local clrBtn=btn(p,"立即清除黑洞",230,Color3.fromRGB(140,60,60),24)

        ri.FocusLost:Connect(function()
            local n=tonumber(ri.Text)
            if n then
                S.bhRadius=math.clamp(n,3,60)
                ri.Text=tostring(S.bhRadius)
            end
        end)
        szi.FocusLost:Connect(function()
            local n=tonumber(szi.Text)
            if n then
                S.bhSize=math.clamp(n,1,20)
                szi.Text=tostring(S.bhSize)
                if S.bhOn then
                    setupCopiedBlackHoleCore()
                end
            end
        end)
        spi.FocusLost:Connect(function()
            local n=tonumber(spi.Text)
            if n then
                S.bhSpeed=math.clamp(n,0.1,15)
                spi.Text=tostring(S.bhSpeed)
            end
        end)
        fi.FocusLost:Connect(function()
            local n=tonumber(fi.Text)
            if n then
                S.bhPullForce=math.clamp(n,10,2000)
                fi.Text=tostring(S.bhPullForce)
            end
        end)
        bhBtn.MouseButton1Click:Connect(function()
            toggleBlackHole()
            bhBtn.Text=S.bhOn and "全服黑洞：开" or "全服黑洞：关"
            bhBtn.BackgroundColor3=S.bhOn and Color3.fromRGB(40,125,80) or Color3.fromRGB(65,65,72)
        end)
        pullBtn.MouseButton1Click:Connect(function()
            S.bhPull=not S.bhPull
            pullBtn.Text=S.bhPull and "引力吸取：开" or "引力吸取：关"
            pullBtn.BackgroundColor3=S.bhPull and Color3.fromRGB(40,125,80) or Color3.fromRGB(65,65,72)
        end)
        clrBtn.MouseButton1Click:Connect(function()
            S.bhOn=false
            clearBlackHole()
            bhBtn.Text="全服黑洞：关"
            bhBtn.BackgroundColor3=Color3.fromRGB(65,65,72)
            notify("已清除黑洞")
        end)
    end

    -- 8 自动发言
    do
        local p = pages["chat"]
        lab(p,"自动发言内容",4); local ti=inp(p,S.chatText,20)
        lab(p,"间隔(秒)",46); local ii=inp(p,S.chatInterval,62)
        local cb=btn(p,"自动发言：关",88,Color3.fromRGB(65,65,72),24)
        local nowBtn=btn(p,"立即发送当前内容",114,Color3.fromRGB(55,95,150),24)

        ti.FocusLost:Connect(function() S.chatText=ti.Text end)
        ii.FocusLost:Connect(function() local n=tonumber(ii.Text); if n and n>0.5 then S.chatInterval=math.clamp(n,0.5,120); ii.Text=tostring(S.chatInterval) end end)
        cb.MouseButton1Click:Connect(function()
            S.autoChat=not S.autoChat
            cb.Text=S.autoChat and "自动发言：开" or "自动发言：关"
            cb.BackgroundColor3=S.autoChat and Color3.fromRGB(40,125,80) or Color3.fromRGB(65,65,72)
        end)
        nowBtn.MouseButton1Click:Connect(function()
            S.chatText=ti.Text
            sendChatMessage(S.chatText)
            notify("已立即发送")
        end)
    end

    -- 9 透视
    do
        local p = pages["esp"]
        lab(p,"两种透视可独立开启",4)
        local e1=btn(p,"透视1 Highlight高亮：关",24,Color3.fromRGB(65,65,72),24)
        local e2=btn(p,"透视2 方框+名字+距离+血条：关",50,Color3.fromRGB(65,65,72),24)
        local cl=btn(p,"清除全部透视",76,Color3.fromRGB(120,55,55),24)

        e1.MouseButton1Click:Connect(function()
            S.esp1=not S.esp1
            e1.Text=S.esp1 and "透视1 Highlight高亮：开" or "透视1 Highlight高亮：关"
            e1.BackgroundColor3=S.esp1 and Color3.fromRGB(40,125,80) or Color3.fromRGB(65,65,72)
            updateESP()
        end)
        e2.MouseButton1Click:Connect(function()
            S.esp2=not S.esp2
            e2.Text=S.esp2 and "透视2 方框+名字+距离+血条：开" or "透视2 方框+名字+距离+血条：关"
            e2.BackgroundColor3=S.esp2 and Color3.fromRGB(40,125,80) or Color3.fromRGB(65,65,72)
            updateESP()
        end)
        cl.MouseButton1Click:Connect(function()
            S.esp1=false; S.esp2=false
            e1.Text="透视1 Highlight高亮：关"; e1.BackgroundColor3=Color3.fromRGB(65,65,72)
            e2.Text="透视2 方框+名字+距离+血条：关"; e2.BackgroundColor3=Color3.fromRGB(65,65,72)
            updateESP()
        end)
    end

    -- 10 时间与自瞄
    do
        local p = pages["misc"]
        lab(p,"时间 (0-24 小时)",4); local ti=inp(p,string.format("%.1f",Lighting.ClockTime),20)
        local sb2=btn(p,"设置时间",46)
        local pb=btn(p,"暂停/恢复时间流动：关",72,Color3.fromRGB(65,65,72))
        lab(p,"自瞄范围 (Studs)",100); local ri=inp(p,S.aimRange,116)
        lab(p,"自瞄平滑度 (0.05-1)",142); local asi=inp(p,S.aimSpeed,158)
        local ab=btn(p,"自瞄：关",184,Color3.fromRGB(65,65,72),24)

        sb2.MouseButton1Click:Connect(function()
            local n=tonumber(ti.Text)
            if n then Lighting.ClockTime=math.clamp(n,0,24); S.savedClockTime=Lighting.ClockTime end
        end)
        pb.MouseButton1Click:Connect(function()
            S.timePaused=not S.timePaused
            pb.Text=S.timePaused and "暂停/恢复时间流动：开" or "暂停/恢复时间流动：关"
            pb.BackgroundColor3=S.timePaused and Color3.fromRGB(40,125,80) or Color3.fromRGB(65,65,72)
            if S.timePaused then S.savedClockTime=Lighting.ClockTime end
        end)
        ri.FocusLost:Connect(function() local n=tonumber(ri.Text); if n and n>0 then S.aimRange=math.clamp(n,10,1000); ri.Text=tostring(S.aimRange) end end)
        asi.FocusLost:Connect(function() local n=tonumber(asi.Text); if n then S.aimSpeed=math.clamp(n,0.05,1); asi.Text=tostring(S.aimSpeed) end end)
        ab.MouseButton1Click:Connect(function()
            S.aimbotEnabled=not S.aimbotEnabled
            ab.Text=S.aimbotEnabled and "自瞄：开" or "自瞄：关"
            ab.BackgroundColor3=S.aimbotEnabled and Color3.fromRGB(40,125,80) or Color3.fromRGB(65,65,72)
        end)
    end

    selTab("userinfo")

    local exd=false
    local exs=UDim2.fromOffset(470,300)
    local cls=UDim2.fromOffset(120,44)
    local exc=UDim.new(0,18)
    local clc=UDim.new(1,0)
    local twi=TweenInfo.new(0.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)

    local function setExpanded(v)
        exd=v
        tb.Visible=not v
        hd.Visible=v
        bn.Visible=v
        bd.Visible=v
        TweenService:Create(mf,twi,{Size=v and exs or cls}):Play()
        TweenService:Create(cr,twi,{CornerRadius=v and exc or clc}):Play()
    end

    local function updateBanner()
        bnl.Text = S.moqStarted and "公告：MOQ 已启动" or "公告：是否启动MOQ？"
    end

    sy.MouseButton1Click:Connect(function()
        if S.closed then return end
        notify("正在校验 Supabase 真实UID 与 MOQ 值...")
        verifySupabase(function(ok, msg)
            if not ok then
                if _G.MOQ_KillAll then _G.MOQ_KillAll(msg) end
                return
            end
            S.moqStarted = true
            updateBanner()
            notify("Supabase 校验通过，MOQ 已启动")
            if _G.MOQ_OnStartChanged then _G.MOQ_OnStartChanged(true) end
        end)
    end)

    sn.MouseButton1Click:Connect(function()
        S.moqStarted=false
        S.driving=false
        S.autoChat=false
        stopPlayerFly()
        stopTeleportFly()
        clearBlackHole()
        clearKeys()
        clearHeldBtns()
        S.bhOn=false
        updateBanner()
        notify("MOQ 已停止")
        if _G.MOQ_OnStartChanged then _G.MOQ_OnStartChanged(false) end
    end)

    local sup=false
    tb.MouseButton1Click:Connect(function()
        if S.closed then return end
        if sup then sup=false; return end
        setExpanded(not exd)
    end)
    colTop.MouseButton1Click:Connect(function() if not S.closed then setExpanded(false) end end)

    -- 拖动
    local drg=false
    local mvd=false
    local sm=Vector2.new(0,0)
    local sp=Vector2.new(0,0)
    local dcs={}
    local function canDrag(t)
        return t==tb or t==mf or t==hd or t==hl
    end

    dcs[#dcs+1]=UserInputService.InputBegan:Connect(function(inp2)
        if S.closed then return end
        if inp2.UserInputType~=Enum.UserInputType.MouseButton1 and inp2.UserInputType~=Enum.UserInputType.Touch then return end
        if not canDrag(inp2.Target) then return end
        drg=true; mvd=false; sup=false
        local ap=mf.AbsolutePosition
        mf.AnchorPoint=Vector2.new(0,0)
        mf.Position=UDim2.fromOffset(ap.X,ap.Y)
        sp=Vector2.new(ap.X,ap.Y)
        sm=Vector2.new(inp2.Position.X,inp2.Position.Y)
    end)

    dcs[#dcs+1]=UserInputService.InputChanged:Connect(function(inp2)
        if not drg then return end
        if inp2.UserInputType~=Enum.UserInputType.MouseMovement and inp2.UserInputType~=Enum.UserInputType.Touch then return end
        local cm=Vector2.new(inp2.Position.X,inp2.Position.Y)
        local d=cm-sm
        if d.Magnitude>8 then mvd=true; sup=true end
        local vp=workspace.CurrentCamera.ViewportSize
        local w,h=mf.AbsoluteSize.X,mf.AbsoluteSize.Y
        mf.Position=UDim2.fromOffset(
            math.clamp(sp.X+d.X,0,math.max(0,vp.X-w)),
            math.clamp(sp.Y+d.Y,0,math.max(0,vp.Y-h))
        )
    end)

    dcs[#dcs+1]=UserInputService.InputEnded:Connect(function(inp2)
        if not drg then return end
        if inp2.UserInputType~=Enum.UserInputType.MouseButton1 and inp2.UserInputType~=Enum.UserInputType.Touch then return end
        drg=false
        if mvd then task.delay(0.15,function() sup=false end) end
    end)

    -- 关闭二级确认
    local cfg=nil
    local function closeScript()
        if S.closed then return end
        S.closed=true
        S.driving=false
        stopPlayerFly()
        stopTeleportFly()
        clearBlackHole()
        clearKeys()
        clearHeldBtns()
        if S.espFolder then S.espFolder:Destroy(); S.espFolder=nil end
        if _G.MOQ_CloseNDS then pcall(_G.MOQ_CloseNDS) end
        for _,c in ipairs(CN) do pcall(function() c:Disconnect() end) end
        for _,c in ipairs(dcs) do pcall(function() c:Disconnect() end) end
        table.clear(CN); table.clear(dcs)
        if cfg and cfg.Parent then cfg:Destroy(); cfg=nil end
        if sg and sg.Parent then sg:Destroy(); sg=nil end
        notify("MOQ 脚本已关闭")
    end
    CSRef=closeScript

    local function showCloseConfirm()
        if S.closed or cfg then return end
        cfg=Instance.new("ScreenGui")
        cfg.Name="MOQCloseConfirm"; cfg.ResetOnSpawn=false
        cfg.IgnoreGuiInset=true; cfg.DisplayOrder=1000000; cfg.Parent=pg

        local ov=Instance.new("Frame"); ov.Size=UDim2.fromScale(1,1)
        ov.BackgroundColor3=Color3.new(0,0,0); ov.BackgroundTransparency=0.5
        ov.BorderSizePixel=0; ov.Parent=cfg

        local dg=Instance.new("Frame"); dg.AnchorPoint=Vector2.new(0.5,0.5)
        dg.Position=UDim2.fromScale(0.5,0.5); dg.Size=UDim2.fromOffset(340,176)
        dg.BackgroundColor3=Color3.fromRGB(22,22,22); dg.BorderSizePixel=0; dg.Parent=cfg
        local dc=Instance.new("UICorner"); dc.CornerRadius=UDim.new(0,16); dc.Parent=dg
        local ds=Instance.new("UIStroke"); ds.Color=Color3.fromRGB(255,80,80)
        ds.Transparency=0.5; ds.Thickness=1.5; ds.Parent=dg

        local ms=Instance.new("TextLabel"); ms.BackgroundTransparency=1
        ms.Size=UDim2.new(1,-32,0,88); ms.Position=UDim2.fromOffset(16,16)
        ms.Text="是否强制关闭MOQ脚本？这就说明你的功能会被强制关闭"
        ms.TextColor3=Color3.new(1,1,1); ms.TextSize=14; ms.Font=Enum.Font.GothamMedium
        ms.TextWrapped=true; ms.TextXAlignment=Enum.TextXAlignment.Center
        ms.TextYAlignment=Enum.TextYAlignment.Center; ms.Parent=dg

        local ys=Instance.new("TextButton"); ys.Size=UDim2.fromOffset(140,36)
        ys.Position=UDim2.fromOffset(16,120); ys.BackgroundColor3=Color3.fromRGB(180,40,40)
        ys.BorderSizePixel=0; ys.Text="确认关闭"; ys.TextColor3=Color3.new(1,1,1)
        ys.TextSize=13; ys.Font=Enum.Font.GothamBold; ys.AutoButtonColor=false; ys.Parent=dg
        local yc=Instance.new("UICorner"); yc.CornerRadius=UDim.new(0,10); yc.Parent=ys

        local ns=Instance.new("TextButton"); ns.Size=UDim2.fromOffset(140,36)
        ns.Position=UDim2.fromOffset(184,120); ns.BackgroundColor3=Color3.fromRGB(60,60,60)
        ns.BorderSizePixel=0; ns.Text="取消"; ns.TextColor3=Color3.new(1,1,1)
        ns.TextSize=13; ns.Font=Enum.Font.GothamBold; ns.AutoButtonColor=false; ns.Parent=dg
        local nc=Instance.new("UICorner"); nc.CornerRadius=UDim.new(0,10); nc.Parent=ns

        ys.MouseButton1Click:Connect(function()
            if cfg then cfg:Destroy(); cfg=nil end
            closeScript()
        end)
        ns.MouseButton1Click:Connect(function()
            if cfg then cfg:Destroy(); cfg=nil end
        end)
    end

    clsTop.MouseButton1Click:Connect(showCloseConfirm)
    updateBanner()
    setExpanded(false)
end)

if not mainUiOk then
    showGlassError("MOQ 界面异常", "主面板创建失败", tostring(mainUiErr))
    return
end

_G.MOQ_KillAll = function(reason)
    S.verified=false
    S.moqStarted=false
    S.driving=false
    S.closed=true
    stopPlayerFly()
    stopTeleportFly()
    clearBlackHole()
    clearKeys()
    clearHeldBtns()
    if _G.MOQ_CloseNDS then pcall(_G.MOQ_CloseNDS) end
    for _,c in ipairs(CN) do pcall(function() c:Disconnect() end) end
    table.clear(CN)
    local g1=pg:FindFirstChild("MOQDock"); if g1 then g1:Destroy() end
    local g2=pg:FindFirstChild("MOQ_NDS_Dock"); if g2 then g2:Destroy() end
    showGlassError("SU数据库校验失败", "真实UID / MOQ值校验未通过，已强制关闭", reason)
end

-- 自然灾害专属
local isNDS=false
pcall(function()
    local nm=tostring(game.Name or ""):lower()
    if game.PlaceId==189707 or nm:find("natural disaster") or nm:find("自然灾害") then
        isNDS=true
    end
end)

local DL = {
    {zh="龙卷风",en="Tornado"},{zh="地震",en="Earthquake"},{zh="洪水",en="Flood"},
    {zh="海啸",en="Tsunami"},{zh="陨石",en="Meteor"},{zh="火山",en="Volcano"},
    {zh="酸雨",en="Acid Rain"},{zh="雷暴",en="Thunderstorm"},{zh="火灾",en="Fire"},
    {zh="暴风雪",en="Blizzard"},{zh="沙尘暴",en="Sandstorm"},{zh="飓风",en="Hurricane"},
    {zh="雪崩",en="Avalanche"},{zh="热浪",en="Heatwave"},{zh="太阳耀斑",en="Solar Flare"},
    {zh="宇宙飞船",en="Spaceship"},{zh="热气球",en="Balloon"},{zh="僵尸",en="Zombie"},
    {zh="流星雨",en="Meteor Shower"}
}

local NDS = {
    ui=nil, enabled=true,
    autoReady=true, antiKB=true, god=true, announce=true,
    hover=false, hoverH=300, hoverTarget=nil,
    lastPos=Vector3.zero, lastCF=nil,
    lastReady=0, lastScan=0,
    lastAnn=nil, lastChat="", lastChatT=0,
    lobbyCF=nil, conns={}, status=nil, main=nil
}

pcall(function()
    local r=getRoot()
    if r then NDS.lobbyCF=r.CFrame end
end)

local function ndsFindPlay()
    for _,d in ipairs(pg:GetDescendants()) do
        if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible and not isOwnUI(d) then
            local t=btnText(d):lower()
            if t=="play" or t=="ready" or t:find("开始游戏") or t:find("准备") or t:find("游玩") or t:find("加入") then
                return d
            end
        end
    end
    return nil
end

local function matchDisaster(raw)
    if not raw or #raw<2 then return nil end
    local txt=tostring(raw)
    local low=txt:lower()
    if low:find("当前灾难") or low:find("发送灾难") or low:find("moq自然灾害") then return nil end
    for _,d in ipairs(DL) do
        if txt:find(d.zh,1,true) then return d.zh end
        if low:find(d.en:lower(),1,true) then return d.en end
    end
    return nil
end

local function ndsDetectDisaster()
    for _,d in ipairs(pg:GetDescendants()) do
        if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) and d.Visible and not isOwnUI(d) then
            local h=matchDisaster(d.Text)
            if h then return h end
        end
    end
    for _,d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Model") or d:IsA("Folder") or d:IsA("BasePart") then
            local h=matchDisaster(d.Name)
            if h then return h end
        end
        if d:IsA("StringValue") or d:IsA("ObjectValue") then
            local h=matchDisaster(d.Value and tostring(d.Value) or d.Name)
            if h then return h end
        end
    end
    return nil
end

local function ndsAnnounce(name, force)
    if not name then return end
    if not force and NDS.lastAnn==name then return end
    NDS.lastAnn=name
    if NDS.status then NDS.status.Text="当前灾难: "..name end
    local msg="当前灾难: "..name
    if NDS.lastChat==msg and os.clock()-NDS.lastChatT<5 then return end
    NDS.lastChat=msg; NDS.lastChatT=os.clock()
    sendChatMessage(msg)
end

local function initNDS()
    if not isNDS then return end
    if NDS.ui and NDS.ui.Parent then return end

    local g=Instance.new("ScreenGui")
    g.Name="MOQ_NDS_Dock"; g.ResetOnSpawn=false
    g.IgnoreGuiInset=true; g.DisplayOrder=999997
    g.ZIndexBehavior=Enum.ZIndexBehavior.Sibling; g.Parent=pg

    local mn=Instance.new("Frame")
    mn.Name="MOQNDSFrame"; mn.AnchorPoint=Vector2.new(1,0)
    mn.Position=UDim2.new(1,-20,0,120)
    mn.Size=UDim2.fromOffset(160,44)
    mn.BackgroundColor3=Color3.fromRGB(18,12,8); mn.BackgroundTransparency=0.1
    mn.BorderSizePixel=0; mn.Active=true; mn.ClipsDescendants=true; mn.Parent=g
    local cc=Instance.new("UICorner"); cc.CornerRadius=UDim.new(1,0); cc.Parent=mn
    local st=Instance.new("UIStroke"); st.Color=Color3.fromRGB(255,170,60)
    st.Transparency=0.35; st.Thickness=1.8; st.Parent=mn

    local tg=Instance.new("TextButton")
    tg.Size=UDim2.fromScale(1,1); tg.BackgroundTransparency=1; tg.BorderSizePixel=0
    tg.Text="MOQ自然灾害"; tg.TextColor3=Color3.fromRGB(255,230,190); tg.TextSize=15
    tg.Font=Enum.Font.GothamBold; tg.AutoButtonColor=false; tg.Active=true; tg.Parent=mn

    local hd=Instance.new("Frame")
    hd.BackgroundColor3=Color3.fromRGB(28,18,10); hd.BackgroundTransparency=0.15
    hd.Size=UDim2.new(1,0,0,30); hd.Visible=false; hd.Active=true; hd.Parent=mn

    local hl=Instance.new("TextLabel")
    hl.BackgroundTransparency=1; hl.Size=UDim2.new(1,-72,1,0); hl.Position=UDim2.fromOffset(8,0)
    hl.Text="MOQ自然灾害"; hl.TextColor3=Color3.fromRGB(255,230,190); hl.TextSize=12
    hl.Font=Enum.Font.GothamBold; hl.TextXAlignment=Enum.TextXAlignment.Left
    hl.Active=true; hl.Parent=hd

    local cb=Instance.new("TextButton")
    cb.Size=UDim2.fromOffset(40,22); cb.Position=UDim2.new(1,-68,0,4)
    cb.BackgroundColor3=Color3.fromRGB(70,55,40); cb.BorderSizePixel=0
    cb.Text="收起"; cb.TextColor3=Color3.new(1,1,1); cb.TextSize=10
    cb.Font=Enum.Font.GothamBold; cb.AutoButtonColor=false; cb.Parent=hd
    local cbc=Instance.new("UICorner"); cbc.CornerRadius=UDim.new(0,6); cbc.Parent=cb

    local xb=Instance.new("TextButton")
    xb.Size=UDim2.fromOffset(24,22); xb.Position=UDim2.new(1,-26,0,4)
    xb.BackgroundColor3=Color3.fromRGB(150,45,45); xb.BorderSizePixel=0
    xb.Text="×"; xb.TextColor3=Color3.new(1,1,1); xb.TextSize=11
    xb.Font=Enum.Font.GothamBold; xb.AutoButtonColor=false; xb.Parent=hd
    local xbc=Instance.new("UICorner"); xbc.CornerRadius=UDim.new(0,6); xbc.Parent=xb

    local ct=Instance.new("ScrollingFrame")
    ct.BackgroundTransparency=1; ct.BorderSizePixel=0
    ct.Size=UDim2.new(1,-10,1,-34); ct.Position=UDim2.fromOffset(5,32)
    ct.CanvasSize=UDim2.new(0,0,0,360); ct.AutomaticCanvasSize=Enum.AutomaticSize.Y
    ct.ScrollBarThickness=2; ct.Visible=false; ct.Parent=mn

    local function mi(t,y)
        local bx=Instance.new("Frame")
        bx.BackgroundColor3=Color3.fromRGB(32,24,18); bx.BackgroundTransparency=0.2
        bx.BorderSizePixel=0; bx.Size=UDim2.new(1,-6,0,26)
        bx.Position=UDim2.fromOffset(2,y); bx.Parent=ct
        local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,6); c.Parent=bx
        local l=Instance.new("TextLabel")
        l.BackgroundTransparency=1; l.Size=UDim2.fromScale(1,1)
        l.Text="  "..t; l.TextColor3=Color3.fromRGB(255,210,140); l.TextSize=10
        l.Font=Enum.Font.GothamMedium; l.TextXAlignment=Enum.TextXAlignment.Left; l.Parent=bx
        return l
    end

    NDS.status=mi("状态：等待中",4)

    local function mt(a,b,def,y,cbfn)
        local bt4=Instance.new("TextButton")
        bt4.BackgroundColor3=def and Color3.fromRGB(140,85,30) or Color3.fromRGB(65,58,52)
        bt4.BorderSizePixel=0; bt4.Size=UDim2.new(1,-6,0,24)
        bt4.Position=UDim2.fromOffset(2,y); bt4.Text=def and a or b
        bt4.TextColor3=Color3.new(1,1,1); bt4.TextSize=11
        bt4.Font=Enum.Font.GothamMedium; bt4.AutoButtonColor=false; bt4.Parent=ct
        local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,6); c.Parent=bt4
        bt4.MouseButton1Click:Connect(function()
            if S.closed then return end
            local on=cbfn()
            bt4.Text=on and a or b
            bt4.BackgroundColor3=on and Color3.fromRGB(140,85,30) or Color3.fromRGB(65,58,52)
        end)
        return bt4
    end

    mt("自动准备/开始：开","自动准备/开始：关",NDS.autoReady,34,function() NDS.autoReady=not NDS.autoReady; return NDS.autoReady end)
    mt("防吹飞/防击退：开","防吹飞/防击退：关",NDS.antiKB,62,function() NDS.antiKB=not NDS.antiKB; return NDS.antiKB end)
    mt("无敌锁血：开","无敌锁血：关",NDS.god,90,function() NDS.god=not NDS.god; return NDS.god end)
    mt("开赛前发送灾难：开","开赛前发送灾难：关",NDS.announce,118,function() NDS.announce=not NDS.announce; return NDS.announce end)
    mt("高空安全悬停：关","高空安全悬停：开",NDS.hover,146,function()
        NDS.hover=not NDS.hover
        if NDS.hover then
            local r=getRoot()
            NDS.hoverTarget=(r and r.Position+Vector3.new(0,NDS.hoverH,0)) or Vector3.new(0,NDS.hoverH,0)
        end
        return NDS.hover
    end)

    local hi=Instance.new("TextBox")
    hi.BackgroundColor3=Color3.fromRGB(30,24,20); hi.BorderSizePixel=0
    hi.Size=UDim2.new(1,-6,0,24); hi.Position=UDim2.fromOffset(2,174)
    hi.Text=tostring(NDS.hoverH); hi.PlaceholderText="安全悬停高度"
    hi.TextColor3=Color3.new(1,1,1); hi.TextSize=11
    hi.Font=Enum.Font.GothamMedium; hi.Parent=ct
    local hic=Instance.new("UICorner"); hic.CornerRadius=UDim.new(0,6); hic.Parent=hi
    hi.FocusLost:Connect(function()
        local n=tonumber(hi.Text)
        if n and n>5 then NDS.hoverH=math.clamp(n,5,5000); hi.Text=tostring(NDS.hoverH) end
    end)

    local function ma(t,y,c)
        local b=Instance.new("TextButton")
        b.BackgroundColor3=c; b.BorderSizePixel=0
        b.Size=UDim2.new(1,-6,0,24); b.Position=UDim2.fromOffset(2,y)
        b.Text=t; b.TextColor3=Color3.new(1,1,1); b.TextSize=11
        b.Font=Enum.Font.GothamMedium; b.AutoButtonColor=false; b.Parent=ct
        local cc2=Instance.new("UICorner"); cc2.CornerRadius=UDim.new(0,6); cc2.Parent=b
        return b
    end

    local ab=ma("立即发送当前灾难",202,Color3.fromRGB(55,115,150))
    ab.MouseButton1Click:Connect(function()
        local dn=ndsDetectDisaster()
        if dn then ndsAnnounce(dn,true) else notify("暂未检测到灾难名") end
    end)

    local hnb=ma("立即上安全高度",230,Color3.fromRGB(150,95,35))
    hnb.MouseButton1Click:Connect(function()
        local r=getRoot(); if not r then return end
        NDS.hover=true; NDS.hoverTarget=r.Position+Vector3.new(0,NDS.hoverH,0)
        notify("已设置安全悬停高度")
    end)

    local lbb=ma("一键回大厅/安全点",258,Color3.fromRGB(55,95,150))
    lbb.MouseButton1Click:Connect(function()
        local r=getRoot(); if not r then return end
        local tg2=NDS.lobbyCF and NDS.lobbyCF.Position or Vector3.new(0,50,0)
        pcall(function()
            r.CFrame=CFrame.new(tg2+Vector3.new(0,5,0))
            r.AssemblyLinearVelocity=Vector3.zero
        end)
        notify("已返回大厅/安全点")
    end)

    local exd=false
    local exs=UDim2.fromOffset(210,304)
    local cls=UDim2.fromOffset(160,44)
    local exc=UDim.new(0,16)
    local clc=UDim.new(1,0)
    local tw2=TweenInfo.new(0.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)

    local function se2(v)
        exd=v
        tg.Visible=not v; hd.Visible=v; ct.Visible=v
        TweenService:Create(mn,tw2,{Size=v and exs or cls}):Play()
        TweenService:Create(cc,tw2,{CornerRadius=v and exc or clc}):Play()
    end

    local sup2=false
    tg.MouseButton1Click:Connect(function()
        if S.closed then return end
        if sup2 then sup2=false; return end
        se2(not exd)
    end)
    cb.MouseButton1Click:Connect(function() se2(false) end)
    xb.MouseButton1Click:Connect(function()
        NDS.enabled=false
        if g and g.Parent then g:Destroy() end
        NDS.ui=nil
        notify("MOQ自然灾害 已关闭")
    end)

    local drg2=false; local mvd2=false
    local sm2=Vector2.new(0,0); local sp2=Vector2.new(0,0)
    local function cd2(t) return t==tg or t==mn or t==hd or t==hl end

    NDS.conns[#NDS.conns+1]=UserInputService.InputBegan:Connect(function(inp3)
        if S.closed then return end
        if inp3.UserInputType~=Enum.UserInputType.MouseButton1 and inp3.UserInputType~=Enum.UserInputType.Touch then return end
        if not cd2(inp3.Target) then return end
        drg2=true; mvd2=false; sup2=false
        local ap=mn.AbsolutePosition
        mn.AnchorPoint=Vector2.new(0,0)
        mn.Position=UDim2.fromOffset(ap.X,ap.Y)
        sp2=Vector2.new(ap.X,ap.Y)
        sm2=Vector2.new(inp3.Position.X,inp3.Position.Y)
    end)

    NDS.conns[#NDS.conns+1]=UserInputService.InputChanged:Connect(function(inp3)
        if not drg2 then return end
        if inp3.UserInputType~=Enum.UserInputType.MouseMovement and inp3.UserInputType~=Enum.UserInputType.Touch then return end
        local cm=Vector2.new(inp3.Position.X,inp3.Position.Y)
        local d=cm-sm2
        if d.Magnitude>8 then mvd2=true; sup2=true end
        local vp=workspace.CurrentCamera.ViewportSize
        local w,h=mn.AbsoluteSize.X,mn.AbsoluteSize.Y
        mn.Position=UDim2.fromOffset(
            math.clamp(sp2.X+d.X,0,math.max(0,vp.X-w)),
            math.clamp(sp2.Y+d.Y,0,math.max(0,vp.Y-h))
        )
    end)

    NDS.conns[#NDS.conns+1]=UserInputService.InputEnded:Connect(function(inp3)
        if not drg2 then return end
        if inp3.UserInputType~=Enum.UserInputType.MouseButton1 and inp3.UserInputType~=Enum.UserInputType.Touch then return end
        drg2=false
        if mvd2 then task.delay(0.15,function() sup2=false end) end
    end)

    NDS.ui=g; NDS.main=mn
    se2(false)
    notify("已加载专属脚本：MOQ自然灾害")
end

_G.MOQ_OnStartChanged=function(started)
    if not isNDS then return end
    if started then
        if not NDS.ui or not NDS.ui.Parent then
            if NDS.enabled then initNDS() end
        elseif NDS.main then
            NDS.main.Visible=true
        end
    else
        if NDS.main then NDS.main.Visible=false end
    end
end

_G.MOQ_CloseNDS=function()
    for _,c in ipairs(NDS.conns) do pcall(function() c:Disconnect() end) end
    table.clear(NDS.conns)
    if NDS.ui and NDS.ui.Parent then NDS.ui:Destroy() end
    NDS.ui=nil
end

local function updateNDS(dt, now)
    if not isNDS or not S.moqStarted or S.closed then return end
    if not NDS.ui or not NDS.ui.Parent then return end

    local ch=getChar(); local hm=getHum(); local rt=getRoot()
    if not ch or not hm or not rt then return end

    if NDS.autoReady and now-NDS.lastReady>=1.2 then
        NDS.lastReady=now
        local pb=ndsFindPlay()
        if pb then
            if NDS.announce then
                local dn=ndsDetectDisaster()
                if dn then ndsAnnounce(dn,false) end
            end
            pcall(function()
                if type(firesignal)=="function" then
                    firesignal(pb.MouseButton1Click)
                    firesignal(pb.Activated)
                end
            end)
            pcall(function()
                local V=game:GetService("VirtualInputManager")
                if V then
                    local p=pb.AbsolutePosition+pb.AbsoluteSize*0.5
                    V:SendMouseButtonEvent(p.X,p.Y,0,true,game,0)
                    V:SendMouseButtonEvent(p.X,p.Y,0,false,game,0)
                end
            end)
        end
    end

    if NDS.god then
        pcall(function()
            if hm.MaxHealth<100000 then hm.MaxHealth=100000 end
            hm.Health=hm.MaxHealth
        end)
    end

    if NDS.antiKB then
        pcall(function()
            hm:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,false)
            hm:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false)
            hm:SetStateEnabled(Enum.HumanoidStateType.Physics,false)
        end)

        if not NDS.hover then
            if NDS.lastCF then
                local dist=(rt.Position-NDS.lastPos).Magnitude
                local vel=rt.AssemblyLinearVelocity.Magnitude
                if dist<90 and dist>12 and vel>110 then
                    pcall(function()
                        rt.CFrame=NDS.lastCF
                        rt.AssemblyLinearVelocity=Vector3.zero
                        rt.Velocity=Vector3.zero
                        rt.AssemblyAngularVelocity=Vector3.zero
                    end)
                else
                    if dist<120 then
                        NDS.lastPos=rt.Position; NDS.lastCF=rt.CFrame
                    else
                        NDS.lastPos=rt.Position; NDS.lastCF=rt.CFrame; NDS.lobbyCF=rt.CFrame
                    end
                end
            else
                NDS.lastPos=rt.Position; NDS.lastCF=rt.CFrame
            end
        else
            NDS.lastPos=rt.Position; NDS.lastCF=rt.CFrame
        end
    end

    if NDS.hover then
        if not NDS.hoverTarget then
            NDS.hoverTarget=rt.Position+Vector3.new(0,NDS.hoverH,0)
        end
        local tcf=CFrame.new(NDS.hoverTarget)*(rt.CFrame-rt.Position)
        pcall(function()
            rt.CFrame=tcf
            rt.AssemblyLinearVelocity=Vector3.zero
            rt.Velocity=Vector3.zero
        end)
    end

    if now-NDS.lastScan>=1.0 then
        NDS.lastScan=now
        local dn=ndsDetectDisaster()
        if dn then
            if NDS.status then NDS.status.Text="当前灾难: "..dn end
            if NDS.announce then ndsAnnounce(dn,false) end
        else
            if NDS.status then
                NDS.status.Text=NDS.hover and "状态：高空安全悬停中" or "状态：等待/监控中"
            end
        end
    end
end

-- 主循环
local okLoop, loopErr = pcall(function()
    CN[#CN+1]=RunService.Heartbeat:Connect(function(dt)
        if S.closed then return end
        local now=os.clock()

        if not S.moqStarted then
            clearKeys()
            clearHeldBtns()
            return
        end

        if S.infHealth or S.noclip then applyLocalPlayer() end
        if S.timePaused then Lighting.ClockTime=S.savedClockTime end

        if S.autoChat and now-S.lastChat>=S.chatInterval then
            S.lastChat=now
            sendChatMessage(S.chatText)
        end

        if S.esp1 or S.esp2 then
            if now-(S.lastEspCheck or 0)>=0.25 then
                S.lastEspCheck=now
                updateESP()
            end
        elseif S.espFolder then
            updateESP()
        end

        if S.aimbotEnabled then
            local tg3=getAimTarget()
            local cam=workspace.CurrentCamera
            if tg3 and cam then
                local acf=CFrame.lookAt(cam.CFrame.Position,tg3.Position)
                cam.CFrame=cam.CFrame:Lerp(acf,math.clamp(S.aimSpeed*0.3,0.05,0.5))
            end
        end

        updateBlackHole(dt, now)

        if isNDS then
            pcall(function() updateNDS(dt, now) end)
        end

        if S.playerFly or S.teleActive then return end

        if S.driving then
            local rt=getVehicle()
            if rt then
                local st=0
                local th=S.forwardDir and 1 or -1
                local yd=0
                if S.autoTurn then
                    if S.isTurning then
                        S.turnPhaseRemaining-=dt
                        st=S.turnRight and 1 or -1
                        yd=S.turnAngleDeg/math.max(0.05,S.turnDurationSec)
                        th*=0.75
                        if S.turnPhaseRemaining<=0 then
                            S.isTurning=false; S.cycleTimer=0; S.turnPhaseRemaining=0
                        end
                    else
                        S.cycleTimer+=dt
                        if S.cycleTimer>=math.max(0.1,S.turnIntervalSec) then
                            S.isTurning=true
                            S.turnPhaseRemaining=math.max(0.05,S.turnDurationSec)
                            S.cycleTimer=0
                        end
                    end
                end
                if S.smartAvoid then
                    local a,sc=checkAvoid()
                    if a~=0 then st=a; th*=sc; yd=math.max(yd,25) end
                end
                applyDrive(th,st,dt,yd)
            end
        end

        if S.autoSweep and now-S.lastSweep>=0.35 then
            S.lastSweep=now
            doSweep()
        end
    end)

    CN[#CN+1]=UserInputService.InputBegan:Connect(function(input,gp)
        if S.closed or gp then return end
        if input.KeyCode==Enum.KeyCode.T then
            toggleTeleportFly()
        elseif input.KeyCode==Enum.KeyCode.F then
            togglePlayerFly()
        end
    end)

    CN[#CN+1]=plr.CharacterAdded:Connect(function()
        if S.closed then return end
        stopPlayerFly()
        stopTeleportFly()
        clearBlackHole()
        clearKeys(); clearHeldBtns()
        S.driving=false; S.isTurning=false
        S.cachedRoot=nil; S.cachedSeat=nil; S.cachedModel=nil; S.cachedConstraints=nil
        S.espHl={}; S.espBox={}
        if isNDS then
            task.wait(0.5)
            local r=getRoot()
            if r then
                NDS.lastPos=r.Position; NDS.lastCF=r.CFrame
                if not NDS.lobbyCF then NDS.lobbyCF=r.CFrame end
            end
        end
    end)
end)

if not okLoop then
    showGlassError("MOQ 循环异常", "主循环启动失败", tostring(loopErr))
end

notify(isNDS and "MOQ 已就绪：点“启动”校验 KEY 并加载 MOQ自然灾害" or "MOQ 已就绪：点“启动”进行 Supabase KEY 校验")