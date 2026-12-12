-- Astra client | MM2 | phone build v2 (new year)
-- everything is OFF at start. tap the round Astra button to open / hide the menu.
local G = (getgenv and getgenv()) or _G
if G.ASTRA_UNLOAD then pcall(G.ASTRA_UNLOAD) end

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting     = game:GetService("Lighting")
local Stats        = game:GetService("Stats")
local HttpService  = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")
local LogService   = game:GetService("LogService")
local RepStorage   = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local ROOT do
    local ok, h = pcall(function() return gethui and gethui() end)
    ROOT = (ok and h) or LP:WaitForChild("PlayerGui")
end

local S = {alive = true, aimOn = false, aimHeld = false, lastShot = 0, lastGhost = 0, lastNoclip = 0,
    ghost = setmetatable({}, {__mode = "k"}), mb = setmetatable({}, {__mode = "k"}), fly = false}
local CONNS = {}
local function keep(c) table.insert(CONNS, c) return c end

-- every feature switch is false at start; the sub-options (box, name, lead...) only matter once their feature is on
local CFG = {
    Lang = "ru",
    ESP = false, Box = true, Name = true, Role = true, Dist = true, Health = true,
    Tracer = false, TracerFrom = "bottom", MaxDist = 800, Chams = false,
    Fullbright = false, TimeLock = false, TimeVal = 14, Snow = false, Watermark = false, Banner = false,
    Aim = false, AimMurderOnly = true, AimVis = true, AimBone = "Head", ShowFov = true, AimFov = 140, AimSmooth = 4,
    Pred = true, PredPing = true, PredMs = 0, SilentOffset = 0,
    SilentAim = false, WallBang = false, AutoShoot = false, AutoGun = false,
    Speed = false, SpeedVal = 32, Jump = false, JumpVal = 75, Noclip = false,
    Fly = false, FlySpeed = 60, AntiFling = false,
    BombAuto = false, BombName = "bomb", BombPing = true, BombLead = 0, BombForward = 0,
    BtnAim = false, BtnShot = false, BtnFling = false, BtnBomb = false,
    AutoWallHop = false, WallHopPower = 55, WallHopDist = 2.2,
    Aura = false, Trail = false, NameTag = false,
    MusicOn = false, MusicVol = 50, MusicId = "9038476117",
}
local DEFAULTS = {}
for k, v in pairs(CFG) do DEFAULTS[k] = v end
G.ASTRA_CFG = CFG

-- ===== language (ru / en) =====
local RU = {
    ["game"] = "игра", ["visuals"] = "визуал", ["player"] = "игрок", ["misc"] = "прочее",
    ["client | new year 2027"] = "клиент | новый год 2027",
    ["sheriff aim"] = "наведение шерифа", ["silent aim"] = "тихий аим (silent aim)", ["prediction"] = "упреждение",
    ["on-screen buttons"] = "кнопки на экране", ["esp"] = "esp (подсветка игроков)", ["world"] = "мир",
    ["extras"] = "дополнительно", ["movement"] = "движение", ["bomb jump"] = "bomb jump (прыжок на бомбе)",
    ["defense"] = "защита", ["fling"] = "флинг", ["teleport"] = "телепорт", ["music"] = "музыка",
    ["config"] = "конфиг", ["interface"] = "интерфейс", ["language"] = "язык",
    ["aimbot"] = "аимбот (наведение камеры)",
    ["tap the AIM button to lock on / off"] = "включи кнопку AIM на экране: она включает и выключает захват цели",
    ["murderer only"] = "только мардерер", ["visibility check"] = "проверка видимости", ["aim bone"] = "часть тела",
    ["Head"] = "голова", ["HumanoidRootPart"] = "торс", ["show fov circle"] = "показывать круг fov",
    ["fov"] = "радиус fov", ["smoothing"] = "плавность", ["instant"] = "мгновенно",
    ["silent aim (gun taps hit the murderer)"] = "silent aim (тап пистолета бьёт по мардереру)",
    ["shoot murderer now"] = "выстрелить в мардерера сейчас",
    ["wallbang (shoot through walls)"] = "wallbang (стрельба сквозь стены)",
    ["wallbang moves the shot origin next to the target. the server may still reject it"] = "wallbang переносит точку выстрела к цели. сервер всё равно может отклонить",
    ["silent forward push"] = "сдвиг вперёд (silent)", ["auto shoot (sheriff)"] = "автострельба (шериф)",
    ["grab gun automatically"] = "автоподбор пистолета", ["lead the target"] = "упреждение цели",
    ["add ping to lead"] = "учитывать пинг", ["extra lead"] = "доп. упреждение",
    ["AIM button"] = "кнопка AIM", ["SHOT button"] = "кнопка SHOT", ["FLING buttons"] = "кнопки FLING",
    ["BOMB JUMP button"] = "кнопка BOMB JUMP",
    ["enable esp"] = "включить esp", ["box"] = "рамка", ["name"] = "ник", ["role"] = "роль", ["distance"] = "дистанция",
    ["health bar"] = "полоска здоровья", ["tracer"] = "линии (tracer)", ["tracer origin"] = "начало линий",
    ["bottom"] = "снизу", ["center"] = "центр", ["max distance"] = "макс. дистанция",
    ["chams (highlight)"] = "chams (подсветка)", ["fullbright"] = "полная яркость",
    ["lock time of day"] = "фиксировать время суток", ["time"] = "время", ["snow"] = "снег",
    ["watermark (fps / ping)"] = "ватермарка (fps / пинг)", ["new year banner"] = "новогодний баннер",
    ["speed"] = "скорость", ["walkspeed"] = "скорость ходьбы", ["jump power"] = "сила прыжка", ["jump value"] = "значение прыжка",
    ["noclip"] = "noclip (сквозь стены)", ["fly (thumbstick, look up/down)"] = "полёт (стик, смотри вверх/вниз)",
    ["fly speed"] = "скорость полёта", ["anti fling"] = "анти-флинг",
    ["fling murderer"] = "флинг мардерера", ["fling sheriff"] = "флинг шерифа", ["fling nearest"] = "флинг ближайшего",
    ["tp to map"] = "тп на карту", ["tp to gun drop"] = "тп к пистолету", ["reset movement"] = "сбросить движение",
    ["auto: bomb jump when you jump holding a bomb"] = "авто: bomb jump при прыжке с бомбой",
    ["bomb jump now (jump, drop, jump again)"] = "bomb jump сейчас (прыжок, бомба, прыжок)",
    ["bomb tool name (part of it)"] = "название бомбы (часть названия)", ["drop earlier by ping"] = "бросать раньше на пинг",
    ["extra drop lead"] = "доп. упреждение броска", ["drop a bit forward"] = "бросать чуть вперёд",
    ["last christmas"] = "музыка (last christmas)", ["volume"] = "громкость", ["audio id"] = "id аудио",
    ["save config"] = "сохранить конфиг", ["load config"] = "загрузить конфиг",
    ["reset to defaults"] = "сбросить всё (всё выключить)", ["notify test"] = "тест уведомления",
    ["unload script"] = "выгрузить скрипт",
    ["no murderer found"] = "мардерер не найден", ["you have no gun"] = "у тебя нет пистолета",
    ["gun remote not found"] = "remote пистолета не найден",
    ["murderer is behind a wall"] = "мардерер за стеной (включи wallbang)",
    ["no gun drop on the map"] = "пистолета нет на карте", ["map not found"] = "карта не найдена",
    ["fling is already running"] = "флинг уже идёт", ["no target for fling"] = "нет цели для флинга",
    ["flinging"] = "флинг", ["prank bomb not found (check the tool name)"] = "бомба не найдена (проверь название)",
    ["writefile not supported"] = "writefile не поддерживается", ["config saved"] = "конфиг сохранён",
    ["save failed"] = "не удалось сохранить", ["no config found"] = "конфиг не найден", ["config corrupt"] = "конфиг повреждён",
    ["config loaded"] = "конфиг загружен", ["defaults restored"] = "всё выключено",
    ["Astra client | new year active"] = "Astra client | уведомление работает",
    ["Astra client loaded"] = "Astra client загружен", ["turn on 'aimbot' first"] = "сначала включи аимбот",
    ["cosmetics"] = "косметика",
    ["aura (particles + glow, only you see it)"] = "аура (частицы и свечение, видно только тебе)",
    ["trail (motion trail, only you see it)"] = "шлейф (след движения, видно только тебе)",
    ["name tag (badge above your head, only you see it)"] = "бейдж над головой (видно только тебе)",
    ["auto wallhop"] = "авто валлхоп",
    ["auto wallhop (jump into a wall to climb it)"] = "авто валлхоп (прыжок в стену — подъём по ней)",
    ["wallhop power"] = "сила валлхопа",
    ["experimental: a Roblox wall-collision quirk, not an official MM2 move. tune the power if it feels off"] = "экспериментально: это особенность физики Roblox, а не функция MM2. подбери силу под себя",
    ["took control of the target"] = "цель под контролем",
    ["could not take control of the target (executor limitation)"] = "не удалось взять контроль над целью (ограничение экзекьютора)",
    ["died right after teleporting (fall damage or anti-cheat?)"] = "умер сразу после телепорта (урон от падения или анти-чит?)",
    ["no spawn point found, used the map center instead"] = "точка спавна не найдена, использован центр карты",
}
local function L(k)
    if CFG.Lang == "ru" then return RU[k] or k end
    return k
