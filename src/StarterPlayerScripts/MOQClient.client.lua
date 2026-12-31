-- ============================================================
-- MOQ 全功能全服同步版（完整修复 + 森林99个夜晚 + 手动面包店 + 扫月亮 + 自然灾害合入版）
-- 保留原 SUPA_URL / SUPA_KEY / 校验逻辑 / 主面板 / 全部现有功能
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

-- Supabase 配置（保持原样不改）
local SUPA_URL = "https://pzaztfmnmxyjaofjixnf.supabase.co"
local SUPA_KEY = "sb_publishable_XfmWX_bdRp7UDjhmO9ZTbA_psOChCcQ"
local SUPA_TABLES = { "users", "moq", "whitelist", "profiles" }
local SUPA_UID_COLS = { "uid", "user_id", "id" }

for _, n in ipairs({"MOQDock","MOQ_NDS_Dock","MOQ_99Nights_Dock","MOQ_Bakery_Dock","MOQ_Moon_Dock","MOQCloseConfirm","MOQ_GlassError","MOQFloat"}) do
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
    verifying = false,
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
    lastEspCheck = 0,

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
local PF_CONN, TC_CONN
local stopTeleportFly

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

CN[#CN + 1] = UserInputService.JumpRequest:Connect(function()
    S.lastJumpRequest = os.clock()
end)

local function getChar() return plr.Character end
local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid") or nil
end
local function getRoot()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart") or nil
end
local function getSeat()
    local h = getHum()
    return h and h.SeatPart or nil
end

local function getVehicle()
    local seat = getSeat()
    if not seat then
        S.cachedRoot, S.cachedSeat, S.cachedModel, S.cachedConstraints = nil, nil, nil, nil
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

    S.cachedSeat, S.cachedModel, S.cachedRoot = seat, model, root

    local cons = { linear = {}, bodyV = {}, bodyG = {}, alignO = {} }
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("LinearVelocity") then table.insert(cons.linear, d)
        elseif d:IsA("BodyVelocity") then table.insert(cons.bodyV, d)
        elseif d:IsA("BodyGyro") then table.insert(cons.bodyG, d)
        elseif d:IsA("AlignOrientation") then table.insert(cons.alignO, d)
        end
    end
    S.cachedConstraints = cons

    pcall(function()
        if root:CanSetNetworkOwnership() then root:SetNetworkOwner(plr) end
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
    local moqVal = nil
    for k, v in pairs(row) do
        if tostring(k):lower():find("moq", 1, true) then
            moqVal = v
            break
        end
    end
    if moqVal == nil then return false, "该真实UID记录中未找到moq字段" end
    local sv = tostring(moqVal)
    local low = sv:lower()
    if sv == "" or low == "nil" or low == "null" or low == "false"
        or low == "0" or low == "moq" or low == "none" or low == "no" then
        return false, "检测到占位/伪造moq值"
    end
    if type(moqVal) == "boolean" and not moqVal then return false, "moq授权为false" end
    if type(moqVal) == "number" and moqVal <= 0 then return false, "moq数值无效" end
    return true, "通过"
end

local function verifySupabase(cb)
    if S.verifying then return end
    S.verifying = true
    task.spawn(function()
        local uid = tostring(plr.UserId)
        local lastErr = "Supabase 未返回有效数据"
        local resultOk, resultMsg = false, lastErr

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
                        resultOk = okR
                        resultMsg = okR and "Supabase 真实UID与MOQ值校验通过" or ("真实UID已找到，但" .. msgR)
                        if okR then S.verified = true end
                        S.verifying = false
                        task.defer(cb, resultOk, resultMsg)
                        return
                    else
                        lastErr = "未找到真实UID: " .. uid
                    end
                else
                    lastErr = "HTTP " .. tostring(code) .. " / 表或字段不匹配"
                end
            end
        end

        S.verifying = false
        task.defer(cb, false, lastErr)
    end)
end

local function getNativeMoveInput()
    local x, z, vy = 0, 0, 0
    if controls then
        local ok, v = pcall(function() return controls:GetMoveVector() end)
        if ok and typeof(v) == "Vector3" then x, z = v.X, v.Z end
    end

    local kx, kz = 0, 0
    if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then kz -= 1 end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then kz += 1 end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then kx -= 1 end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then kx += 1 end
    if math.abs(x) < 0.05 and math.abs(z) < 0.05 and (kx ~= 0 or kz ~= 0) then x, z = kx, kz end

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

    if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E)
        or (hum and hum.Jump) or (os.clock() - S.lastJumpRequest < 0.25) or S.teleUpHeld or S.pfUpHeld then
        vy += 1
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
        or UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.C) or S.teleDownHeld or S.pfDownHeld then
        vy -= 1
    end

    return worldMove, vy
end

