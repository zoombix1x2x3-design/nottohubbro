--[[
    xezute hub - Combat + ESP (Fixed Full)
    Silent Aim + Box + เลือดเขียวลดตาม% + ชื่อ + ไอเท็ม
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()

WindUI:AddTheme({
    Name = "Blood Red",
    Accent = Color3.fromHex("#E63946"),
    Background = Color3.fromHex("#0f0a0a"),
    BackgroundTransparency = 0.04,
    Outline = Color3.fromHex("#3a1a1a"),
    Text = Color3.fromHex("#ffffff"),
    Placeholder = Color3.fromHex("#b06a6a"),
    Button = Color3.fromHex("#301010"),
    Icon = Color3.fromHex("#ff4d4d"),
    Hover = Color3.fromHex("#ff6b6b"),
    WindowBackground = Color3.fromHex("#0f0a0a"),
    WindowShadow = Color3.fromHex("#000000"),
    WindowTopbarTitle = Color3.fromHex("#ffffff"),
    WindowTopbarAuthor = Color3.fromHex("#ff6b6b"),
    WindowTopbarIcon = Color3.fromHex("#e63946"),
    WindowTopbarButtonIcon = Color3.fromHex("#ff6b6b"),
    TabBackground = Color3.fromHex("#1a0f0f"),
    TabTitle = Color3.fromHex("#ffffff"),
    TabIcon = Color3.fromHex("#ff4d4d"),
    ElementBackground = Color3.fromHex("#2a1212"),
    ElementTitle = Color3.fromHex("#ffffff"),
    ElementDesc = Color3.fromHex("#e0a0a0"),
    ElementIcon = Color3.fromHex("#ff5a5a"),
    PopupBackground = Color3.fromHex("#0f0a0a"),
    PopupBackgroundTransparency = 0,
    PopupTitle = Color3.fromHex("#ffffff"),
    PopupContent = Color3.fromHex("#e0a0a0"),
    PopupIcon = Color3.fromHex("#ff4d4d"),
    Toggle = Color3.fromHex("#501515"),
    ToggleBar = Color3.fromHex("#E63946"),
    Checkbox = Color3.fromHex("#501515"),
    CheckboxIcon = Color3.fromHex("#E63946"),
    Slider = Color3.fromHex("#501515"),
    SliderThumb = Color3.fromHex("#E63946"),
})
WindUI:SetTheme("Blood Red")

local CONFIG_FOLDER = "xezute/"
local CONFIG_FILE = CONFIG_FOLDER .. "settings.json"
if isfolder and not isfolder("xezute") then pcall(makefolder, "xezute") end

local Config = {
    SilentAim = false,
    FOV = 130,
    MaxDistance = 500,
    TeamCheck = false,
    IgnoreFriends = true,
    ShowTarget = true,
    AimPart = "Head",
    HitChance = 100,
    AimMode = "ล็อกกลางจอ",

    ESPEnabled = false,
    ShowBox = true,
    ShowHealth = true,
    ShowName = true,
    ShowItems = true,
    NameSize = 13,
    ItemSize = 11,
    ESPMaxDistance = 3000,
}

local function SaveConfig()
    if not writefile then return end
    pcall(function()
        if isfolder and not isfolder("xezute") then makefolder("xezute") end
        writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
    end)
end

local function LoadConfig()
    if not isfile or not isfile(CONFIG_FILE) then return false end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CONFIG_FILE)) end)
    if not ok or type(data) ~= "table" then return false end
    for k, v in pairs(data) do
        if Config[k] ~= nil then Config[k] = v end
    end
    return true
end

local function DeleteConfig()
    if isfile and isfile(CONFIG_FILE) then pcall(delfile, CONFIG_FILE) end
end

LoadConfig()
local CurrentTarget = nil
local IgnoreList = {}

-- FOV GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CoreGui_" .. tostring(math.random(10000, 99999))
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = PlayerGui