end

local C = {
    bg = Color3.fromRGB(16, 20, 36), text = Color3.fromRGB(236, 242, 255), dim = Color3.fromRGB(145, 160, 192),
    accent = Color3.fromRGB(232, 60, 84), accent2 = Color3.fromRGB(255, 196, 96), off = Color3.fromRGB(64, 72, 98),
    white = Color3.new(1, 1, 1),
    murder = Color3.fromRGB(232, 60, 84), sheriff = Color3.fromRGB(86, 166, 255), inno = Color3.fromRGB(90, 205, 170),
}
local ROLECOL = {Murderer = C.murder, Sheriff = C.sheriff, Innocent = C.inno}
local FONT, FONTB = Enum.Font.GothamMedium, Enum.Font.GothamBold

local function new(cls, parent, props)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
local function round(o, r) return new("UICorner", o, {CornerRadius = UDim.new(0, r or 8)}) end
local function grad(o, c1, c2, rot)
    return new("UIGradient", o, {Color = ColorSequence.new(c1, c2), Rotation = rot or 0})
end
local function tween(o, t, props) pcall(function() TweenService:Create(o, TweenInfo.new(t or 0.15), props):Play() end) end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end

local toast = function() end
local refreshers, trList = {}, {}
local function refreshAll() for _, f in ipairs(refreshers) do f() end end
local function bindText(o, key, prop)
    prop = prop or "Text"
    table.insert(trList, {o = o, k = key, p = prop})
    o[prop] = L(key)
end

-- ===== on-screen error box (phones have no console) =====
local errGui
do
    local lines, label = {}, nil
    local listenUntil = os.clock() + 40
    errGui = new("ScreenGui", nil, {Name = "astra_err", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 2001})
    errGui.Parent = ROOT
    keep(LogService.MessageOut:Connect(function(msg, kind)
        if os.clock() > listenUntil or kind ~= Enum.MessageType.MessageError or #lines >= 3 then return end
        table.insert(lines, string.sub(msg, 1, 220))
        if not label then
            label = new("TextButton", errGui, {
                Size = UDim2.new(0.92, 0, 0, 120), Position = UDim2.new(0.04, 0, 0, 8),
                BackgroundColor3 = Color3.fromRGB(120, 20, 30), BackgroundTransparency = 0.1, BorderSizePixel = 0,
                TextColor3 = C.white, Font = Enum.Font.Code, TextSize = 12, TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, AutoButtonColor = false,
            })
            label.MouseButton1Click:Connect(function() label:Destroy(); label = nil; lines = {} end)
        end
        label.Text = "[Astra] error (tap to close):\n" .. table.concat(lines, "\n")
    end))
end

-- ===== roles =====
-- a player's knife is only visible while it is in his hands, so roles are also read from the game's own player data
local roleCache, roleAt, pdRemote = {}, 0, nil
local function refreshRoles()
    if S.rolesBusy or not S.alive then return end
    if not (pdRemote and pdRemote.Parent) then
        local r = RepStorage:FindFirstChild("GetPlayerData", true)
        pdRemote = (r and r:IsA("RemoteFunction")) and r or nil
    end
    local r = pdRemote
    if not r then return end
    S.rolesBusy = true
    task.delay(3, function() S.rolesBusy = false end)
    task.spawn(function()
        local ok, data = pcall(function() return r:InvokeServer() end)
        if ok and type(data) == "table" then
            local fresh = {}
            for k, info in pairs(data) do
                local name = typeof(k) == "Instance" and k.Name or tostring(k)
                if type(info) == "table" and info.Role then fresh[name] = info.Role end
            end
            roleCache = fresh
        end
        S.rolesBusy = false
    end)
end

local function roleOf(plr)
    if os.clock() - roleAt > 1.5 then roleAt = os.clock(); refreshRoles() end
    local c, b = plr.Character, plr:FindFirstChildOfClass("Backpack")
    if (c and c:FindFirstChild("Knife")) or (b and b:FindFirstChild("Knife")) then return "Murderer" end
    if (c and c:FindFirstChild("Gun")) or (b and b:FindFirstChild("Gun")) then return "Sheriff" end
    local r = roleCache[plr.Name]
    if r == "Murderer" then return "Murderer" end
    if r == "Sheriff" or r == "Hero" then return "Sheriff" end
    return "Innocent"
end

local pingCache, pingAt = 0.08, 0
local function getPing()
    local now = os.clock()
    if now - pingAt < 0.5 then return pingCache end
    pingAt = now
    local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
    pingCache = ok and (v / 1000) or 0.08
    return pingCache
end

-- position history (about 0.2s) -> real velocity, not frame spikes
local hist = {}
keep(RunService.Heartbeat:Connect(function()
    local now = os.clock()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            if r then
                local h = hist[plr]
                if not h then h = {}; hist[plr] = h end
                table.insert(h, {t = now, p = r.Position})
                while #h > 2 and now - h[1].t > 0.2 do table.remove(h, 1) end
            end
        end
    end
end))

local function measuredVel(plr)
    local h = hist[plr]
    if not h or #h < 2 then return Vector3.zero end
    local a, b = h[1], h[#h]
    local dt = b.t - a.t
    if dt < 0.03 then return Vector3.zero end
    local d = b.p - a.p
    local v = Vector3.new(d.X, 0, d.Z) / dt
    if v.Magnitude > 60 then v = v.Unit * 60 end
    return v
end

-- lead = (ping + extra ms) * horizontal velocity, clamped so a jump/teleport cannot throw the aim away
local function leadOffset(plr, hum)
    if not CFG.Pred then return Vector3.zero end
    local v = measuredVel(plr)
    if hum and hum.MoveDirection.Magnitude > 0 then
        local walk = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z) * hum.WalkSpeed
        v = v:Lerp(walk, 0.5)
    end
    local t = CFG.PredMs / 1000
    if CFG.PredPing then t = t + getPing() end
    local off = v * t
    if off.Magnitude > 12 then off = off.Unit * 12 end
    return off
end

local function findMurderer()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character and roleOf(plr) == "Murderer" then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local root = plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and root then return plr, root, hum end
        end
    end
end

local function findTarget(cam, vp)
    local me = LP.Character
    if not me then return nil end
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local bestD, bestPos, bestPlr = CFG.AimFov, nil, nil
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {me}
    for _, plr in ipairs(Players:GetPlayers()) do
        local char = plr ~= LP and plr.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            local part = char:FindFirstChild(CFG.AimBone) or char:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and part and (not CFG.AimMurderOnly or roleOf(plr) == "Murderer") then
                local aimPos = part.Position + leadOffset(plr, hum)
                local sp = cam:WorldToViewportPoint(aimPos)
                local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                if sp.Z > 0 and d < bestD then
                    local visible = true
                    if CFG.AimVis then
                        local origin = cam.CFrame.Position
                        local r = workspace:Raycast(origin, aimPos - origin, params)
                        visible = (r == nil) or r.Instance:IsDescendantOf(char)
                    end
                    if visible then bestD, bestPos, bestPlr = d, aimPos, plr end
                end
            end
        end
    end
    return bestPos, bestPlr
end

-- ===== shooting =====
-- the gun's remote differs between MM2 versions: ShootGun / CreateBeam (RemoteFunction, position) or Shoot (RemoteEvent, origin + target)
local function findGunRemote(gun)
    local ks = gun:FindFirstChild("KnifeServer")
    local sg = ks and ks:FindFirstChild("ShootGun")
    if sg and sg:IsA("RemoteFunction") then return "rf", sg end
    local kl = gun:FindFirstChild("KnifeLocal")
    local cb = kl and kl:FindFirstChild("CreateBeam")
    local rf = cb and cb:FindFirstChild("RemoteFunction")
    if rf and rf:IsA("RemoteFunction") then return "rf", rf end
    local any = gun:FindFirstChild("ShootGun", true)
    if any and any:IsA("RemoteFunction") then return "rf", any end
    local sh = gun:FindFirstChild("Shoot") or (gun:FindFirstChild("Events") and gun.Events:FindFirstChild("Shoot"))
    if sh and sh:IsA("RemoteEvent") then return "re", sh end
    return nil
end