local function saveAndStyleChar(style)
    local c = getChar()
    if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
            if not S.pfSaved[p] then
                S.pfSaved[p] = {
                    Size = p.Size, Color = p.Color, Material = p.Material,
                    Transparency = p.Transparency, CanCollide = p.CanCollide,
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
    for p, st in pairs(S.pfSaved) do
        if p and p.Parent then
            pcall(function()
                p.Size, p.Color, p.Material, p.Transparency, p.CanCollide =
                    st.Size, st.Color, st.Material, st.Transparency, st.CanCollide
                if st.Shape and p:IsA("Part") then p.Shape = st.Shape end
            end)
        end
    end
    table.clear(S.pfSaved)
end

local function stopPlayerFly()
    if not S.playerFly then return end
    S.playerFly = false
    S.pfUpHeld, S.pfDownHeld = false, false

    if PF_CONN then PF_CONN:Disconnect(); PF_CONN = nil end
    if S.pfBV and S.pfBV.Parent then S.pfBV:Destroy() end
    if S.pfBG and S.pfBG.Parent then S.pfBG:Destroy() end
    S.pfBV, S.pfBG, S.pfPart, S.pfRot = nil, nil, nil, nil

    if not S.bhOn then restoreCharStyle() end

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
    if not root or root.Anchored then notify("没有可飞行角色"); return end
    local hum = getHum()

    S.pfPart = root
    S.pfTarget = root.Position
    S.pfRot = root.CFrame - root.Position
    S.playerFly = true

    if not S.bhOn then saveAndStyleChar("fly") end

    pcall(function()
        if controls and controls.Enable then controls:Enable() end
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

    PF_CONN = RunService.Heartbeat:Connect(function(dt)
        if not S.playerFly or S.closed or not S.moqStarted then
            stopPlayerFly()
            return
        end
        local p = S.pfPart
        if not p or not p.Parent or p.Anchored then stopPlayerFly(); return end

        local wm, vy = getNativeMoveInput()
        if wm.Magnitude > 0.05 then S.pfTarget += wm.Unit * S.playerFlySpeed * dt end
        if vy ~= 0 then S.pfTarget += Vector3.new(0, vy * S.playerFlySpeed * dt, 0) end

        local rot = S.pfRot or (p.CFrame - p.Position)
        local tcf = CFrame.new(S.pfTarget) * rot
        pcall(function()
            p.CFrame = tcf
            p.AssemblyLinearVelocity = Vector3.zero
            p.AssemblyAngularVelocity = Vector3.zero
        end)
        if S.pfBV and S.pfBV.Parent then S.pfBV.Velocity = (S.pfTarget - p.Position) * 8 end
        if S.pfBG and S.pfBG.Parent then S.pfBG.CFrame = tcf end
    end)
end

local function togglePlayerFly()
    if S.playerFly then
        stopPlayerFly()
        notify("玩家飞行已关闭")
    else
        startPlayerFly()
        if S.playerFly then notify("玩家飞行已开启（全服可见发光）") end
    end
end

local function getTelePart()
    local vr = getVehicle()
    if vr and S.ufoCompat then return vr end
    return getRoot()
end

stopTeleportFly = function()
    if not S.teleActive then return end
    S.teleActive = false
    S.teleUpHeld, S.teleDownHeld = false, false

    if TC_CONN then TC_CONN:Disconnect(); TC_CONN = nil end
    if S.teleBV and S.teleBV.Parent then S.teleBV:Destroy() end
    if S.teleBG and S.teleBG.Parent then S.teleBG:Destroy() end
    S.teleBV, S.teleBG, S.telePart, S.teleRot = nil, nil, nil, nil

    local h = getHum()
    if h then
        pcall(function()
            h.PlatformStand = false
            h.Jump = false
        end)
    end
end

local function startTeleportFly()
    if S.closed or not S.moqStarted then notify("请先启动 MOQ"); return end
    if S.playerFly then stopPlayerFly() end

    local pt = getTelePart()
    if not pt or pt.Anchored then notify("没有可起飞载具/角色"); return end

    S.telePart = pt
    S.teleTarget = pt.Position
    S.teleRot = pt.CFrame - pt.Position
    S.teleActive = true

    pcall(function()
        if controls and controls.Enable then controls:Enable() end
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

    TC_CONN = RunService.Heartbeat:Connect(function(dt)
        if not S.teleActive or S.closed or not S.moqStarted then
            stopTeleportFly()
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
            p.AssemblyAngularVelocity = Vector3.zero
        end)
        if S.teleBV and S.teleBV.Parent then S.teleBV.Velocity = (S.teleTarget - p.Position) * 8 end
        if S.teleBG and S.teleBG.Parent then S.teleBG.CFrame = tcf end
    end)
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
    if not text or text == "" then return end
    pcall(function()
        local ce = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
        if ce and ce:FindFirstChild("SayMessageRequest") then
            ce.SayMessageRequest:FireServer(text, "All")
            return
        end
        if TextChatService and TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
            local ch = TextChatService:FindFirstChild("TextChannels")
            local gen = ch and ch:FindFirstChild("RBXGeneral")
            if gen and gen.SendAsync then
                gen:SendAsync(text)
            end
        end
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
                    if tr:CanSetNetworkOwnership() then tr:SetNetworkOwner(plr) end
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
                        if ag < ba then ba, best = ag, tr end
                    end
                end
            end
        end
    end
    return best
end

local function clearAllESP()
    for _, hl in pairs(S.espHl) do
        if hl and hl.Parent then pcall(function() hl:Destroy() end) end
    end
    for _, ent in pairs(S.espBox) do
        if ent and ent.gui and ent.gui.Parent then pcall(function() ent.gui:Destroy() end) end
    end
    table.clear(S.espHl)
    table.clear(S.espBox)
    if S.espFolder and S.espFolder.Parent then
        pcall(function() S.espFolder:Destroy() end)
    end
    S.espFolder = nil
end

local function updateESP()
    if not S.esp1 and not S.esp2 then
        clearAllESP()
        return
    end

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
                local dist = (root.Position - (cam and cam.CFrame.Position or Vector3.zero)).Magnitude
                ent.dist.Text = string.format("%.0fm", dist)
                if hum then
                    ent.hp.Size = UDim2.fromScale(math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1), 1)
                end
            elseif S.espBox[p] then
                if S.espBox[p].gui and S.espBox[p].gui.Parent then S.espBox[p].gui:Destroy() end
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
end

local function restoreBlackHole()
    for _, bv in pairs(S.bhOtherBodies) do
        if bv and bv.Parent then pcall(function() bv:Destroy() end) end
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
                    part.Size, part.Color, part.Material, part.Transparency, part.CanCollide =
                        st.Size, st.Color, st.Material, st.Transparency, st.CanCollide
                    if st.Shape and part:IsA("Part") then part.Shape = st.Shape end
                    part.TopSurface, part.BottomSurface, part.CastShadow =
                        st.TopSurface, st.BottomSurface, st.CastShadow
                end)
            end
        end
        local hum = getHum()
        if hum then pcall(function() hum.PlatformStand = saved.platform end) end
        S.bhSaved = nil
    end
end

local function applyBlackHoleLook()
    local c, root, hum = getChar(), getRoot(), getHum()
    if not c or not root then return end

    if not S.bhSaved then
        S.bhSaved = { parts = {}, platform = hum and hum.PlatformStand or false }
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then
                S.bhSaved.parts[p] = {
                    Size = p.Size, Color = p.Color, Material = p.Material,
                    Transparency = p.Transparency, CanCollide = p.CanCollide,
                    Shape = p:IsA("Part") and p.Shape or nil,
                    TopSurface = p.TopSurface, BottomSurface = p.BottomSurface,
                    CastShadow = p.CastShadow,
                }
            end
        end
    end

    local sz = S.bhSize
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
            local mul = (p == root) and 3 or (p.Name == "Head" and 1.6 or (p.Name:find("Torso") and 2.2 or 1.2))
            pcall(function()
                if p:IsA("Part") then p.Shape = Enum.PartType.Ball end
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
        if root:CanSetNetworkOwnership() then root:SetNetworkOwner(plr) end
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
        if getChar() then op.FilterDescendantsInstances = { getChar() } end

        local parts = {}
        pcall(function() parts = workspace:GetPartBoundsInRadius(center, radius, op) end)

        for _, p in ipairs(parts) do
            if p and p.Parent and p ~= rt and not p.Anchored then
                local diff = center - p.Position
                local dist = diff.Magnitude
                if dist > 0.5 and dist < radius then
                    local dir = diff.Unit
                    local tan = (-diff):Cross(Vector3.yAxis)
                    if tan.Magnitude > 0.01 then tan = tan.Unit else tan = Vector3.zero end
                    local fd = (dir + tan * 0.35).Unit
                    local vel = fd * math.clamp(S.bhPullForce * (1 - dist / radius * 0.5), 40, 600)

                    pcall(function()
                        if p:CanSetNetworkOwnership() then p:SetNetworkOwner(plr) end
                        p.AssemblyLinearVelocity = vel
                        p:ApplyImpulse(fd * p.AssemblyMass * S.bhPullForce * 0.25)
                    end)
                end
            end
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
        if p.Name == "MOQDock" or p.Name == "MOQ_NDS_Dock" or p.Name == "MOQ_99Nights_Dock" or p.Name == "MOQ_Bakery_Dock" or p.Name == "MOQ_Moon_Dock" or p.Name == "MOQCloseConfirm" then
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
        return n:find("扫") or n:find("刷") or l:find("broom") or l:find("brush") or l:find("sweep") or l:find("vacuum")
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
    return nil
end

local function doSweep()
    if not S.autoSweep or not S.moqStarted then return end
    local h = getHum()
    local tl = getSweepTool()
    if tl and h then
        if tl.Parent ~= getChar() then pcall(function() h:EquipTool(tl) end) end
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
                if gb and gb.Parent then fireBtn(gb, false) end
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
        if ff.Magnitude < 0.01 then ff = Vector3.new(0, 0, -1) end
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
                pcall(function() lv.VectorVelocity = ds; lv.Enabled = true end)
            end
            for _, bv in ipairs(cs.bodyV) do
                pcall(function() bv.Velocity = ds end)
            end
        end
        pcall(function() rt.AssemblyLinearVelocity = ds end)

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
    if not rt then rt, md = getRoot(), getChar() end
    if not rt then return 0, 1 end

    local now = os.clock()
    if now - S.lastRayCheck < 0.15 then return S.rayAvoidSteer, S.rayAvoidThrottleScale end
    S.lastRayCheck = now

    local og = rt.Position + Vector3.new(0, 2, 0)
    local lk = rt.CFrame.LookVector
    local fl = Vector3.new(lk.X, 0, lk.Z)
    if fl.Magnitude < 0.01 then
        S.rayAvoidSteer, S.rayAvoidThrottleScale = 0, 1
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
        S.rayAvoidSteer, S.rayAvoidThrottleScale = 0, 1
    end

    return S.rayAvoidSteer, S.rayAvoidThrottleScale
end

-- ============================================================
-- 在森林中的99个夜晚专属召唤模块
-- ============================================================
local F99 = {
    ui = nil,
    main = nil,
    enabled = true,
    spawnCount = 1,
    autoPullDrops = false,
    lastPull = 0,
    lastScan = 0,
    cachedRemotes = {},
    status = nil,
}

local F99_ITEMS = {
    wood = { label = "召唤木头", keywords = { "log", "wood", "plank", "timber", "branch", "木头", "木材", "木板" } },
    carrot = { label = "召唤胡萝卜", keywords = { "carrot", "veggie", "food", "crop", "胡萝卜", "萝卜" } },
    gun = { label = "召唤枪", keywords = { "gun", "rifle", "pistol", "shotgun", "revolver", "weapon", "枪", "步枪", "手枪", "霰弹" } },
    ammo = { label = "召唤子弹", keywords = { "ammo", "bullet", "shell", "mag", "cartridge", "子弹", "弹药", "弹匣" } },
}

local function f99MatchName(name, keywords)
    local low = tostring(name or ""):lower()
    for _, kw in ipairs(keywords) do
        if low:find(tostring(kw):lower(), 1, true) then
            return true
        end
    end
    return false
end

local function f99ScanRemotes(force)
    local now = os.clock()
    if not force and now - F99.lastScan < 4 and #F99.cachedRemotes > 0 then
        return F99.cachedRemotes
    end
    F99.lastScan = now
    local list = {}
    for _, root in ipairs({ ReplicatedStorage, workspace }) do
        pcall(function()
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
                    local n = d.Name:lower()
                    if n:find("spawn") or n:find("summon") or n:find("give") or n:find("item")
                        or n:find("craft") or n:find("drop") or n:find("buy") or n:find("equip")
                        or n:find("wood") or n:find("carrot") or n:find("gun") or n:find("ammo") then
                        table.insert(list, d)
                    end
                end
            end
        end)
    end
    F99.cachedRemotes = list
    return list
end

local function f99TryRemoteSummon(key, keywords, count)
    local remotes = f99ScanRemotes(false)
    local root = getRoot()
    local cf = root and root.CFrame or CFrame.new()
    local hitCount = 0

    for _, rem in ipairs(remotes) do
        local matched = f99MatchName(rem.Name, keywords)
        if matched or rem.Name:lower():find("spawn") or rem.Name:lower():find("summon") or rem.Name:lower():find("give") then
            local payloads = matched and {
                { key, count },
                { keywords[1], count },
                { Item = key, Count = count, CFrame = cf },
                key,
            } or {
                { key, count },
                { keywords[1], count },
            }
            for _, arg in ipairs(payloads) do
                local ok = pcall(function()
                    if rem:IsA("RemoteEvent") then
                        if type(arg) == "table" and #arg == 2 and type(arg[1]) == "string" then
                            rem:FireServer(arg[1], arg[2])
                        else
                            rem:FireServer(arg)
                        end
                    elseif rem:IsA("RemoteFunction") then
                        if type(arg) == "table" and #arg == 2 and type(arg[1]) == "string" then
                            rem:InvokeServer(arg[1], arg[2])
                        else
                            rem:InvokeServer(arg)
                        end
                    end
                end)
                if ok and matched then
                    hitCount += 1
                    break
                end
            end
        end
    end
    return hitCount
end

local function f99PullMatchingDrops(keywords, maxTake)
    local root = getRoot()
    if not root then return 0 end
    local pulled = 0
    local limit = math.max(1, maxTake or 3)
    local char = getChar()

    for _, d in ipairs(workspace:GetDescendants()) do
        if pulled >= limit then break end
        if (d:IsA("BasePart") or d:IsA("Model")) and f99MatchName(d.Name, keywords) then
            if not char or not d:IsDescendantOf(char) then
                local targetPart = d:IsA("Model") and (d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart")) or d
                if targetPart and targetPart:IsA("BasePart") and not targetPart.Anchored then
                    local ok = pcall(function()
                        if targetPart:CanSetNetworkOwnership() then targetPart:SetNetworkOwner(plr) end
                        local dest = root.CFrame * CFrame.new(math.random(-3, 3), 2, -math.random(2, 5))
                        if d:IsA("Model") then d:PivotTo(dest) else targetPart.CFrame = dest end
                    end)
                    if ok then pulled += 1 end
                end
            end
        end
    end
    return pulled
end

local function summon99Item(itemKey)
    if S.closed or not S.moqStarted then
        notify("请先启动 MOQ")
        return
    end
    local cfgItem = F99_ITEMS[itemKey]
    if not cfgItem then return end

    local count = math.clamp(tonumber(F99.spawnCount) or 1, 1, 50)
    local remoteHits = f99TryRemoteSummon(itemKey, cfgItem.keywords, count)
    local pulled = f99PullMatchingDrops(cfgItem.keywords, count)

    if F99.status then
        F99.status.Text = string.format("%s: 接口%d / 拉取%d", cfgItem.label, remoteHits, pulled)
    end
    if remoteHits > 0 or pulled > 0 then
        notify(string.format("已尝试%s x%d（接口%d/拉取%d）", cfgItem.label, count, remoteHits, pulled))
    else
        notify(cfgItem.label .. "：当前服未检出可刷取接口或掉落物")
    end
end

local function is99NightsPlace()
    local ok, res = pcall(function()
        local nm = tostring(game.Name or ""):lower()
        return game.PlaceId == 79546208627805
            or nm:find("99 nights")
            or nm:find("forest")
            or nm:find("森林中的99个夜晚")
            or nm:find("森林生存99天")
    end)
    return ok and res or false
end

local function init99NightsUI()
    if F99.ui and F99.ui.Parent then return end

    local g = Instance.new("ScreenGui")
    g.Name = "MOQ_99Nights_Dock"
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = true
    g.DisplayOrder = 999996
    g.Parent = pg

    local mn = Instance.new("Frame")
    mn.Name = "MOQ99Frame"
    mn.Position = UDim2.new(0, 16, 0, 140)
    mn.Size = UDim2.fromOffset(188, 42)
    mn.BackgroundColor3 = Color3.fromRGB(14, 24, 18)
    mn.BackgroundTransparency = 0.12
    mn.BorderSizePixel = 0
    mn.Active = true
    mn.ClipsDescendants = true
    mn.Parent = g

    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(1, 0); cc.Parent = mn
    local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(90, 220, 140); st.Thickness = 1.6; st.Parent = mn

    local tg = Instance.new("TextButton")
    tg.Size = UDim2.fromScale(1, 1); tg.BackgroundTransparency = 1
    tg.Text = "森林99个夜晚"; tg.TextColor3 = Color3.fromRGB(210, 255, 225); tg.TextSize = 14; tg.Font = Enum.Font.GothamBold; tg.Parent = mn

    local hd = Instance.new("Frame")
    hd.Size = UDim2.new(1, 0, 0, 28); hd.BackgroundColor3 = Color3.fromRGB(20, 36, 26); hd.Visible = false; hd.Parent = mn

    local hl = Instance.new("TextLabel")
    hl.BackgroundTransparency = 1; hl.Position = UDim2.fromOffset(8, 0); hl.Size = UDim2.new(1, -66, 1, 0)
    hl.Text = "森林中的99个夜晚"; hl.TextColor3 = Color3.new(1, 1, 1); hl.TextSize = 12; hl.Font = Enum.Font.GothamBold; hl.TextXAlignment = Enum.TextXAlignment.Left; hl.Parent = hd

    local col = Instance.new("TextButton")
    col.Size = UDim2.fromOffset(36, 20); col.Position = UDim2.new(1, -60, 0, 4); col.BackgroundColor3 = Color3.fromRGB(60, 75, 65)
    col.Text = "收起"; col.TextColor3 = Color3.new(1, 1, 1); col.TextSize = 10; col.Font = Enum.Font.GothamBold; col.Parent = hd

    local cls = Instance.new("TextButton")
    cls.Size = UDim2.fromOffset(20, 20); cls.Position = UDim2.new(1, -22, 0, 4); cls.BackgroundColor3 = Color3.fromRGB(150, 45, 45)
    cls.Text = "×"; cls.TextColor3 = Color3.new(1, 1, 1); cls.TextSize = 11; cls.Font = Enum.Font.GothamBold; col.Parent = hd

    local body = Instance.new("Frame")
    body.BackgroundTransparency = 1; body.Position = UDim2.fromOffset(6, 32); body.Size = UDim2.new(1, -12, 1, -38); body.Visible = false; body.Parent = mn

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, 0, 0, 22); status.BackgroundColor3 = Color3.fromRGB(24, 42, 31)
    status.Text = "状态：就绪"; status.TextColor3 = Color3.fromRGB(170, 245, 195); status.TextSize = 10; status.Font = Enum.Font.GothamMedium; status.Parent = body
    Instance.new("UICorner", status).CornerRadius = UDim.new(0, 6)
    F99.status = status

    local cntBox = Instance.new("TextBox")
    cntBox.Position = UDim2.fromOffset(0, 26); cntBox.Size = UDim2.new(1, 0, 0, 22); cntBox.BackgroundColor3 = Color3.fromRGB(32, 46, 38)
    cntBox.Text = tostring(F99.spawnCount); cntBox.TextColor3 = Color3.new(1, 1, 1); cntBox.TextSize = 11; cntBox.Font = Enum.Font.GothamMedium; cntBox.Parent = body
    Instance.new("UICorner", cntBox).CornerRadius = UDim.new(0, 6)
    cntBox.FocusLost:Connect(function()
        local n = tonumber(cntBox.Text)
        if n then F99.spawnCount = math.clamp(math.floor(n), 1, 50); cntBox.Text = tostring(F99.spawnCount) end
    end)

    local function mkAction(text, y, color, key)
        local b = Instance.new("TextButton")
        b.Position = UDim2.fromOffset(0, y); b.Size = UDim2.new(1, 0, 0, 26); b.BackgroundColor3 = color
        b.Text = text; b.TextColor3 = Color3.new(1, 1, 1); b.TextSize = 11; b.Font = Enum.Font.GothamBold; b.Parent = body
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        b.MouseButton1Click:Connect(function() summon99Item(key) end)
    end

    mkAction("召唤木头", 54, Color3.fromRGB(92, 68, 42), "wood")
    mkAction("召唤胡萝卜", 84, Color3.fromRGB(165, 92, 32), "carrot")
    mkAction("召唤枪", 114, Color3.fromRGB(58, 86, 128), "gun")
    mkAction("召唤子弹", 144, Color3.fromRGB(72, 92, 62), "ammo")

    local pullBtn = Instance.new("TextButton")
    pullBtn.Position = UDim2.fromOffset(0, 174); pullBtn.Size = UDim2.new(1, 0, 0, 24); pullBtn.BackgroundColor3 = Color3.fromRGB(55, 65, 60)
    pullBtn.Text = "自动拉取掉落物：关"; pullBtn.TextColor3 = Color3.new(1, 1, 1); pullBtn.TextSize = 10; pullBtn.Font = Enum.Font.GothamBold; pullBtn.Parent = body
    Instance.new("UICorner", pullBtn).CornerRadius = UDim.new(0, 6)
    pullBtn.MouseButton1Click:Connect(function()
        F99.autoPullDrops = not F99.autoPullDrops
        pullBtn.Text = F99.autoPullDrops and "自动拉取掉落物：开" or "自动拉取掉落物：关"
        pullBtn.BackgroundColor3 = F99.autoPullDrops and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(55, 65, 60)
    end)

    local expanded = false
    local function setExp(v)
        expanded = v; tg.Visible = not v; hd.Visible = v; body.Visible = v
        TweenService:Create(mn, TweenInfo.new(0.2), { Size = v and UDim2.fromOffset(204, 240) or UDim2.fromOffset(188, 42) }):Play()
        TweenService:Create(cc, TweenInfo.new(0.2), { CornerRadius = v and UDim.new(0, 14) or UDim.new(1, 0) }):Play()
    end

    tg.MouseButton1Click:Connect(function() if not S.closed then setExp(true) end end)
    col.MouseButton1Click:Connect(function() setExp(false) end)
    cls.MouseButton1Click:Connect(function()
        F99.enabled = false
        if g and g.Parent then g:Destroy() end
        F99.ui = nil
    end)

    F99.ui, F99.main = g, mn
    setExp(false)
end

local function close99NightsUI()
    F99.autoPullDrops = false
    if F99.ui and F99.ui.Parent then pcall(function() F99.ui:Destroy() end) end
    F99.ui, F99.main = nil, nil
end

-- ============================================================
-- Build a Bakery（面包店）手动专属模块
-- ============================================================
local BBAK = {
    ui = nil,
    main = nil,
    manualEnabled = false,
    goldAmount = 1000,
    autoCollectCash = false,
    lastCollect = 0,
    lastScan = 0,
    cachedCoinRemotes = {},
    status = nil,
}

local function scanBakeryCoinRemotes(force)
    local now = os.clock()
    if not force and now - BBAK.lastScan < 5 and #BBAK.cachedCoinRemotes > 0 then
        return BBAK.cachedCoinRemotes
    end
    BBAK.lastScan = now
    local list = {}
    pcall(function()
        for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
            if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
                local n = d.Name:lower()
                if n:find("coin") or n:find("cash") or n:find("money")
                    or n:find("reward") or n:find("claim") or n:find("deliver") or n:find("gold") then
                    table.insert(list, d)
                end
            end
        end
    end)
    BBAK.cachedCoinRemotes = list
    return list
end

local function tryBakeryCustomGold()
    if S.closed or not S.moqStarted then
        notify("请先启动 MOQ")
        return
    end
    local amt = math.clamp(tonumber(BBAK.goldAmount) or 1, 1, 1e9)
    local remotes = scanBakeryCoinRemotes(true)
    local hits = 0

    for _, rem in ipairs(remotes) do
        local ok = pcall(function()
            if rem:IsA("RemoteEvent") then
                rem:FireServer(amt)
            elseif rem:IsA("RemoteFunction") then
                rem:InvokeServer(amt)
            end
        end)
        if ok then hits += 1 end
    end

    if BBAK.status then
        BBAK.status.Text = string.format("金币试探 %d: 候选%d", amt, hits)
    end
    if hits > 0 then
        notify(string.format("已试探金币接口 x%d（命中%d，服务端校验会拦截无效改钱）", amt, hits))
    else
        notify("未检出可试探的金币/现金 Remote")
    end
end

local function collectBakeryCash(maxTake)
    local root = getRoot()
    if not root then return 0 end
    local taken = 0
    local limit = math.max(1, maxTake or 8)
    for _, d in ipairs(workspace:GetDescendants()) do
        if taken >= limit then break end
        if d:IsA("ProximityPrompt") and d.Enabled then
            local parent = d.Parent
            local pos = parent and (parent:IsA("BasePart") and parent.Position or (parent:IsA("Model") and parent:GetPivot().Position))
            if pos and (pos - root.Position).Magnitude <= 35 then
                local txt = (d.ActionText .. " " .. d.ObjectText .. " " .. d.Name):lower()
                if txt:find("cash") or txt:find("coin") or txt:find("collect") or txt:find("claim") or txt:find("收") or txt:find("领") then
                    local ok = pcall(function()
                        if type(fireproximityprompt) == "function" then
                            fireproximityprompt(d)
                        else
                            d:InputHoldBegin()
                            task.delay(0.05, function() pcall(function() d:InputHoldEnd() end) end)
                        end
                    end)
                    if ok then taken += 1 end
                end
            end
        end
    end
    return taken
end

local function closeBakeryUI()
    BBAK.autoCollectCash = false
    if BBAK.ui and BBAK.ui.Parent then pcall(function() BBAK.ui:Destroy() end) end
    BBAK.ui, BBAK.main, BBAK.status = nil, nil, nil
end

local function initBakeryUI()
    if BBAK.ui and BBAK.ui.Parent then return end

    local g = Instance.new("ScreenGui")
    g.Name = "MOQ_Bakery_Dock"
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = true
    g.DisplayOrder = 999995
    g.Parent = pg

    local mn = Instance.new("Frame")
    mn.Name = "MOQBakeryFrame"
    mn.Position = UDim2.new(0, 16, 0, 192)
    mn.Size = UDim2.fromOffset(188, 42)
    mn.BackgroundColor3 = Color3.fromRGB(36, 24, 16)
    mn.BackgroundTransparency = 0.12
    mn.BorderSizePixel = 0
    mn.Active = true
    mn.ClipsDescendants = true
    mn.Parent = g

    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(1, 0); cc.Parent = mn
    local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(240, 185, 110); st.Thickness = 1.6; st.Parent = mn

    local tg = Instance.new("TextButton")
    tg.Size = UDim2.fromScale(1, 1); tg.BackgroundTransparency = 1
    tg.Text = "面包店手动面板"; tg.TextColor3 = Color3.fromRGB(255, 232, 195); tg.TextSize = 13; tg.Font = Enum.Font.GothamBold; tg.Parent = mn

    local hd = Instance.new("Frame")
    hd.Size = UDim2.new(1, 0, 0, 28); hd.BackgroundColor3 = Color3.fromRGB(54, 36, 22); hd.Visible = false; hd.Parent = mn

    local hl = Instance.new("TextLabel")
    hl.BackgroundTransparency = 1; hl.Position = UDim2.fromOffset(8, 0); hl.Size = UDim2.new(1, -66, 1, 0)
    hl.Text = "Build a Bakery"; hl.TextColor3 = Color3.new(1, 1, 1); hl.TextSize = 12; hl.Font = Enum.Font.GothamBold; hl.TextXAlignment = Enum.TextXAlignment.Left; hl.Parent = hd

    local col = Instance.new("TextButton")
    col.Size = UDim2.fromOffset(36, 20); col.Position = UDim2.new(1, -60, 0, 4); col.BackgroundColor3 = Color3.fromRGB(85, 70, 58)
    col.Text = "收起"; col.TextColor3 = Color3.new(1, 1, 1); col.TextSize = 10; col.Font = Enum.Font.GothamBold; col.Parent = hd

    local cls = Instance.new("TextButton")
    cls.Size = UDim2.fromOffset(20, 20); cls.Position = UDim2.new(1, -22, 0, 4); cls.BackgroundColor3 = Color3.fromRGB(150, 45, 45)
    cls.Text = "×"; cls.TextColor3 = Color3.new(1, 1, 1); cls.TextSize = 11; cls.Font = Enum.Font.GothamBold; cls.Parent = hd

    local body = Instance.new("Frame")
    body.BackgroundTransparency = 1; body.Position = UDim2.fromOffset(6, 32); body.Size = UDim2.new(1, -12, 1, -38); body.Visible = false; body.Parent = mn

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, 0, 0, 22); status.BackgroundColor3 = Color3.fromRGB(62, 42, 26)
    status.Text = "状态：手动就绪"; status.TextColor3 = Color3.fromRGB(255, 228, 185); status.TextSize = 10; status.Font = Enum.Font.GothamMedium; status.Parent = body
    Instance.new("UICorner", status).CornerRadius = UDim.new(0, 6)
    BBAK.status = status

    local goldBox = Instance.new("TextBox")
    goldBox.Position = UDim2.fromOffset(0, 26); goldBox.Size = UDim2.new(1, 0, 0, 22); goldBox.BackgroundColor3 = Color3.fromRGB(48, 38, 30)
    goldBox.Text = tostring(BBAK.goldAmount); goldBox.TextColor3 = Color3.new(1, 1, 1); goldBox.TextSize = 11; goldBox.Font = Enum.Font.GothamMedium; goldBox.Parent = body
    Instance.new("UICorner", goldBox).CornerRadius = UDim.new(0, 6)
    goldBox.FocusLost:Connect(function()
        local n = tonumber(goldBox.Text)
        if n then BBAK.goldAmount = math.clamp(math.floor(n), 1, 1e9); goldBox.Text = tostring(BBAK.goldAmount) end
    end)

    local tryBtn = Instance.new("TextButton")
    tryBtn.Position = UDim2.fromOffset(0, 54); tryBtn.Size = UDim2.new(1, 0, 0, 26); tryBtn.BackgroundColor3 = Color3.fromRGB(175, 118, 34)
    tryBtn.Text = "试探增加金币"; tryBtn.TextColor3 = Color3.new(1, 1, 1); tryBtn.TextSize = 11; tryBtn.Font = Enum.Font.GothamBold; tryBtn.Parent = body
    Instance.new("UICorner", tryBtn).CornerRadius = UDim.new(0, 6)
    tryBtn.MouseButton1Click:Connect(tryBakeryCustomGold)

    local onceBtn = Instance.new("TextButton")
    onceBtn.Position = UDim2.fromOffset(0, 86); onceBtn.Size = UDim2.new(1, 0, 0, 26); onceBtn.BackgroundColor3 = Color3.fromRGB(76, 112, 68)
    onceBtn.Text = "一键收款/领取"; onceBtn.TextColor3 = Color3.new(1, 1, 1); onceBtn.TextSize = 11; onceBtn.Font = Enum.Font.GothamBold; onceBtn.Parent = body
    Instance.new("UICorner", onceBtn).CornerRadius = UDim.new(0, 6)
    onceBtn.MouseButton1Click:Connect(function()
        local n = collectBakeryCash(12)
        notify("已尝试触发收款交互: " .. tostring(n))
    end)

    local autoBtn = Instance.new("TextButton")
    autoBtn.Position = UDim2.fromOffset(0, 118); autoBtn.Size = UDim2.new(1, 0, 0, 24); autoBtn.BackgroundColor3 = Color3.fromRGB(65, 65, 72)
    autoBtn.Text = "自动收款：关"; autoBtn.TextColor3 = Color3.new(1, 1, 1); autoBtn.TextSize = 10; autoBtn.Font = Enum.Font.GothamBold; autoBtn.Parent = body
    Instance.new("UICorner", autoBtn).CornerRadius = UDim.new(0, 6)
    autoBtn.MouseButton1Click:Connect(function()
        BBAK.autoCollectCash = not BBAK.autoCollectCash
        autoBtn.Text = BBAK.autoCollectCash and "自动收款：开" or "自动收款：关"
        autoBtn.BackgroundColor3 = BBAK.autoCollectCash and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
    end)

    local expanded = false
    local function setExp(v)
        expanded = v; tg.Visible = not v; hd.Visible = v; body.Visible = v
        TweenService:Create(mn, TweenInfo.new(0.2), { Size = v and UDim2.fromOffset(204, 184) or UDim2.fromOffset(188, 42) }):Play()
        TweenService:Create(cc, TweenInfo.new(0.2), { CornerRadius = v and UDim.new(0, 14) or UDim.new(1, 0) }):Play()
    end

    tg.MouseButton1Click:Connect(function() if not S.closed then setExp(true) end end)
    col.MouseButton1Click:Connect(function() setExp(false) end)
    cls.MouseButton1Click:Connect(function()
        BBAK.manualEnabled = false
        closeBakeryUI()
    end)

    BBAK.ui, BBAK.main = g, mn
    setExp(false)
end

-- ============================================================
-- Sweep The Moon（扫月亮）专属模块 + 背包容量修改/试探
-- ============================================================
local MOON = {
    ui = nil,
    main = nil,
    enabled = true,
    bagCapacity = 500,
    autoSweepDust = false,
    autoSellTank = false,
    lastSweep = 0,
    lastSell = 0,
    lastScan = 0,
    cachedRemotes = {},
    savedBaseCFrame = nil,
    status = nil,
}

local function isSweepMoonPlace()
    local ok, res = pcall(function()
        local nm = tostring(game.Name or ""):lower()
        return game.PlaceId == 109576450376407
            or game.PlaceId == 76678170614451
            or game.PlaceId == 96702555636724
            or game.PlaceId == 92540628028223
            or nm:find("sweep the moon")
            or nm:find("clean the moon")
            or nm:find("moon cleaners")
            or nm:find("moon sweepers")
            or nm:find("扫月亮")
    end)
    return ok and res or false
end

local function moonScanRemotes(force)
    local now = os.clock()
    if not force and now - MOON.lastScan < 4 and #MOON.cachedRemotes > 0 then
        return MOON.cachedRemotes
    end
    MOON.lastScan = now
    local list = {}
    pcall(function()
        for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
            if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
                local n = d.Name:lower()
                if n:find("sell") or n:find("unload") or n:find("deposit") or n:find("tank")
                    or n:find("bag") or n:find("capacity") or n:find("upgrade") or n:find("sweep") or n:find("clean") then
                    table.insert(list, d)
                end
            end
        end
    end)
    MOON.cachedRemotes = list
    return list
end

local function applyMoonBagCapacity()
    if S.closed or not S.moqStarted then
        notify("请先启动 MOQ")
        return
    end
    local cap = math.clamp(tonumber(MOON.bagCapacity) or 500, 1, 1e9)
    local updatedNodes = 0

    for _, root in ipairs({ plr, plr:FindFirstChild("leaderstats"), getChar() }) do
        if root then
            pcall(function()
                for _, d in ipairs(root:GetDescendants()) do
                    if d:IsA("NumberValue") or d:IsA("IntValue") then
                        local n = d.Name:lower()
                        if n:find("max") or n:find("cap") or n:find("bag") or n:find("tank") or n:find("storage") or n:find("容量") then
                            d.Value = cap
                            updatedNodes += 1
                        end
                    end
                end
            end)
        end
    end

    local remotes = moonScanRemotes(true)
    local remoteHits = 0
    for _, rem in ipairs(remotes) do
        local n = rem.Name:lower()
        if n:find("cap") or n:find("bag") or n:find("tank") or n:find("upgrade") then
            local ok = pcall(function()
                if rem:IsA("RemoteEvent") then
                    rem:FireServer("Capacity", cap)
                    rem:FireServer(cap)
                elseif rem:IsA("RemoteFunction") then
                    rem:InvokeServer("Capacity", cap)
                end
            end)
            if ok then remoteHits += 1 end
        end
    end

    if MOON.status then
        MOON.status.Text = string.format("容量 %d: 本地%d/接口%d", cap, updatedNodes, remoteHits)
    end
    notify(string.format("容量试探 %d（本地节点%d/接口%d，服务端校验会拦截真扩容）", cap, updatedNodes, remoteHits))
end

local function moonSweepOnce(maxTake)
    local root = getRoot()
    if not root then return 0 end
    doSweep()

    local taken = 0
    local limit = math.max(1, maxTake or 10)
    for _, d in ipairs(workspace:GetDescendants()) do
        if taken >= limit then break end
        if d:IsA("ProximityPrompt") and d.Enabled then
            local parent = d.Parent
            local pos = parent and (parent:IsA("BasePart") and parent.Position or (parent:IsA("Model") and parent:GetPivot().Position))
            if pos and (pos - root.Position).Magnitude <= 30 then
                local txt = (d.ActionText .. " " .. d.ObjectText .. " " .. d.Name):lower()
                if txt:find("sweep") or txt:find("clean") or txt:find("dust") or txt:find("扫") or txt:find("清") then
                    local ok = pcall(function()
                        if type(fireproximityprompt) == "function" then
                            fireproximityprompt(d)
                        else
                            d:InputHoldBegin()
                            task.delay(0.05, function() pcall(function() d:InputHoldEnd() end) end)
                        end
                    end)
                    if ok then taken += 1 end
                end
            end
        end
    end
    return taken
end

local function moonSellOrUnload()
    if S.closed or not S.moqStarted then
        notify("请先启动 MOQ")
        return
    end
    local remotes = moonScanRemotes(false)
    local hits = 0
    for _, rem in ipairs(remotes) do
        local n = rem.Name:lower()
        if n:find("sell") or n:find("unload") or n:find("deposit") then
            local ok = pcall(function()
                if rem:IsA("RemoteEvent") then rem:FireServer()
                elseif rem:IsA("RemoteFunction") then rem:InvokeServer() end
            end)
            if ok then hits += 1 end
        end
    end

    local root = getRoot()
    if root then
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ProximityPrompt") and d.Enabled then
                local txt = (d.ActionText .. " " .. d.ObjectText .. " " .. d.Name):lower()
                if txt:find("sell") or txt:find("unload") or txt:find("deposit") or txt:find("卸") or txt:find("卖") then
                    local parent = d.Parent
                    local pos = parent and (parent:IsA("BasePart") and parent.Position or (parent:IsA("Model") and parent:GetPivot().Position))
                    if pos and (pos - root.Position).Magnitude <= 45 then
                        pcall(function()
                            if type(fireproximityprompt) == "function" then fireproximityprompt(d) end
                        end)
                        hits += 1
                    end
                end
            end
        end
    end

    if MOON.status then
        MOON.status.Text = "卸货/出售触发: " .. tostring(hits)
    end
    notify("已触发扫月亮卸货/出售: " .. tostring(hits))
end

local function closeMoonUI()
    MOON.autoSweepDust = false
    MOON.autoSellTank = false
    if MOON.ui and MOON.ui.Parent then pcall(function() MOON.ui:Destroy() end) end
    MOON.ui, MOON.main, MOON.status = nil, nil, nil
end

local function initMoonUI()
    if MOON.ui and MOON.ui.Parent then return end

    local g = Instance.new("ScreenGui")
    g.Name = "MOQ_Moon_Dock"
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = true
    g.DisplayOrder = 999994
    g.Parent = pg

    local mn = Instance.new("Frame")
    mn.Name = "MOQMoonFrame"
    mn.Position = UDim2.new(0, 16, 0, 244)
    mn.Size = UDim2.fromOffset(188, 42)
    mn.BackgroundColor3 = Color3.fromRGB(20, 24, 42)
    mn.BackgroundTransparency = 0.12
    mn.BorderSizePixel = 0
    mn.Active = true
    mn.ClipsDescendants = true
    mn.Parent = g

    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(1, 0); cc.Parent = mn
    local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(145, 195, 255); st.Thickness = 1.6; st.Parent = mn

    local tg = Instance.new("TextButton")
    tg.Size = UDim2.fromScale(1, 1); tg.BackgroundTransparency = 1
    tg.Text = "扫月亮面板"; tg.TextColor3 = Color3.fromRGB(215, 236, 255); tg.TextSize = 14; tg.Font = Enum.Font.GothamBold; tg.Parent = mn

    local hd = Instance.new("Frame")
    hd.Size = UDim2.new(1, 0, 0, 28); hd.BackgroundColor3 = Color3.fromRGB(30, 38, 66); hd.Visible = false; hd.Parent = mn

    local hl = Instance.new("TextLabel")
    hl.BackgroundTransparency = 1; hl.Position = UDim2.fromOffset(8, 0); hl.Size = UDim2.new(1, -66, 1, 0)
    hl.Text = "Sweep The Moon"; hl.TextColor3 = Color3.new(1, 1, 1); hl.TextSize = 12; hl.Font = Enum.Font.GothamBold; hl.TextXAlignment = Enum.TextXAlignment.Left; hl.Parent = hd

    local col = Instance.new("TextButton")
    col.Size = UDim2.fromOffset(36, 20); col.Position = UDim2.new(1, -60, 0, 4); col.BackgroundColor3 = Color3.fromRGB(65, 74, 98)
    col.Text = "收起"; col.TextColor3 = Color3.new(1, 1, 1); col.TextSize = 10; col.Font = Enum.Font.GothamBold; col.Parent = hd

    local cls = Instance.new("TextButton")
    cls.Size = UDim2.fromOffset(20, 20); cls.Position = UDim2.new(1, -22, 0, 4); cls.BackgroundColor3 = Color3.fromRGB(150, 45, 45)
    cls.Text = "×"; cls.TextColor3 = Color3.new(1, 1, 1); cls.TextSize = 11; cls.Font = Enum.Font.GothamBold; cls.Parent = hd

    local body = Instance.new("Frame")
    body.BackgroundTransparency = 1; body.Position = UDim2.fromOffset(6, 32); body.Size = UDim2.new(1, -12, 1, -38); body.Visible = false; body.Parent = mn

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, 0, 0, 22); status.BackgroundColor3 = Color3.fromRGB(36, 46, 78)
    status.Text = "状态：就绪"; status.TextColor3 = Color3.fromRGB(195, 225, 255); status.TextSize = 10; status.Font = Enum.Font.GothamMedium; status.Parent = body
    Instance.new("UICorner", status).CornerRadius = UDim.new(0, 6)
    MOON.status = status

    local capBox = Instance.new("TextBox")
    capBox.Position = UDim2.fromOffset(0, 26); capBox.Size = UDim2.new(1, 0, 0, 22); capBox.BackgroundColor3 = Color3.fromRGB(32, 38, 56)
    capBox.Text = tostring(MOON.bagCapacity); capBox.TextColor3 = Color3.new(1, 1, 1); capBox.TextSize = 11; capBox.Font = Enum.Font.GothamMedium; capBox.Parent = body
    Instance.new("UICorner", capBox).CornerRadius = UDim.new(0, 6)
    capBox.FocusLost:Connect(function()
        local n = tonumber(capBox.Text)
        if n then MOON.bagCapacity = math.clamp(math.floor(n), 1, 1e9); capBox.Text = tostring(MOON.bagCapacity) end
    end)

    local capBtn = Instance.new("TextButton")
    capBtn.Position = UDim2.fromOffset(0, 54); capBtn.Size = UDim2.new(1, 0, 0, 26); capBtn.BackgroundColor3 = Color3.fromRGB(64, 118, 185)
    capBtn.Text = "修改/试探背包容量"; capBtn.TextColor3 = Color3.new(1, 1, 1); capBtn.TextSize = 11; capBtn.Font = Enum.Font.GothamBold; capBtn.Parent = body
    Instance.new("UICorner", capBtn).CornerRadius = UDim.new(0, 6)
    capBtn.MouseButton1Click:Connect(applyMoonBagCapacity)

    local sellBtn = Instance.new("TextButton")
    sellBtn.Position = UDim2.fromOffset(0, 86); sellBtn.Size = UDim2.new(1, 0, 0, 26); sellBtn.BackgroundColor3 = Color3.fromRGB(58, 134, 108)
    sellBtn.Text = "一键卸货/出售"; sellBtn.TextColor3 = Color3.new(1, 1, 1); sellBtn.TextSize = 11; sellBtn.Font = Enum.Font.GothamBold; sellBtn.Parent = body
    Instance.new("UICorner", sellBtn).CornerRadius = UDim.new(0, 6)
    sellBtn.MouseButton1Click:Connect(moonSellOrUnload)

    local swBtn = Instance.new("TextButton")
    swBtn.Position = UDim2.fromOffset(0, 118); swBtn.Size = UDim2.new(1, 0, 0, 24); swBtn.BackgroundColor3 = Color3.fromRGB(65, 65, 72)
    swBtn.Text = "自动扫尘：关"; swBtn.TextColor3 = Color3.new(1, 1, 1); swBtn.TextSize = 10; swBtn.Font = Enum.Font.GothamBold; swBtn.Parent = body
    Instance.new("UICorner", swBtn).CornerRadius = UDim.new(0, 6)
    swBtn.MouseButton1Click:Connect(function()
        MOON.autoSweepDust = not MOON.autoSweepDust
        swBtn.Text = MOON.autoSweepDust and "自动扫尘：开" or "自动扫尘：关"
        swBtn.BackgroundColor3 = MOON.autoSweepDust and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
    end)

    local asBtn = Instance.new("TextButton")
    asBtn.Position = UDim2.fromOffset(0, 146); asBtn.Size = UDim2.new(1, 0, 0, 24); asBtn.BackgroundColor3 = Color3.fromRGB(65, 65, 72)
    asBtn.Text = "自动卸货：关"; asBtn.TextColor3 = Color3.new(1, 1, 1); asBtn.TextSize = 10; asBtn.Font = Enum.Font.GothamBold; asBtn.Parent = body
    Instance.new("UICorner", asBtn).CornerRadius = UDim.new(0, 6)
    asBtn.MouseButton1Click:Connect(function()
        MOON.autoSellTank = not MOON.autoSellTank
        asBtn.Text = MOON.autoSellTank and "自动卸货：开" or "自动卸货：关"
        asBtn.BackgroundColor3 = MOON.autoSellTank and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
    end)

    local expanded = false
    local function setExp(v)
        expanded = v; tg.Visible = not v; hd.Visible = v; body.Visible = v
        TweenService:Create(mn, TweenInfo.new(0.2), { Size = v and UDim2.fromOffset(204, 212) or UDim2.fromOffset(188, 42) }):Play()
        TweenService:Create(cc, TweenInfo.new(0.2), { CornerRadius = v and UDim.new(0, 14) or UDim.new(1, 0) }):Play()
    end

    tg.MouseButton1Click:Connect(function() if not S.closed then setExp(true) end end)
    col.MouseButton1Click:Connect(function() setExp(false) end)
    cls.MouseButton1Click:Connect(function()
        MOON.enabled = false
        closeMoonUI()
    end)

    MOON.ui, MOON.main = g, mn
    setExp(false)
