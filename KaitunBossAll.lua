-- ============================================================
--   Kaitun Boss ( All ) - Auto Farm All Boss Script
--   Blox Fruits | Auto Farm Boss per Sea | Server Hop
-- ============================================================

local Players        = game:GetService("Players")
local TweenService   = game:GetService("TweenService")
local TeleportService= game:GetService("TeleportService")
local HttpService    = game:GetService("HttpService")
local RunService     = game:GetService("RunService")
local VirtualUser    = game:GetService("VirtualUser")
local Lighting       = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace      = game:GetService("Workspace")

local Plr   = Players.LocalPlayer
local PlaceId = game.PlaceId
local JobId   = game.JobId

-- ── Detect Sea ─────────────────────────────────────────────
local SEA = 1
if PlaceId == 4442272183 or PlaceId == 79091703265657 then
    SEA = 2
elseif PlaceId == 7449423635 or PlaceId == 100117331123089 then
    SEA = 3
end

-- ── Boss Lists per Sea (exclude Ice Admiral [lv.700]) ──────
local BOSS_LISTS = {
    [1] = {
        "The Gorilla King", "Bobby", "Yeti",
        "Mob Leader", "Vice Admiral", "Warden",
        "Chief Warden", "Swan", "Magma Admiral",
        "Fishman Lord", "Wysper", "Thunder God",
        "Cyborg", "Saber Expert"
    },
    [2] = {
        "Diamond", "Jeremy", "Fajita", "Don Swan",
        "Smoke Admiral", "Cursed Captain", "Darkbeard",
        "Order", "Awakened Ice Admiral", "Tide Keeper"
        -- "Ice Admiral [lv.700]" excluded as requested
    },
    [3] = {
        "Tyrant of the Skies", "Stone", "Island Empress",
        "Kilo Admiral", "Captain Elephant", "Beautiful Pirate",
        "rip_indra True Form", "Longma", "Soul Reaper", "Cake Queen", "Dough King"
    }
}

local bossList = BOSS_LISTS[SEA] or BOSS_LISTS[1]

-- ── State ──────────────────────────────────────────────────
local _G_AutoAllBoss = true
local _G_UIVisible   = true

-- ══════════════════════════════════════════════════════════
--  BLUR EFFECT (50% blur, NOT blackout)
-- ══════════════════════════════════════════════════════════
local blurEffect = Instance.new("BlurEffect")
blurEffect.Size  = 14   -- moderate blur ≈ 50% fog feel
blurEffect.Parent = Lighting

-- Optional: slight ColorCorrection to darken slightly
local cc = Instance.new("ColorCorrectionEffect")
cc.Brightness = -0.08
cc.Contrast   = 0
cc.TintColor  = Color3.fromRGB(220, 230, 255)
cc.Parent = Lighting

-- ══════════════════════════════════════════════════════════
--  UI  – minimal ScreenGui
-- ══════════════════════════════════════════════════════════
local screenGui = Instance.new("ScreenGui")
screenGui.Name              = "KaitunBossUI"
screenGui.ResetOnSpawn      = false
screenGui.DisplayOrder      = 999
screenGui.IgnoreGuiInset    = true
screenGui.Parent            = Plr.PlayerGui

-- Main frame (top-left, draggable)
local frame = Instance.new("Frame")
frame.Size            = UDim2.new(0, 210, 0, 90)
frame.Position        = UDim2.new(0, 16, 0, 16)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
frame.BackgroundTransparency = 0.22
frame.BorderSizePixel = 0
frame.Parent          = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame

-- Title "Kaitun"
local titleLabel = Instance.new("TextLabel")
titleLabel.Size              = UDim2.new(1, -44, 0, 32)
titleLabel.Position          = UDim2.new(0, 10, 0, 4)
titleLabel.BackgroundTransparency = 1
titleLabel.Text              = "Kaitun Boss ( All )"
titleLabel.Font              = Enum.Font.GothamBold
titleLabel.TextSize          = 18
titleLabel.TextColor3        = Color3.fromRGB(100, 190, 255)  -- light blue
titleLabel.TextXAlignment    = Enum.TextXAlignment.Left
titleLabel.Parent            = frame

-- Boss name label
local bossLabel = Instance.new("TextLabel")
bossLabel.Size              = UDim2.new(1, -10, 0, 22)
bossLabel.Position          = UDim2.new(0, 10, 0, 36)
bossLabel.BackgroundTransparency = 1
bossLabel.Text              = "Boss: --"
bossLabel.Font              = Enum.Font.Gotham
bossLabel.TextSize          = 13
bossLabel.TextColor3        = Color3.fromRGB(255, 255, 255)
bossLabel.TextXAlignment    = Enum.TextXAlignment.Left
bossLabel.Parent            = frame