-- wall: start the shot right next to the target so no wall lies on the ray (the server raycasts from the origin we send)
local function shootNow(wall, quiet)
    local function say(k) if not quiet then toast(L(k)) end end
    if not S.alive or os.clock() - S.lastShot < 0.15 then return end
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (hum and hum.Health > 0) then return end
    local plr, root, thum = findMurderer()
    if not plr then say("no murderer found") return end
    local gun = char:FindFirstChild("Gun")
    if not gun then
        local bp = LP:FindFirstChildOfClass("Backpack")
        local g = bp and bp:FindFirstChild("Gun")
        if not g then say("you have no gun") return end
        hum:EquipTool(g)
        local t0 = os.clock()
        while not char:FindFirstChild("Gun") and os.clock() - t0 < 0.6 do task.wait() end
        gun = char:FindFirstChild("Gun")
        if not gun then return end
    end
    local kind, remote = findGunRemote(gun)
    if not kind then
        if not quiet then
            local names = {}
            for _, d in ipairs(gun:GetDescendants()) do
                if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then table.insert(names, d.Name) end
            end
            toast(L("gun remote not found") .. ": " .. table.concat(names, ", "))
        end
        return
    end
    local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or char:FindFirstChild("HumanoidRootPart")
    local pos = root.Position + leadOffset(plr, thum) + thum.MoveDirection * CFG.SilentOffset
    local origin = hand.Position
    if wall then
        local d = origin - pos
        if d.Magnitude > 0.1 then origin = pos + d.Unit * math.min(3, d.Magnitude) end
    else
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {char}
        local hit = workspace:Raycast(origin, pos - origin, params)
        if hit and not hit.Instance:IsDescendantOf(plr.Character) then say("murderer is behind a wall") return end
    end
    S.lastShot = os.clock()
    if kind == "rf" then
        task.spawn(function() pcall(function() remote:InvokeServer(1, pos, "AH2") end) end)
    else
        pcall(function() remote:FireServer(CFrame.new(origin), CFrame.new(pos)) end)
    end
end
S.shoot = function(wall, quiet) task.spawn(shootNow, wall, quiet) end

-- silent aim: turn off the gun's own client, any tap on the gun shoots the murderer instead
local function silentScan()
    for _, cont in ipairs({LP.Character, LP:FindFirstChildOfClass("Backpack")}) do
        local g = cont and cont:FindFirstChild("Gun")
        if g and g:IsA("Tool") then
            for _, nm in ipairs({"GunClient", "KnifeLocal"}) do
                local gc = g:FindFirstChild(nm)
                if gc and gc:IsA("LocalScript") then
                    if CFG.SilentAim then
                        if gc.Enabled then gc.Enabled = false; S.mb[gc] = true end
                    elseif S.mb[gc] then
                        gc.Enabled = true; S.mb[gc] = nil
                    end
                end
            end
            if CFG.SilentAim and not S.mb[g] then
                S.mb[g] = g.Activated:Connect(function()
                    if CFG.SilentAim then S.shoot(CFG.WallBang, false) end
                end)
            end
        end
    end
end

local function grabGun()
    local drop = workspace:FindFirstChild("GunDrop", true)
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not (drop and drop:IsA("BasePart") and root) then return end
    if char:FindFirstChild("Gun") or (LP:FindFirstChildOfClass("Backpack") and LP.Backpack:FindFirstChild("Gun")) then return end
    if firetouchinterest then
        firetouchinterest(root, drop, 0)
        firetouchinterest(root, drop, 1)
    else
        local old = root.CFrame
        root.CFrame = drop.CFrame + Vector3.new(0, 3, 0)
        task.wait(0.15)
        root.CFrame = old
    end
end

task.spawn(function()
    while S.alive do
        task.wait(0.4)
        pcall(silentScan)
        if CFG.AutoGun then pcall(grabGun) end
        if CFG.AutoShoot and roleOf(LP) == "Sheriff" and LP.Character and LP.Character:FindFirstChild("Gun") then
            S.shoot(CFG.WallBang, true)
        end
    end
end)

-- ===== movement / defense / lighting =====
local function killFly()
    if S.flyBV then S.flyBV:Destroy(); S.flyBV = nil end
    if S.flyBG then S.flyBG:Destroy(); S.flyBG = nil end
    if S.fly then
        local c = LP.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if h then h.PlatformStand = false end
    end
    S.fly = false
end

local function updateFly()
    if S.flinging then return end
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (CFG.Fly and hrp and hum and hum.Health > 0) then
        if S.fly then killFly() end
        return
    end
    if not (S.flyBV and S.flyBV.Parent == hrp) then
        killFly()
        S.flyBV = new("BodyVelocity", hrp, {MaxForce = Vector3.new(1e6, 1e6, 1e6), Velocity = Vector3.zero})
        S.flyBG = new("BodyGyro", hrp, {MaxTorque = Vector3.new(1e6, 1e6, 1e6), P = 1e4})
    end
    S.fly = true
    hum.PlatformStand = true
    local cam = workspace.CurrentCamera
    local md = hum.MoveDirection -- thumbstick / wasd, world space
    local dir = Vector3.zero
    if md.Magnitude > 0.05 then
        local v = cam.CFrame:VectorToObjectSpace(md)
        dir = cam.CFrame.LookVector * (-v.Z) + cam.CFrame.RightVector * v.X
    end
    S.flyBV.Velocity = dir.Magnitude > 0.01 and dir.Unit * CFG.FlySpeed or Vector3.zero
    S.flyBG.CFrame = cam.CFrame
end

local lightOrig = {
    Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
    GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient,
}
local speedOn, jumpOn, fbOn, tlOn = false, false, false, false

keep(RunService.Heartbeat:Connect(function()
    if not S.alive then return end
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        if CFG.Speed then hum.WalkSpeed = CFG.SpeedVal; speedOn = true
        elseif speedOn then hum.WalkSpeed = 16; speedOn = false end
        if CFG.Jump then hum.UseJumpPower = true; hum.JumpPower = CFG.JumpVal; jumpOn = true
        elseif jumpOn then hum.JumpPower = 50; jumpOn = false end
    end
    if CFG.TimeLock then Lighting.ClockTime = CFG.TimeVal; tlOn = true
    elseif tlOn then Lighting.ClockTime = lightOrig.ClockTime; tlOn = false end
    if CFG.Fullbright then
        Lighting.Brightness = 2; Lighting.ClockTime = 14
        Lighting.GlobalShadows = false; Lighting.Ambient = C.white
        fbOn = true
    elseif fbOn then
        Lighting.Brightness, Lighting.ClockTime = lightOrig.Brightness, lightOrig.ClockTime
        Lighting.GlobalShadows, Lighting.Ambient = lightOrig.GlobalShadows, lightOrig.Ambient
        fbOn = false
    end
    pcall(updateFly)
end))

local function ghostSet(on)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            for _, p in ipairs(plr.Character:GetDescendants()) do
                if p:IsA("BasePart") then
                    if on then
                        if S.ghost[p] == nil then S.ghost[p] = p.CanCollide end
                        p.CanCollide = false
                    elseif S.ghost[p] ~= nil then
                        p.CanCollide = S.ghost[p]; S.ghost[p] = nil
                    end
                end
            end
        end
    end
end

keep(RunService.Stepped:Connect(function()
    if not S.alive then return end
    local now = os.clock()
    local char = LP.Character
    if CFG.Noclip and char and not S.flinging and now - S.lastNoclip > 0.1 then
        S.lastNoclip = now
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
    if now - S.lastGhost > 0.15 then
        S.lastGhost = now
        if S.flinging then
            -- anti fling is paused while our own fling runs
        elseif CFG.AntiFling then
            ghostSet(true)
            if char then
                for _, p in ipairs(char:GetDescendants()) do
                    if p:IsA("BasePart") and not p.Anchored then
                        if p.AssemblyLinearVelocity.Magnitude > 150 then p.AssemblyLinearVelocity = Vector3.zero end
                        if p.AssemblyAngularVelocity.Magnitude > 150 then p.AssemblyAngularVelocity = Vector3.zero end
                    end
                end
            end
        elseif next(S.ghost) then
            ghostSet(false)
        end
    end
end))

-- ===== auto wallhop: jump into a wall to climb it (unverified, a Roblox collision quirk, not an
-- official MM2 move). While moving into a close vertical surface: jump every time you touch ground
-- (chains the jump like bhop) and, while airborne against the wall, hold your upward speed at the
-- power slider instead of letting gravity win, so repeated jumps climb instead of just bumping it. =====
keep(RunService.Heartbeat:Connect(function()
    if not (S.alive and CFG.AutoWallHop) then return end
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not (hum and root and hum.Health > 0) then return end
    local move = hum.MoveDirection
    if move.Magnitude < 0.1 then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char}
    local hit = workspace:Raycast(root.Position, move.Unit * CFG.WallHopDist, params)
    if not (hit and math.abs(hit.Normal.Y) < 0.4) then return end
    if hum.FloorMaterial ~= Enum.Material.Air then
        hum.Jump = true
    else
        local v = root.AssemblyLinearVelocity
        if v.Y < CFG.WallHopPower then
            root.AssemblyLinearVelocity = Vector3.new(v.X, CFG.WallHopPower, v.Z)
        end
    end
end))

-- "tp to map" used to aim at the center of a guessed model's bounding box, which could be inside
-- solid geometry or over a void and then kill you; it now aims at the real spawn point (or the map
-- center as a fallback) and drops a ray to the actual floor instead of guessing a height.
-- "tp to gun drop" is back to the plain, direct jump it always was.
local function groundAt(x, z, fromY)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LP.Character}
    local result = workspace:Raycast(Vector3.new(x, fromY or 1500, z), Vector3.new(0, -3000, 0), params)
    return result and result.Position or nil
end

local function tpTo(pos)
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then root.CFrame = CFrame.new(pos) end
end
local function tpToGunDrop()
    local drop = workspace:FindFirstChild("GunDrop", true)
    if not (drop and drop:IsA("BasePart")) then toast(L("no gun drop on the map")) return end
    tpTo(drop.Position + Vector3.new(0, 4, 0))