end

-- ============================================================
-- 自然灾害模拟器（NDS）专属模块：多维度识别 + 防摔落 + 回安全区 + 灾情提示
-- ============================================================
local NDS = {
    ui = nil,
    main = nil,
    enabled = true,
    manualEnabled = false,
    antiFall = true,
    disasterAlert = true,
    lastDisasterText = "",
    lastAlertTime = 0,
    lastAlertScan = 0,
    safeCFrame = nil,
    status = nil,
}

local NDS_PLACE_IDS = {
    [189707] = true,
}

local function isNDSPlace()
    local ok, res = pcall(function()
        if NDS_PLACE_IDS[game.PlaceId] then
            return true
        end
        local nm = tostring(game.Name or ""):lower()
        if nm:find("natural disaster") or nm:find("自然灾害") then
            return true
        end
        local hasGui = (pg:FindFirstChild("SurvivalGui") ~= nil)
        local hasTower = (workspace:FindFirstChild("SurvivalTower") ~= nil)
            or (workspace:FindFirstChild("Disaster") ~= nil)
            or (workspace:FindFirstChild("Structures") ~= nil)
        return hasGui or hasTower
    end)
    return ok and res or false
end

local function ndsCaptureSafeSpot()
    local root = getRoot()
    if root then
        NDS.safeCFrame = root.CFrame + Vector3.new(0, 3, 0)
        return true
    end
    return false