local Circle = Instance.new("Frame")
Circle.AnchorPoint = Vector2.new(0.5, 0.5)
Circle.Size = UDim2.new(0, Config.FOV * 2, 0, Config.FOV * 2)
Circle.Position = UDim2.new(0.5, 0, 0.5, 0)
Circle.BackgroundTransparency = 1
Circle.Visible = false
Circle.Parent = ScreenGui
local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(230, 57, 70)
Stroke.Thickness = 2
Stroke.Transparency = 0.25
Stroke.Parent = Circle
Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)

local TargetLabel = Instance.new("TextLabel")
TargetLabel.Size = UDim2.new(0, 300, 0, 30)
TargetLabel.Position = UDim2.new(0.5, -150, 0, 80)
TargetLabel.BackgroundTransparency = 1
TargetLabel.Text = ""
TargetLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
TargetLabel.TextStrokeTransparency = 0.35
TargetLabel.TextSize = 18
TargetLabel.Font = Enum.Font.GothamBold
TargetLabel.Visible = false
TargetLabel.Parent = ScreenGui

local LineFrame = Instance.new("Frame")
LineFrame.AnchorPoint = Vector2.new(0.5, 0.5)
LineFrame.BackgroundColor3 = Color3.fromRGB(230, 57, 70)
LineFrame.BorderSizePixel = 0
LineFrame.Visible = false
LineFrame.Parent = ScreenGui

local function UpdateFOVCircle()
    Circle.Size = UDim2.new(0, Config.FOV * 2, 0, Config.FOV * 2)
    Circle.Visible = Config.SilentAim
    if Config.SilentAim then
        if Config.AimMode == "ตามเมาส์" then
            local m = UserInputService:GetMouseLocation()
            Circle.Position = UDim2.new(0, m.X, 0, m.Y)
        else
            Circle.Position = UDim2.new(0.5, 0, 0.5, 0)
        end
    end
end

local function GetAimPart(char)
    if not char then return nil end
    return char:FindFirstChild(Config.AimPart or "Head")
        or char:FindFirstChild("Head")
        or char:FindFirstChild("HumanoidRootPart")
end

local function UpdateTargetLine()
    if not Config.SilentAim or not Config.ShowTarget or not CurrentTarget or not CurrentTarget.Character then
        LineFrame.Visible = false
        return
    end
    local aimPart = GetAimPart(CurrentTarget.Character)
    if not aimPart then LineFrame.Visible = false return end
    local screenPos, onScreen = Camera:WorldToViewportPoint(aimPart.Position)
    if not onScreen or screenPos.Z < 0 then LineFrame.Visible = false return end
    local center
    if Config.AimMode == "ตามเมาส์" then
        local m = UserInputService:GetMouseLocation()
        center = Vector2.new(m.X, m.Y)
    else
        center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    end
    local targetPos = Vector2.new(screenPos.X, screenPos.Y)
    local distance = (targetPos - center).Magnitude
    local angle = math.atan2(targetPos.Y - center.Y, targetPos.X - center.X)
    LineFrame.Size = UDim2.new(0, distance, 0, 2)
    LineFrame.Position = UDim2.new(0, (center.X + targetPos.X) / 2, 0, (center.Y + targetPos.Y) / 2)
    LineFrame.Rotation = math.deg(angle)
    LineFrame.Visible = true
end

local function GetAimReference()
    if Config.AimMode == "ตามเมาส์" then
        local m = UserInputService:GetMouseLocation()
        return Vector2.new(m.X, m.Y)
    end
    return Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
end