end
local function tpToMap()
    local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
    local x, z = nil, nil
    if spawn then
        x, z = spawn.Position.X, spawn.Position.Z
    else
        local best, bestN = nil, 0
        for _, m in ipairs(workspace:GetChildren()) do
            if m:IsA("Model") and not Players:GetPlayerFromCharacter(m) and not m:FindFirstChildOfClass("Humanoid") then
                local n = #m:GetDescendants()
                if n > bestN then best, bestN = m, n end
            end
        end
        if not best then toast(L("map not found")) return end
        local cf = best:GetBoundingBox()
        x, z = cf.Position.X, cf.Position.Z
    end
    local ground = groundAt(x, z, 1500)
    if not ground then toast(L("map not found")) return end
    tpTo(ground + Vector3.new(0, 4, 0))
end

-- ===== fling: spin into the target, then go back home. anti fling / noclip / fly pause while it runs =====
local function nearestPlayer()
    local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not r then return nil end
    local best, bestD = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        local c = plr ~= LP and plr.Character
        local tr = c and c:FindFirstChild("HumanoidRootPart")
        local th = c and c:FindFirstChildOfClass("Humanoid")
        if tr and th and th.Health > 0 then
            local d = (tr.Position - r.Position).Magnitude
            if d < bestD then best, bestD = plr, d end
        end
    end
    return best
end
local function pickByRole(role)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character and roleOf(plr) == role then
            local h = plr.Character:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 and plr.Character:FindFirstChild("HumanoidRootPart") then return plr end
        end
    end
    return nil
end
-- MM2 players do not physically collide with each other (that is why standing inside the target
-- did nothing before): bumping your own hitbox into them cannot push them. The real way to move
-- someone else's character is to take over the network ownership of their body for a moment and
-- set their velocity directly. This needs SetNetworkOwner, which only an executor can call from a
-- LocalScript; if yours blocks it, the function says so instead of pretending it worked.
local function flingPlayer(plr)
    if S.flinging then toast(L("fling is already running")) return end
    if not (plr and plr.Character) then toast(L("no target for fling")) return end
    local tchar = plr.Character
    local troot = tchar:FindFirstChild("HumanoidRootPart")
    local thum = tchar:FindFirstChildOfClass("Humanoid")
    if not (troot and thum and thum.Health > 0) then toast(L("no target for fling")) return end

    local parts = {}
    for _, d in ipairs(tchar:GetDescendants()) do
        if d:IsA("BasePart") and not d.Anchored then table.insert(parts, d) end
    end
    local took = 0
    for _, d in ipairs(parts) do
        if pcall(function() d:SetNetworkOwner(LP) end) then took = took + 1 end
    end
    if took == 0 then
        toast(L("could not take control of the target (executor limitation)"))
        return
    end

    S.flinging = true
    killFly()
    toast(L("flinging") .. " " .. plr.Name)
    task.spawn(function()
        local t0 = os.clock()
        while S.alive and os.clock() - t0 < 1.3 and troot.Parent and thum.Health > 0 do
            troot.AssemblyAngularVelocity = Vector3.new(math.random(-20, 20), 4500, math.random(-20, 20))
            troot.AssemblyLinearVelocity = Vector3.new(math.random(-220, 220), 650, math.random(-220, 220))
            RunService.Heartbeat:Wait()
        end
        for _, d in ipairs(parts) do
            pcall(function() d:SetNetworkOwnershipAuto() end)
        end
        S.flinging = false
    end)
end

-- ===== bomb jump (MM2 Prank Bomb): jump, at the top of the jump drop the bomb at your feet, jump off it =====
-- the camera is pointed at your feet for the drop, then jump is held so you jump again the moment you touch the bomb.
-- the tool is found by a part of its name (default "bomb"), in your hands or in your backpack.
local function findBomb()
    local pat = string.lower(tostring(CFG.BombName))
    if pat == "" then pat = "bomb" end
    for _, cont in ipairs({LP.Character, LP:FindFirstChildOfClass("Backpack")}) do
        if cont then
            for _, t in ipairs(cont:GetChildren()) do
                if t:IsA("Tool") and string.find(string.lower(t.Name), pat, 1, true) then return t end
            end
        end
    end
    return nil
end
local function bombJump(forceJump, quiet)
    if S.bombBusy or not S.alive then return end
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not (hum and root and hum.Health > 0) then return end
    local tool = findBomb()
    if not tool then
        if not quiet then toast(L("prank bomb not found (check the tool name)")) end
        return
    end
    S.bombBusy = true
    task.spawn(function()
        local function done()
            S.bombAimUntil = nil
            S.bombBusy = false
        end
        if tool.Parent ~= char then
            pcall(function() hum:EquipTool(tool) end)
            local t0 = os.clock()
            while tool.Parent ~= char and os.clock() - t0 < 0.6 do task.wait() end
            if tool.Parent ~= char then done() return end
        end
        if forceJump and hum.FloorMaterial ~= Enum.Material.Air then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
        -- wait for the top of the jump; drop a bit earlier by the latency so the bomb is already under you
        local lead = (CFG.BombPing and getPing() * 0.5 or 0) + CFG.BombLead / 1000
        local vThr = math.max(workspace.Gravity * lead, 1)
        local t0, rose = os.clock(), false
        while os.clock() - t0 < 1 and S.alive do
            local vy = root.AssemblyLinearVelocity.Y
            if vy > vThr + 2 then rose = true end
            if rose and vy <= vThr then break end
            RunService.Heartbeat:Wait()
        end
        if not (rose and S.alive and tool.Parent == char) then done() return end
        S.bombAimUntil = os.clock() + 0.7 -- the render step points the camera at your feet
        RunService.RenderStepped:Wait()
        RunService.RenderStepped:Wait()
        pcall(function() tool:Activate() end)
        -- keep jump held, like holding space: you jump again as soon as you land on the bomb
        local t1 = os.clock()
        while os.clock() - t1 < 0.55 and S.alive do
            hum.Jump = true
            RunService.Heartbeat:Wait()
        end
        done()
    end)
end
keep(UIS.JumpRequest:Connect(function()
    if CFG.BombAuto then bombJump(false, true) end
end))

-- ===== esp (Frames, no Drawing library) =====
local espGui = new("ScreenGui", nil, {Name = "astra_esp", ResetOnSpawn = false, IgnoreGuiInset = true,
    DisplayOrder = 50, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
espGui.Parent = ROOT
local esp, chams = {}, {}

local function buildEsp(plr)
    local t = {}
    t.box = new("Frame", espGui, {BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false})
    t.stroke = new("UIStroke", t.box, {Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    local function text(size)
        return new("TextLabel", espGui, {Size = UDim2.fromOffset(140, 14), BackgroundTransparency = 1, Font = FONTB,
            TextSize = size, TextColor3 = C.white, TextStrokeTransparency = 0.4, Visible = false})
    end
    t.name, t.role, t.dist = text(12), text(11), text(11)
    t.hpBack = new("Frame", espGui, {BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4, BorderSizePixel = 0, Visible = false})
    t.hp = new("Frame", t.hpBack, {AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
        Size = UDim2.fromScale(1, 1), BorderSizePixel = 0})
    t.tracer = new("Frame", espGui, {AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Visible = false})
    esp[plr] = t
    return t
end
local function hideEsp(t)
    for _, k in ipairs({"box", "name", "role", "dist", "hpBack", "tracer"}) do t[k].Visible = false end
end
local function removeEsp(plr)
    local t = esp[plr]
    if t then
        for _, k in ipairs({"box", "name", "role", "dist", "hpBack", "tracer"}) do t[k]:Destroy() end
        esp[plr] = nil
    end
    if chams[plr] then chams[plr]:Destroy(); chams[plr] = nil end
    hist[plr] = nil
end
keep(Players.PlayerRemoving:Connect(removeEsp))

local function updateEsp(plr, cam, vp, role, col)
    local t = esp[plr] or buildEsp(plr)
    local char = plr.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local head = char and char:FindFirstChild("Head")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (CFG.ESP and hrp and head and hum and hum.Health > 0) then hideEsp(t) return end
    local dist = (cam.CFrame.Position - hrp.Position).Magnitude
    if dist > CFG.MaxDist then hideEsp(t) return end
    local top = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.7, 0))
    local bot = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.1, 0))
    local mid = cam:WorldToViewportPoint(hrp.Position)
    if top.Z <= 0 or bot.Z <= 0 then hideEsp(t) return end
    local h = bot.Y - top.Y
    if h < 4 then hideEsp(t) return end
    local w, cx = h * 0.55, mid.X
    local tr = math.clamp(dist / CFG.MaxDist, 0, 1) * 0.55

    t.box.Visible = CFG.Box
    t.box.Position, t.box.Size = UDim2.fromOffset(cx - w / 2, top.Y), UDim2.fromOffset(w, h)
    t.stroke.Color, t.stroke.Transparency = col, tr

    t.name.Visible = CFG.Name
    t.name.Text = plr.Name
    t.name.Position, t.name.TextTransparency = UDim2.fromOffset(cx - 70, top.Y - 28), tr
    t.role.Visible = CFG.Role
    t.role.Text = string.upper(role)
    t.role.Position, t.role.TextColor3, t.role.TextTransparency = UDim2.fromOffset(cx - 70, top.Y - 15), col, tr
    t.dist.Visible = CFG.Dist
    t.dist.Text = math.floor(dist) .. "m"
    t.dist.Position, t.dist.TextTransparency = UDim2.fromOffset(cx - 70, bot.Y + 2), tr

    local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
    t.hpBack.Visible = CFG.Health
    t.hpBack.Position, t.hpBack.Size = UDim2.fromOffset(cx - w / 2 - 6, top.Y), UDim2.fromOffset(3, h)
    t.hp.Size = UDim2.fromScale(1, pct)
    t.hp.BackgroundColor3 = Color3.fromHSV(pct * 0.33, 1, 1)

    t.tracer.Visible = CFG.Tracer and mid.Z > 0
    if t.tracer.Visible then
        local from = CFG.TracerFrom == "center" and Vector2.new(vp.X / 2, vp.Y / 2) or Vector2.new(vp.X / 2, vp.Y)
        local to = Vector2.new(mid.X, mid.Y)
        local d = to - from
        t.tracer.Position = UDim2.fromOffset((from.X + to.X) / 2, (from.Y + to.Y) / 2)
        t.tracer.Size = UDim2.fromOffset(d.Magnitude, 1)
        t.tracer.Rotation = math.deg(math.atan2(d.Y, d.X))
        t.tracer.BackgroundColor3, t.tracer.BackgroundTransparency = Color3.fromRGB(255, 214, 120), tr
    end