-- Distance label
local distLabel = Instance.new("TextLabel")
distLabel.Size              = UDim2.new(1, -10, 0, 22)
distLabel.Position          = UDim2.new(0, 10, 0, 56)
distLabel.BackgroundTransparency = 1
distLabel.Text              = "Distance: --"
distLabel.Font              = Enum.Font.Gotham
distLabel.TextSize          = 13
distLabel.TextColor3        = Color3.fromRGB(255, 255, 255)
distLabel.TextXAlignment    = Enum.TextXAlignment.Left
distLabel.Parent            = frame

-- Toggle UI button (image button top-right)
local toggleBtn = Instance.new("ImageButton")
toggleBtn.Size              = UDim2.new(0, 32, 0, 32)
toggleBtn.Position          = UDim2.new(1, -38, 0, 4)
toggleBtn.BackgroundColor3  = Color3.fromRGB(30, 30, 50)
toggleBtn.BackgroundTransparency = 0.3
toggleBtn.Image             = "rbxassetid://16060333448"
toggleBtn.Parent            = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 7)
btnCorner.Parent = toggleBtn

-- Toggle visibility
toggleBtn.MouseButton1Click:Connect(function()
    _G_UIVisible = not _G_UIVisible
    titleLabel.Visible = _G_UIVisible
    bossLabel.Visible  = _G_UIVisible
    distLabel.Visible  = _G_UIVisible
end)

-- Make frame draggable
local dragging, dragStart, startPos
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging  = true
        dragStart = input.Position
        startPos  = frame.Position
    end
end)
frame.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)
frame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- ══════════════════════════════════════════════════════════
--  HELPERS
-- ══════════════════════════════════════════════════════════
local v391 = false

local function CheckNearestTeleporter(targetCF)
    -- stub – extend if needed for area teleporters
    return nil
end

local function requestEntrance(pos)
    pcall(function()
        ReplicatedStorage.Remotes.CommF_:InvokeServer("requestEntrance", pos)
        local hrp = Plr.Character and Plr.Character:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.CFrame = hrp.CFrame + Vector3.new(0, 50, 0) end
        task.wait(0.5)
    end)
end

local function topos(targetCF)
    local char = Plr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if char.Humanoid.Health <= 0 then return end

    local mag = (targetCF.Position - hrp.Position).Magnitude
    if not char:FindFirstChild("PartTele") then
        local pt = Instance.new("Part", char)
        pt.Size       = Vector3.new(10, 1, 10)
        pt.Name       = "PartTele"
        pt.Anchored   = true
        pt.Transparency = 1
        pt.CanCollide = true
        pt.CFrame     = hrp.CFrame
        pt:GetPropertyChangedSignal("CFrame"):Connect(function()
            if not v391 then return end
            task.wait()
            if char and char:FindFirstChild("HumanoidRootPart") then
                hrp.CFrame = pt.CFrame
            end
        end)
    end
    v391 = true
    local tween = TweenService:Create(
        char.PartTele,
        TweenInfo.new(mag / 360, Enum.EasingStyle.Linear),
        {CFrame = targetCF}
    )
    tween:Play()
    tween.Completed:Connect(function(state)
        if state == Enum.PlaybackState.Completed then
            if char:FindFirstChild("PartTele") then char.PartTele:Destroy() end
            v391 = false
        end
    end)
end

local function AutoHaki()
    local char = Plr.Character
    if char and not char:FindFirstChild("HasBuso") then
        pcall(function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso")
        end)
    end
end

local function EquipBestWeapon()
    -- Equip first available tool
    local bp = Plr.Backpack
    if bp:FindFirstChildOfClass("Tool") then
        local tool = bp:FindFirstChildOfClass("Tool")
        pcall(function()
            Plr.Character.Humanoid:EquipTool(tool)
        end)
    end
end

-- ── Server Hop (non-duplicate, within 1 second attempt) ───
local function Hop()
    local placeId = game.PlaceId
    pcall(function()
        local data = HttpService:JSONDecode(
            game:HttpGet("https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100")
        )
        for _, server in ipairs(data.data) do
            if server.id ~= JobId and server.playing < server.maxPlayers then
                TeleportService:TeleportToPlaceInstance(placeId, server.id, Plr)
                return
            end
        end
        -- fallback rejoin same place
        TeleportService:Teleport(placeId, Plr)
    end)