local function GetClosestAimPart()
    if not Config.SilentAim then CurrentTarget = nil return nil end
    local bestPart, bestPlayer = nil, nil
    local bestScreenDist = Config.FOV + 1
    local myChar = LocalPlayer.Character
    if not myChar then return nil end
    local myRoot = myChar:FindFirstChild("HumanoidRootPart")
        or myChar:FindFirstChild("UpperTorso")
        or myChar:FindFirstChild("Torso")
    if not myRoot then return nil end
    local center = GetAimReference()

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and not IgnoreList[plr] then
            if Config.IgnoreFriends and LocalPlayer:IsFriendsWith(plr.UserId) then continue end
            local char = plr.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local aimPart = GetAimPart(char)
            local root = char:FindFirstChild("HumanoidRootPart")
                or char:FindFirstChild("UpperTorso")
                or char:FindFirstChild("Torso")
            if hum and hum.Health > 0 and aimPart and root then
                if Config.TeamCheck and plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then continue end
                if (myRoot.Position - root.Position).Magnitude <= Config.MaxDistance then
                    local sp, onScreen = Camera:WorldToViewportPoint(aimPart.Position)
                    if onScreen and sp.Z > 0 then
                        local screenDist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if screenDist <= Config.FOV and screenDist < bestScreenDist then
                            bestScreenDist = screenDist
                            bestPart = aimPart
                            bestPlayer = plr
                        end
                    end
                end
            end
        end
    end
    CurrentTarget = bestPlayer
    return bestPart
end

-- Silent Aim
task.spawn(function()
    local ok, ProjectileHandler = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("ProjectileHandler"))
    end)
    if not ok or not ProjectileHandler or not ProjectileHandler.SimulateProjectile then return end
    local oldSimulate = ProjectileHandler.SimulateProjectile
    ProjectileHandler.SimulateProjectile = function(self, setting, tool, handle, vmHandle, directions1, directions2, firePoint, hitFX, bloodFX, holeFX, explosionFX, bulletData, whizData, damageData)
        pcall(function()
            if not Config.SilentAim then return end
            if math.random(1, 100) > (Config.HitChance or 100) then return end
            local targetPart = GetClosestAimPart()
            if not targetPart then return end
            local origin = nil
            if firePoint and typeof(firePoint) == "Instance" then
                origin = firePoint.WorldPosition
            end
            if not origin and handle then
                local fp = handle:FindFirstChild("GunFirePoint")
                if fp then origin = fp.WorldPosition end
            end
            if not origin and LocalPlayer.Character then
                local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if hrp then origin = hrp.Position end
            end
            if not origin then return end
            local headPos = targetPart.Position
            if targetPart.Name == "Head" then
                headPos = headPos + Vector3.new(0, 0.08, 0)
            end
            local toHead = headPos - origin
            if toHead.Magnitude < 0.05 then return end
            local dir = toHead.Unit
            local graze = Vector3.new(
                (math.random() - 0.5) * 0.22,
                (math.random() - 0.5) * 0.16,
                (math.random() - 0.5) * 0.22
            )
            local aimPos = headPos + graze + dir * (1.2 + math.random() * 1.1)
            local finalDir = (aimPos - origin)
            if finalDir.Magnitude < 0.05 then return end
            finalDir = finalDir.Unit
            if typeof(directions1) == "table" then
                for i = 1, #directions1 do directions1[i] = finalDir end
            end
            if typeof(directions2) == "table" then
                for i = 1, #directions2 do directions2[i] = finalDir end
            end
        end)
        return oldSimulate(self, setting, tool, handle, vmHandle, directions1, directions2, firePoint, hitFX, bloodFX, holeFX, explosionFX, bulletData, whizData, damageData)
    end
end)

-- ====================== ESP ======================
local ESPGui = Instance.new("ScreenGui")
ESPGui.Name = "ESP_" .. tostring(math.random(10000, 99999))
ESPGui.ResetOnSpawn = false
ESPGui.IgnoreGuiInset = true
ESPGui.Parent = PlayerGui

local ESPObjects = {}

local function MakeLine()
    local f = Instance.new("Frame")
    f.BorderSizePixel = 0
    f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Visible = false
    f.Parent = ESPGui
    return f