end

local function updateChams(plr, col)
    local char = plr.Character
    local h = chams[plr]
    if not (CFG.Chams and char) then
        if h then h:Destroy(); chams[plr] = nil end
        return
    end
    if not h or h.Parent ~= char then
        if h then h:Destroy() end
        h = new("Highlight", char, {DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, FillTransparency = 0.6, OutlineTransparency = 0})
        chams[plr] = h
    end
    h.FillColor, h.OutlineColor = col, col
end

-- ===== cosmetics: purely visual, only you see them (particles/trails/billboards never replicate
-- to other clients from a LocalScript). rebuilt on toggle and whenever your character respawns. =====
local cosmetic = {char = nil, objs = {}}
local function clearCosmetics()
    for _, o in ipairs(cosmetic.objs) do pcall(function() o:Destroy() end) end
    cosmetic.objs, cosmetic.char = {}, nil
end
local function buildCosmetics(char)
    clearCosmetics()
    if not (CFG.Aura or CFG.Trail or CFG.NameTag) then return end
    cosmetic.char = char
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    if CFG.Aura and hrp then
        local a = new("Attachment", hrp, {Position = Vector3.new(0, -1.4, 0)})
        local e = new("ParticleEmitter", a, {
            Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 24,
            Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(0.4, 1.2),
            SpreadAngle = Vector2.new(180, 180), LightEmission = 0.8,
            Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)}),
            Color = ColorSequence.new(C.accent, C.accent2),
        })
        local l = new("PointLight", hrp, {Color = C.accent2, Brightness = 1.4, Range = 9, Shadows = false})
        table.insert(cosmetic.objs, a); table.insert(cosmetic.objs, l)
    end
    if CFG.Trail and hrp then
        local a1 = new("Attachment", hrp, {Position = Vector3.new(0, 1, 0)})
        local a2 = new("Attachment", hrp, {Position = Vector3.new(0, -1, 0)})
        local tr = new("Trail", hrp, {
            Attachment0 = a1, Attachment1 = a2, Lifetime = 0.5, MinLength = 0,
            Color = ColorSequence.new(C.accent, C.accent2),
            Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)}),
        })
        table.insert(cosmetic.objs, a1); table.insert(cosmetic.objs, a2); table.insert(cosmetic.objs, tr)
    end
    if CFG.NameTag and head then
        local bb = new("BillboardGui", head, {Size = UDim2.fromOffset(120, 28), StudsOffset = Vector3.new(0, 1, 0), AlwaysOnTop = true})
        local lbl = new("TextLabel", bb, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = FONTB,
            TextSize = 16, TextColor3 = C.white, Text = "\xe2\x9c\xa6 Astra \xe2\x9c\xa6", TextStrokeTransparency = 0.4})
        grad(lbl, C.accent, C.accent2, 0)
        table.insert(cosmetic.objs, bb)
    end
end
local function refreshCosmetics()
    if LP.Character then buildCosmetics(LP.Character) end
end
keep(LP.CharacterAdded:Connect(function(char)
    task.wait(0.3)
    if CFG.Aura or CFG.Trail or CFG.NameTag then buildCosmetics(char) end
end))

-- ===== main gui (dark glass) =====
local gui = new("ScreenGui", nil, {Name = "astra_client", ResetOnSpawn = false, IgnoreGuiInset = true,
    DisplayOrder = 100, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
gui.Parent = ROOT

local snow = new("Frame", gui, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0, Visible = false})

toast = function(msg)
    if S.toastObj and S.toastObj.Parent then S.toastObj:Destroy() end
    local t = new("TextLabel", gui, {
        AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16), Size = UDim2.fromOffset(320, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.bg, BackgroundTransparency = 0.08, BorderSizePixel = 0,
        Text = msg, Font = FONT, TextSize = 13, TextColor3 = C.text, TextWrapped = true, ZIndex = 100,
    })
    S.toastObj = t
    round(t, 12)
    new("UIPadding", t, {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)})
    new("UIStroke", t, {Color = C.accent2, Thickness = 1, Transparency = 0.5})
    task.delay(2.6, function()
        if not t.Parent then return end
        tween(t, 0.4, {TextTransparency = 1, BackgroundTransparency = 1})
        task.wait(0.45)
        t:Destroy()
    end)
end

local blur = new("BlurEffect", Lighting, {Name = "Astra_Blur", Size = 0})

local W, H = 560, 330
local main = new("Frame", gui, {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H),
    BackgroundColor3 = C.white, BackgroundTransparency = 0.18, BorderSizePixel = 0, Active = true, ClipsDescendants = true,
})
round(main, 18)
new("UIStroke", main, {Color = C.white, Thickness = 1, Transparency = 0.78})
grad(main, Color3.fromRGB(46, 54, 92), Color3.fromRGB(14, 17, 32), 120)
local fit = new("UIScale", main, {Scale = 1})
local function refit()
    local vp = gui.AbsoluteSize
    fit.Scale = math.clamp(math.min((vp.X - 16) / W, (vp.Y - 16) / H), 0.4, 1)
end
refit()
keep(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit))

local topLine = new("Frame", main, {Position = UDim2.fromOffset(20, 0), Size = UDim2.new(1, -40, 0, 2), BackgroundColor3 = C.white, BorderSizePixel = 0})
round(topLine, 1)
grad(topLine, C.accent, C.accent2, 0)

local function setMenu(v)
    main.Visible = v
    tween(blur, 0.3, {Size = v and 16 or 0})
end

-- sidebar
local side = new("Frame", main, {Size = UDim2.new(0, 124, 1, 0), BackgroundTransparency = 1})
new("Frame", side, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 14), Size = UDim2.new(0, 1, 1, -28),
    BackgroundColor3 = C.white, BackgroundTransparency = 0.88, BorderSizePixel = 0})
local logo = new("TextLabel", side, {Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1,
    Text = "Astra", Font = FONTB, TextSize = 28, TextColor3 = C.white})
grad(logo, C.accent, C.accent2, 0)
bindText(new("TextLabel", side, {Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1,
    Font = FONT, TextSize = 10, TextColor3 = C.dim}), "client | new year 2027")

-- header: page title, language chip, close. drag the window by the header
local head = new("Frame", main, {Position = UDim2.fromOffset(124, 0), Size = UDim2.new(1, -124, 0, 46), BackgroundTransparency = 1, Active = true})
local pageTitle = new("TextLabel", head, {Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -110, 1, 0), BackgroundTransparency = 1,
    Text = "", Font = FONTB, TextSize = 16, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left})
local langBtn = new("TextButton", head, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -52, 0.5, 0), Size = UDim2.fromOffset(40, 26),
    BackgroundColor3 = C.white, BackgroundTransparency = 0.88, BorderSizePixel = 0, Text = string.upper(CFG.Lang),
    Font = FONTB, TextSize = 12, TextColor3 = C.accent2, AutoButtonColor = false})
round(langBtn, 13)
local closeBtn = new("TextButton", head, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(30, 26),
    BackgroundColor3 = C.accent, BackgroundTransparency = 0.25, BorderSizePixel = 0, Text = "X", Font = FONTB, TextSize = 13,
    TextColor3 = C.white, AutoButtonColor = false})
round(closeBtn, 13)
closeBtn.MouseButton1Click:Connect(function() setMenu(false) end)
new("Frame", main, {Position = UDim2.fromOffset(124, 46), Size = UDim2.new(1, -124, 0, 1), BackgroundColor3 = C.white,
    BackgroundTransparency = 0.9, BorderSizePixel = 0})