end

local function ndsFindSafeAnchor()
    local candidates = {
        workspace:FindFirstChild("SafeZone"),
        workspace:FindFirstChild("LobbySpawn"),
        workspace:FindFirstChild("SpawnLocation"),
        workspace:FindFirstChild("SurvivalTower"),
    }
    for _, obj in ipairs(candidates) do
        if obj then
            if obj:IsA("BasePart") then
                return obj.CFrame + Vector3.new(0, obj.Size.Y * 0.5 + 4, 0)
            elseif obj:IsA("Model") then
                local ok, cf = pcall(function() return obj:GetPivot() end)
                if ok and cf then return cf + Vector3.new(0, 5, 0) end
            end
        end
    end
    return NDS.safeCFrame
end

local function ndsReturnToSafeZone()
    if S.closed or not S.moqStarted then
        notify("请先启动 MOQ")
        return
    end
    local pt = getTelePart()
    if not pt then
        notify("未找到可传送角色/载具")
        return
    end
    local targetCF = ndsFindSafeAnchor()
    if not targetCF then
        notify("未找到安全区，已记录当前位置为备用安全点")
        ndsCaptureSafeSpot()
        return
    end

    if S.teleActive then
        S.teleTarget = targetCF.Position
    else
        pcall(function()
            pt.AssemblyLinearVelocity = Vector3.zero
            pt.AssemblyAngularVelocity = Vector3.zero
            pt.CFrame = targetCF
        end)
    end
    if NDS.status then NDS.status.Text = "状态：已返回安全区" end
    notify("已传送回安全区")
end

local function ndsApplyAntiFall()
    if not NDS.antiFall or S.closed or not S.moqStarted then return end
    local root = getRoot()
    local hum = getHum()
    if not root or not hum then return end

    local vy = root.AssemblyLinearVelocity.Y
    if vy < -42 then
        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        if getChar() then rayParams.FilterDescendantsInstances = { getChar() } end

        local hit = workspace:Raycast(root.Position, Vector3.new(0, -28, 0), rayParams)
        if hit then
            pcall(function()
                root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, -8, root.AssemblyLinearVelocity.Z)
                if hum:GetState() == Enum.HumanoidStateType.Freefall then
                    hum:ChangeState(Enum.HumanoidStateType.Running)
                end
            end)
        end
    end
end

local function ndsScanDisasterAlert(now)
    if not NDS.disasterAlert or S.closed or not S.moqStarted then return end
    if now - NDS.lastAlertScan < 1.0 then return end
    NDS.lastAlertScan = now

    local detected = nil
    pcall(function()
        local sg = pg:FindFirstChild("SurvivalGui")
        if sg then
            for _, d in ipairs(sg:GetDescendants()) do
                if d:IsA("TextLabel") and d.Visible and d.Text ~= "" then
                    local t = tostring(d.Text)
                    if t:find("Disaster") or t:find("Warning") or t:find("Tornado")
                        or t:find("Tsunami") or t:find("Volcano") or t:find("Earthquake")
                        or t:find("Blizzard") or t:find("Meteor") or t:find("Sandstorm")
                        or t:find("灾害") or t:find("警报") or t:find("海啸") or t:find("龙卷") then
                        detected = t
                        break
                    end
                end
            end
        end
    end)

    if detected and detected ~= NDS.lastDisasterText and now - NDS.lastAlertTime >= 2.5 then
        NDS.lastDisasterText = detected
        NDS.lastAlertTime = now
        if NDS.status then NDS.status.Text = "灾情：" .. string.sub(detected, 1, 24) end
        notify("灾情提示：" .. detected)
    end
end

local function closeNDSUI()
    if NDS.ui and NDS.ui.Parent then pcall(function() NDS.ui:Destroy() end) end
    NDS.ui, NDS.main, NDS.status = nil, nil, nil
end