end

local function DestroyESP(player)
    local d = ESPObjects[player]
    if not d then return end
    for _, v in pairs(d) do
        pcall(function()
            if typeof(v) == "Instance" then v:Destroy() end
        end)
    end
    ESPObjects[player] = nil
end

local function CreateESP(player)
    if player == LocalPlayer then return end
    DestroyESP(player)

    local top = MakeLine()
    local bottom = MakeLine()
    local left = MakeLine()
    local right = MakeLine()

    -- เลือด: พื้นดำ + เขียว
    local hpBg = Instance.new("Frame")
    hpBg.BorderSizePixel = 0
    hpBg.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    hpBg.BackgroundTransparency = 0
    hpBg.AnchorPoint = Vector2.new(0.5, 0.5)
    hpBg.Visible = false
    hpBg.ZIndex = 5
    hpBg.Parent = ESPGui

    local hpFill = Instance.new("Frame")
    hpFill.BorderSizePixel = 0
    hpFill.BackgroundColor3 = Color3.fromRGB(0, 255, 70)
    hpFill.BackgroundTransparency = 0
    hpFill.AnchorPoint = Vector2.new(0, 1)
    hpFill.Position = UDim2.new(0, 0, 1, 0)
    hpFill.Size = UDim2.new(1, 0, 1, 0)
    hpFill.ZIndex = 6
    hpFill.Parent = hpBg

    local nameL = Instance.new("TextLabel")
    nameL.BackgroundTransparency = 1
    nameL.Text = player.Name
    nameL.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameL.TextStrokeTransparency = 0.3
    nameL.TextSize = Config.NameSize
    nameL.Font = Enum.Font.GothamBold
    nameL.AnchorPoint = Vector2.new(0.5, 1)
    nameL.Visible = false
    nameL.Parent = ESPGui

    local itemL = Instance.new("TextLabel")
    itemL.BackgroundTransparency = 1
    itemL.Text = ""
    itemL.TextColor3 = Color3.fromRGB(255, 170, 170)
    itemL.TextStrokeTransparency = 0.35
    itemL.TextSize = Config.ItemSize
    itemL.Font = Enum.Font.Gotham
    itemL.AnchorPoint = Vector2.new(0.5, 0)
    itemL.Visible = false
    itemL.Parent = ESPGui

    ESPObjects[player] = {
        Top = top, Bottom = bottom, Left = left, Right = right,
        HpBg = hpBg, HpFill = hpFill,
        NameLabel = nameL, ItemLabel = itemL,
    }
end

local function GetLockedBox(char)
    local head = char:FindFirstChild("Head")
    local root = char:FindFirstChild("HumanoidRootPart")
        or char:FindFirstChild("UpperTorso")
        or char:FindFirstChild("Torso")
    if not head or not root then return nil end

    local topW = head.Position + Vector3.new(0, 1.0, 0)
    local botW = root.Position + Vector3.new(0, -3.0, 0)

    local top = Camera:WorldToViewportPoint(topW)
    local bot = Camera:WorldToViewportPoint(botW)

    if top.Z < 0 and bot.Z < 0 then return nil end

    local minY = math.min(top.Y, bot.Y)
    local maxY = math.max(top.Y, bot.Y)
    local h = maxY - minY

    -- ระยะไกลบังคับขนาดขั้นต่ำ
    if h < 12 then
        h = 12
        local cy = (top.Y + bot.Y) * 0.5
        minY = cy - h * 0.5
        maxY = cy + h * 0.5
    end

    local w = math.max(h * 0.42, 6)
    local cx = (top.X + bot.X) * 0.5

    return cx - w * 0.5, minY, cx + w * 0.5, maxY
end