do
    local dragging, startIn, startPos
    head.InputBegan:Connect(function(i)
        if isPress(i) then dragging, startIn, startPos = true, i.Position, main.Position end
    end)
    keep(UIS.InputChanged:Connect(function(i)
        if dragging and isMove(i) then
            local d = (i.Position - startIn) / fit.Scale
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
    keep(UIS.InputEnded:Connect(function(i) if isPress(i) then dragging = false end end))
end

local body = new("Frame", main, {Position = UDim2.fromOffset(124, 47), Size = UDim2.new(1, -124, 1, -47), BackgroundTransparency = 1})

-- tap = action, drag = move (the round Astra button and the on-screen action buttons)
local function tapDrag(btn, onTap)
    local dragging, moved, startIn, startPos = false, false, nil, nil
    btn.InputBegan:Connect(function(i)
        if isPress(i) then dragging, moved, startIn, startPos = true, false, i.Position, btn.Position end
    end)
    keep(UIS.InputChanged:Connect(function(i)
        if dragging and isMove(i) then
            local d = i.Position - startIn
            if moved or d.Magnitude > 8 then
                moved = true
                btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end
    end))
    keep(UIS.InputEnded:Connect(function(i)
        if dragging and isPress(i) then
            dragging = false
            if not moved then onTap() end
        end
    end))
end

local function circleBtn(text, pos, size)
    local b = new("TextButton", gui, {Position = pos, Size = UDim2.fromOffset(size, size), BackgroundColor3 = C.bg,
        BackgroundTransparency = 0.12, BorderSizePixel = 0, Text = text, Font = FONTB, TextSize = 11,
        TextColor3 = C.accent2, AutoButtonColor = false, ZIndex = 60, Visible = false})
    new("UICorner", b, {CornerRadius = UDim.new(1, 0)})
    local st = new("UIStroke", b, {Color = C.white, Thickness = 1.5})
    grad(st, C.accent, C.accent2, 45)
    return b
end

local openBtn = circleBtn("Astra", UDim2.new(0, 14, 0.5, -23), 46)
openBtn.Visible = true
tapDrag(openBtn, function() setMenu(not main.Visible) end)

-- ===== widgets =====
local order = 0
local function nxt() order = order + 1 return order end

local function rowFrame(page, h)
    local f = new("Frame", page, {Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.white, BackgroundTransparency = 0.93,
        BorderSizePixel = 0, LayoutOrder = nxt()})
    round(f, 10)
    new("UIStroke", f, {Color = C.white, Thickness = 1, Transparency = 0.92})
    return f
end
local function rowLabel(parent, key, props)
    local p = {Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -70, 1, 0), BackgroundTransparency = 1, Text = "",
        Font = FONT, TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}
    for k, v in pairs(props or {}) do p[k] = v end
    local l = new("TextLabel", parent, p)
    if key then bindText(l, key) end
    return l
end
local function section(page, key)
    local f = new("Frame", page, {Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = nxt()})
    local bar = new("Frame", f, {Position = UDim2.fromOffset(2, 6), Size = UDim2.fromOffset(3, 13), BackgroundColor3 = C.white, BorderSizePixel = 0})
    round(bar, 2)
    grad(bar, C.accent, C.accent2, 90)
    local l = new("TextLabel", f, {Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -12, 1, 0), BackgroundTransparency = 1,
        Font = FONTB, TextSize = 12, TextColor3 = C.accent2, TextXAlignment = Enum.TextXAlignment.Left})
    bindText(l, key)
end
local function info(page, key, h)
    local l = new("TextLabel", page, {Size = UDim2.new(1, 0, 0, h or 30), BackgroundTransparency = 1, Font = FONT, TextSize = 11,
        TextColor3 = C.dim, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        LayoutOrder = nxt()})
    new("UIPadding", l, {PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4)})
    bindText(l, key)
end

local function toggle(page, key, cfgKey, cb)
    local r = rowFrame(page, 38)
    rowLabel(r, key)
    local sw = new("Frame", r, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(42, 22),
        BackgroundColor3 = C.off, BorderSizePixel = 0})
    round(sw, 11)
    local knob = new("Frame", sw, {Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = C.white, BorderSizePixel = 0})
    round(knob, 9)
    local hit = new("TextButton", r, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 2})
    local function paint()
        local on = CFG[cfgKey] == true
        tween(sw, 0.15, {BackgroundColor3 = on and C.accent or C.off})
        tween(knob, 0.15, {Position = on and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)})
    end
    hit.MouseButton1Click:Connect(function()
        CFG[cfgKey] = not CFG[cfgKey]
        paint()
        if cb then
            local ok, err = pcall(cb, CFG[cfgKey])
            if not ok then warn("[Astra] " .. key .. ": " .. tostring(err)) end
        end
    end)
    table.insert(refreshers, paint)
    paint()
end

local function slider(page, key, cfgKey, min, max, step, fmt)
    local r = rowFrame(page, 50)
    rowLabel(r, key, {Position = UDim2.fromOffset(12, 3), Size = UDim2.new(1, -100, 0, 22)})
    local val = rowLabel(r, nil, {Position = UDim2.new(1, -92, 0, 3), Size = UDim2.fromOffset(80, 22),
        TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = C.accent2, Font = FONTB})
    local bar = new("Frame", r, {Position = UDim2.fromOffset(12, 35), Size = UDim2.new(1, -24, 0, 6), BackgroundColor3 = C.off, BorderSizePixel = 0})
    round(bar, 3)
    local fill = new("Frame", bar, {Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.white, BorderSizePixel = 0})
    round(fill, 3)
    grad(fill, C.accent, C.accent2, 0)
    local knob = new("Frame", bar, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = C.white, BorderSizePixel = 0})
    round(knob, 7)
    local hit = new("TextButton", r, {Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Text = "", ZIndex = 2})
    local function paint()
        local v = CFG[cfgKey]
        local pct = math.clamp((v - min) / (max - min), 0, 1)
        fill.Size = UDim2.fromScale(pct, 1)
        knob.Position = UDim2.fromScale(pct, 0.5)
        val.Text = fmt and fmt(v) or tostring(v)
    end
    local function setX(x)
        local pct = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        CFG[cfgKey] = math.clamp(min + math.floor((max - min) * pct / step + 0.5) * step, min, max)
        paint()
    end
    local drag = false
    hit.InputBegan:Connect(function(i)
        if isPress(i) then drag = true; page.ScrollingEnabled = false; setX(i.Position.X) end
    end)
    keep(UIS.InputChanged:Connect(function(i) if drag and isMove(i) then setX(i.Position.X) end end))
    keep(UIS.InputEnded:Connect(function(i)
        if drag and isPress(i) then drag = false; page.ScrollingEnabled = true end
    end))
    table.insert(refreshers, paint)
    paint()
end

local function cycle(page, key, cfgKey, opts, display, cb)
    local r = rowFrame(page, 38)
    rowLabel(r, key, {Size = UDim2.new(0.55, 0, 1, 0)})
    local val = rowLabel(r, nil, {Position = UDim2.new(0.55, 0, 0, 0), Size = UDim2.new(0.45, -12, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = C.accent2, Font = FONTB})
    local hit = new("TextButton", r, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 2})
    local function paint()
        local v = CFG[cfgKey]
        val.Text = display and display(v) or L(tostring(v))
    end
    hit.MouseButton1Click:Connect(function()
        local i = table.find(opts, CFG[cfgKey]) or 1
        CFG[cfgKey] = opts[i % #opts + 1]
        paint()
        if cb then pcall(cb, CFG[cfgKey]) end
    end)
    table.insert(refreshers, paint)
    paint()
end

local function button(page, key, fn, primary)
    local b = new("TextButton", page, {Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = primary and C.white or C.white,
        BackgroundTransparency = primary and 0 or 0.88, BorderSizePixel = 0, Text = "", AutoButtonColor = false, LayoutOrder = nxt()})
    round(b, 10)
    if primary then grad(b, C.accent, Color3.fromRGB(255, 130, 90), 0) end
    local l = new("TextLabel", b, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = FONTB, TextSize = 13, TextColor3 = C.white})
    bindText(l, key)
    b.MouseButton1Click:Connect(function()
        tween(l, 0.08, {TextSize = 11})
        task.delay(0.1, function() tween(l, 0.15, {TextSize = 13}) end)
        local ok, err = pcall(fn)
        if not ok then warn("[Astra] " .. key .. ": " .. tostring(err)) end
    end)
end

local function textInput(page, key, cfgKey)
    local r = rowFrame(page, 62)
    rowLabel(r, key, {Position = UDim2.fromOffset(12, 3), Size = UDim2.new(1, -24, 0, 22)})
    local box = new("TextBox", r, {Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -24, 0, 26), BackgroundColor3 = C.white,
        BackgroundTransparency = 0.88, BorderSizePixel = 0, Font = FONT, TextSize = 13, TextColor3 = C.text,
        Text = tostring(CFG[cfgKey]), ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left})
    round(box, 8)
    new("UIPadding", box, {PaddingLeft = UDim.new(0, 8)})
    box.FocusLost:Connect(function() CFG[cfgKey] = box.Text end)
    table.insert(refreshers, function() box.Text = tostring(CFG[cfgKey]) end)
end

local pages, tabs = {}, {}
local function newPage(name)
    local p = new("ScrollingFrame", body, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
        ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y})
    new("UIListLayout", p, {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})
    new("UIPadding", p, {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 16)})
    pages[name] = p
    return p
end
local function selectPage(name)
    S.page = name
    for k, p in pairs(pages) do p.Visible = (k == name) end
    for k, t in pairs(tabs) do
        tween(t.pill, 0.2, {BackgroundTransparency = (k == name) and 0.08 or 1})
        tween(t.lbl, 0.2, {TextColor3 = (k == name) and C.white or C.dim})
    end
    pageTitle.Text = L(name)