local function initNDSUI()
    if NDS.ui and NDS.ui.Parent then return end

    local g = Instance.new("ScreenGui")
    g.Name = "MOQ_NDS_Dock"
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = true
    g.DisplayOrder = 999993
    g.Parent = pg

    local mn = Instance.new("Frame")
    mn.Name = "MOQNDSFrame"
    mn.Position = UDim2.new(0, 16, 0, 296)
    mn.Size = UDim2.fromOffset(188, 42)
    mn.BackgroundColor3 = Color3.fromRGB(28, 22, 38)
    mn.BackgroundTransparency = 0.12
    mn.BorderSizePixel = 0
    mn.Active = true
    mn.ClipsDescendants = true
    mn.Parent = g

    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(1, 0); cc.Parent = mn
    local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(190, 150, 255); st.Thickness = 1.6; st.Parent = mn

    local tg = Instance.new("TextButton")
    tg.Size = UDim2.fromScale(1, 1); tg.BackgroundTransparency = 1
    tg.Text = "自然灾害面板"; tg.TextColor3 = Color3.fromRGB(235, 222, 255); tg.TextSize = 13; tg.Font = Enum.Font.GothamBold; tg.Parent = mn

    local hd = Instance.new("Frame")
    hd.Size = UDim2.new(1, 0, 0, 28); hd.BackgroundColor3 = Color3.fromRGB(44, 34, 62); hd.Visible = false; hd.Parent = mn

    local hl = Instance.new("TextLabel")
    hl.BackgroundTransparency = 1; hl.Position = UDim2.fromOffset(8, 0); hl.Size = UDim2.new(1, -66, 1, 0)
    hl.Text = "自然灾害模拟器"; hl.TextColor3 = Color3.new(1, 1, 1); hl.TextSize = 12; hl.Font = Enum.Font.GothamBold; hl.TextXAlignment = Enum.TextXAlignment.Left; hl.Parent = hd

    local col = Instance.new("TextButton")
    col.Size = UDim2.fromOffset(36, 20); col.Position = UDim2.new(1, -60, 0, 4); col.BackgroundColor3 = Color3.fromRGB(78, 70, 96)
    col.Text = "收起"; col.TextColor3 = Color3.new(1, 1, 1); col.TextSize = 10; col.Font = Enum.Font.GothamBold; col.Parent = hd

    local cls = Instance.new("TextButton")
    cls.Size = UDim2.fromOffset(20, 20); cls.Position = UDim2.new(1, -22, 0, 4); cls.BackgroundColor3 = Color3.fromRGB(150, 45, 45)
    cls.Text = "×"; cls.TextColor3 = Color3.new(1, 1, 1); cls.TextSize = 11; cls.Font = Enum.Font.GothamBold; cls.Parent = hd

    local body = Instance.new("Frame")
    body.BackgroundTransparency = 1; body.Position = UDim2.fromOffset(6, 32); body.Size = UDim2.new(1, -12, 1, -38); body.Visible = false; body.Parent = mn

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, 0, 0, 22); status.BackgroundColor3 = Color3.fromRGB(52, 40, 72)
    status.Text = "灾情：等待检测"; status.TextColor3 = Color3.fromRGB(230, 215, 255); status.TextSize = 10; status.Font = Enum.Font.GothamMedium; status.Parent = body
    Instance.new("UICorner", status).CornerRadius = UDim.new(0, 6)
    NDS.status = status

    local fallBtn = Instance.new("TextButton")
    fallBtn.Position = UDim2.fromOffset(0, 26); fallBtn.Size = UDim2.new(1, 0, 0, 24)
    fallBtn.BackgroundColor3 = NDS.antiFall and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
    fallBtn.Text = NDS.antiFall and "防摔落伤害：开" or "防摔落伤害：关"
    fallBtn.TextColor3 = Color3.new(1, 1, 1); fallBtn.TextSize = 10; fallBtn.Font = Enum.Font.GothamBold; fallBtn.Parent = body
    Instance.new("UICorner", fallBtn).CornerRadius = UDim.new(0, 6)
    fallBtn.MouseButton1Click:Connect(function()
        NDS.antiFall = not NDS.antiFall
        fallBtn.Text = NDS.antiFall and "防摔落伤害：开" or "防摔落伤害：关"
        fallBtn.BackgroundColor3 = NDS.antiFall and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
    end)

    local alertBtn = Instance.new("TextButton")
    alertBtn.Position = UDim2.fromOffset(0, 54); alertBtn.Size = UDim2.new(1, 0, 0, 24)
    alertBtn.BackgroundColor3 = NDS.disasterAlert and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
    alertBtn.Text = NDS.disasterAlert and "灾情提示辅助：开" or "灾情提示辅助：关"
    alertBtn.TextColor3 = Color3.new(1, 1, 1); alertBtn.TextSize = 10; alertBtn.Font = Enum.Font.GothamBold; alertBtn.Parent = body
    Instance.new("UICorner", alertBtn).CornerRadius = UDim.new(0, 6)
    alertBtn.MouseButton1Click:Connect(function()
        NDS.disasterAlert = not NDS.disasterAlert
        alertBtn.Text = NDS.disasterAlert and "灾情提示辅助：开" or "灾情提示辅助：关"
        alertBtn.BackgroundColor3 = NDS.disasterAlert and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
    end)

    local safeBtn = Instance.new("TextButton")
    safeBtn.Position = UDim2.fromOffset(0, 82); safeBtn.Size = UDim2.new(1, 0, 0, 26)
    safeBtn.BackgroundColor3 = Color3.fromRGB(92, 68, 156)
    safeBtn.Text = "一键回安全区"; safeBtn.TextColor3 = Color3.new(1, 1, 1); safeBtn.TextSize = 11; safeBtn.Font = Enum.Font.GothamBold; safeBtn.Parent = body
    Instance.new("UICorner", safeBtn).CornerRadius = UDim.new(0, 6)
    safeBtn.MouseButton1Click:Connect(ndsReturnToSafeZone)

    local markBtn = Instance.new("TextButton")
    markBtn.Position = UDim2.fromOffset(0, 112); markBtn.Size = UDim2.new(1, 0, 0, 24)
    markBtn.BackgroundColor3 = Color3.fromRGB(64, 82, 128)
    markBtn.Text = "记录当前为安全点"; markBtn.TextColor3 = Color3.new(1, 1, 1); markBtn.TextSize = 10; markBtn.Font = Enum.Font.GothamBold; markBtn.Parent = body
    Instance.new("UICorner", markBtn).CornerRadius = UDim.new(0, 6)
    markBtn.MouseButton1Click:Connect(function()
        if ndsCaptureSafeSpot() then
            if NDS.status then NDS.status.Text = "状态：已记录安全点" end
            notify("已记录当前位置为备用安全区")
        end
    end)

    local expanded = false
    local function setExp(v)
        expanded = v; tg.Visible = not v; hd.Visible = v; body.Visible = v
        TweenService:Create(mn, TweenInfo.new(0.2), { Size = v and UDim2.fromOffset(204, 182) or UDim2.fromOffset(188, 42) }):Play()
        TweenService:Create(cc, TweenInfo.new(0.2), { CornerRadius = v and UDim.new(0, 14) or UDim.new(1, 0) }):Play()
    end

    tg.MouseButton1Click:Connect(function() if not S.closed then setExp(true) end end)
    col.MouseButton1Click:Connect(function() setExp(false) end)
    cls.MouseButton1Click:Connect(function()
        NDS.enabled = false
        NDS.manualEnabled = false
        closeNDSUI()
    end)

    NDS.ui, NDS.main = g, mn
    setExp(false)
end

_G.MOQ_CloseNDS = closeNDSUI