local function UpdateESP()
    if not Config.ESPEnabled then
        for _, d in pairs(ESPObjects) do
            for _, v in pairs(d) do
                if typeof(v) == "Instance" and v:IsA("GuiObject") then
                    v.Visible = false
                end
            end
        end
        return
    end

    local myRoot = LocalPlayer.Character and (
        LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        or LocalPlayer.Character:FindFirstChild("Torso")
    )

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not ESPObjects[player] then CreateESP(player) end
        local d = ESPObjects[player]
        if not d then continue end

        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and (
            char:FindFirstChild("HumanoidRootPart")
            or char:FindFirstChild("Torso")
            or char:FindFirstChild("UpperTorso")
        )

        if not char or not hum or not root then
            for _, v in pairs(d) do
                if typeof(v) == "Instance" and v:IsA("GuiObject") then
                    v.Visible = false
                end
            end
            continue
        end

        if myRoot then
            local dist = (myRoot.Position - root.Position).Magnitude
            if dist > (Config.ESPMaxDistance or 3000) then
                for _, v in pairs(d) do
                    if typeof(v) == "Instance" and v:IsA("GuiObject") then
                        v.Visible = false
                    end
                end
                continue
            end
        end

        local isDead = hum.Health <= 0
        local minX, minY, maxX, maxY = GetLockedBox(char)
        if not minX then
            for _, v in pairs(d) do
                if typeof(v) == "Instance" and v:IsA("GuiObject") then
                    v.Visible = false
                end
            end
            continue
        end

        local boxW = maxX - minX
        local boxH = maxY - minY
        local cx = (minX + maxX) * 0.5
        local cy = (minY + maxY) * 0.5
        local thick = 1.5
        local hp = isDead and 0 or math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)

        local col = Color3.fromRGB(255, 255, 255)
        if isDead then
            col = Color3.fromRGB(40, 40, 40)
        elseif CurrentTarget == player then
            col = Color3.fromRGB(255, 60, 60)
        elseif IgnoreList[player] then
            col = Color3.fromRGB(140, 140, 140)
        end

        -- Box
        if Config.ShowBox then
            d.Top.Size = UDim2.new(0, boxW, 0, thick)
            d.Top.Position = UDim2.new(0, cx, 0, minY)
            d.Top.BackgroundColor3 = col
            d.Top.Visible = true

            d.Bottom.Size = UDim2.new(0, boxW, 0, thick)
            d.Bottom.Position = UDim2.new(0, cx, 0, maxY)
            d.Bottom.BackgroundColor3 = col
            d.Bottom.Visible = true

            d.Left.Size = UDim2.new(0, thick, 0, boxH)
            d.Left.Position = UDim2.new(0, minX, 0, cy)
            d.Left.BackgroundColor3 = col
            d.Left.Visible = true

            d.Right.Size = UDim2.new(0, thick, 0, boxH)
            d.Right.Position = UDim2.new(0, maxX, 0, cy)
            d.Right.BackgroundColor3 = col
            d.Right.Visible = true
        else
            d.Top.Visible = false
            d.Bottom.Visible = false
            d.Left.Visible = false
            d.Right.Visible = false
        end

        -- เลือดเขียวลดตาม %
        if Config.ShowHealth then
            d.HpBg.Size = UDim2.new(0, 6, 0, boxH)
            d.HpBg.Position = UDim2.new(0, minX - 8, 0, cy)
            d.HpBg.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            d.HpBg.Visible = true

            d.HpFill.BackgroundColor3 = Color3.fromRGB(0, 255, 70)
            d.HpFill.Size = UDim2.new(1, 0, hp, 0)
            d.HpFill.Position = UDim2.new(0, 0, 1, 0)
            d.HpFill.Visible = true
        else
            d.HpBg.Visible = false
        end

        -- ชื่อ
        if Config.ShowName then
            d.NameLabel.TextSize = Config.NameSize
            d.NameLabel.Position = UDim2.new(0, cx, 0, minY - 3)
            d.NameLabel.Size = UDim2.new(0, 160, 0, 16)
            if isDead then
                d.NameLabel.Text = player.Name .. " [DEAD]"
                d.NameLabel.TextColor3 = Color3.fromRGB(50, 50, 50)
            elseif CurrentTarget == player then
                d.NameLabel.Text = "[LOCK] " .. player.Name
                d.NameLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
            elseif IgnoreList[player] then
                d.NameLabel.Text = "[IGNORE] " .. player.Name
                d.NameLabel.TextColor3 = Color3.fromRGB(140, 140, 140)
            else
                d.NameLabel.Text = player.Name
                d.NameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
            d.NameLabel.Visible = true
        else
            d.NameLabel.Visible = false
        end

        -- ไอเท็ม
        if Config.ShowItems and not isDead then
            local items = {}
            for _, t in ipairs(char:GetChildren()) do
                if t:IsA("Tool") then table.insert(items, t.Name) end
            end
            if player:FindFirstChild("Backpack") then
                for _, t in ipairs(player.Backpack:GetChildren()) do
                    if t:IsA("Tool") then table.insert(items, t.Name) end
                end
            end
            d.ItemLabel.Text = #items > 0 and table.concat(items, ", ") or ""
            d.ItemLabel.TextSize = Config.ItemSize
            d.ItemLabel.Position = UDim2.new(0, cx, 0, maxY + 3)
            d.ItemLabel.Size = UDim2.new(0, 180, 0, 14)
            d.ItemLabel.Visible = #items > 0
        else
            d.ItemLabel.Visible = false
        end
    end