end

-- ── Rejoin on kick/disconnect ──────────────────────────────
game:GetService("Players").LocalPlayer.OnTeleport:Connect(function(state)
    if state == Enum.TeleportState.Failed then
        task.wait(3)
        TeleportService:Teleport(PlaceId, Plr)
    end
end)

-- ── Anti-AFK ──────────────────────────────────────────────
task.spawn(function()
    while task.wait(55) do
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:Button2Down(Vector2.new(0,0), Workspace.CurrentCamera.CFrame)
            task.wait(0.1)
            VirtualUser:Button2Up(Vector2.new(0,0), Workspace.CurrentCamera.CFrame)
        end)
    end
end)

-- ══════════════════════════════════════════════════════════
--  MAIN BOSS FARM LOOP
-- ══════════════════════════════════════════════════════════
local currentBossName = "--"
local currentDist     = "--"

-- Update UI every 0.5s
task.spawn(function()
    while task.wait(0.5) do
        bossLabel.Text  = "Boss: "     .. currentBossName
        distLabel.Text  = "Distance: " .. currentDist
    end
end)

local function findBossInstance(name)
    local inEnemies = Workspace:FindFirstChild("Enemies") and Workspace.Enemies:FindFirstChild(name)
    if inEnemies then return inEnemies end
    local inRS = ReplicatedStorage:FindFirstChild(name)
    if inRS then return inRS end
    return nil
end

local function killBoss(bossName)
    currentBossName = bossName
    local timeout = 120  -- max seconds to wait for boss to spawn
    local waited  = 0

    -- Wait for boss to exist
    while waited < timeout do
        local boss = findBossInstance(bossName)
        if boss then break end
        currentDist = "waiting spawn..."
        task.wait(2)
        waited = waited + 2
        if not _G_AutoAllBoss then return false end
    end

    local boss = findBossInstance(bossName)
    if not boss then
        currentBossName = bossName .. " (skipped)"
        return true  -- skip and continue to next
    end

    -- Teleport near boss (if in ReplicatedStorage, teleport there first)
    if ReplicatedStorage:FindFirstChild(bossName) then
        local rsBoss = ReplicatedStorage:FindFirstChild(bossName)
        if rsBoss:FindFirstChild("HumanoidRootPart") then
            topos(rsBoss.HumanoidRootPart.CFrame * CFrame.new(5, 10, 2))
            task.wait(1)
        end
    end

    -- Find in Enemies and kill
    local killTimeout = 90
    local killTimer   = 0
    while killTimer < killTimeout do
        if not _G_AutoAllBoss then return false end
        local enemy = Workspace.Enemies and Workspace.Enemies:FindFirstChild(bossName)
        if not enemy then
            -- Boss may have despawned
            break
        end
        if enemy:FindFirstChild("Humanoid") and enemy:FindFirstChild("HumanoidRootPart") then
            if enemy.Humanoid.Health <= 0 then break end

            -- Update distance display
            local char = Plr.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local dist = math.floor((enemy.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude)
                currentDist = tostring(dist) .. " studs"
            end

            -- Move to boss
            AutoHaki()
            EquipBestWeapon()
            pcall(function()
                enemy.HumanoidRootPart.CanCollide = false
                enemy.Humanoid.WalkSpeed = 0
                enemy.HumanoidRootPart.Size = Vector3.new(80, 80, 80)
            end)
            topos(enemy.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
            pcall(function()
                sethiddenproperty(Plr, "SimulationRadius", math.huge)
            end)
        end
        task.wait()
        killTimer = killTimer + task.wait()
    end

    currentDist = "Killed!"
    task.wait(1)
    return true
end

-- Main farm loop
task.spawn(function()
    task.wait(2)  -- short delay on start

    while _G_AutoAllBoss do
        local allKilled = true

        for _, bossName in ipairs(bossList) do
            if not _G_AutoAllBoss then break end
            local ok = killBoss(bossName)
            if not ok then
                allKilled = false
                break
            end
        end

        if allKilled and _G_AutoAllBoss then
            -- All bosses killed → hop server within 1s
            currentBossName = "All Killed! Hopping..."
            currentDist     = "switching server"
            task.wait(1)
            Hop()
            task.wait(5)  -- wait for teleport
        end
    end
end)

print("[KaitunBossAll] Script loaded – Sea " .. SEA .. " | " .. #bossList .. " bosses queued.")