end
for i, name in ipairs({"game", "visuals", "player", "misc"}) do
    local b = new("TextButton", side, {Position = UDim2.fromOffset(0, 78 + (i - 1) * 44), Size = UDim2.new(1, 0, 0, 40),
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false})
    local pill = new("Frame", b, {Position = UDim2.fromOffset(10, 3), Size = UDim2.new(1, -20, 1, -6), BackgroundColor3 = C.white,
        BackgroundTransparency = 1, BorderSizePixel = 0})
    round(pill, 12)
    grad(pill, C.accent, Color3.fromRGB(255, 130, 90), 0)
    local lbl = new("TextLabel", pill, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = FONTB, TextSize = 14, TextColor3 = C.dim})
    bindText(lbl, name)
    tabs[name] = {pill = pill, lbl = lbl}
    b.MouseButton1Click:Connect(function() selectPage(name) end)
    newPage(name)
end

local function applyLang()
    for _, e in ipairs(trList) do
        if e.o.Parent then e.o[e.p] = L(e.k) end
    end
    langBtn.Text = string.upper(CFG.Lang)
    pageTitle.Text = L(S.page or "game")
    refreshAll()
end
langBtn.MouseButton1Click:Connect(function()
    CFG.Lang = (CFG.Lang == "ru") and "en" or "ru"
    applyLang()
end)

-- ===== pages =====
do
    local p = pages.game
    section(p, "sheriff aim")
    toggle(p, "aimbot", "Aim")
    info(p, "tap the AIM button to lock on / off", 30)
    toggle(p, "murderer only", "AimMurderOnly")
    toggle(p, "visibility check", "AimVis")
    cycle(p, "aim bone", "AimBone", {"Head", "HumanoidRootPart"})
    toggle(p, "show fov circle", "ShowFov")
    slider(p, "fov", "AimFov", 20, 400, 5, function(v) return v .. "px" end)
    slider(p, "smoothing", "AimSmooth", 1, 20, 1, function(v) return v == 1 and L("instant") or tostring(v) end)
    section(p, "silent aim")
    toggle(p, "silent aim (gun taps hit the murderer)", "SilentAim")
    button(p, "shoot murderer now", function() S.shoot(CFG.WallBang, false) end, true)
    toggle(p, "wallbang (shoot through walls)", "WallBang")
    info(p, "wallbang moves the shot origin next to the target. the server may still reject it", 30)
    slider(p, "silent forward push", "SilentOffset", 0, 10, 0.1, function(v) return string.format("%.1f", v) .. "st" end)
    toggle(p, "auto shoot (sheriff)", "AutoShoot")
    toggle(p, "grab gun automatically", "AutoGun")
    section(p, "prediction")
    toggle(p, "lead the target", "Pred")
    toggle(p, "add ping to lead", "PredPing")
    slider(p, "extra lead", "PredMs", 0, 200, 5, function(v) return v .. "ms" end)
    section(p, "on-screen buttons")
    toggle(p, "AIM button", "BtnAim")
    toggle(p, "SHOT button", "BtnShot")
    toggle(p, "FLING buttons", "BtnFling")
    toggle(p, "BOMB JUMP button", "BtnBomb")
end
do
    local p = pages.visuals
    section(p, "esp")
    toggle(p, "enable esp", "ESP")
    toggle(p, "box", "Box")
    toggle(p, "name", "Name")
    toggle(p, "role", "Role")
    toggle(p, "distance", "Dist")
    toggle(p, "health bar", "Health")
    toggle(p, "tracer", "Tracer")
    cycle(p, "tracer origin", "TracerFrom", {"bottom", "center"})
    slider(p, "max distance", "MaxDist", 100, 1500, 50, function(v) return v .. "m" end)
    toggle(p, "chams (highlight)", "Chams")
    section(p, "world")
    toggle(p, "fullbright", "Fullbright")
    toggle(p, "lock time of day", "TimeLock")
    slider(p, "time", "TimeVal", 0, 24, 1, function(v) return v .. ":00" end)
    section(p, "extras")
    toggle(p, "snow", "Snow")
    toggle(p, "watermark (fps / ping)", "Watermark")
    toggle(p, "new year banner", "Banner")
    section(p, "cosmetics")
    toggle(p, "aura (particles + glow, only you see it)", "Aura", refreshCosmetics)
    toggle(p, "trail (motion trail, only you see it)", "Trail", refreshCosmetics)
    toggle(p, "name tag (badge above your head, only you see it)", "NameTag", refreshCosmetics)
end
do
    local p = pages.player
    section(p, "movement")
    toggle(p, "speed", "Speed")
    slider(p, "walkspeed", "SpeedVal", 16, 200, 1)
    toggle(p, "jump power", "Jump")
    slider(p, "jump value", "JumpVal", 50, 250, 5)
    toggle(p, "noclip", "Noclip")
    toggle(p, "fly (thumbstick, look up/down)", "Fly", function(v) if not v then killFly() end end)
    slider(p, "fly speed", "FlySpeed", 20, 200, 5, function(v) return v .. "/s" end)
    section(p, "auto wallhop")
    toggle(p, "auto wallhop (jump into a wall to climb it)", "AutoWallHop")
    slider(p, "wallhop power", "WallHopPower", 20, 120, 5, function(v) return v .. "/s" end)
    info(p, "experimental: a Roblox wall-collision quirk, not an official MM2 move. tune the power if it feels off", 36)
    section(p, "bomb jump")
    toggle(p, "auto: bomb jump when you jump holding a bomb", "BombAuto")
    button(p, "bomb jump now (jump, drop, jump again)", function() bombJump(true, false) end, true)
    textInput(p, "bomb tool name (part of it)", "BombName")
    toggle(p, "drop earlier by ping", "BombPing")
    slider(p, "extra drop lead", "BombLead", 0, 200, 5, function(v) return v .. "ms" end)
    slider(p, "drop a bit forward", "BombForward", 0, 3, 0.1, function(v) return string.format("%.1f", v) .. "st" end)
    section(p, "defense")
    toggle(p, "anti fling", "AntiFling")
    section(p, "fling")
    button(p, "fling murderer", function() flingPlayer(pickByRole("Murderer")) end)
    button(p, "fling sheriff", function() flingPlayer(pickByRole("Sheriff")) end)
    button(p, "fling nearest", function() flingPlayer(nearestPlayer()) end)
    section(p, "teleport")
    button(p, "tp to map", tpToMap)
    button(p, "tp to gun drop", tpToGunDrop)
    button(p, "reset movement", function()
        CFG.Speed, CFG.Jump, CFG.Noclip, CFG.Fly = false, false, false, false
        CFG.SpeedVal, CFG.JumpVal = DEFAULTS.SpeedVal, DEFAULTS.JumpVal
        killFly()
        refreshAll()
    end)
end

-- config / unload
local FILE = "astra_client.json"
local function saveConfig()
    if not writefile then toast(L("writefile not supported")) return end
    local ok = pcall(function() writefile(FILE, HttpService:JSONEncode(CFG)) end)
    toast(L(ok and "config saved" or "save failed"))
end
local function loadConfig()
    if not (readfile and isfile and isfile(FILE)) then toast(L("no config found")) return end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(FILE)) end)
    if not ok or type(data) ~= "table" then toast(L("config corrupt")) return end
    for k, v in pairs(data) do
        if CFG[k] ~= nil and typeof(v) == typeof(CFG[k]) then CFG[k] = v end
    end
    applyLang()
    toast(L("config loaded"))
end

local unload
do
    local p = pages.misc
    section(p, "language")
    cycle(p, "language", "Lang", {"ru", "en"}, function(v) return v == "ru" and "Русский" or "English" end, function() applyLang() end)
    section(p, "music")
    toggle(p, "last christmas", "MusicOn")
    slider(p, "volume", "MusicVol", 0, 100, 1, function(v) return v .. "%" end)
    textInput(p, "audio id", "MusicId")
    section(p, "config")
    button(p, "save config", saveConfig)
    button(p, "load config", loadConfig)
    button(p, "reset to defaults", function()
        for k, v in pairs(DEFAULTS) do
            if k ~= "Lang" then CFG[k] = v end
        end
        killFly()
        S.aimOn = false
        refreshAll()
        toast(L("defaults restored"))
    end)
    section(p, "interface")
    button(p, "notify test", function() toast(L("Astra client | new year active")) end)
    button(p, "unload script", function() unload() end, true)
end

-- ===== on-screen action buttons (only shown when switched on in the menu) =====
local aimBtn = circleBtn("AIM", UDim2.new(1, -84, 0.3, 0), 58)
local shotBtn = circleBtn("SHOT", UDim2.new(1, -84, 0.3, 70), 58)
local flmBtn = circleBtn("FLING\nMURD", UDim2.new(1, -152, 0.3, 0), 58)
local flsBtn = circleBtn("FLING\nSHER", UDim2.new(1, -152, 0.3, 70), 58)
local bjBtn = circleBtn("BOMB\nJUMP", UDim2.new(1, -220, 0.3, 0), 58)
tapDrag(aimBtn, function()
    if not CFG.Aim then toast(L("turn on 'aimbot' first")) return end
    S.aimOn = not S.aimOn
end)
tapDrag(shotBtn, function() S.shoot(CFG.WallBang, false) end)
tapDrag(flmBtn, function() flingPlayer(pickByRole("Murderer")) end)
tapDrag(flsBtn, function() flingPlayer(pickByRole("Sheriff")) end)
tapDrag(bjBtn, function() bombJump(true, false) end)