end

Players.PlayerRemoving:Connect(function(p)
    DestroyESP(p)
    IgnoreList[p] = nil
end)
Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        task.wait(0.4)
        if Config.ESPEnabled then CreateESP(plr) end
    end)
end)
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then CreateESP(p) end
end

RunService.RenderStepped:Connect(function()
    if Config.SilentAim then
        GetClosestAimPart()
        UpdateFOVCircle()
        UpdateTargetLine()
        if Config.ShowTarget and CurrentTarget and CurrentTarget.Character then
            TargetLabel.Visible = true
            TargetLabel.Text = "TARGET: " .. CurrentTarget.Name
        else
            TargetLabel.Visible = false
        end
    else
        CurrentTarget = nil
        TargetLabel.Visible = false
        LineFrame.Visible = false
        Circle.Visible = false
    end
    UpdateESP()
end)

-- ====================== UI ======================
local Window = WindUI:CreateWindow({
    Title = "xezute hub",
    Icon = "sword",
    Author = "Blood Red · Combat",
    Folder = "xezute",
    Size = UDim2.fromOffset(580, 620),
    Theme = "Blood Red",
    Transparent = true,
    Resizable = true,
    SideBarWidth = 200,
    ToggleKey = Enum.KeyCode.K,
})

local AimTab = Window:Tab({ Title = "Aim", Icon = "crosshair" })
AimTab:Section({ Title = "Silent Aim", TextSize = 15 })
AimTab:Toggle({
    Title = "เปิด Silent Aim",
    Value = Config.SilentAim,
    Callback = function(v) Config.SilentAim = v UpdateFOVCircle() SaveConfig() end
})
AimTab:Dropdown({
    Title = "โหมดล็อก FOV",
    Values = {"ล็อกกลางจอ", "ตามเมาส์"},
    Multi = false,
    Default = Config.AimMode,
    Callback = function(v) Config.AimMode = v UpdateFOVCircle() SaveConfig() end
})
AimTab:Dropdown({
    Title = "จุดเล็ง",
    Values = {"Head", "HumanoidRootPart"},
    Multi = false,
    Default = Config.AimPart,
    Callback = function(v) Config.AimPart = v SaveConfig() end
})
AimTab:Dropdown({
    Title = "โอกาสยิงโดน",
    Values = {"10", "20", "30", "40", "50", "60", "70", "80", "90", "100"},
    Multi = false,
    Default = tostring(Config.HitChance),
    Callback = function(v) Config.HitChance = tonumber(v) or 100 SaveConfig() end
})
AimTab:Slider({
    Title = "ขนาดวง FOV",
    Value = {Min = 50, Max = 400, Default = Config.FOV},
    Callback = function(v) Config.FOV = v UpdateFOVCircle() SaveConfig() end
})
AimTab:Slider({
    Title = "ระยะล็อค Silent",
    Value = {Min = 100, Max = 1000, Default = Config.MaxDistance},
    Callback = function(v) Config.MaxDistance = v SaveConfig() end
})
AimTab:Toggle({
    Title = "Team Check",
    Value = Config.TeamCheck,
    Callback = function(v) Config.TeamCheck = v SaveConfig() end
})
AimTab:Toggle({
    Title = "แสดง Target / Tracer",
    Value = Config.ShowTarget,
    Callback = function(v) Config.ShowTarget = v SaveConfig() end
})
AimTab:Toggle({
    Title = "ไม่ล็อกเพื่อน",
    Value = Config.IgnoreFriends,
    Callback = function(v) Config.IgnoreFriends = v SaveConfig() end
})