-- 主界面
local uiOk, uiErr = pcall(function()
    local sg = Instance.new("ScreenGui")
    sg.Name = "MOQDock"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true; sg.DisplayOrder = 999999; sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; sg.Parent = pg

    local mf = Instance.new("Frame")
    mf.Name = "MOQFrame"; mf.AnchorPoint = Vector2.new(0.5, 0); mf.Position = UDim2.new(0.5, 0, 0, 60); mf.Size = UDim2.fromOffset(120, 44)
    mf.BackgroundColor3 = Color3.fromRGB(12, 14, 20); mf.BackgroundTransparency = 0.12; mf.BorderSizePixel = 0; mf.Active = true; mf.ClipsDescendants = true; mf.Parent = sg

    local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(1, 0); cr.Parent = mf
    local sr = Instance.new("UIStroke"); sr.Color = Color3.fromRGB(210, 220, 255); sr.Transparency = 0.5; sr.Thickness = 1.8; sr.Parent = mf

    local tb = Instance.new("TextButton")
    tb.Size = UDim2.fromScale(1, 1); tb.BackgroundTransparency = 1; tb.BorderSizePixel = 0; tb.Text = "MOQ"; tb.TextColor3 = Color3.new(1, 1, 1); tb.TextSize = 20; tb.Font = Enum.Font.GothamBold; tb.AutoButtonColor = false; tb.Active = true; tb.Parent = mf

    local hd = Instance.new("Frame")
    hd.BackgroundColor3 = Color3.fromRGB(18, 20, 28); hd.BackgroundTransparency = 0.2; hd.Size = UDim2.new(1, 0, 0, 30); hd.Visible = false; hd.Active = true; hd.Parent = mf

    local hl = Instance.new("TextLabel")
    hl.BackgroundTransparency = 1; hl.Size = UDim2.new(1, -110, 1, 0); hl.Position = UDim2.fromOffset(10, 0); hl.Text = "MOQ 控制面板"; hl.TextColor3 = Color3.new(1, 1, 1); hl.TextSize = 12; hl.Font = Enum.Font.GothamBold; hl.TextXAlignment = Enum.TextXAlignment.Left; hl.Active = true; hl.Parent = hd

    local function topBtn(text, x, w, color)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(w, 22); b.Position = UDim2.fromOffset(x, 4); b.BackgroundColor3 = color; b.BorderSizePixel = 0; b.Text = text; b.TextColor3 = Color3.new(1, 1, 1); b.TextSize = 11; b.Font = Enum.Font.GothamBold; b.AutoButtonColor = false; b.Parent = hd
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = b
        return b
    end

    local colTop = topBtn("收起", 386, 38, Color3.fromRGB(60, 65, 78))
    local clsTop = topBtn("×", 428, 24, Color3.fromRGB(150, 45, 45))

    local bn = Instance.new("Frame")
    bn.BackgroundColor3 = Color3.fromRGB(24, 32, 44); bn.BackgroundTransparency = 0.15; bn.BorderSizePixel = 0; bn.Size = UDim2.new(1, -10, 0, 32); bn.Position = UDim2.fromOffset(5, 32); bn.Visible = false; bn.Parent = mf
    local bnc = Instance.new("UICorner"); bnc.CornerRadius = UDim.new(0, 8); bnc.Parent = bn

    local bnl = Instance.new("TextLabel")
    bnl.BackgroundTransparency = 1; bnl.Size = UDim2.new(1, -110, 1, 0); bnl.Position = UDim2.fromOffset(8, 0); bnl.Text = "公告：是否启动MOQ？"; bnl.TextColor3 = Color3.fromRGB(220, 240, 255); bnl.TextSize = 11; bnl.Font = Enum.Font.GothamBold; bnl.TextXAlignment = Enum.TextXAlignment.Left; bnl.Parent = bn

    local sy = Instance.new("TextButton")
    sy.Size = UDim2.fromOffset(48, 22); sy.Position = UDim2.new(1, -104, 0, 5); sy.BackgroundColor3 = Color3.fromRGB(40, 135, 85); sy.BorderSizePixel = 0; sy.Text = "启动"; sy.TextColor3 = Color3.new(1, 1, 1); sy.TextSize = 11; sy.Font = Enum.Font.GothamBold; sy.AutoButtonColor = false; sy.Parent = bn
    local syc = Instance.new("UICorner"); syc.CornerRadius = UDim.new(0, 6); syc.Parent = sy

    local sn = Instance.new("TextButton")
    sn.Size = UDim2.fromOffset(48, 22); sn.Position = UDim2.new(1, -52, 0, 5); sn.BackgroundColor3 = Color3.fromRGB(130, 45, 45); sn.BorderSizePixel = 0; sn.Text = "停止"; sn.TextColor3 = Color3.new(1, 1, 1); sn.TextSize = 11; sn.Font = Enum.Font.GothamBold; sn.AutoButtonColor = false; sn.Parent = bn
    local snc = Instance.new("UICorner"); snc.CornerRadius = UDim.new(0, 6); snc.Parent = sn

    local bd = Instance.new("Frame")
    bd.BackgroundTransparency = 1; bd.Size = UDim2.new(1, -10, 1, -70); bd.Position = UDim2.fromOffset(5, 68); bd.Visible = false; bd.Parent = mf

    local sb = Instance.new("ScrollingFrame")
    sb.BackgroundColor3 = Color3.fromRGB(16, 18, 25); sb.BackgroundTransparency = 0.25; sb.BorderSizePixel = 0; sb.Size = UDim2.new(0, 96, 1, 0); sb.CanvasSize = UDim2.new(0, 0, 0, 0); sb.AutomaticCanvasSize = Enum.AutomaticSize.Y; sb.ScrollBarThickness = 2; sb.Parent = bd
    local sbc = Instance.new("UICorner"); sbc.CornerRadius = UDim.new(0, 10); sbc.Parent = sb

    local ph = Instance.new("Frame")
    ph.BackgroundColor3 = Color3.fromRGB(16, 18, 25); ph.BackgroundTransparency = 0.25; ph.BorderSizePixel = 0; ph.Size = UDim2.new(1, -102, 1, 0); ph.Position = UDim2.fromOffset(102, 0); ph.ClipsDescendants = true; ph.Parent = bd
    local phc = Instance.new("UICorner"); phc.CornerRadius = UDim.new(0, 10); phc.Parent = ph

    local tabs = {
        {"用户信息", "userinfo"}, {"本地玩家", "local"}, {"通用", "general"}, {"旋转与范围", "rotate"},
        {"玩家飞行", "pfly"}, {"传送与甩飞", "tele"}, {"全服黑洞", "bh"}, {"自动发言", "chat"},
        {"透视", "esp"}, {"时间与自瞄", "misc"}, {"森林99个夜晚", "f99"}, {"面包店(手动)", "bakery"},
        {"扫月亮", "moon"}, {"自然灾害", "nds"},
    }
    local pages, tbs = {}, {}

    local function mkPage(n)
        local p = Instance.new("ScrollingFrame")
        p.Name = n; p.BackgroundTransparency = 1; p.BorderSizePixel = 0; p.Size = UDim2.new(1, -8, 1, -8); p.Position = UDim2.fromOffset(4, 4); p.CanvasSize = UDim2.new(0, 0, 0, 0); p.AutomaticCanvasSize = Enum.AutomaticSize.Y; p.ScrollBarThickness = 2; p.Visible = false; p.Parent = ph
        return p
    end
    local function lab(pa, t, y)
        local l = Instance.new("TextLabel"); l.BackgroundTransparency = 1; l.Size = UDim2.new(1, -8, 0, 16); l.Position = UDim2.fromOffset(4, y); l.Text = t; l.TextColor3 = Color3.fromRGB(180, 195, 215); l.TextSize = 11; l.Font = Enum.Font.Gotham; l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = pa
        return l
    end
    local function inp(pa, def, y, h)
        local b = Instance.new("TextBox"); b.BackgroundColor3 = Color3.fromRGB(30, 34, 44); b.BorderSizePixel = 0; b.Size = UDim2.new(1, -8, 0, h or 22); b.Position = UDim2.fromOffset(4, y); b.Text = tostring(def); b.TextColor3 = Color3.new(1, 1, 1); b.TextSize = 11; b.Font = Enum.Font.GothamMedium; b.ClearTextOnFocus = false; b.TextXAlignment = Enum.TextXAlignment.Left; b.Parent = pa
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = b
        local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 6); pad.Parent = b
        return b
    end
    local function btn(pa, text, y, col, h)
        local b = Instance.new("TextButton"); b.BackgroundColor3 = col or Color3.fromRGB(42, 105, 75); b.BorderSizePixel = 0; b.Size = UDim2.new(1, -8, 0, h or 22); b.Position = UDim2.fromOffset(4, y); b.Text = text; b.TextColor3 = Color3.new(1, 1, 1); b.TextSize = 11; b.Font = Enum.Font.GothamMedium; b.AutoButtonColor = false; b.Parent = pa
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = b
        return b
    end
    local function half(pa, lt, rt, y)
        local l = btn(pa, lt, y, Color3.fromRGB(45, 88, 145)); l.Size = UDim2.new(0.5, -6, 0, 22)
        local r = btn(pa, rt, y, Color3.fromRGB(45, 88, 145)); r.Size = UDim2.new(0.5, -6, 0, 22); r.Position = UDim2.new(0.5, 2, 0, y)
        return l, r
    end
    local function info(pa, k, v, y)
        local bx = Instance.new("Frame"); bx.BackgroundColor3 = Color3.fromRGB(28, 32, 42); bx.BackgroundTransparency = 0.25; bx.BorderSizePixel = 0; bx.Size = UDim2.new(1, -8, 0, 20); bx.Position = UDim2.fromOffset(4, y); bx.Parent = pa
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = bx
        local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Size = UDim2.fromScale(1, 1); t.Text = "  " .. k .. ": " .. tostring(v); t.TextColor3 = Color3.fromRGB(160, 230, 240); t.TextSize = 10; t.Font = Enum.Font.GothamMedium; t.TextXAlignment = Enum.TextXAlignment.Left; t.Parent = bx
    end

    for _, tab in ipairs(tabs) do pages[tab[2]] = mkPage(tab[2]) end
    local lay = Instance.new("UIListLayout"); lay.Padding = UDim.new(0, 4); lay.SortOrder = Enum.SortOrder.LayoutOrder; lay.Parent = sb
    local sp = Instance.new("UIPadding"); sp.PaddingLeft = UDim.new(0, 4); sp.PaddingRight = UDim.new(0, 4); sp.PaddingTop = UDim.new(0, 4); sp.Parent = sb

    local function selTab(k)
        for kk, pp in pairs(pages) do pp.Visible = (kk == k) end
        for kk, bb in pairs(tbs) do bb.BackgroundColor3 = (kk == k) and Color3.fromRGB(60, 110, 180) or Color3.fromRGB(30, 34, 45) end
    end

    for i, tab in ipairs(tabs) do
        local b = Instance.new("TextButton"); b.Size = UDim2.new(1, 0, 0, 22); b.BackgroundColor3 = Color3.fromRGB(30, 34, 45); b.BorderSizePixel = 0; b.Text = tab[1]; b.TextColor3 = Color3.fromRGB(220, 230, 245); b.TextSize = 10; b.Font = Enum.Font.GothamMedium; b.AutoButtonColor = false; b.LayoutOrder = i; b.Parent = sb
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = b
        b.MouseButton1Click:Connect(function() if not S.closed then selTab(tab[2]) end end)
        tbs[tab[2]] = b
    end

    -- 1 用户信息
    do
        local p = pages["userinfo"]
        local cid = "N/A"; pcall(function() cid = game:GetService("RbxAnalyticsService"):GetClientId() or "N/A" end)
        local rg = "HK"; pcall(function() local ok, r = pcall(function() return LocalizationService:GetCountryRegionId() end); if ok and r then rg = tostring(r) end end)
        local lc = tostring(LocalizationService.RobloxLocaleId or "zh-cn")
        local ex = "Delta"; pcall(function() if type(identifyexecutor) == "function" then ex = identifyexecutor() end end)
        local jid = game.JobId ~= "" and game.JobId or tostring(game.GameId)
        local y = 4
        local function ai(k, v) info(p, k, v, y); y += 24 end
        ai("您的用户昵称", plr.DisplayName); ai("您的用户名", plr.Name); ai("您的用户ID", tostring(plr.UserId))
        ai("您的客户端ID", cid); ai("您的地区", rg); ai("您的语言", lc)
        ai("您的账户年龄(天)", tostring(plr.AccountAge)); ai("您的账户年龄(年)", string.format("%.2f", plr.AccountAge / 365))
        ai("您使用的注入器", ex); ai("您当前服务器的ID", jid); ai("您当前的服务器位置ID", tostring(game.PlaceId))
    end

    -- 2 本地玩家
    do
        local p = pages["local"]
        lab(p, "行走速度", 4); local wi = inp(p, 20, 20); local wb = btn(p, "应用行走速度", 46)
        lab(p, "跳跃力", 72); local ji = inp(p, 60, 88); local jb = btn(p, "应用跳跃力", 114)
        local ib = btn(p, "无限血量：关", 140, Color3.fromRGB(65, 65, 72))
        local nb = btn(p, "穿墙：关", 166, Color3.fromRGB(65, 65, 72))
        wb.MouseButton1Click:Connect(function() local n = tonumber(wi.Text); local h = getHum(); if n and h then h.WalkSpeed = math.clamp(n, 1, 500) end end)
        jb.MouseButton1Click:Connect(function() local n = tonumber(ji.Text); local h = getHum(); if n and h then pcall(function() h.UseJumpPower = true; h.JumpPower = math.clamp(n, 10, 500) end) end end)
        ib.MouseButton1Click:Connect(function() S.infHealth = not S.infHealth; ib.Text = S.infHealth and "无限血量：开" or "无限血量：关"; ib.BackgroundColor3 = S.infHealth and Color3.fromRGB(40, 130, 80) or Color3.fromRGB(65, 65, 72); if S.infHealth then applyLocalPlayer() end end)
        nb.MouseButton1Click:Connect(function() S.noclip = not S.noclip; nb.Text = S.noclip and "穿墙：开" or "穿墙：关"; nb.BackgroundColor3 = S.noclip and Color3.fromRGB(40, 130, 80) or Color3.fromRGB(65, 65, 72); if S.noclip then applyLocalPlayer() end end)
    end

    -- 3 通用
    do
        local p = pages["general"]; local y = 4
        local function tg(a, b, def, cb)
            local bt3 = btn(p, def and a or b, y, def and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)); y += 26
            bt3.MouseButton1Click:Connect(function() local on = cb(); bt3.Text = on and a or b; bt3.BackgroundColor3 = on and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72) end)
        end
        tg("自动清扫：开", "自动清扫：关", S.autoSweep, function() S.autoSweep = not S.autoSweep; return S.autoSweep end)
        tg("飞碟兼容：开", "飞碟兼容：关", S.ufoCompat, function() S.ufoCompat = not S.ufoCompat; return S.ufoCompat end)
        tg("智能避障：开", "智能避障：关", S.smartAvoid, function() S.smartAvoid = not S.smartAvoid; return S.smartAvoid end)
        tg("自动驾驶：开", "自动驾驶：关", S.driving, function() S.driving = not S.driving; return S.driving end)
        local cbb = btn(p, "关闭脚本（需二次确认）", y + 4, Color3.fromRGB(155, 45, 45))
        cbb.MouseButton1Click:Connect(function() if CSRef then CSRef() end end)
    end

    -- 4 旋转与范围
    do
        local p = pages["rotate"]
        lab(p, "驾驶速度", 4); local si = inp(p, S.driveSpeed, 20)
        lab(p, "转向间隔(秒)", 46); local tii = inp(p, S.turnIntervalSec, 62)
        lab(p, "每次转向角度(0-50°)", 88); local tai = inp(p, S.turnAngleDeg, 104)
        lab(p, "转向持续时间(秒)", 130); local tdi = inp(p, S.turnDurationSec, 146)
        lab(p, "脉冲间隔(10-50ms)", 172); local pi = inp(p, S.turnPulseMs, 188)
        local db, tdb = half(p, "行驶方向：前进", "转向方向：右转", 214)
        local atb = btn(p, "自动转向：开", 240, Color3.fromRGB(40, 125, 80))
        local smb = btn(p, "速度智能调节：开", 266, Color3.fromRGB(40, 125, 80))
        lab(p, "自动增加速度 / 持续时间(秒)", 292)
        local bi = inp(p, S.boostAmount, 310); local bdi = inp(p, S.boostDuration, 336)

        si.FocusLost:Connect(function() local n = tonumber(si.Text); if n and n > 0 then S.driveSpeed = math.clamp(n, 5, 300); S.currentSpeed = S.driveSpeed; si.Text = tostring(S.driveSpeed) end end)
        tii.FocusLost:Connect(function() local n = tonumber(tii.Text); if n and n > 0 then S.turnIntervalSec = math.clamp(n, 0.1, 120); tii.Text = tostring(S.turnIntervalSec) end end)
        tai.FocusLost:Connect(function() local n = tonumber(tai.Text); if n then S.turnAngleDeg = math.clamp(math.floor(n), 0, 50); tai.Text = tostring(S.turnAngleDeg) end end)
        tdi.FocusLost:Connect(function() local n = tonumber(tdi.Text); if n and n > 0 then S.turnDurationSec = math.clamp(n, 0.05, 30); tdi.Text = tostring(S.turnDurationSec) end end)
        pi.FocusLost:Connect(function() local n = tonumber(pi.Text); if n then S.turnPulseMs = math.clamp(math.floor(n), 10, 50); pi.Text = tostring(S.turnPulseMs) end end)
        bi.FocusLost:Connect(function() local n = tonumber(bi.Text); if n then S.boostAmount = math.clamp(math.floor(n), 1, 100); bi.Text = tostring(S.boostAmount) end end)
        bdi.FocusLost:Connect(function() local n = tonumber(bdi.Text); if n and n > 0 then S.boostDuration = math.clamp(n, 0.2, 30); bdi.Text = tostring(S.boostDuration) end end)
        db.MouseButton1Click:Connect(function() S.forwardDir = not S.forwardDir; db.Text = S.forwardDir and "行驶方向：前进" or "行驶方向：后退" end)
        tdb.MouseButton1Click:Connect(function() S.turnRight = not S.turnRight; tdb.Text = S.turnRight and "转向方向：右转" or "转向方向：左转" end)
        atb.MouseButton1Click:Connect(function() S.autoTurn = not S.autoTurn; atb.Text = S.autoTurn and "自动转向：开" or "自动转向：关"; atb.BackgroundColor3 = S.autoTurn and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72) end)
        smb.MouseButton1Click:Connect(function() S.smartSpeed = not S.smartSpeed; smb.Text = S.smartSpeed and "速度智能调节：开" or "速度智能调节：关"; smb.BackgroundColor3 = S.smartSpeed and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72) end)
    end

    -- 5 玩家飞行
    do
        local p = pages["pfly"]
        lab(p, "玩家飞行速度", 4); local fsi = inp(p, S.playerFlySpeed, 20)
        local fb = btn(p, "玩家飞行：关", 46, Color3.fromRGB(65, 65, 72), 26)
        local ub, db = half(p, "▲ 上升(按住)", "▼ 下降(按住)", 78)
        lab(p, "WASD/摇杆移动，Space/E升，Shift/Ctrl降；开启后角色发光全服可见", 106)
        fsi.FocusLost:Connect(function() local n = tonumber(fsi.Text); if n and n > 0 then S.playerFlySpeed = math.clamp(n, 5, 2000); fsi.Text = tostring(S.playerFlySpeed) end end)
        fb.MouseButton1Click:Connect(function() togglePlayerFly(); fb.Text = S.playerFly and "玩家飞行：开" or "玩家飞行：关"; fb.BackgroundColor3 = S.playerFly and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72) end)
        ub.MouseButton1Down:Connect(function() S.pfUpHeld = true end); ub.MouseButton1Up:Connect(function() S.pfUpHeld = false end); ub.MouseLeave:Connect(function() S.pfUpHeld = false end)
        db.MouseButton1Down:Connect(function() S.pfDownHeld = true end); db.MouseButton1Up:Connect(function() S.pfDownHeld = false end); db.MouseLeave:Connect(function() S.pfDownHeld = false end)
    end

    -- 6 传送与甩飞
    do
        local p = pages["tele"]
        lab(p, "传送飞行速度", 4); local tsi = inp(p, S.teleSpeed, 20)
        local tbt = btn(p, "传送飞行：关", 46, Color3.fromRGB(65, 65, 72), 24)
        local ub, db = half(p, "▲ 上升(按住)", "▼ 下降(按住)", 74)
        lab(p, "坐标传送 X / Y / Z", 100)
        local xi = inp(p, "0", 118); xi.Size = UDim2.new(0.33, -4, 0, 22)
        local yi = inp(p, "50", 118); yi.Size = UDim2.new(0.33, -4, 0, 22); yi.Position = UDim2.new(0.33, 0, 0, 118)
        local zi = inp(p, "0", 118); zi.Size = UDim2.new(0.33, -4, 0, 22); zi.Position = UDim2.new(0.66, 0, 0, 118)
        local tpb = btn(p, "传送到坐标", 144)
        local tpab = btn(p, "传送到准星/前方", 170, Color3.fromRGB(55, 95, 150))
        local flb = btn(p, "甩飞附近玩家", 196, Color3.fromRGB(140, 60, 60))

        tsi.FocusLost:Connect(function() local n = tonumber(tsi.Text); if n and n > 0 then S.teleSpeed = math.clamp(n, 5, 2000); tsi.Text = tostring(S.teleSpeed) end end)
        tbt.MouseButton1Click:Connect(function() toggleTeleportFly(); tbt.Text = S.teleActive and "传送飞行：开" or "传送飞行：关"; tbt.BackgroundColor3 = S.teleActive and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72) end)
        ub.MouseButton1Down:Connect(function() S.teleUpHeld = true end); ub.MouseButton1Up:Connect(function() S.teleUpHeld = false end); ub.MouseLeave:Connect(function() S.teleUpHeld = false end)
        db.MouseButton1Down:Connect(function() S.teleDownHeld = true end); db.MouseButton1Up:Connect(function() S.teleDownHeld = false end); db.MouseLeave:Connect(function() S.teleDownHeld = false end)

        tpb.MouseButton1Click:Connect(function()
            local pt = getTelePart(); if not pt then return end
            local tg = Vector3.new(tonumber(xi.Text) or pt.Position.X, tonumber(yi.Text) or pt.Position.Y, tonumber(zi.Text) or pt.Position.Z)
            if S.teleActive then S.teleTarget = tg else pcall(function() pt.CFrame = CFrame.new(tg) * (pt.CFrame - pt.Position) end) end
            notify("已传送至坐标")
        end)
        tpab.MouseButton1Click:Connect(function()
            local pt, cam = getTelePart(), workspace.CurrentCamera; if not pt or not cam then return end
            local pr = RaycastParams.new(); pr.FilterType = Enum.RaycastFilterType.Exclude
            if getChar() then pr.FilterDescendantsInstances = { getChar() } end
            local hit = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 500, pr)
            local tp = hit and (hit.Position + Vector3.new(0, 5, 0)) or (cam.CFrame.Position + cam.CFrame.LookVector * 50)
            if S.teleActive then S.teleTarget = tp else pcall(function() pt.CFrame = CFrame.new(tp) * (pt.CFrame - pt.Position) end) end
            notify("已传送到准星位置")
        end)
        flb.MouseButton1Click:Connect(flingNearbyPlayers)
    end

    -- 7 全服黑洞
    do
        local p = pages["bh"]
        lab(p, "黑洞半径", 4); local ri = inp(p, S.bhRadius, 20)
        lab(p, "球体大小", 46); local szi = inp(p, S.bhSize, 62)
        lab(p, "旋转速度", 88); local spi = inp(p, S.bhSpeed, 104)
        lab(p, "引力强度", 130); local fi = inp(p, S.bhPullForce, 146)
        local bhBtn = btn(p, "全服黑洞：关", 174, Color3.fromRGB(65, 65, 72), 26)
        local pullBtn = btn(p, "引力吸取：开", 204, Color3.fromRGB(40, 125, 80), 24)
        local clrBtn = btn(p, "立即清除黑洞", 230, Color3.fromRGB(140, 60, 60), 24)

        ri.FocusLost:Connect(function() local n = tonumber(ri.Text); if n then S.bhRadius = math.clamp(n, 3, 60); ri.Text = tostring(S.bhRadius) end end)
        szi.FocusLost:Connect(function() local n = tonumber(szi.Text); if n then S.bhSize = math.clamp(n, 1, 20); szi.Text = tostring(S.bhSize); if S.bhOn then applyBlackHoleLook() end end end)
        spi.FocusLost:Connect(function() local n = tonumber(spi.Text); if n then S.bhSpeed = math.clamp(n, 0.1, 15); spi.Text = tostring(S.bhSpeed) end end)
        fi.FocusLost:Connect(function() local n = tonumber(fi.Text); if n then S.bhPullForce = math.clamp(n, 10, 2000); fi.Text = tostring(S.bhPullForce) end end)
        bhBtn.MouseButton1Click:Connect(function() toggleBlackHole(); bhBtn.Text = S.bhOn and "全服黑洞：开" or "全服黑洞：关"; bhBtn.BackgroundColor3 = S.bhOn and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72) end)
        pullBtn.MouseButton1Click:Connect(function() S.bhPull = not S.bhPull; pullBtn.Text = S.bhPull and "引力吸取：开" or "引力吸取：关"; pullBtn.BackgroundColor3 = S.bhPull and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72) end)
        clrBtn.MouseButton1Click:Connect(function() S.bhOn = false; restoreBlackHole(); bhBtn.Text = "全服黑洞：关"; bhBtn.BackgroundColor3 = Color3.fromRGB(65, 65, 72); notify("已清除黑洞") end)
    end

    -- 8 自动发言
    do
        local p = pages["chat"]
        lab(p, "自动发言内容", 4); local ti = inp(p, S.chatText, 20)
        lab(p, "间隔(秒)", 46); local ii = inp(p, S.chatInterval, 62)
        local cb = btn(p, "自动发言：关", 88, Color3.fromRGB(65, 65, 72), 24)
        local nowBtn = btn(p, "立即发送当前内容", 114, Color3.fromRGB(55, 95, 150), 24)
        ti.FocusLost:Connect(function() S.chatText = ti.Text end)
        ii.FocusLost:Connect(function() local n = tonumber(ii.Text); if n and n >= 0.5 then S.chatInterval = math.clamp(n, 0.5, 120); ii.Text = tostring(S.chatInterval) end end)
        cb.MouseButton1Click:Connect(function() S.autoChat = not S.autoChat; cb.Text = S.autoChat and "自动发言：开" or "自动发言：关"; cb.BackgroundColor3 = S.autoChat and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72) end)
        nowBtn.MouseButton1Click:Connect(function() S.chatText = ti.Text; sendChatMessage(S.chatText); notify("已全服发送") end)
    end

    -- 9 透视
    do
        local p = pages["esp"]
        lab(p, "透视1/2为客户端视野辅助；角色发光/黑洞等为全服可见", 4)
        local e1 = btn(p, "透视1 Highlight高亮：关", 24, Color3.fromRGB(65, 65, 72), 24)
        local e2 = btn(p, "透视2 方框+名字+距离+血条：关", 50, Color3.fromRGB(65, 65, 72), 24)
        local cl = btn(p, "清除全部透视", 76, Color3.fromRGB(120, 55, 55), 24)
        e1.MouseButton1Click:Connect(function() S.esp1 = not S.esp1; e1.Text = S.esp1 and "透视1 Highlight高亮：开" or "透视1 Highlight高亮：关"; e1.BackgroundColor3 = S.esp1 and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72); updateESP() end)
        e2.MouseButton1Click:Connect(function() S.esp2 = not S.esp2; e2.Text = S.esp2 and "透视2 方框+名字+距离+血条：开" or "透视2 方框+名字+距离+血条：关"; e2.BackgroundColor3 = S.esp2 and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72); updateESP() end)
        cl.MouseButton1Click:Connect(function() S.esp1, S.esp2 = false, false; e1.Text = "透视1 Highlight高亮：关"; e2.Text = "透视2 方框+名字+距离+血条：关"; e1.BackgroundColor3 = Color3.fromRGB(65, 65, 72); e2.BackgroundColor3 = Color3.fromRGB(65, 65, 72); updateESP() end)
    end

    -- 10 时间与自瞄
    do
        local p = pages["misc"]
        lab(p, "时间 (0-24 小时)", 4); local ti = inp(p, string.format("%.1f", Lighting.ClockTime), 20); local sb2 = btn(p, "设置时间", 46)
        local pb = btn(p, "暂停/恢复时间流动：关", 72, Color3.fromRGB(65, 65, 72))
        lab(p, "自瞄范围 (Studs)", 100); local ri = inp(p, S.aimRange, 116)
        lab(p, "自瞄平滑度 (0.05-1)", 142); local asi = inp(p, S.aimSpeed, 158)
        local ab = btn(p, "自瞄：关", 184, Color3.fromRGB(65, 65, 72), 24)
        sb2.MouseButton1Click:Connect(function() local n = tonumber(ti.Text); if n then Lighting.ClockTime = math.clamp(n, 0, 24); S.savedClockTime = Lighting.ClockTime end end)
        pb.MouseButton1Click:Connect(function() S.timePaused = not S.timePaused; pb.Text = S.timePaused and "暂停/恢复时间流动：开" or "暂停/恢复时间流动：关"; pb.BackgroundColor3 = S.timePaused and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72); if S.timePaused then S.savedClockTime = Lighting.ClockTime end end)
        ri.FocusLost:Connect(function() local n = tonumber(ri.Text); if n and n > 0 then S.aimRange = math.clamp(n, 10, 1000); ri.Text = tostring(S.aimRange) end end)
        asi.FocusLost:Connect(function() local n = tonumber(asi.Text); if n then S.aimSpeed = math.clamp(n, 0.05, 1); asi.Text = tostring(S.aimSpeed) end end)
        ab.MouseButton1Click:Connect(function() S.aimbotEnabled = not S.aimbotEnabled; ab.Text = S.aimbotEnabled and "自瞄：开" or "自瞄：关"; ab.BackgroundColor3 = S.aimbotEnabled and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72) end)
    end

    -- 11 在森林中的99个夜晚专属
    do
        local p = pages["f99"]
        lab(p, "召唤数量 (1-50)", 4)
        local ci = inp(p, F99.spawnCount, 20)
        ci.FocusLost:Connect(function()
            local n = tonumber(ci.Text)
            if n then F99.spawnCount = math.clamp(math.floor(n), 1, 50); ci.Text = tostring(F99.spawnCount) end
        end)
        local bw = btn(p, "召唤木头", 48, Color3.fromRGB(92, 68, 42))
        local bc = btn(p, "召唤胡萝卜", 74, Color3.fromRGB(165, 92, 32))
        local bgun = btn(p, "召唤枪", 100, Color3.fromRGB(58, 86, 128))
        local bammo = btn(p, "召唤子弹", 126, Color3.fromRGB(72, 92, 62))
        local bopen = btn(p, "打开/关闭独立悬浮面板", 154, Color3.fromRGB(40, 110, 75))
        bw.MouseButton1Click:Connect(function() summon99Item("wood") end)
        bc.MouseButton1Click:Connect(function() summon99Item("carrot") end)
        bgun.MouseButton1Click:Connect(function() summon99Item("gun") end)
        bammo.MouseButton1Click:Connect(function() summon99Item("ammo") end)
        bopen.MouseButton1Click:Connect(function()
            if F99.ui and F99.ui.Parent then
                close99NightsUI()
                notify("已关闭森林中的99个夜晚悬浮面板")
            else
                F99.enabled = true
                init99NightsUI()
                notify("已打开森林中的99个夜晚悬浮面板")
            end
        end)
    end

    -- 12 Build a Bakery（手动专属）
    do
        local p = pages["bakery"]
        lab(p, "手动模式：不自动切服，需手动开启", 4)
        lab(p, "自定义金币数量 (仅接口试探)", 22)
        local gi = inp(p, BBAK.goldAmount, 40)
        gi.FocusLost:Connect(function()
            local n = tonumber(gi.Text)
            if n then BBAK.goldAmount = math.clamp(math.floor(n), 1, 1e9); gi.Text = tostring(BBAK.goldAmount) end
        end)
        local btry = btn(p, "试探增加金币", 68, Color3.fromRGB(175, 118, 34))
        local bonce = btn(p, "一键收款/领取", 94, Color3.fromRGB(76, 112, 68))
        local bauto = btn(p, "自动收款：关", 120, Color3.fromRGB(65, 65, 72))
        local bpanel = btn(p, "手动打开/关闭面包店悬浮窗", 146, Color3.fromRGB(120, 78, 36))

        btry.MouseButton1Click:Connect(tryBakeryCustomGold)
        bonce.MouseButton1Click:Connect(function()
            local n = collectBakeryCash(12)
            notify("已尝试触发收款交互: " .. tostring(n))
        end)
        bauto.MouseButton1Click:Connect(function()
            BBAK.autoCollectCash = not BBAK.autoCollectCash
            bauto.Text = BBAK.autoCollectCash and "自动收款：开" or "自动收款：关"
            bauto.BackgroundColor3 = BBAK.autoCollectCash and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
        end)
        bpanel.MouseButton1Click:Connect(function()
            if BBAK.ui and BBAK.ui.Parent then
                BBAK.manualEnabled = false
                closeBakeryUI()
                notify("已关闭面包店手动悬浮窗")
            else
                BBAK.manualEnabled = true
                initBakeryUI()
                notify("已打开面包店手动悬浮窗")
            end
        end)
    end

    -- 13 扫月亮专属
    do
        local p = pages["moon"]
        lab(p, "自定义背包/储罐容量 (试探)", 4)
        local mi = inp(p, MOON.bagCapacity, 22)
        mi.FocusLost:Connect(function()
            local n = tonumber(mi.Text)
            if n then MOON.bagCapacity = math.clamp(math.floor(n), 1, 1e9); mi.Text = tostring(MOON.bagCapacity) end
        end)
        local bcap = btn(p, "修改/试探背包容量", 50, Color3.fromRGB(64, 118, 185))
        local bsell = btn(p, "一键卸货/出售", 76, Color3.fromRGB(58, 134, 108))
        local bsw = btn(p, "自动扫尘：关", 102, Color3.fromRGB(65, 65, 72))
        local bas = btn(p, "自动卸货：关", 128, Color3.fromRGB(65, 65, 72))
        local bopen = btn(p, "打开/关闭扫月亮悬浮窗", 154, Color3.fromRGB(48, 72, 138))

        bcap.MouseButton1Click:Connect(applyMoonBagCapacity)
        bsell.MouseButton1Click:Connect(moonSellOrUnload)
        bsw.MouseButton1Click:Connect(function()
            MOON.autoSweepDust = not MOON.autoSweepDust
            bsw.Text = MOON.autoSweepDust and "自动扫尘：开" or "自动扫尘：关"
            bsw.BackgroundColor3 = MOON.autoSweepDust and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
        end)
        bas.MouseButton1Click:Connect(function()
            MOON.autoSellTank = not MOON.autoSellTank
            bas.Text = MOON.autoSellTank and "自动卸货：开" or "自动卸货：关"
            bas.BackgroundColor3 = MOON.autoSellTank and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
        end)
        bopen.MouseButton1Click:Connect(function()
            if MOON.ui and MOON.ui.Parent then
                closeMoonUI()
                notify("已关闭扫月亮悬浮窗")
            else
                MOON.enabled = true
                initMoonUI()
                notify("已打开扫月亮悬浮窗")
            end
        end)
    end

    -- 14 自然灾害模拟器（自动识别 + 手动开关）
    do
        local p = pages["nds"]
        lab(p, "自动识别状态: " .. (isNDSPlace() and "已命中 NDS" or "未命中(可手动开)"), 4)
        local bfall = btn(p, NDS.antiFall and "防摔落伤害：开" or "防摔落伤害：关", 26, NDS.antiFall and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72))
        local balert = btn(p, NDS.disasterAlert and "灾情提示辅助：开" or "灾情提示辅助：关", 52, NDS.disasterAlert and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72))
        local bsafe = btn(p, "一键回安全区", 78, Color3.fromRGB(92, 68, 156))
        local bmark = btn(p, "记录当前为安全点", 104, Color3.fromRGB(64, 82, 128))
        local bopen = btn(p, "手动打开/关闭自然灾害悬浮窗", 130, Color3.fromRGB(110, 68, 165))

        bfall.MouseButton1Click:Connect(function()
            NDS.antiFall = not NDS.antiFall
            bfall.Text = NDS.antiFall and "防摔落伤害：开" or "防摔落伤害：关"
            bfall.BackgroundColor3 = NDS.antiFall and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
        end)
        balert.MouseButton1Click:Connect(function()
            NDS.disasterAlert = not NDS.disasterAlert
            balert.Text = NDS.disasterAlert and "灾情提示辅助：开" or "灾情提示辅助：关"
            balert.BackgroundColor3 = NDS.disasterAlert and Color3.fromRGB(40, 125, 80) or Color3.fromRGB(65, 65, 72)
        end)
        bsafe.MouseButton1Click:Connect(ndsReturnToSafeZone)
        bmark.MouseButton1Click:Connect(function()
            if ndsCaptureSafeSpot() then
                notify("已记录当前位置为备用安全区")
            end
        end)
        bopen.MouseButton1Click:Connect(function()
            if NDS.ui and NDS.ui.Parent then
                NDS.manualEnabled = false
                closeNDSUI()
                notify("已关闭自然灾害悬浮窗")
            else
                NDS.enabled = true
                NDS.manualEnabled = true
                ndsCaptureSafeSpot()
                initNDSUI()
                notify("已手动打开自然灾害悬浮窗")
            end
        end)
    end

    selTab("userinfo")

    local exd = false
    local exs, cls = UDim2.fromOffset(470, 300), UDim2.fromOffset(120, 44)
    local exc, clc = UDim.new(0, 18), UDim.new(1, 0)
    local twi = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    local function setExpanded(v)
        exd = v; tb.Visible = not v; hd.Visible = v; bn.Visible = v; bd.Visible = v
        TweenService:Create(mf, twi, { Size = v and exs or cls }):Play()
        TweenService:Create(cr, twi, { CornerRadius = v and exc or clc }):Play()
    end

    local function updateBanner()
        bnl.Text = S.moqStarted and "公告：MOQ 已启动" or "公告：是否启动MOQ？"
    end

    sy.MouseButton1Click:Connect(function()
        if S.closed or S.verifying then return end
        notify("正在异步校验 Supabase 真实UID 与 MOQ 值...")
        verifySupabase(function(ok, msg)
            if S.closed then return end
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
        S.moqStarted, S.driving, S.autoChat, S.bhOn = false, false, false, false
        BBAK.autoCollectCash = false
        MOON.autoSweepDust, MOON.autoSellTank = false, false
        stopPlayerFly(); stopTeleportFly(); restoreBlackHole(); clearKeys(); clearHeldBtns()
        updateBanner()
        notify("MOQ 已停止")
        if _G.MOQ_OnStartChanged then _G.MOQ_OnStartChanged(false) end
    end)

    local sup = false
    tb.MouseButton1Click:Connect(function()
        if S.closed then return end
        if sup then sup = false; return end
        setExpanded(not exd)
    end)
    colTop.MouseButton1Click:Connect(function() if not S.closed then setExpanded(false) end end)

    local drg, mvd = false, false
    local sm, sp = Vector2.zero, Vector2.zero
    local dcs = {}
    local function canDrag(t) return t == tb or t == mf or t == hd or t == hl end

    dcs[#dcs + 1] = UserInputService.InputBegan:Connect(function(inp2, gp)
        if S.closed or gp then return end
        if inp2.UserInputType ~= Enum.UserInputType.MouseButton1 and inp2.UserInputType ~= Enum.UserInputType.Touch then return end
        if not canDrag(inp2.Target) then return end
        drg, mvd, sup = true, false, false
        local ap = mf.AbsolutePosition
        mf.AnchorPoint = Vector2.new(0, 0); mf.Position = UDim2.fromOffset(ap.X, ap.Y)
        sp = Vector2.new(ap.X, ap.Y); sm = Vector2.new(inp2.Position.X, inp2.Position.Y)
    end)

    dcs[#dcs + 1] = UserInputService.InputChanged:Connect(function(inp2)
        if not drg then return end
        if inp2.UserInputType ~= Enum.UserInputType.MouseMovement and inp2.UserInputType ~= Enum.UserInputType.Touch then return end
        local cm = Vector2.new(inp2.Position.X, inp2.Position.Y)
        local d = cm - sm
        if d.Magnitude > 8 then mvd, sup = true, true end
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        local w, h = mf.AbsoluteSize.X, mf.AbsoluteSize.Y
        mf.Position = UDim2.fromOffset(math.clamp(sp.X + d.X, 0, math.max(0, vp.X - w)), math.clamp(sp.Y + d.Y, 0, math.max(0, vp.Y - h)))
    end)

    dcs[#dcs + 1] = UserInputService.InputEnded:Connect(function(inp2)
        if not drg then return end
        if inp2.UserInputType ~= Enum.UserInputType.MouseButton1 and inp2.UserInputType ~= Enum.UserInputType.Touch then return end
        drg = false
        if mvd then task.delay(0.15, function() sup = false end) end
    end)

    local cfg = nil
    local function closeScript()
        if S.closed then return end
        S.closed, S.driving = true, false
        stopPlayerFly(); stopTeleportFly(); restoreBlackHole(); clearKeys(); clearHeldBtns(); clearAllESP(); close99NightsUI(); closeBakeryUI(); closeMoonUI(); closeNDSUI()
        if _G.MOQ_CloseNDS then pcall(_G.MOQ_CloseNDS) end
        for _, c in ipairs(CN) do pcall(function() c:Disconnect() end) end
        for _, c in ipairs(dcs) do pcall(function() c:Disconnect() end) end
        table.clear(CN); table.clear(dcs)
        if cfg and cfg.Parent then cfg:Destroy(); cfg = nil end
        if sg and sg.Parent then sg:Destroy(); sg = nil end
        notify("MOQ 脚本已关闭")
    end
    CSRef = closeScript

    local function showCloseConfirm()
        if S.closed or cfg then return end
        cfg = Instance.new("ScreenGui"); cfg.Name = "MOQCloseConfirm"; cfg.ResetOnSpawn = false; cfg.IgnoreGuiInset = true; cfg.DisplayOrder = 1000000; cfg.Parent = pg
        local ov = Instance.new("Frame"); ov.Size = UDim2.fromScale(1, 1); ov.BackgroundColor3 = Color3.new(0, 0, 0); ov.BackgroundTransparency = 0.5; ov.BorderSizePixel = 0; ov.Parent = cfg
        local dg = Instance.new("Frame"); dg.AnchorPoint = Vector2.new(0.5, 0.5); dg.Position = UDim2.fromScale(0.5, 0.5); dg.Size = UDim2.fromOffset(340, 176); dg.BackgroundColor3 = Color3.fromRGB(22, 22, 22); dg.BorderSizePixel = 0; dg.Parent = cfg
        local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(0, 16); dc.Parent = dg
        local ms = Instance.new("TextLabel"); ms.BackgroundTransparency = 1; ms.Size = UDim2.new(1, -32, 0, 88); ms.Position = UDim2.fromOffset(16, 16); ms.Text = "是否强制关闭MOQ脚本？这就说明你的功能会被强制关闭"; ms.TextColor3 = Color3.new(1, 1, 1); ms.TextSize = 14; ms.Font = Enum.Font.GothamMedium; ms.TextWrapped = true; ms.Parent = dg
        local ys = Instance.new("TextButton"); ys.Size = UDim2.fromOffset(140, 36); ys.Position = UDim2.fromOffset(16, 120); ys.BackgroundColor3 = Color3.fromRGB(180, 40, 40); ys.BorderSizePixel = 0; ys.Text = "确认关闭"; ys.TextColor3 = Color3.new(1, 1, 1); ys.TextSize = 13; ys.Font = Enum.Font.GothamBold; ys.Parent = dg
        local ns = Instance.new("TextButton"); ns.Size = UDim2.fromOffset(140, 36); ns.Position = UDim2.fromOffset(184, 120); ns.BackgroundColor3 = Color3.fromRGB(60, 60, 60); ns.BorderSizePixel = 0; ns.Text = "取消"; ns.TextColor3 = Color3.new(1, 1, 1); ns.TextSize = 13; ns.Font = Enum.Font.GothamBold; ns.Parent = dg
        ys.MouseButton1Click:Connect(function() if cfg then cfg:Destroy(); cfg = nil end; closeScript() end)
        ns.MouseButton1Click:Connect(function() if cfg then cfg:Destroy(); cfg = nil end end)
    end

    clsTop.MouseButton1Click:Connect(showCloseConfirm)
    updateBanner()
    setExpanded(false)
end)