-- ===== input (pc extras: hold right mouse = aim, E = shoot, G = menu) =====
keep(UIS.InputBegan:Connect(function(i, gp)
    if not S.alive then return end
    if i.UserInputType == Enum.UserInputType.MouseButton2 and not gp then S.aimHeld = true end
    if gp then return end
    if i.UserInputType == Enum.UserInputType.Keyboard then
        if i.KeyCode == Enum.KeyCode.G then setMenu(not main.Visible)
        elseif i.KeyCode == Enum.KeyCode.E and CFG.SilentAim then S.shoot(CFG.WallBang, false) end
    end
end))
keep(UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton2 then S.aimHeld = false end
end))

-- ===== render =====
local fovC = new("Frame", espGui, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1,
    BorderSizePixel = 0, Visible = false})
new("UICorner", fovC, {CornerRadius = UDim.new(1, 0)})
new("UIStroke", fovC, {Color = C.accent, Thickness = 1.5, Transparency = 0.2})

-- watermark + banner (shown only when switched on)
local wm = new("TextLabel", gui, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(300, 22),
    BackgroundColor3 = C.bg, BackgroundTransparency = 0.15, BorderSizePixel = 0, Font = FONTB, TextSize = 12,
    TextColor3 = C.accent2, Text = "Astra client | new year", ZIndex = 30, Visible = false})
round(wm, 11)
local banner = new("TextLabel", gui, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 34), Size = UDim2.fromOffset(280, 24),
    BackgroundColor3 = Color3.fromRGB(150, 20, 38), BackgroundTransparency = 0.1, BorderSizePixel = 0,
    Text = "*  HAPPY NEW YEAR 2027  *", Font = FONTB, TextSize = 13, TextColor3 = Color3.fromRGB(255, 235, 190), ZIndex = 31, Visible = false})
round(banner, 12)

keep(RunService.RenderStepped:Connect(function()
    if not S.alive then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local needEsp = CFG.ESP or CFG.Chams
    if needEsp or S.espWas then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP then
                local role = needEsp and roleOf(plr) or "Innocent"
                local col = ROLECOL[role]
                local ok, err = pcall(function()
                    updateChams(plr, col)
                    updateEsp(plr, cam, vp, role, col)
                end)
                if not ok then warn("[Astra esp] " .. tostring(err)) end
            end
        end
    end
    S.espWas = needEsp
    fovC.Size = UDim2.fromOffset(CFG.AimFov * 2, CFG.AimFov * 2)
    fovC.Visible = CFG.Aim and CFG.ShowFov
    aimBtn.Visible, shotBtn.Visible = CFG.BtnAim, CFG.BtnShot
    flmBtn.Visible, flsBtn.Visible = CFG.BtnFling, CFG.BtnFling
    bjBtn.Visible = CFG.BtnBomb
    aimBtn.TextColor3 = S.aimOn and C.white or C.accent2
    aimBtn.BackgroundColor3 = S.aimOn and C.accent or C.bg
    snow.Visible = CFG.Snow
    wm.Visible = CFG.Watermark
    banner.Visible = CFG.Banner
end))

-- the camera script runs at Camera priority; aim after it so it sticks
RunService:BindToRenderStep("AstraAim", Enum.RenderPriority.Camera.Value + 1, function()
    if S.alive and S.bombAimUntil and os.clock() < S.bombAimUntil then
        local cam0 = workspace.CurrentCamera
        local r0 = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if cam0 and r0 then
            local flat = Vector3.new(r0.CFrame.LookVector.X, 0, r0.CFrame.LookVector.Z)
            flat = flat.Magnitude > 0.01 and flat.Unit or Vector3.zero
            local tgt = r0.Position - Vector3.new(0, 3, 0) + flat * CFG.BombForward
            local look = cam0.CFrame.LookVector
            local up = Vector3.new(look.X, 0, look.Z)
            up = up.Magnitude > 0.01 and up.Unit or Vector3.new(0, 0, -1)
            local dir = tgt - cam0.CFrame.Position
            if math.abs(dir.Unit.Y) < 0.98 then up = Vector3.yAxis end
            cam0.CFrame = CFrame.lookAt(cam0.CFrame.Position, tgt, up)
        end
        return
    end
    if not (S.alive and CFG.Aim and (S.aimOn or S.aimHeld)) then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local pos = findTarget(cam, cam.ViewportSize)
    if pos then
        local goal = CFrame.lookAt(cam.CFrame.Position, pos)
        cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(1 / CFG.AimSmooth, 0.02, 1))
    end
end)

-- watermark text, snow, music
do
    local frames, last = 0, os.clock()
    keep(RunService.RenderStepped:Connect(function() frames = frames + 1 end))
    task.spawn(function()
        while S.alive do
            task.wait(0.5)
            local now = os.clock()
            local fps = math.floor(frames / math.max(now - last, 0.001) + 0.5)
            frames, last = 0, now
            if CFG.Watermark then
                wm.Text = string.format("Astra client | new year   %d fps   %d ms", fps, math.floor(getPing() * 1000 + 0.5))
            end
        end
    end)

    local flakes = {}
    for i = 1, 28 do
        local f = new("Frame", snow, {Size = UDim2.fromOffset(math.random(2, 4), math.random(2, 4)), BackgroundColor3 = C.white,
            BackgroundTransparency = math.random(25, 60) / 100, BorderSizePixel = 0, ZIndex = 0})
        round(f, 2)
        flakes[i] = {f = f, x = math.random() * 100, y = math.random() * 100, spd = 0.5 + math.random() * 1.6,
            drift = (math.random() - 0.5) * 0.5, ph = math.random() * 6.28}
    end
    keep(RunService.RenderStepped:Connect(function(dt)
        if not CFG.Snow then return end
        for _, k in ipairs(flakes) do
            k.y = k.y + k.spd * dt * 5
            k.x = k.x + k.drift * dt * 2
            k.ph = k.ph + dt
            if k.y > 102 then k.y = -2; k.x = math.random() * 100 end
            if k.x > 101 then k.x = -1 elseif k.x < -1 then k.x = 101 end
            k.f.Position = UDim2.new(k.x / 100, math.sin(k.ph * 2) * 6, k.y / 100, 0)
        end
    end))
end

local snd = new("Sound", SoundService, {Name = "astra_newyear_music", Looped = true,
    Volume = math.clamp(CFG.MusicVol / 100, 0, 10), SoundId = "rbxassetid://" .. tostring(CFG.MusicId)})
task.spawn(function()
    local lastId = tostring(CFG.MusicId)
    while S.alive do
        task.wait(0.4)
        local id = tostring(CFG.MusicId)
        local clean = id:gsub("rbxassetid://", ""):gsub("%s", "")
        if clean == "" then
            lastId = id
            if snd.IsPlaying then snd:Stop() end
        elseif id ~= lastId then
            lastId = id
            snd.SoundId = "rbxassetid://" .. clean
            if CFG.MusicOn then snd:Play() end
        end
        snd.Volume = math.clamp(CFG.MusicVol / 100, 0, 10)
        if CFG.MusicOn then
            if not snd.IsPlaying and clean ~= "" then snd:Play() end
        elseif snd.IsPlaying then
            snd:Stop()
        end
    end
end)

-- ===== unload =====
unload = function()
    S.alive = false
    G.ASTRA_UNLOAD = nil
    pcall(function() RunService:UnbindFromRenderStep("AstraAim") end)
    for _, c in ipairs(CONNS) do pcall(function() c:Disconnect() end) end
    for plr in pairs(esp) do removeEsp(plr) end
    for _, h in pairs(chams) do pcall(function() h:Destroy() end) end
    for k, v in pairs(S.mb) do
        if typeof(v) == "RBXScriptConnection" then pcall(function() v:Disconnect() end)
        elseif v == true and k.Parent then k.Enabled = true end
    end
    ghostSet(false)
    killFly()
    pcall(clearCosmetics)
    local c = LP.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    if hum then
        if speedOn then hum.WalkSpeed = 16 end
        if jumpOn then hum.JumpPower = 50 end
    end
    Lighting.Brightness, Lighting.ClockTime = lightOrig.Brightness, lightOrig.ClockTime
    Lighting.GlobalShadows, Lighting.Ambient = lightOrig.GlobalShadows, lightOrig.Ambient
    pcall(function() snd:Stop(); snd:Destroy() end)
    pcall(function() blur:Destroy() end)
    pcall(function() espGui:Destroy() end)
    pcall(function() errGui:Destroy() end)
    gui:Destroy()
end
G.ASTRA_UNLOAD = unload

-- ===== start =====
selectPage("game")
refreshAll()
setMenu(true)
toast(L("Astra client loaded"))
task.delay(40, function()
    -- the error box only matters at startup
    if errGui and errGui.Parent and #errGui:GetChildren() == 0 then errGui:Destroy() end
end)