local ESPTab = Window:Tab({ Title = "ESP", Icon = "eye" })
ESPTab:Toggle({
    Title = "เปิด ESP",
    Value = Config.ESPEnabled,
    Callback = function(v) Config.ESPEnabled = v SaveConfig() end
})
ESPTab:Toggle({
    Title = "Box",
    Value = Config.ShowBox,
    Callback = function(v) Config.ShowBox = v SaveConfig() end
})
ESPTab:Toggle({
    Title = "เลือด (เขียวลดตาม%)",
    Value = Config.ShowHealth,
    Callback = function(v) Config.ShowHealth = v SaveConfig() end
})
ESPTab:Toggle({
    Title = "ชื่อ (บนกล่อง)",
    Value = Config.ShowName,
    Callback = function(v) Config.ShowName = v SaveConfig() end
})
ESPTab:Toggle({
    Title = "ไอเท็ม (ล่างกล่อง)",
    Value = Config.ShowItems,
    Callback = function(v) Config.ShowItems = v SaveConfig() end
})
ESPTab:Slider({
    Title = "ระยะมอง ESP (เมตร)",
    Value = {Min = 100, Max = 5000, Default = Config.ESPMaxDistance},
    Callback = function(v) Config.ESPMaxDistance = v SaveConfig() end
})
ESPTab:Slider({
    Title = "ขนาดชื่อ",
    Value = {Min = 10, Max = 20, Default = Config.NameSize},
    Callback = function(v) Config.NameSize = v SaveConfig() end
})
ESPTab:Slider({
    Title = "ขนาดไอเท็ม",
    Value = {Min = 9, Max = 18, Default = Config.ItemSize},
    Callback = function(v) Config.ItemSize = v SaveConfig() end
})

local ConfigTab = Window:Tab({ Title = "Config", Icon = "save" })
ConfigTab:Button({
    Title = "เซฟ Config",
    Callback = function()
        SaveConfig()
        WindUI:Notify({ Title = "xezute hub", Content = "เซฟแล้ว", Duration = 2 })
    end
})
ConfigTab:Button({
    Title = "โหลด Config",
    Callback = function()
        LoadConfig()
        UpdateFOVCircle()
        WindUI:Notify({ Title = "xezute hub", Content = "โหลดแล้ว", Duration = 2 })
    end
})
ConfigTab:Button({
    Title = "ลบ Config",
    Callback = function()
        DeleteConfig()
        WindUI:Notify({ Title = "xezute hub", Content = "ลบแล้ว", Duration = 2 })
    end
})

task.spawn(function()
    task.wait(0.5)
    UpdateFOVCircle()
end)

print("✅ xezute hub Fixed Full | ESP ไกล + เลือดเขียวลดตาม%")