if not uiOk then
    showGlassError("MOQ界面异常", "主面板创建失败", tostring(uiErr))
    return
end

_G.MOQ_KillAll = function(reason)
    S.verified, S.moqStarted, S.driving, S.closed = false, false, false, true
    stopPlayerFly(); stopTeleportFly(); restoreBlackHole(); clearKeys(); clearHeldBtns(); clearAllESP(); close99NightsUI(); closeBakeryUI(); closeMoonUI(); closeNDSUI()
    if _G.MOQ_CloseNDS then pcall(_G.MOQ_CloseNDS) end
    for _, c in ipairs(CN) do pcall(function() c:Disconnect() end) end
    table.clear(CN)
    local g1 = pg:FindFirstChild("MOQDock"); if g1 then g1:Destroy() end
    local g2 = pg:FindFirstChild("MOQ_NDS_Dock"); if g2 then g2:Destroy() end
    local g3 = pg:FindFirstChild("MOQ_99Nights_Dock"); if g3 then g3:Destroy() end
    local g4 = pg:FindFirstChild("MOQ_Bakery_Dock"); if g4 then g4:Destroy() end
    local g5 = pg:FindFirstChild("MOQ_Moon_Dock"); if g5 then g5:Destroy() end
    showGlassError("SU数据库校验失败", "真实UID / MOQ值校验未通过，已强制关闭", reason)
end

_G.MOQ_OnStartChanged = function(started)
    if started and F99.enabled and is99NightsPlace() then
        init99NightsUI()
        if F99.main then F99.main.Visible = true end
    elseif F99.main then
        F99.main.Visible = false
    end
    if started and MOON.enabled and isSweepMoonPlace() then
        initMoonUI()
        if MOON.main then MOON.main.Visible = true end
    elseif MOON.main then
        MOON.main.Visible = false
    end
    if started and NDS.enabled and isNDSPlace() then
        ndsCaptureSafeSpot()
        initNDSUI()
        if NDS.main then NDS.main.Visible = true end
    elseif NDS.main then
        NDS.main.Visible = (started and NDS.manualEnabled)
    end
    if BBAK.main then
        BBAK.main.Visible = (started and BBAK.manualEnabled)
    end
end

-- 主循环
local okLoop, loopErr = pcall(function()
    CN[#CN + 1] = RunService.Heartbeat:Connect(function(dt)
        if S.closed then return end
        local now = os.clock()

        if not S.moqStarted then
            clearKeys(); clearHeldBtns()
            return
        end

        ndsApplyAntiFall()
        ndsScanDisasterAlert(now)

        if S.infHealth or S.noclip then applyLocalPlayer() end
        if S.timePaused then Lighting.ClockTime = S.savedClockTime end

        if S.autoChat and now - S.lastChat >= S.chatInterval then
            S.lastChat = now
            sendChatMessage(S.chatText)
        end

        if F99.autoPullDrops and now - F99.lastPull >= 1.2 then
            F99.lastPull = now
            for _, cfgItem in pairs(F99_ITEMS) do
                f99PullMatchingDrops(cfgItem.keywords, 2)
            end
        end

        if BBAK.autoCollectCash and now - BBAK.lastCollect >= 1.2 then
            BBAK.lastCollect = now
            collectBakeryCash(8)
        end

        if MOON.autoSweepDust and now - MOON.lastSweep >= 0.45 then
            MOON.lastSweep = now
            moonSweepOnce(10)
        end

        if MOON.autoSellTank and now - MOON.lastSell >= 3.0 then
            MOON.lastSell = now
            moonSellOrUnload()
        end

        if S.esp1 or S.esp2 then
            if now - S.lastEspCheck >= 0.25 then S.lastEspCheck = now; updateESP() end
        elseif S.espFolder then
            clearAllESP()
        end

        if S.aimbotEnabled then
            local tg3, cam = getAimTarget(), workspace.CurrentCamera
            if tg3 and cam then
                local acf = CFrame.lookAt(cam.CFrame.Position, tg3.Position)
                cam.CFrame = cam.CFrame:Lerp(acf, math.clamp(S.aimSpeed * 0.3, 0.05, 0.5))
            end
        end

        updateBlackHole(dt, now)

        if S.playerFly or S.teleActive then return end

        if S.driving and getVehicle() then
            local st, th, yd = 0, S.forwardDir and 1 or -1, 0
            if S.autoTurn then
                if S.isTurning then
                    S.turnPhaseRemaining -= dt
                    st = S.turnRight and 1 or -1
                    yd = S.turnAngleDeg / math.max(0.05, S.turnDurationSec)
                    th *= 0.75
                    if S.turnPhaseRemaining <= 0 then S.isTurning, S.cycleTimer, S.turnPhaseRemaining = false, 0, 0 end
                else
                    S.cycleTimer += dt
                    if S.cycleTimer >= math.max(0.1, S.turnIntervalSec) then
                        S.isTurning, S.turnPhaseRemaining, S.cycleTimer = true, math.max(0.05, S.turnDurationSec), 0
                    end
                end
            end
            if S.smartAvoid then
                local a, sc = checkAvoid()
                if a ~= 0 then st, th, yd = a, th * sc, math.max(yd, 25) end
            end
            applyDrive(th, st, dt, yd)
        end

        if S.autoSweep and now - S.lastSweep >= 0.35 then
            S.lastSweep = now
            doSweep()
        end
    end)

    CN[#CN + 1] = UserInputService.InputBegan:Connect(function(input, gp)
        if S.closed or gp then return end
        if input.KeyCode == Enum.KeyCode.T then toggleTeleportFly()
        elseif input.KeyCode == Enum.KeyCode.F then togglePlayerFly() end
    end)

    CN[#CN + 1] = plr.CharacterAdded:Connect(function()
        if S.closed then return end
        stopPlayerFly(); stopTeleportFly(); restoreBlackHole(); clearKeys(); clearHeldBtns(); clearAllESP()
        S.driving, S.isTurning = false, false
        S.cachedRoot, S.cachedSeat, S.cachedModel, S.cachedConstraints = nil, nil, nil, nil
    end)
end)

if not okLoop then
    showGlassError("MOQ循环异常", "主循环启动失败", tostring(loopErr))
end

notify("MOQ已就绪：点启动进行Supabase KEY校验")
