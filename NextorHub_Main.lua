--[[
    Nextor Hub MAIN - Blox Fruits
    Banana UI | Preto e Branco
    Tabs: Farming, Sub Farm, Secret Quest, Christmas, Lair, Sea, Raid&Fruits,
          Volcanic&Dojo, Race&V4, ESP&Stats, Travel, Shop, PvP, Settings
]]

repeat task.wait() until game:IsLoaded()
repeat task.wait() until game.Players.LocalPlayer

local Players           = game:GetService("Players")
local RS                = game:GetService("ReplicatedStorage")
local TweenService      = game:GetService("TweenService")
local TeleportService   = game:GetService("TeleportService")
local HttpService       = game:GetService("HttpService")
local RunService        = game:GetService("RunService")
local VirtualUser       = game:GetService("VirtualUser")
local CoreGui           = game:GetService("CoreGui")
local CollectionService = game:GetService("CollectionService")

local LP = Players.LocalPlayer
local Char, HRP, Hum

local function RefreshChar()
    Char = LP.Character or LP.CharacterAdded:Wait()
    HRP  = Char:WaitForChild("HumanoidRootPart")
    Hum  = Char:WaitForChild("Humanoid")
end
RefreshChar()
LP.CharacterAdded:Connect(RefreshChar)

LP.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

--------------------------------------------------------------------
-- CONFIG
--------------------------------------------------------------------
local C = {
    TweenSpeed = 190,
    HopMinPlayers = 1,
    HopMaxPlayers = 8,
    HopAvoidFull = true,
    StatusLive = false,
    StatusNotifyBoss = true,
    StatusNotifyIsland = true,
    StatusInterval = 8,
    FastAttack = false,
    Bring = false,
    FarmWeapon = "Melee",
    AutoFarmLevel = false,
    AutoFarmNearest = false,
    AutoBone = false,
    AutoChest = false,
    AutoBerry = false,
    AutoMaterials = false,
    -- Boss spawn
    SelectBoss = "Any",
    AutoFarmBoss = false,
    -- Fruit extras
    AutoTweenFruit = false,
    AutoNotifyFruit = false,
    AutoUseFruit = false,
    AutoAwaken = false,
    SelectedRaid = "Flame",
    -- Sea
    SeaZone = "Danger 1",
    SeaBoat = "Beast Hunter",
    SeaEvents = {},
    SeaWeapon = "Melee",
    SeaSkills = false,
    AutoDodgeTerror = false,
    AutoDodgeBeast = false,
    AutoEscapeRough = false,
    AutoFloatBoat = false,
    BoatHeight = 20,
    AutoResetBoatDead = false,
    AutoFindKitsune = false,
    AutoTradeAzure = false,
    AutoCollectAzure = false,
    AutoTweenKitsune = false,
    AutoFindLevi = false,
    AutoAttackLevi = false,
    AutoLeviSegments = false,
    AutoM1Dragonstorm = false,
    AutoFruitM1 = false,
    AutoM1SkullGuitar = false,
    AutoShootLeviHeart = false,
    AutoDeliverBoat = false,

    -- Sub Farm
    AutoElite = false,
    AutoEliteHop = false,
    AutoRipIndra = false,
    AutoRipIndraHop = false,
    AutoDarkbeard = false,
    AutoYama = false,
    AutoTushita = false,
    AutoCDK = false,
    AutoSharkAnchor = false,
    AutoSkullGuitar = false,
    AutoTTK = false,
    AutoLegendarySword = false,
    -- Secret Quest
    AutoSecretQuest = false,
    AutoSecretHop = false,
    -- Christmas
    AutoDeliver = false,
    AutoFreeFruit = false,
    AutoGiftBox = false,
    AutoOrnaments = false,
    AutoStockings = false,
    AutoKrampus = false,
    AutoCandy = false,
    AutoFullXmas = false,
    -- Lair
    AutoFindLair = false,
    AutoEnterPortal = false,
    AutoLairKeys = false,
    AutoLairBoss = false,
    AutoFullLair = false,
    SelectLair = "Any",
    AutoEnterLair = false,
    AutoLairKeys = false,
    AutoLairBoss = false,
    AutoLairFarm = false,
    LairType = "Any",
    -- Sea
    AutoSeaEvent = false,
    AutoLeviathan = false,
    AutoKitsune = false,
    -- Raid / Fruit
    AutoRaid = false,
    AutoBuyChip = false,
    AutoStoreFruit = false,
    AutoRandomFruit = false,
    AutoFindFruit = false,
    -- Volcanic / Dojo / Prehistoric
    AutoDojo = false,
    AutoDragonHunter = false,
    AutoVolcanic = false,
    AutoDracoV2 = false,
    AutoDracoV3 = false,
    AutoDracoTrial = false,
    GolemWeapon = "Melee",
    VolcanicSkills = false,
    AutoCraftVolcanicMagnet = false,
    AutoFindPrehistoric = false,
    AutoEventPrehistoric = false,
    AutoM1SkullVolcanic = false,
    AutoCollectBone = false,
    AutoCollectDragonEgg = false,
    AutoFullyPrehistoric = false,
    -- Race
    AutoRaceV2 = false,
    AutoRaceV3 = false,
    AutoRaceV4 = false,
    AutoTrial = false,
    -- ESP
    EspPlayer = false,
    EspBoss = false,
    EspFruit = false,
    EspChest = false,
    -- Stats
    AutoStats = false,
    -- PvP
    Aimbot = false,
    SilentAim = false,
}

local Threads = {}

--------------------------------------------------------------------
-- HELPERS
--------------------------------------------------------------------
local function Comm(...)
    local ok, rem = pcall(function()
        return RS:WaitForChild("Remotes", 3):WaitForChild("CommF_", 3)
    end)
    if ok and rem then
        return pcall(function() return rem:InvokeServer(...) end)
    end
    return false
end

local function GetHRP()
    if LP.Character then return LP.Character:FindFirstChild("HumanoidRootPart") end
end

-- Tween estilo Windy (ToTarget)
local curTw = nil
local function CancelTweenOnly()
    if curTw then
        pcall(function() curTw:Cancel() end)
        curTw = nil
    end
end

local function TweenTo(cf, speed)
    local eng = getgenv().WindyMove
    if eng and eng(cf) then return end

    local hrp = GetHRP()
    if not hrp then return end
    if typeof(cf) == "Vector3" then cf = CFrame.new(cf) end

    local dist = (hrp.Position - cf.Position).Magnitude
    if dist <= 8 then
        hrp.CFrame = cf
        return
    end

    CancelTweenOnly()
    speed = speed or C.TweenSpeed or 190
    local t = dist / speed
    curTw = TweenService:Create(hrp, TweenInfo.new(t, Enum.EasingStyle.Linear), {CFrame = cf})
    curTw:Play()
    curTw.Completed:Wait()
    curTw = nil
end

local function Equip(name)
    local bp, ch = LP.Backpack, LP.Character
    if not ch then return end
    local tool = bp:FindFirstChild(name) or ch:FindFirstChild(name)
    if tool and tool:IsA("Tool") then Hum:EquipTool(tool) return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then Hum:EquipTool(t) break end
    end
end

local function FastAttackLoop()
    while C.FastAttack do
        pcall(function()
            local t = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
            if t then t:Activate() end
        end)
        task.wait(0.1)
    end
end

local function GetLevel()
    local ok, v = pcall(function() return LP.Data.Level.Value end)
    return ok and v or 1
end

local function GetSea()
    local id = game.PlaceId
    if id == 2753915549 then return 1
    elseif id == 4442272183 then return 2
    elseif id == 7449423635 then return 3 end
    return 1
end

local function Notify(t, d)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = t or "Nextor",
            Text = d or "",
            Duration = 4,
        })
    end)
end

--------------------------------------------------------------------
-- QUEST TABLE
--------------------------------------------------------------------
local QuestTable = {
    {Level=1,   Giver="BanditQuest1", Id=1, Mob="Bandit", CF=CFrame.new(1059,17,1546)},
    {Level=10,  Giver="JungleQuest", Id=1, Mob="Monkey", CF=CFrame.new(-1602,37,146)},
    {Level=25,  Giver="JungleQuest", Id=2, Mob="Gorilla", CF=CFrame.new(-1602,37,146)},
    {Level=30,  Giver="BuggyQuest1", Id=1, Mob="Pirate", CF=CFrame.new(-1140,5,3827)},
    {Level=40,  Giver="BuggyQuest1", Id=2, Mob="Brute", CF=CFrame.new(-1140,5,3827)},
    {Level=60,  Giver="DesertQuest", Id=1, Mob="Desert Bandit", CF=CFrame.new(897,6,4389)},
    {Level=75,  Giver="DesertQuest", Id=2, Mob="Desert Officer", CF=CFrame.new(897,6,4389)},
    {Level=90,  Giver="SnowQuest", Id=1, Mob="Snow Bandit", CF=CFrame.new(1386,87,-1297)},
    {Level=100, Giver="SnowQuest", Id=2, Mob="Snowman", CF=CFrame.new(1386,87,-1297)},
    {Level=120, Giver="MarineQuest2", Id=1, Mob="Chief Petty Officer", CF=CFrame.new(-5030,29,4325)},
    {Level=150, Giver="SkyQuest", Id=1, Mob="Sky Bandit", CF=CFrame.new(-4842,718,-2623)},
    {Level=175, Giver="SkyQuest", Id=2, Mob="Dark Master", CF=CFrame.new(-4842,718,-2623)},
    {Level=190, Giver="PrisonerQuest", Id=1, Mob="Prisoner", CF=CFrame.new(5309,2,475)},
    {Level=210, Giver="PrisonerQuest", Id=2, Mob="Dangerous Prisoner", CF=CFrame.new(5309,2,475)},
    {Level=250, Giver="ColosseumQuest", Id=1, Mob="Toga Warrior", CF=CFrame.new(-1577,8,-2985)},
    {Level=275, Giver="ColosseumQuest", Id=2, Mob="Gladiator", CF=CFrame.new(-1577,8,-2985)},
    {Level=300, Giver="MagmaQuest", Id=1, Mob="Military Soldier", CF=CFrame.new(-5315,12,8514)},
    {Level=325, Giver="MagmaQuest", Id=2, Mob="Military Spy", CF=CFrame.new(-5315,12,8514)},
    {Level=375, Giver="FishmanQuest", Id=1, Mob="Fishman Warrior", CF=CFrame.new(61123,18,1569)},
    {Level=400, Giver="FishmanQuest", Id=2, Mob="Fishman Commando", CF=CFrame.new(61123,18,1569)},
    {Level=450, Giver="SkyExp1Quest", Id=1, Mob="God's Guard", CF=CFrame.new(-4722,845,-1954)},
    {Level=475, Giver="SkyExp1Quest", Id=2, Mob="Shanda", CF=CFrame.new(-4722,845,-1954)},
    {Level=500, Giver="SkyExp2Quest", Id=1, Mob="Royal Soldier", CF=CFrame.new(-7900,563,-1412)},
    {Level=525, Giver="SkyExp2Quest", Id=2, Mob="Royal Archer", CF=CFrame.new(-7900,563,-1412)},
    {Level=625, Giver="FountainQuest", Id=1, Mob="Galley Pirate", CF=CFrame.new(5255,39,4050)},
    {Level=650, Giver="FountainQuest", Id=2, Mob="Galley Captain", CF=CFrame.new(5255,39,4050)},
    {Level=700, Giver="Area1Quest", Id=1, Mob="Raider", CF=CFrame.new(-425,73,1837)},
    {Level=725, Giver="Area1Quest", Id=2, Mob="Mercenary", CF=CFrame.new(-425,73,1837)},
    {Level=775, Giver="Area2Quest", Id=1, Mob="Swan Pirate", CF=CFrame.new(968,73,1421)},
    {Level=800, Giver="Area2Quest", Id=2, Mob="Factory Staff", CF=CFrame.new(968,73,1421)},
    {Level=875, Giver="MarineQuest3", Id=1, Mob="Marine Lieutenant", CF=CFrame.new(-2441,73,-3219)},
    {Level=900, Giver="MarineQuest3", Id=2, Mob="Marine Captain", CF=CFrame.new(-2441,73,-3219)},
    {Level=950, Giver="ZombieQuest", Id=1, Mob="Zombie", CF=CFrame.new(-5493,49,-794)},
    {Level=975, Giver="ZombieQuest", Id=2, Mob="Vampire", CF=CFrame.new(-5493,49,-794)},
    {Level=1000,Giver="SnowMountainQuest", Id=1, Mob="Snow Trooper", CF=CFrame.new(607,401,-5370)},
    {Level=1050,Giver="SnowMountainQuest", Id=2, Mob="Winter Warrior", CF=CFrame.new(607,401,-5370)},
    {Level=1100,Giver="IceSideQuest", Id=1, Mob="Lab Subordinate", CF=CFrame.new(-6063,16,-4904)},
    {Level=1125,Giver="IceSideQuest", Id=2, Mob="Horned Warrior", CF=CFrame.new(-6063,16,-4904)},
    {Level=1175,Giver="FireSideQuest", Id=1, Mob="Magma Ninja", CF=CFrame.new(-5430,16,-5297)},
    {Level=1200,Giver="FireSideQuest", Id=2, Mob="Lava Pirate", CF=CFrame.new(-5430,16,-5297)},
    {Level=1250,Giver="ShipQuest1", Id=1, Mob="Ship Deckhand", CF=CFrame.new(920,125,32869)},
    {Level=1275,Giver="ShipQuest1", Id=2, Mob="Ship Engineer", CF=CFrame.new(920,125,32869)},
    {Level=1300,Giver="ShipQuest2", Id=1, Mob="Ship Steward", CF=CFrame.new(920,125,32869)},
    {Level=1325,Giver="ShipQuest2", Id=2, Mob="Ship Officer", CF=CFrame.new(920,125,32869)},
    {Level=1350,Giver="FrostQuest", Id=1, Mob="Arctic Warrior", CF=CFrame.new(5668,28,-6484)},
    {Level=1375,Giver="FrostQuest", Id=2, Mob="Snow Lurker", CF=CFrame.new(5668,28,-6484)},
    {Level=1425,Giver="ForgottenQuest", Id=1, Mob="Sea Soldier", CF=CFrame.new(-3053,239,-10145)},
    {Level=1450,Giver="ForgottenQuest", Id=2, Mob="Water Fighter", CF=CFrame.new(-3053,239,-10145)},
    {Level=1500,Giver="PiratePortQuest", Id=1, Mob="Pirate Millionaire", CF=CFrame.new(-290,44,5580)},
    {Level=1525,Giver="PiratePortQuest", Id=2, Mob="Pistol Billionaire", CF=CFrame.new(-290,44,5580)},
    {Level=1575,Giver="AmazonQuest", Id=1, Mob="Dragon Crew Warrior", CF=CFrame.new(4103,21,-456)},
    {Level=1600,Giver="AmazonQuest", Id=2, Mob="Dragon Crew Archer", CF=CFrame.new(4103,21,-456)},
    {Level=1625,Giver="AmazonQuest2", Id=1, Mob="Female Islander", CF=CFrame.new(5447,602,751)},
    {Level=1650,Giver="AmazonQuest2", Id=2, Mob="Giant Islander", CF=CFrame.new(5447,602,751)},
    {Level=1700,Giver="MarineTreeIsland", Id=1, Mob="Marine Commodore", CF=CFrame.new(2740,73,-770)},
    {Level=1725,Giver="MarineTreeIsland", Id=2, Mob="Marine Rear Admiral", CF=CFrame.new(2740,73,-770)},
    {Level=1775,Giver="DeepForestIsland", Id=1, Mob="Fishman Raider", CF=CFrame.new(-10560,332,-8367)},
    {Level=1800,Giver="DeepForestIsland", Id=2, Mob="Fishman Captain", CF=CFrame.new(-10560,332,-8367)},
    {Level=1825,Giver="DeepForestIsland2", Id=1, Mob="Forest Pirate", CF=CFrame.new(-13248,332,-7625)},
    {Level=1850,Giver="DeepForestIsland2", Id=2, Mob="Mythological Pirate", CF=CFrame.new(-13248,332,-7625)},
    {Level=1900,Giver="DeepForestIsland3", Id=1, Mob="Jungle Pirate", CF=CFrame.new(-11976,332,-10640)},
    {Level=1925,Giver="DeepForestIsland3", Id=2, Mob="Musketeer Pirate", CF=CFrame.new(-11976,332,-10640)},
    {Level=1975,Giver="HauntedQuest1", Id=1, Mob="Reborn Skeleton", CF=CFrame.new(-9478,142,5780)},
    {Level=2000,Giver="HauntedQuest1", Id=2, Mob="Living Zombie", CF=CFrame.new(-9478,142,5780)},
    {Level=2025,Giver="HauntedQuest2", Id=1, Mob="Demonic Soul", CF=CFrame.new(-9515,172,6078)},
    {Level=2050,Giver="HauntedQuest2", Id=2, Mob="Posessed Mummy", CF=CFrame.new(-9515,172,6078)},
    {Level=2075,Giver="NutsIslandQuest", Id=1, Mob="Peanut Scout", CF=CFrame.new(-2104,38,-10193)},
    {Level=2100,Giver="NutsIslandQuest", Id=2, Mob="Peanut President", CF=CFrame.new(-2104,38,-10193)},
    {Level=2125,Giver="IceCreamIslandQuest", Id=1, Mob="Ice Cream Chef", CF=CFrame.new(-820,66,-10965)},
    {Level=2150,Giver="IceCreamIslandQuest", Id=2, Mob="Ice Cream Commander", CF=CFrame.new(-820,66,-10965)},
    {Level=2200,Giver="CakeQuest1", Id=1, Mob="Cookie Crafter", CF=CFrame.new(-2338,38,-12100)},
    {Level=2225,Giver="CakeQuest1", Id=2, Mob="Cake Guard", CF=CFrame.new(-2338,38,-12100)},
    {Level=2250,Giver="CakeQuest2", Id=1, Mob="Baking Staff", CF=CFrame.new(-1945,62,-12980)},
    {Level=2275,Giver="CakeQuest2", Id=2, Mob="Head Baker", CF=CFrame.new(-1945,62,-12980)},
    {Level=2300,Giver="ChocQuest1", Id=1, Mob="Cocoa Warrior", CF=CFrame.new(230,25,-12100)},
    {Level=2325,Giver="ChocQuest1", Id=2, Mob="Chocolate Bar Battler", CF=CFrame.new(230,25,-12100)},
    {Level=2350,Giver="ChocQuest2", Id=1, Mob="Sweet Thief", CF=CFrame.new(150,25,-12750)},
    {Level=2375,Giver="ChocQuest2", Id=2, Mob="Candy Rebel", CF=CFrame.new(150,25,-12750)},
    {Level=2400,Giver="CandyQuest1", Id=1, Mob="Candy Pirate", CF=CFrame.new(-1500,25,-14500)},
    {Level=2425,Giver="CandyQuest1", Id=2, Mob="Snow Demon", CF=CFrame.new(-1500,25,-14500)},
    {Level=2450,Giver="TikiQuest1", Id=1, Mob="Tiki Warrior", CF=CFrame.new(-16500,55,450)},
    {Level=2475,Giver="TikiQuest1", Id=2, Mob="Tiki Guard", CF=CFrame.new(-16500,55,450)},
    {Level=2500,Giver="TikiQuest2", Id=1, Mob="Isle Native", CF=CFrame.new(-16650,55,1050)},
    {Level=2525,Giver="TikiQuest2", Id=2, Mob="Island Boy", CF=CFrame.new(-16650,55,1050)},
    {Level=2550,Giver="TikiQuest3", Id=1, Mob="Sun-kissed Warrior", CF=CFrame.new(-16500,55,1600)},
    {Level=2575,Giver="TikiQuest3", Id=2, Mob="Isle Champion", CF=CFrame.new(-16500,55,1600)},
}

local function GetQuest(lvl)
    local best = QuestTable[1]
    for _, q in ipairs(QuestTable) do
        if lvl >= q.Level then best = q else break end
    end
    return best
end

local function FindMob(name)
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return end
    local hrp = GetHRP()
    if not hrp then return end
    local closest, dist = nil, math.huge
    for _, m in ipairs(enemies:GetChildren()) do
        if m.Name == name and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
            local mh = m:FindFirstChild("HumanoidRootPart")
            if mh then
                local d = (hrp.Position - mh.Position).Magnitude
                if d < dist then dist, closest = d, m end
            end
        end
    end
    return closest
end

local function Attack(mob)
    local hrp = GetHRP()
    if not hrp or not mob then return end
    local mh = mob:FindFirstChild("HumanoidRootPart")
    if not mh then return end
    if C.Bring then
        pcall(function() mh.CFrame = hrp.CFrame * CFrame.new(0, 0, -3) end)
    else
        TweenTo(mh.CFrame * CFrame.new(0, 0, 3))
    end
    Equip(C.FarmWeapon)
    pcall(function()
        local t = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
        if t then t:Activate() end
    end)
end

local function ServerHop()
    pcall(function()
        local data = HttpService:JSONDecode(game:HttpGet(
            "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"))
        for _, s in ipairs(data.data or {}) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP)
                break
            end
        end
    end)
end

--------------------------------------------------------------------
-- FARM LOGIC
--------------------------------------------------------------------
local function StartFarmLevel()
    task.spawn(function()
        while C.AutoFarmLevel do
            pcall(function()
                local q = GetQuest(GetLevel())
                Comm("StartQuest", q.Giver, q.Id)
                task.wait(0.2)
                local mob = FindMob(q.Mob)
                if mob then Attack(mob) else TweenTo(q.CF) end
            end)
            task.wait(0.2)
        end
    end)
end

local function StartFarmNearest()
    task.spawn(function()
        while C.AutoFarmNearest do
            pcall(function()
                local enemies = workspace:FindFirstChild("Enemies")
                if not enemies then return end
                local hrp = GetHRP()
                if not hrp then return end
                local closest, dist = nil, math.huge
                for _, m in ipairs(enemies:GetChildren()) do
                    if m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                        local mh = m:FindFirstChild("HumanoidRootPart")
                        if mh then
                            local d = (hrp.Position - mh.Position).Magnitude
                            if d < dist then dist, closest = d, m end
                        end
                    end
                end
                if closest then Attack(closest) end
            end)
            task.wait(0.2)
        end
    end)
end

local function CollectByName(keywords, flag)
    task.spawn(function()
        while C[flag] do
            pcall(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if not C[flag] then break end
                    local n = string.lower(obj.Name)
                    for _, kw in ipairs(keywords) do
                        if n:find(kw) then
                            local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                            if part then
                                TweenTo(part.CFrame)
                                local hrp = GetHRP()
                                if hrp and firetouchinterest then
                                    pcall(function()
                                        firetouchinterest(hrp, part, 0)
                                        firetouchinterest(hrp, part, 1)
                                    end)
                                end
                                for _, d in ipairs(obj:GetDescendants()) do
                                    if d:IsA("ProximityPrompt") then
                                        pcall(function() fireproximityprompt(d) end)
                                    end
                                end
                                task.wait(0.25)
                            end
                            break
                        end
                    end
                end
            end)
            task.wait(1)
        end
    end)
end

--------------------------------------------------------------------
-- CHRISTMAS 2026 LOGIC
--------------------------------------------------------------------
local function FindNorthPole()
    for _, obj in ipairs(workspace:GetChildren()) do
        local n = string.lower(obj.Name)
        if n:find("north") or n:find("christmas") or n:find("pole") or n:find("holiday") or n:find("candy") then
            local p = obj:FindFirstChildWhichIsA("BasePart", true)
            if p then return p.CFrame end
        end
    end
    local sea = GetSea()
    if sea == 1 then return CFrame.new(-800, 30, 5800)
    elseif sea == 2 then return CFrame.new(-5000, 50, -500)
    else return CFrame.new(-2000, 50, -12000) end
end

local function TweenNorthPole()
    TweenTo(FindNorthPole())
end

local function AutoDeliverPresents()
    task.spawn(function()
        while C.AutoDeliver or C.AutoFullXmas do
            pcall(function()
                TweenNorthPole()
                task.wait(0.8)
                Comm("SantaClaws")
                Comm("TalkSanta")
                Comm("StartDelivery")
                Comm("GetGifts")
                task.wait(0.4)
                local chimneys = {}
                for _, obj in ipairs(workspace:GetDescendants()) do
                    local n = string.lower(obj.Name)
                    if (n:find("chimney") or n:find("fireplace") or n:find("chamine")) and obj:IsA("BasePart") then
                        table.insert(chimneys, obj)
                    end
                end
                for _, ch in ipairs(chimneys) do
                    if not (C.AutoDeliver or C.AutoFullXmas) then break end
                    TweenTo(ch.CFrame + Vector3.new(0, 14, 0))
                    task.wait(0.25)
                    TweenTo(ch.CFrame + Vector3.new(0, -2, 0))
                    task.wait(0.35)
                    for _, d in ipairs(ch:GetDescendants()) do
                        if d:IsA("ProximityPrompt") then
                            pcall(function() fireproximityprompt(d) end)
                        end
                    end
                    local hrp = GetHRP()
                    if hrp and firetouchinterest then
                        pcall(function()
                            firetouchinterest(hrp, ch, 0)
                            firetouchinterest(hrp, ch, 1)
                        end)
                    end
                    task.wait(0.4)
                end
            end)
            task.wait(2)
        end
    end)
end

local function AutoCollectFreeFruit()
    task.spawn(function()
        while C.AutoFreeFruit or C.AutoFullXmas do
            pcall(function()
                TweenNorthPole()
                task.wait(0.5)
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if not (C.AutoFreeFruit or C.AutoFullXmas) then break end
                    local n = string.lower(obj.Name)
                    if n:find("present") or n:find("gift") or n:find("holiday") then
                        local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            TweenTo(part.CFrame)
                            local hrp = GetHRP()
                            if hrp and firetouchinterest then
                                pcall(function()
                                    firetouchinterest(hrp, part, 0)
                                    firetouchinterest(hrp, part, 1)
                                end)
                            end
                            if obj:IsA("Tool") then
                                local h = obj:FindFirstChild("Handle")
                                if h then TweenTo(h.CFrame) end
                            end
                            task.wait(0.25)
                        end
                    end
                end
            end)
            task.wait(1.2)
        end
    end)
end

local function AutoBreakGiftBoxes()
    task.spawn(function()
        while C.AutoGiftBox or C.AutoFullXmas do
            pcall(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if not (C.AutoGiftBox or C.AutoFullXmas) then break end
                    local n = string.lower(obj.Name)
                    if (n:find("gift") and n:find("box")) or n:find("giftbox") or n:find("presentbox") then
                        local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            TweenTo(part.CFrame * CFrame.new(0, 0, 3))
                            Equip(C.FarmWeapon)
                            for _ = 1, 10 do
                                pcall(function()
                                    local t = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
                                    if t then t:Activate() end
                                end)
                                task.wait(0.1)
                            end
                        end
                    end
                end
                -- festive intruders / elves
                local enemies = workspace:FindFirstChild("Enemies")
                if enemies then
                    for _, m in ipairs(enemies:GetChildren()) do
                        local n = string.lower(m.Name)
                        if (n:find("elf") or n:find("festive") or n:find("goon") or n:find("intruder"))
                            and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                            Attack(m)
                        end
                    end
                end
            end)
            task.wait(0.8)
        end
    end)
end

local function AutoOrnamentsStockings()
    task.spawn(function()
        while C.AutoOrnaments or C.AutoStockings or C.AutoCandy or C.AutoFullXmas do
            pcall(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                    local n = string.lower(obj.Name)
                    if n:find("ornament") or n:find("stocking") or n:find("candy") then
                        local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            TweenTo(part.CFrame)
                            local hrp = GetHRP()
                            if hrp and firetouchinterest then
                                pcall(function()
                                    firetouchinterest(hrp, part, 0)
                                    firetouchinterest(hrp, part, 1)
                                end)
                            end
                            for _, d in ipairs(obj:GetDescendants()) do
                                if d:IsA("ProximityPrompt") then
                                    pcall(function() fireproximityprompt(d) end)
                                end
                            end
                            task.wait(0.2)
                        end
                    end
                end
                local enemies = workspace:FindFirstChild("Enemies")
                if enemies then
                    for _, m in ipairs(enemies:GetChildren()) do
                        local n = string.lower(m.Name)
                        if (n:find("elf") or n:find("festive") or n:find("goon"))
                            and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                            Attack(m)
                        end
                    end
                end
            end)
            task.wait(1)
        end
    end)
end

local function AutoKrampus()
    task.spawn(function()
        while C.AutoKrampus or C.AutoFullXmas do
            pcall(function()
                TweenNorthPole()
                task.wait(0.6)
                Comm("TreeElf")
                Comm("SummonKrampus")
                Comm("OpenKrampusPortal")
                Comm("Krampus")
                task.wait(1)
                local function fightNamed(name)
                    local enemies = workspace:FindFirstChild("Enemies")
                    if enemies then
                        for _, m in ipairs(enemies:GetChildren()) do
                            if string.lower(m.Name):find(name) and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                                while m.Humanoid.Health > 0 and (C.AutoKrampus or C.AutoFullXmas) do
                                    Attack(m)
                                    task.wait(0.12)
                                end
                            end
                        end
                    end
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if string.lower(obj.Name):find(name) and obj:FindFirstChild("Humanoid") then
                            while obj.Humanoid.Health > 0 and (C.AutoKrampus or C.AutoFullXmas) do
                                Attack(obj)
                                task.wait(0.12)
                            end
                        end
                    end
                end
                fightNamed("krampus")
            end)
            task.wait(2)
        end
    end)
end

--------------------------------------------------------------------
-- LAIR DUNGEON LOGIC (Update 31)
--------------------------------------------------------------------
local function FindLair()
    for _, obj in ipairs(workspace:GetChildren()) do
        local n = string.lower(obj.Name)
        if n:find("lair") or n:find("skyward") or n:find("demonic") or n:find("crystal") or n:find("burning") or n:find("shrine") then
            local p = obj:FindFirstChildWhichIsA("BasePart", true)
            if p then return obj, p end
        end
    end
    for _, obj in ipairs(workspace:GetDescendants()) do
        local n = string.lower(obj.Name)
        if n:find("lair") and (n:find("portal") or n:find("entrance") or n:find("shrine")) then
            if obj:IsA("BasePart") then return obj.Parent, obj end
            local p = obj:FindFirstChildWhichIsA("BasePart", true)
            if p then return obj, p end
        end
    end
    return nil
end

local function AutoFindLair()
    task.spawn(function()
        while C.AutoFindLair or C.AutoLairFarm do
            pcall(function()
                local island, part = FindLair()
                if part then
                    TweenTo(part.CFrame * CFrame.new(0, 5, 0))
                    local enemies = workspace:FindFirstChild("Enemies")
                    if enemies then
                        for _, m in ipairs(enemies:GetChildren()) do
                            if m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                                local mh = m:FindFirstChild("HumanoidRootPart")
                                if mh and (mh.Position - part.Position).Magnitude < 150 then
                                    Attack(m)
                                end
                            end
                        end
                    end
                else
                    local hrp = GetHRP()
                    if hrp then
                        local ang = math.rad(math.random(0, 360))
                        local dist = 700 + math.random(0, 500)
                        TweenTo(CFrame.new(hrp.Position + Vector3.new(math.cos(ang)*dist, 0, math.sin(ang)*dist)))
                    end
                end
            end)
            task.wait(2)
        end
    end)
end

local function AutoEnterLair()
    task.spawn(function()
        while C.AutoEnterLair or C.AutoLairFarm do
            pcall(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                    local n = string.lower(obj.Name)
                    if (n:find("portal") or n:find("entrance")) and (n:find("lair") or n:find("dungeon") or n:find("violet") or n:find("shrine")) then
                        local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            TweenTo(part.CFrame)
                            for _, d in ipairs(obj:GetDescendants()) do
                                if d:IsA("ProximityPrompt") then
                                    pcall(function() fireproximityprompt(d) end)
                                end
                            end
                            local hrp = GetHRP()
                            if hrp and firetouchinterest then
                                pcall(function()
                                    firetouchinterest(hrp, part, 0)
                                    firetouchinterest(hrp, part, 1)
                                end)
                            end
                            Comm("EnterLair")
                        end
                    end
                end
            end)
            task.wait(1.2)
        end
    end)
end

local function AutoLairKeys()
    task.spawn(function()
        while C.AutoLairKeys or C.AutoLairFarm do
            pcall(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                    local n = string.lower(obj.Name)
                    if n:find("key") then
                        local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            TweenTo(part.CFrame)
                            local hrp = GetHRP()
                            if hrp and firetouchinterest then
                                pcall(function()
                                    firetouchinterest(hrp, part, 0)
                                    firetouchinterest(hrp, part, 1)
                                end)
                            end
                            for _, d in ipairs(obj:GetDescendants()) do
                                if d:IsA("ProximityPrompt") then
                                    pcall(function() fireproximityprompt(d) end)
                                end
                            end
                            task.wait(0.25)
                        end
                    end
                end
                local enemies = workspace:FindFirstChild("Enemies")
                if enemies then
                    for _, m in ipairs(enemies:GetChildren()) do
                        if m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                            Attack(m)
                            task.wait(0.12)
                        end
                    end
                end
            end)
            task.wait(0.7)
        end
    end)
end

local function AutoLairBoss()
    task.spawn(function()
        while C.AutoLairBoss or C.AutoLairFarm do
            pcall(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                    local n = string.lower(obj.Name)
                    if n:find("boss") and (n:find("door") or n:find("gate") or n:find("portal")) then
                        local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            TweenTo(part.CFrame)
                            for _, d in ipairs(obj:GetDescendants()) do
                                if d:IsA("ProximityPrompt") then
                                    pcall(function() fireproximityprompt(d) end)
                                end
                            end
                            Comm("StartLairBoss")
                            Comm("BossFight")
                            Comm("Fight")
                        end
                    end
                end
                local enemies = workspace:FindFirstChild("Enemies")
                if enemies then
                    for _, m in ipairs(enemies:GetChildren()) do
                        local n = string.lower(m.Name)
                        if (n:find("boss") or n:find("tyrant") or n:find("ashen") or n:find("keeper") or n:find("lair"))
                            and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                            while m.Humanoid.Health > 0 and (C.AutoLairBoss or C.AutoLairFarm) do
                                Attack(m)
                                task.wait(0.1)
                            end
                        end
                    end
                end
            end)
            task.wait(1)
        end
    end)
end

--------------------------------------------------------------------
-- ESP
--------------------------------------------------------------------
local EspFolder
local function ClearEsp()
    if EspFolder then EspFolder:Destroy() end
    EspFolder = Instance.new("Folder")
    EspFolder.Name = "NextorESP"
    EspFolder.Parent = CoreGui
end

local function MakeEsp(obj, color, text)
    if not obj then return end
    local part = obj:IsA("BasePart") and obj or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart", true)
    if not part then return end
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 120, 0, 30)
    bb.AlwaysOnTop = true
    bb.Adornee = part
    bb.Parent = EspFolder
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text or obj.Name
    lbl.TextColor3 = color or Color3.new(1, 1, 1)
    lbl.TextStrokeTransparency = 0.3
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.Parent = bb
end

local function RunEsp()
    task.spawn(function()
        while C.EspPlayer or C.EspBoss or C.EspFruit or C.EspChest do
            ClearEsp()
            pcall(function()
                if C.EspPlayer then
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LP and plr.Character then
                            MakeEsp(plr.Character, Color3.fromRGB(0, 200, 255), plr.Name)
                        end
                    end
                end
                if C.EspBoss then
                    local enemies = workspace:FindFirstChild("Enemies")
                    if enemies then
                        for _, m in ipairs(enemies:GetChildren()) do
                            if m:FindFirstChild("Humanoid") and m.Humanoid.MaxHealth >= 50000 then
                                MakeEsp(m, Color3.fromRGB(255, 50, 50), m.Name)
                            end
                        end
                    end
                end
                if C.EspFruit then
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("Tool") and obj.Name:find("Fruit") then
                            MakeEsp(obj, Color3.fromRGB(255, 200, 0), obj.Name)
                        end
                    end
                end
                if C.EspChest then
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if string.lower(obj.Name):find("chest") then
                            MakeEsp(obj, Color3.fromRGB(255, 215, 0), "Chest")
                        end
                    end
                end
            end)
            task.wait(2)
        end
        ClearEsp()
    end)
end

--------------------------------------------------------------------
-- BANANA UI PRETO/BRANCO
--------------------------------------------------------------------
getgenv().UIColor = {
    ["Border Color"] = Color3.fromRGB(255, 255, 255),
    ["Click Effect Color"] = Color3.fromRGB(230, 230, 230),
    ["Setting Icon Color"] = Color3.fromRGB(220, 220, 220),
    ["Logo Image"] = "rbxassetid://751923654256",
    ["Search Icon Color"] = Color3.fromRGB(220, 220, 220),
    ["Search Icon Highlight Color"] = Color3.fromRGB(255, 255, 255),
    ["GUI Text Color"] = Color3.fromRGB(240, 240, 240),
    ["Text Color"] = Color3.fromRGB(240, 240, 240),
    ["Placeholder Text Color"] = Color3.fromRGB(160, 160, 160),
    ["Title Text Color"] = Color3.fromRGB(255, 255, 255),
    ["Background Main Color"] = Color3.fromRGB(12, 12, 14),
    ["Background 1 Color"] = Color3.fromRGB(22, 22, 26),
    ["Background 1 Transparency"] = 0.05,
    ["Background 2 Color"] = Color3.fromRGB(32, 32, 38),
    ["Background 3 Color"] = Color3.fromRGB(42, 42, 48),
    ["Background Image"] = "",
    ["Page Selected Color"] = Color3.fromRGB(255, 255, 255),
    ["Section Text Color"] = Color3.fromRGB(220, 220, 220),
    ["Section Underline Color"] = Color3.fromRGB(255, 255, 255),
    ["Toggle Border Color"] = Color3.fromRGB(255, 255, 255),
    ["Toggle Checked Color"] = Color3.fromRGB(255, 255, 255),
    ["Toggle Desc Color"] = Color3.fromRGB(170, 170, 170),
    ["Button Color"] = Color3.fromRGB(255, 255, 255),
    ["Label Color"] = Color3.fromRGB(28, 28, 32),
    ["Dropdown Icon Color"] = Color3.fromRGB(220, 220, 220),
    ["Dropdown Selected Color"] = Color3.fromRGB(255, 255, 255),
    ["Dropdown Selected Check Color"] = Color3.fromRGB(200, 200, 200),
    ["Textbox Highlight Color"] = Color3.fromRGB(255, 255, 255),
    ["Box Highlight Color"] = Color3.fromRGB(255, 255, 255),
    ["Slider Line Color"] = Color3.fromRGB(255, 255, 255),
    ["Slider Highlight Color"] = Color3.fromRGB(200, 200, 200),
}


-- SEA EVENT HELPERS (Update 31)
--------------------------------------------------------------------
local function SeaFindBoat()
    local best, bestDist = nil, 1e9
    local hrp = GetHRP()
    if not hrp then return nil end
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("VehicleSeat") or obj:IsA("Seat") then
            local n = string.lower(obj.Name)
            local model = obj:FindFirstAncestorOfClass("Model")
            local label = model and string.lower(model.Name) or n
            if label:find("boat") or label:find("ship") or label:find("hunter")
                or label:find("guardian") or label:find("brigade") or label:find("dinghy")
                or label:find("sloop") or label:find("miracle") or label:find("sentinel")
                or n:find("vehicle") then
                local p = obj:IsA("BasePart") and obj or obj.Parent and obj.Parent:FindFirstChildWhichIsA("BasePart")
                if p then
                    local d = (p.Position - hrp.Position).Magnitude
                    if d < bestDist then bestDist = d; best = model or obj end
                end
            end
        end
    end
    return best, bestDist
end

local function SeaBoatPart(boat)
    if not boat then return nil end
    if boat:IsA("BasePart") then return boat end
    return boat:FindFirstChild("HumanoidRootPart")
        or boat:FindFirstChildWhichIsA("VehicleSeat", true)
        or boat:FindFirstChildWhichIsA("BasePart", true)
end

local function SeaSpawnBoat()
    pcall(function()
        Comm("BuyBoat", C.SeaBoat)
        Comm("BoatDealer", "Buy", C.SeaBoat)
        Comm("TravelBoat", C.SeaBoat)
    end)
end

local function SeaSitBoat()
    local boat = SeaFindBoat()
    local seat = nil
    if boat then
        if boat:IsA("VehicleSeat") then seat = boat
        else seat = boat:FindFirstChildWhichIsA("VehicleSeat", true) end
    end
    if seat and Hum then
        pcall(function() seat:Sit(Hum) end)
        return true
    end
    return false
end

local function SeaEnemyMatches(name, kinds)
    local n = string.lower(name or "")
    for _, k in ipairs(kinds) do
        if n:find(string.lower(k)) then return true end
    end
    return false
end

local function SeaScanTargets(kinds)
    local list = {}
    local folders = {workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("Characters"), workspace}
    for _, folder in ipairs(folders) do
        if folder then
            for _, m in ipairs(folder:GetChildren()) do
                if m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                    if SeaEnemyMatches(m.Name, kinds) then
                        table.insert(list, m)
                    end
                end
            end
        end
    end
    -- also deep scan for sea beast body parts
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj.Humanoid.Health > 0 then
            if SeaEnemyMatches(obj.Name, kinds) then
                local already = false
                for _, x in ipairs(list) do if x == obj then already = true break end end
                if not already then table.insert(list, obj) end
            end
        end
    end
    return list
end

local function SeaAttackTarget(m)
    if not m or not m.Parent then return end
    Equip(C.SeaWeapon or C.Weapon or "Melee")
    Attack(m)
    -- Update 31: M1 damages Sea Beasts — keep activating tool
    local tool = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
    if tool then pcall(function() tool:Activate() end) end
    if C.SeaSkills then
        for _, key in ipairs({"Z","X","C","V","F"}) do
            pcall(function()
                game:GetService("VirtualInputManager"):SendKeyEvent(true, Enum.KeyCode[key], false, game)
                task.wait(0.04)
                game:GetService("VirtualInputManager"):SendKeyEvent(false, Enum.KeyCode[key], false, game)
            end)
        end
    end
end

local function SeaDodgeAway(fromPos, dist)
    dist = dist or 120
    local hrp = GetHRP()
    if not hrp or not fromPos then return end
    local dir = (hrp.Position - fromPos)
    if dir.Magnitude < 1 then dir = Vector3.new(1, 0, 0) else dir = dir.Unit end
    local dest = hrp.Position + dir * dist + Vector3.new(0, 30, 0)
    TweenTo(CFrame.new(dest))
end



--------------------------------------------------------------------

--------------------------------------------------------------------
-- LAIR DUNGEON FULL LOGIC (Update 31)
-- Flow: Sail Danger 6 → Island → Clear platform/Dark Mirror →
-- Violet portal → 2 keys → Boss door → Kill boss → Exit
--------------------------------------------------------------------
local Lair = {
    Phase = "idle", -- idle, find, clear_outside, enter, keys, boss_door, boss, exit
    Keys = 0,
    LastNotify = 0,
    Busy = false,
}

local LAIR_ISLAND_KW = {
    "lair", "shrine", "demonic", "skyward", "crystal", "burning",
    "pain lair", "flame lair", "dark lair", "ice lair", "light lair",
    "ashen", "martyr", "seraph", "frost warden", "abyss walker",
}
local LAIR_PORTAL_KW = {"portal", "violet", "entrance", "layer"}
local LAIR_KEY_KW = {"key", "lair key", "dungeon key"}
local LAIR_BOSS_KW = {
    "ashen tyrant", "silent martyr", "fallen seraph", "frost warden",
    "abyss walker", "blighted", "noxious", "terror of the skies",
    "boss", "martyr", "tyrant", "seraph", "warden",
}
local LAIR_MIRROR_KW = {"dark mirror", "mirror", "summon opponent"}
local LAIR_DOOR_KW = {"boss door", "boss gate", "boss fight", "ready", "fight"}
local LAIR_EXIT_KW = {"exit", "cleared"}

local function LairNotify(msg)
    if os.clock() - Lair.LastNotify > 2.5 then
        Lair.LastNotify = os.clock()
        pcall(Notify, "Lair", msg)
        print("[Lair]", msg)
    end
end

local function LairNameMatch(name, list)
    local n = string.lower(tostring(name or ""))
    for _, k in ipairs(list) do
        if n:find(k, 1, true) then return true end
    end
    return false
end

local function LairPart(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj end
    return obj:FindFirstChild("HumanoidRootPart")
        or obj:FindFirstChildWhichIsA("BasePart", true)
end

local function LairScan(keywords, deep)
    local hits = {}
    local roots = {workspace}
    if deep then
        -- limited deep only when needed
    end
    for _, root in ipairs(workspace:GetChildren()) do
        local n = string.lower(root.Name)
        for _, k in ipairs(keywords) do
            if n:find(k, 1, true) then
                table.insert(hits, root)
                break
            end
        end
    end
    -- also enemies folder models
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, m in ipairs(enemies:GetChildren()) do
            if LairNameMatch(m.Name, keywords) then
                table.insert(hits, m)
            end
        end
    end
    -- descendants for keys/portals (capped)
    local count = 0
    for _, obj in ipairs(workspace:GetDescendants()) do
        count += 1
        if count > 4000 then break end
        if obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("ProximityPrompt") then
            local n = string.lower(obj.Name)
            for _, k in ipairs(keywords) do
                if n:find(k, 1, true) then
                    table.insert(hits, obj)
                    break
                end
            end
        end
    end
    return hits
end

local function LairNearest(list)
    local hrp = GetHRP()
    if not hrp then return nil end
    local best, bd = nil, 1e9
    for _, obj in ipairs(list) do
        local p = LairPart(obj)
        if p then
            local d = (p.Position - hrp.Position).Magnitude
            if d < bd then bd, best = d, obj end
        end
    end
    return best, bd
end

local function LairAttackNear(maxDist)
    maxDist = maxDist or 120
    local hrp = GetHRP()
    if not hrp then return false end
    local enemies = workspace:FindFirstChild("Enemies")
    local best, bd = nil, 1e9
    local function consider(m)
        if m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
            local p = m:FindFirstChild("HumanoidRootPart")
            if p then
                local d = (p.Position - hrp.Position).Magnitude
                if d < bd and d < maxDist then bd, best = d, m end
            end
        end
    end
    if enemies then
        for _, m in ipairs(enemies:GetChildren()) do consider(m) end
    end
    -- copies / mirror NPCs sometimes outside Enemies
    for _, m in ipairs(workspace:GetChildren()) do
        if m:IsA("Model") and m ~= LP.Character then consider(m) end
    end
    if best then
        Attack(best)
        return true
    end
    return false
end

local function LairTouch(obj)
    local p = LairPart(obj)
    local hrp = GetHRP()
    if not p or not hrp then return end
    TweenTo(p.CFrame * CFrame.new(0, 2, 0))
    task.wait(0.2)
    if firetouchinterest then
        pcall(firetouchinterest, hrp, p, 0)
        pcall(firetouchinterest, hrp, p, 1)
    end
    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
        or (p.Parent and p.Parent:FindFirstChildWhichIsA("ProximityPrompt", true))
    if prompt and fireproximityprompt then
        pcall(fireproximityprompt, prompt)
    end
end

local function LairInside()
    -- heuristic: timer UI / key icons / lair folder names
    for _, g in ipairs(LP.PlayerGui:GetDescendants()) do
        local t = string.lower(tostring(g.Text or g.Name or ""))
        if t:find("lair") or t:find("rank") or t:find("key") and t:find("gold") then
            return true
        end
        if t:find("time left") or t:find("flame lair") or t:find("pain lair") then
            return true
        end
    end
    for _, obj in ipairs(workspace:GetChildren()) do
        local n = string.lower(obj.Name)
        if n:find("lair") and (n:find("flame") or n:find("pain") or n:find("dark") or n:find("ice") or n:find("light") or n:find("dungeon")) then
            return true
        end
    end
    return false
end

local function LairCountKeys()
    local keys = 0
    -- backpack / character tools
    for _, bag in ipairs({LP.Backpack, LP.Character}) do
        if bag then
            for _, t in ipairs(bag:GetChildren()) do
                if LairNameMatch(t.Name, LAIR_KEY_KW) then keys += 1 end
            end
        end
    end
    -- GUI key icons gold
    for _, g in ipairs(LP.PlayerGui:GetDescendants()) do
        local n = string.lower(g.Name .. tostring(g.Text or ""))
        if n:find("key") and (n:find("gold") or n:find("collected") or n:find("2/2") or n:find("1/2")) then
            if n:find("2/2") or n:find("all keys") then return 2 end
            if n:find("1/2") then keys = math.max(keys, 1) end
        end
    end
    return keys
end

local function LairFindIsland()
    local hits = LairScan(LAIR_ISLAND_KW, false)
    -- prefer models with many parts
    local best, bd = LairNearest(hits)
    return best, bd
end

local function LairStepFind()
    LairNotify("Procurando ilha Lair (Danger 6)...")
    local island, dist = LairFindIsland()
    if island then
        local p = LairPart(island)
        if p then
            LairNotify("Ilha encontrada — indo...")
            TweenTo(p.CFrame * CFrame.new(0, 20, 0))
            Lair.Phase = "clear_outside"
            return
        end
    end
    -- sail outward
    local hrp = GetHRP()
    if hrp then
        TweenTo(hrp.CFrame * CFrame.new(0, 40, -90))
    end
    -- kill sea threats while searching
    LairAttackNear(150)
end

local function LairStepClearOutside()
    LairNotify("Limpando plataforma / Dark Mirror...")
    -- interact mirror
    for _, obj in ipairs(LairScan(LAIR_MIRROR_KW, true)) do
        LairTouch(obj)
        Comm("DarkMirror", "Summon")
        Comm("SummonOpponent")
    end
    local fighting = LairAttackNear(100)
    if not fighting then
        -- try portal if doors open
        local portals = LairScan(LAIR_PORTAL_KW, true)
        local portal = LairNearest(portals)
        if portal then
            LairNotify("Portão aberto — entrando no portal")
            LairTouch(portal)
            task.wait(1)
            if LairInside() then
                Lair.Phase = "keys"
                Lair.Keys = 0
            else
                -- still try enter phase
                Lair.Phase = "enter"
            end
        else
            -- climb stairs / shrine
            local shrine = LairNearest(LairScan({"shrine", "stairs", "temple"}, true))
            if shrine then LairTouch(shrine) end
        end
    end
end

local function LairStepEnter()
    LairNotify("Entrando no portal violeta...")
    local portals = LairScan(LAIR_PORTAL_KW, true)
    local portal = LairNearest(portals)
    if portal then
        LairTouch(portal)
        task.wait(1.2)
    end
    if LairInside() then
        Lair.Phase = "keys"
        Lair.Keys = 0
    else
        -- keep clearing outside
        if LairAttackNear(80) then
            -- stay
        else
            Lair.Phase = "clear_outside"
        end
    end
end

local function LairStepKeys()
    Lair.Keys = math.max(Lair.Keys, LairCountKeys())
    LairNotify("Coletando chaves (" .. tostring(Lair.Keys) .. "/2)...")

    -- attack room enemies first
    if LairAttackNear(200) then
        return
    end

    -- pick up keys in world
    local keys = LairScan(LAIR_KEY_KW, true)
    local key = LairNearest(keys)
    if key then
        LairTouch(key)
        task.wait(0.4)
        Lair.Keys = math.max(Lair.Keys, LairCountKeys())
    else
        -- explore: move to unexplored-ish parts / random offset in lair
        local hrp = GetHRP()
        if hrp then
            local offsets = {
                CFrame.new(40, 5, 0), CFrame.new(-40, 5, 0),
                CFrame.new(0, 5, 40), CFrame.new(0, 5, -40),
                CFrame.new(30, 5, 30), CFrame.new(-30, 5, -30),
            }
            local cf = offsets[math.random(1, #offsets)]
            TweenTo(hrp.CFrame * cf)
        end
    end

    -- also collect relic chests / mushrooms
    for _, obj in ipairs(LairScan({"relic chest", "chest", "mushroom", "sack"}, true)) do
        local p = LairPart(obj)
        local hrp = GetHRP()
        if p and hrp and (p.Position - hrp.Position).Magnitude < 80 then
            LairTouch(obj)
        end
    end

    if Lair.Keys >= 2 or LairCountKeys() >= 2 then
        Lair.Keys = 2
        Lair.Phase = "boss_door"
        LairNotify("2 chaves — indo à porta do boss")
    end
end

local function LairStepBossDoor()
    LairNotify("Abrindo porta do boss...")
    local doors = LairScan(LAIR_DOOR_KW, true)
    local door = LairNearest(doors)
    if door then
        LairTouch(door)
        Comm("BossFight", "Fight")
        Comm("BossFight", "Ready")
        Comm("Lair", "StartBoss")
        -- fire any ready prompts
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") then
                local n = string.lower(obj.Name .. tostring(obj.ActionText or "") .. tostring(obj.ObjectText or ""))
                if n:find("fight") or n:find("ready") or n:find("boss") then
                    if fireproximityprompt then pcall(fireproximityprompt, obj) end
                end
            end
        end
        task.wait(1)
        Lair.Phase = "boss"
    else
        -- walk back toward entrance-ish
        local exit = LairNearest(LairScan({"entrance", "campfire", "start"}, true))
        if exit then LairTouch(exit) end
        LairAttackNear(100)
    end
end

local function LairStepBoss()
    LairNotify("Lutando contra o boss...")
    local bosses = LairScan(LAIR_BOSS_KW, true)
    local boss = LairNearest(bosses)
    if boss and boss:FindFirstChild("Humanoid") and boss.Humanoid.Health > 0 then
        Attack(boss)
        return
    end
    -- any high HP enemy
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, m in ipairs(enemies:GetChildren()) do
            if m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 and m.Humanoid.MaxHealth >= 50000 then
                Attack(m)
                return
            end
        end
    end
    -- if no boss, maybe already dead → exit
    if not LairAttackNear(150) then
        Lair.Phase = "exit"
    end
end

local function LairStepExit()
    LairNotify("Saindo do Lair (EXIT)...")
    local exits = LairScan(LAIR_EXIT_KW, true)
    local ex = LairNearest(exits)
    if ex then
        LairTouch(ex)
    end
    task.wait(2)
    if not LairInside() then
        LairNotify("Lair limpo — reiniciando busca")
        Lair.Phase = "find"
        Lair.Keys = 0
    else
        -- keep trying exit / kill leftovers
        if not LairAttackNear(100) then
            local hrp = GetHRP()
            if hrp then TweenTo(hrp.CFrame * CFrame.new(0, 10, -30)) end
        end
    end
end

function LairFullLoop()
    if Lair.Busy then return end
    Lair.Busy = true
    Lair.Phase = "find"
    Lair.Keys = 0
    LairNotify("Auto Full Lair iniciado")
    while C.AutoFullLair do
        local ok, err = pcall(function()
            if not GetHRP() then task.wait(1) return end
            if Lair.Phase == "find" then
                LairStepFind()
            elseif Lair.Phase == "clear_outside" then
                LairStepClearOutside()
            elseif Lair.Phase == "enter" then
                LairStepEnter()
            elseif Lair.Phase == "keys" then
                LairStepKeys()
            elseif Lair.Phase == "boss_door" then
                LairStepBossDoor()
            elseif Lair.Phase == "boss" then
                LairStepBoss()
            elseif Lair.Phase == "exit" then
                LairStepExit()
            else
                Lair.Phase = "find"
            end
        end)
        if not ok then
            print("[Lair] err", err)
            task.wait(1)
        end
        task.wait(0.35)
    end
    Lair.Busy = false
    Lair.Phase = "idle"
    LairNotify("Auto Full Lair desligado")
end

function FindLairLoop()
    while C.AutoFindLair do
        pcall(function()
            if LairInside() then return end
            local island = select(1, LairFindIsland())
            if island then
                local p = LairPart(island)
                if p then TweenTo(p.CFrame * CFrame.new(0, 15, 0)) end
            else
                local hrp = GetHRP()
                if hrp then TweenTo(hrp.CFrame * CFrame.new(0, 35, -80)) end
            end
        end)
        task.wait(1.2)
    end
end

function EnterPortalLoop()
    while C.AutoEnterPortal do
        pcall(function()
            for _, obj in ipairs(LairScan(LAIR_MIRROR_KW, true)) do LairTouch(obj) end
            LairAttackNear(90)
            for _, obj in ipairs(LairScan(LAIR_PORTAL_KW, true)) do LairTouch(obj) end
        end)
        task.wait(0.8)
    end
end

function LairKeysLoop()
    while C.AutoLairKeys do
        pcall(function()
            if not LairInside() and not C.AutoFullLair then
                -- still try
            end
            LairStepKeys()
        end)
        task.wait(0.4)
    end
end

function LairBossLoop()
    while C.AutoLairBoss do
        pcall(function()
            LairStepBossDoor()
            LairStepBoss()
        end)
        task.wait(0.35)
    end
end


--------------------------------------------------------------------
-- AUTO SHARK ANCHOR (Monster Magnet → Anchored Terrorshark)
--------------------------------------------------------------------
local function HasItem(namePart)
    namePart = string.lower(namePart)
    for _, bag in ipairs({LP.Backpack, LP.Character}) do
        if bag then
            for _, t in ipairs(bag:GetChildren()) do
                if string.lower(t.Name):find(namePart) then return true, t end
            end
        end
    end
    return false, nil
end

local function SharkAnchorLoop()
    Notify("Shark Anchor", "Iniciado — magnet + terror shark")
    while C.AutoSharkAnchor do
        pcall(function()
            -- already own it?
            if select(1, HasItem("shark anchor")) then
                Notify("Shark Anchor", "Já tem Shark Anchor!")
                C.AutoSharkAnchor = false
                return
            end

            -- try craft prerequisites + Monster Magnet (Shark Hunter @ Tiki)
            if not select(1, HasItem("monster magnet")) then
                Comm("SharkHunter", "Craft", "Shark Tooth Necklace")
                Comm("SharkHunter", "Craft", "Terror Jaw")
                Comm("SharkHunter", "Craft", "Monster Magnet")
                Comm("CraftItem", "Monster Magnet")
                Comm("BuyItem", "Monster Magnet")
                -- walk to Shark Hunter if visible
                for _, obj in ipairs(workspace:GetDescendants()) do
                    local n = string.lower(obj.Name)
                    if n:find("shark hunter") or n:find("sharkhunter") then
                        local p = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                        if p and GetHRP() and (p.Position - GetHRP().Position).Magnitude < 300 then
                            TweenTo(p.CFrame * CFrame.new(0, 0, 3))
                            local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                            if prompt and fireproximityprompt then pcall(fireproximityprompt, prompt) end
                        end
                    end
                end
            end

            -- ensure boat + sail danger 2-6
            if SeaSpawnBoat then pcall(SeaSpawnBoat) end
            if SeaSitBoat then pcall(SeaSitBoat) end
            local hrp = GetHRP()
            if hrp then
                TweenTo(hrp.CFrame * CFrame.new(0, 25, -60))
            end

            -- find Terrorshark / Anchored Terrorshark
            local targets = {}
            local function consider(m)
                if not m or not m:FindFirstChild("Humanoid") then return end
                if m.Humanoid.Health <= 0 then return end
                local n = string.lower(m.Name)
                if n:find("terror") or n:find("anchored") or (n:find("shark") and m.Humanoid.MaxHealth >= 100000) then
                    table.insert(targets, m)
                end
            end
            local enemies = workspace:FindFirstChild("Enemies")
            if enemies then
                for _, m in ipairs(enemies:GetChildren()) do consider(m) end
            end
            for _, m in ipairs(workspace:GetChildren()) do
                if m:IsA("Model") then consider(m) end
            end
            if SeaScanTargets then
                for _, m in ipairs(SeaScanTargets({"terror", "anchored", "shark"})) do consider(m) end
            end

            if #targets > 0 then
                -- prefer highest HP (Anchored = 195k)
                table.sort(targets, function(a, b)
                    return (a.Humanoid.MaxHealth or 0) > (b.Humanoid.MaxHealth or 0)
                end)
                local boss = targets[1]
                local maxHp = boss.Humanoid.MaxHealth or 0
                if maxHp >= 180000 then
                    Notify("Shark Anchor", "Anchored Terrorshark! Matando...")
                end
                -- deal damage (need ~10% for drop credit)
                Attack(boss)
                Equip(C.Weapon or "Melee")
                local tool = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
                if tool then pcall(function() tool:Activate() end) end
                for _, key in ipairs({"Z", "X", "C", "V", "F"}) do
                    pcall(function()
                        game:GetService("VirtualInputManager"):SendKeyEvent(true, Enum.KeyCode[key], false, game)
                        task.wait(0.03)
                        game:GetService("VirtualInputManager"):SendKeyEvent(false, Enum.KeyCode[key], false, game)
                    end)
                end
            end
        end)
        task.wait(0.3)
    end
    Notify("Shark Anchor", "Desligado")
end


--------------------------------------------------------------------
-- AUTO DOJO TRAINER (belts that require SEA)
-- Yellow: 5 sea enemies (Shark/Piranha)
-- Green:  stay on boat Danger Level 4+
-- Red:    kill Terrorshark
-- Black:  Prehistoric Island + 3 Dinosaur Bones
-- Others: accept quest at Dojo Trainer + farm nearby
--------------------------------------------------------------------
local function DojoReadQuestText()
    local text = ""
    for _, g in ipairs(LP.PlayerGui:GetDescendants()) do
        local t = tostring(g.Text or g.ContentText or "")
        if #t > 3 then
            local low = string.lower(t)
            if low:find("belt") or low:find("water warrior") or low:find("beyond the horizon")
                or low:find("teitoku") or low:find("ryu") or low:find("sea")
                or low:find("shark") or low:find("danger") or low:find("dinosaur")
                or low:find("elite") or low:find("trade") or low:find("fruit")
                or low:find("quest") or low:find("dojo") then
                text = text .. " " .. low
            end
        end
    end
    return text
end

local function DojoDetectBelt()
    local q = DojoReadQuestText()
    if q:find("water warrior") or q:find("yellow") and q:find("shark") or q:find("5 sea") or q:find("sea enem") then
        return "yellow"
    end
    if q:find("beyond the horizon") or q:find("danger level") or (q:find("green") and q:find("boat")) then
        return "green"
    end
    if q:find("teitoku") or q:find("terrorshark") or (q:find("red") and q:find("terror")) then
        return "red"
    end
    if q:find("ryu") or q:find("dinosaur") or q:find("prehistoric") or q:find("black belt") then
        return "black"
    end
    if q:find("elite pirate") or q:find("hanto") or q:find("purple") then
        return "purple"
    end
    if q:find("diplomacy") or q:find("trade") or q:find("orange") then
        return "orange"
    end
    if q:find("saikeirei") or q:find("drop") and q:find("fruit") or q:find("blue") then
        return "blue"
    end
    if q:find("white") or q:find("admittance") or q:find("20") then
        return "white"
    end
    return "unknown"
end

local function DojoTalkTrainer()
    for _, obj in ipairs(workspace:GetDescendants()) do
        local n = string.lower(obj.Name)
        if n:find("dojo trainer") or n:find("dojotrainer") then
            local p = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
            if p and GetHRP() then
                TweenTo(p.CFrame * CFrame.new(0, 0, 3))
                task.wait(0.3)
                local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt and fireproximityprompt then pcall(fireproximityprompt, prompt) end
                Comm("DojoTrainer", "StartQuest")
                Comm("StartQuest", "Dojo")
                return true
            end
        end
    end
    -- Hydra Island approximate
    if GetHRP() then
        TweenTo(CFrame.new(5200, 20, 600)) -- rough Hydra area fallback
    end
    return false
end

local function DojoKillSeaMobs(needCount)
    needCount = needCount or 5
    local killed = 0
    local names = {"shark", "piranha", "fish", "sea"}
    local function scan()
        local list = {}
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, m in ipairs(enemies:GetChildren()) do
                if m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                    local n = string.lower(m.Name)
                    for _, k in ipairs(names) do
                        if n:find(k) then table.insert(list, m) break end
                    end
                end
            end
        end
        return list
    end
    local t0 = os.clock()
    while C.AutoDojo and killed < needCount and os.clock() - t0 < 120 do
        local mobs = scan()
        if #mobs > 0 then
            Attack(mobs[1])
            if mobs[1].Humanoid.Health <= 0 then killed += 1 end
        else
            -- sail a bit
            if SeaSpawnBoat then pcall(SeaSpawnBoat) end
            if SeaSitBoat then pcall(SeaSitBoat) end
            local hrp = GetHRP()
            if hrp then TweenTo(hrp.CFrame * CFrame.new(0, 20, -40)) end
        end
        task.wait(0.3)
    end
end

local function DojoStayDanger4()
    -- Green belt: stay on boat at danger 4+
    Notify("Dojo", "Green Belt — barco Danger 4+")
    if SeaSpawnBoat then pcall(SeaSpawnBoat) end
    if SeaSitBoat then pcall(SeaSitBoat) end
    local t0 = os.clock()
    while C.AutoDojo and os.clock() - t0 < 180 do
        local hrp = GetHRP()
        if hrp then
            -- keep moving outward to maintain danger
            TweenTo(hrp.CFrame * CFrame.new(0, 25, -50))
        end
        -- kill anything that approaches
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, m in ipairs(enemies:GetChildren()) do
                if m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                    local p = m:FindFirstChild("HumanoidRootPart")
                    if p and GetHRP() and (p.Position - GetHRP().Position).Magnitude < 120 then
                        Attack(m)
                    end
                end
            end
        end
        task.wait(0.5)
        -- check if quest progressed away from green
        if DojoDetectBelt() ~= "green" and DojoDetectBelt() ~= "unknown" then break end
    end
end

local function DojoKillTerror()
    Notify("Dojo", "Red Belt — matar Terrorshark")
    if SeaSpawnBoat then pcall(SeaSpawnBoat) end
    if SeaSitBoat then pcall(SeaSitBoat) end
    local t0 = os.clock()
    while C.AutoDojo and os.clock() - t0 < 300 do
        local found = nil
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, m in ipairs(enemies:GetChildren()) do
                local n = string.lower(m.Name)
                if (n:find("terror") or (n:find("shark") and m:FindFirstChild("Humanoid") and m.Humanoid.MaxHealth >= 100000))
                    and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                    found = m
                    break
                end
            end
        end
        for _, m in ipairs(workspace:GetChildren()) do
            if m:IsA("Model") and m:FindFirstChild("Humanoid") then
                local n = string.lower(m.Name)
                if n:find("terror") and m.Humanoid.Health > 0 then found = m break end
            end
        end
        if found then
            Attack(found)
        else
            local hrp = GetHRP()
            if hrp then TweenTo(hrp.CFrame * CFrame.new(0, 30, -55)) end
        end
        task.wait(0.35)
        if DojoDetectBelt() ~= "red" and DojoDetectBelt() ~= "unknown" then break end
    end
end

local function DojoBlackBones()
    Notify("Dojo", "Black Belt — Prehistoric + 3 bones")
    -- find prehistoric / volcanic island
    for _, obj in ipairs(workspace:GetChildren()) do
        local n = string.lower(obj.Name)
        if n:find("prehistoric") or n:find("volcanic") or n:find("dinosaur") then
            local p = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
            if p then TweenTo(p.CFrame * CFrame.new(0, 30, 0)) end
        end
    end
    -- collect bones
    for _ = 1, 40 do
        if not C.AutoDojo then break end
        for _, obj in ipairs(workspace:GetDescendants()) do
            local n = string.lower(obj.Name)
            if n:find("dinosaur bone") or n:find("dino bone") or (n:find("bone") and n:find("dino")) then
                local p = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                if p and GetHRP() and (p.Position - GetHRP().Position).Magnitude < 200 then
                    TweenTo(p.CFrame)
                    if firetouchinterest then
                        pcall(firetouchinterest, GetHRP(), p, 0)
                        pcall(firetouchinterest, GetHRP(), p, 1)
                    end
                end
            end
        end
        -- kill island enemies
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, m in ipairs(enemies:GetChildren()) do
                if m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                    Attack(m)
                    break
                end
            end
        end
        task.wait(0.4)
    end
end

local function DojoFarmWhite()
    -- kill 20-30 nearby NPCs within level range
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, m in ipairs(enemies:GetChildren()) do
            if not C.AutoDojo then break end
            if m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                Attack(m)
                task.wait(0.25)
            end
        end
    end
end

local function DojoFarmElites()
    -- Purple: 3 Elite Pirates
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, m in ipairs(enemies:GetChildren()) do
            local n = string.lower(m.Name)
            if n:find("elite") and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                Attack(m)
            end
        end
    end
end

function DojoTrainerLoop()
    Notify("Dojo", "Auto Dojo Trainer ON")
    while C.AutoDojo do
        pcall(function()
            DojoTalkTrainer()
            local belt = DojoDetectBelt()
            if belt == "yellow" then
                Notify("Dojo", "Yellow — 5 sea enemies")
                DojoKillSeaMobs(5)
            elseif belt == "green" then
                DojoStayDanger4()
            elseif belt == "red" then
                DojoKillTerror()
            elseif belt == "black" then
                DojoBlackBones()
            elseif belt == "purple" then
                DojoFarmElites()
            elseif belt == "white" or belt == "unknown" then
                DojoFarmWhite()
            elseif belt == "orange" or belt == "blue" then
                -- trade / fruit drop need player interaction — just return to trainer
                DojoTalkTrainer()
                task.wait(2)
            else
                DojoFarmWhite()
            end
        end)
        task.wait(0.6)
    end
    Notify("Dojo", "Auto Dojo Trainer OFF")
end


--------------------------------------------------------------------
-- CONFIG SAVE / LOAD
--------------------------------------------------------------------
local CONFIG_FILE = "NextorHub_Config.json"

local function ConfigSerialize(t)
    -- only plain values
    local out = {}
    for k, v in pairs(t) do
        local ty = type(v)
        if ty == "boolean" or ty == "number" or ty == "string" then
            out[k] = v
        elseif ty == "table" then
            -- shallow: only string arrays
            local ok = true
            local arr = {}
            for i, x in pairs(v) do
                if type(i) ~= "number" or type(x) ~= "string" then ok = false break end
                arr[i] = x
            end
            if ok then out[k] = arr end
        end
    end
    return out
end

function SaveConfig()
    local ok, err = pcall(function()
        local payload = ConfigSerialize(C)
        local json = HttpService:JSONEncode(payload)
        if writefile then
            writefile(CONFIG_FILE, json)
        elseif isfolder and makefolder and writefile then
            writefile(CONFIG_FILE, json)
        end
    end)
    if ok then
        Notify("Config", "Salvo em "..CONFIG_FILE)
    else
        Notify("Config", "Falha ao salvar")
        print("[Config] save err", err)
    end
end

function LoadConfig()
    local ok, err = pcall(function()
        if not (isfile and isfile(CONFIG_FILE)) then
            Notify("Config", "Arquivo não encontrado")
            return
        end
        local json = readfile(CONFIG_FILE)
        local decoded = HttpService:JSONDecode(json)
        for k, v in pairs(decoded) do
            if C[k] ~= nil then
                C[k] = v
            end
        end
        Notify("Config", "Carregado")
    end)
    if not ok then
        Notify("Config", "Falha ao carregar")
        print("[Config] load err", err)
    end
end

--------------------------------------------------------------------
-- FILTERED SERVER HOP
--------------------------------------------------------------------
function ServerHopFiltered()
    Notify("Hop", "Buscando server...")
    local minP = C.HopMinPlayers or 1
    local maxP = C.HopMaxPlayers or 8
    pcall(function()
        local cursor = ""
        for page = 1, 5 do
            local url = "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"
            if cursor ~= "" then url = url.."&cursor="..cursor end
            local raw = game:HttpGet(url)
            local data = HttpService:JSONDecode(raw)
            cursor = data.nextPageCursor or ""
            local candidates = {}
            for _, s in ipairs(data.data or {}) do
                local playing = s.playing or 0
                local maxPlayers = s.maxPlayers or 12
                if s.id ~= game.JobId
                    and playing >= minP
                    and playing <= maxP
                    and (not C.HopAvoidFull or playing < maxPlayers) then
                    table.insert(candidates, s)
                end
            end
            if #candidates > 0 then
                table.sort(candidates, function(a, b) return (a.playing or 0) < (b.playing or 0) end)
                local pick = candidates[math.random(1, math.min(3, #candidates))]
                Notify("Hop", "Indo para server com "..tostring(pick.playing).." players")
                TeleportService:TeleportToPlaceInstance(game.PlaceId, pick.id, LP)
                return
            end
            if cursor == "" then break end
            task.wait(0.4)
        end
        Notify("Hop", "Nenhum server no filtro — hop livre")
        ServerHop()
    end)
end

-- keep old ServerHop as fallback (already defined)

--------------------------------------------------------------------
-- STABLE AUTO FARM LEVEL
--------------------------------------------------------------------
local FarmLevelBusy = false

local function GetPlayerLevel()
    local lvl = 1
    pcall(function()
        local data = LP:FindFirstChild("Data")
        if data and data:FindFirstChild("Level") then
            lvl = data.Level.Value
        elseif LP:FindFirstChild("leaderstats") and LP.leaderstats:FindFirstChild("Level") then
            lvl = LP.leaderstats.Level.Value
        end
    end)
    return tonumber(lvl) or 1
end

local function HasQuestActive()
    local ok = false
    pcall(function()
        for _, g in ipairs(LP.PlayerGui:GetDescendants()) do
            local t = string.lower(tostring(g.Text or ""))
            if t:find("defeat") or t:find("quest") and (t:find("/") or t:find("kill")) then
                ok = true
                break
            end
        end
    end)
    return ok
end

function AutoFarmLevelLoop()
    if FarmLevelBusy then return end
    FarmLevelBusy = true
    Notify("Farm Level", "Iniciado (quest estável)")
    local lastQuestName = ""
    local noMobTicks = 0
    while C.AutoFarmLevel do
        pcall(function()
            local hrp = GetHRP()
            if not hrp then task.wait(1) return end
            local lvl = GetPlayerLevel()
            local q = GetQuest(lvl)
            if not q then return end

            -- start quest if needed
            if lastQuestName ~= (q.Giver..tostring(q.Id)) or not HasQuestActive() then
                TweenTo(q.CF)
                task.wait(0.15)
                Comm("StartQuest", q.Giver, q.Id)
                lastQuestName = q.Giver..tostring(q.Id)
                task.wait(0.25)
            end

            -- find matching mob
            local mob = nil
            if FindMob then
                mob = FindMob(q.Mob)
            end
            if not mob then
                local enemies = workspace:FindFirstChild("Enemies")
                if enemies then
                    for _, m in ipairs(enemies:GetChildren()) do
                        if m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                            local n = string.lower(m.Name)
                            if n:find(string.lower(q.Mob), 1, true) then
                                mob = m
                                break
                            end
                        end
                    end
                end
            end

            if mob then
                noMobTicks = 0
                Attack(mob)
                -- skills lightly
                if C.FastAttack then
                    local tool = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
                    if tool then pcall(function() tool:Activate() end) end
                end
            else
                noMobTicks += 1
                TweenTo(q.CF * CFrame.new(0, 5, 0))
                if noMobTicks > 25 then
                    -- re-start quest / slight offset
                    Comm("StartQuest", q.Giver, q.Id)
                    noMobTicks = 0
                end
            end
        end)
        task.wait(0.18)
    end
    FarmLevelBusy = false
    Notify("Farm Level", "Desligado")
end

--------------------------------------------------------------------
-- STATUS SERVER LIVE + NOTIFY
--------------------------------------------------------------------
local StatusBusy = false
local StatusSeen = {}

local STATUS_BOSSES = {
    {name = "Elite Hunter", keys = {"elite hunter", "diablo", "urban", "kilo"}},
    {name = "Tyrant of the Skies", keys = {"tyrant"}},
    {name = "Dough King", keys = {"dough king"}},
    {name = "Cake Prince", keys = {"cake prince"}},
    {name = "Rip Indra", keys = {"rip_indra", "indra"}},
    {name = "Darkbeard", keys = {"darkbeard"}},
}

local STATUS_ISLANDS = {
    {name = "Mirage Island", keys = {"mirage"}},
    {name = "Kitsune Island", keys = {"kitsune"}},
    {name = "Frozen Dimension", keys = {"frozen"}},
    {name = "Prehistoric Island", keys = {"prehistor"}},
    {name = "Volcanic Island", keys = {"volcanic island", "volcano"}},
    {name = "Lair Island", keys = {"lair", "demonic", "skyward", "burning lair", "crystal lair"}},
}

local function StatusScanBosses()
    local found = {}
    local enemies = workspace:FindFirstChild("Enemies")
    local function consider(m)
        if not m or not m:FindFirstChild("Humanoid") then return end
        if m.Humanoid.Health <= 0 then return end
        local n = string.lower(m.Name)
        for _, b in ipairs(STATUS_BOSSES) do
            for _, k in ipairs(b.keys) do
                if n:find(k, 1, true) then
                    found[b.name] = math.floor(m.Humanoid.Health)
                end
            end
        end
    end
    if enemies then
        for _, m in ipairs(enemies:GetChildren()) do consider(m) end
    end
    for _, m in ipairs(workspace:GetChildren()) do
        if m:IsA("Model") then consider(m) end
    end
    return found
end

local function StatusScanIslands()
    local found = {}
    for _, obj in ipairs(workspace:GetChildren()) do
        local n = string.lower(obj.Name)
        for _, isl in ipairs(STATUS_ISLANDS) do
            for _, k in ipairs(isl.keys) do
                if n:find(k, 1, true) then
                    found[isl.name] = true
                end
            end
        end
    end
    return found
end

function StatusLiveLoop()
    if StatusBusy then return end
    StatusBusy = true
    Notify("Status", "Monitor ao vivo ON")
    while C.StatusLive do
        pcall(function()
            local bosses = StatusScanBosses()
            local islands = StatusScanIslands()
            for name, hp in pairs(bosses) do
                local key = "boss:"..name
                if not StatusSeen[key] then
                    StatusSeen[key] = true
                    if C.StatusNotifyBoss then
                        Notify("Boss", name.." SPAWNED · HP "..tostring(hp))
                    end
                end
            end
            -- clear gone bosses
            for key in pairs(StatusSeen) do
                if key:sub(1,5) == "boss:" then
                    local nm = key:sub(6)
                    if not bosses[nm] then StatusSeen[key] = nil end
                end
            end
            for name in pairs(islands) do
                local key = "isl:"..name
                if not StatusSeen[key] then
                    StatusSeen[key] = true
                    if C.StatusNotifyIsland then
                        Notify("Ilha", name.." ATIVA")
                    end
                end
            end
            for key in pairs(StatusSeen) do
                if key:sub(1,4) == "isl:" then
                    local nm = key:sub(5)
                    if not islands[nm] then StatusSeen[key] = nil end
                end
            end
        end)
        task.wait(tonumber(C.StatusInterval) or 8)
    end
    StatusBusy = false
    Notify("Status", "Monitor OFF")
end

function StatusCheckNow()
    local bosses = StatusScanBosses()
    local islands = StatusScanIslands()
    local bList, iList = {}, {}
    for n, hp in pairs(bosses) do table.insert(bList, n.." ("..hp..")") end
    for n in pairs(islands) do table.insert(iList, n) end
    Notify("Bosses", (#bList > 0) and table.concat(bList, ", ") or "Nenhum")
    Notify("Ilhas", (#iList > 0) and table.concat(iList, ", ") or "Nenhuma")
end

-- NEXTOR CUSTOM UI (base: interface própria do usuário)
--------------------------------------------------------------------
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local LP = player

local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local CARD, LINE, GRAY = Color3.fromRGB(22, 22, 22), Color3.fromRGB(55, 55, 55), Color3.fromRGB(150, 150, 150)
local HOVER = Color3.fromRGB(40, 40, 40)
local ICON = "rbxassetid://751923654256"

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function tween(o, t, props, style)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint), props)
	tw:Play()
	return tw
end
local function round(o, r) new("UICorner", {CornerRadius = UDim.new(0, r)}, o) end
local function stroke(o, c) return new("UIStroke", {Color = c, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o) end
local function label(parent, text, props)
	local l = new("TextLabel", {BackgroundTransparency = 1, Text = text, TextColor3 = WHITE,
		Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left}, parent)
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end

local pgui = player:WaitForChild("PlayerGui")
pcall(function() if gethui then pgui = gethui() end end)
if pgui:FindFirstChild("NextorHub") then pgui.NextorHub:Destroy() end
local gui = new("ScreenGui", {Name = "NextorHub", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999}, pgui)
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)

local function draggable(handle, target)
	local start, origin
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			start, origin = i.Position, target.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then start = nil end
			end)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if start and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - start
			target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
		end
	end)
end

-- Open/Close floating button
local openBtn = new("ImageButton", {
	Size = UDim2.fromOffset(52, 52),
	Position = UDim2.new(0, 20, 0.5, -26),
	BackgroundColor3 = BLACK,
	Image = ICON,
	ScaleType = Enum.ScaleType.Fit,
	AutoButtonColor = false,
	ZIndex = 50,
}, gui)
round(openBtn, 26)
stroke(openBtn, WHITE).Thickness = 1.5
draggable(openBtn, openBtn)

local main = new("Frame", {Size = UDim2.fromOffset(720, 480), Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = BLACK, ClipsDescendants = true, Visible = false}, gui)
round(main, 20)
local border = stroke(main, WHITE)
border.Thickness = 1.5

local cam = workspace.CurrentCamera
local fit = math.min(1, (cam.ViewportSize.X - 20) / 720, (cam.ViewportSize.Y - 20) / 480)
new("UIScale", {Scale = fit}, main)

local bg = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK}, main)
round(bg, 20)
new("UIGradient", {Rotation = 60, Color = ColorSequence.new(Color3.fromRGB(30, 30, 30), BLACK)}, bg)

local header = new("Frame", {Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Active = true}, main)
new("ImageLabel", {Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(14, 9), BackgroundTransparency = 1, Image = ICON}, header)
label(header, "Nextor Hub | BF", {Position = UDim2.fromOffset(50, 7), Size = UDim2.fromOffset(280, 18), Font = Enum.Font.GothamBlack, TextSize = 16})
label(header, "Blox Fruits  ·  " .. player.DisplayName, {Position = UDim2.fromOffset(50, 26), Size = UDim2.fromOffset(280, 14), TextSize = 11, TextColor3 = GRAY})
local closeBtn = new("TextButton", {Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -40, 0, 8), BackgroundColor3 = CARD,
	Text = "×", TextColor3 = WHITE, TextSize = 20, Font = Enum.Font.GothamBold, AutoButtonColor = false}, header)
round(closeBtn, 8)
draggable(header, main)

local bar = new("Frame", {Size = UDim2.new(1, -24, 0, 36), Position = UDim2.fromOffset(12, 50), BackgroundColor3 = CARD}, main)
round(bar, 18)
local body = new("Frame", {Size = UDim2.new(1, -24, 1, -100), Position = UDim2.fromOffset(12, 94), BackgroundTransparency = 1, ClipsDescendants = true}, main)

local TAB_NAMES = {
	"Farming","Sub Farm","Secret","Christmas","Lair","Sea","Raid/Fruit","Volcanic","Race","ESP","Travel","Shop","Status","PvP","Settings"
}
local TAB_COUNT = #TAB_NAMES
local tabs, current = {}, nil
local pill = new("Frame", {BackgroundColor3 = HOVER, BorderSizePixel = 0}, bar)
round(pill, 15)

local function select(tab)
	if current == tab then return end
	current = tab
	for _, t in ipairs(tabs) do
		t.page.Visible = (t == tab)
		tween(t.button, 0.2, {TextColor3 = t == tab and WHITE or GRAY})
	end
	tween(pill, 0.35, {Position = UDim2.new((tab.index - 1) / TAB_COUNT, 3, 0, 3), Size = UDim2.new(1 / TAB_COUNT, -6, 1, -6)}, Enum.EasingStyle.Back)
	tab.page.Position = UDim2.fromOffset(40, 0)
	tween(tab.page, 0.35, {Position = UDim2.fromOffset(0, 0)})
end

local function addTab(name)
	local tab = {index = #tabs + 1}
	tab.button = new("TextButton", {
		Size = UDim2.fromScale(1 / TAB_COUNT, 1),
		Position = UDim2.fromScale(#tabs / TAB_COUNT, 0),
		BackgroundTransparency = 1, Text = name, TextColor3 = GRAY,
		Font = Enum.Font.GothamBold, TextSize = 9, ZIndex = 2,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, bar)
	tab.page = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false}, body)
	for side, x in pairs({left = 0, right = 0.5}) do
		local col = new("ScrollingFrame", {
			Size = UDim2.new(0.5, -5, 1, 0),
			Position = UDim2.new(x, x > 0 and 5 or 0, 0, 0),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
			ScrollBarImageColor3 = WHITE, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		}, tab.page)
		new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, col)
		new("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8)}, col)
		tab[side] = col
	end
	tab.button.Activated:Connect(function() select(tab) end)
	table.insert(tabs, tab)
	return tab
end

local function card(col, h)
	local c = new("Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = CARD}, col)
	round(c, 12)
	stroke(c, LINE)
	return c
end
local function text(c, title, desc)
	label(c, title, {Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -60, 0, 18), Font = Enum.Font.GothamBold, TextSize = 12})
	if desc and desc ~= "" then
		label(c, desc, {Position = UDim2.fromOffset(12, 24), Size = UDim2.new(1, -60, 0, 16), TextSize = 10, TextColor3 = GRAY})
	end
end
local function Section(col, name)
	local f = new("Frame", {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1}, col)
	label(f, name, {Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold, TextSize = 12})
end
local function Toggle(col, name, desc, callback, default)
	local c = card(col, 48)
	text(c, name, desc or "")
	local on = default and true or false
	local track = new("Frame", {Size = UDim2.fromOffset(36, 18), Position = UDim2.new(1, -48, 0.5, -9), BackgroundColor3 = on and WHITE or LINE}, c)
	round(track, 9)
	local knob = new("Frame", {Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(on and 20 or 2, 2), BackgroundColor3 = on and BLACK or WHITE}, track)
	round(knob, 7)
	local btn = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ""}, c)
	btn.Activated:Connect(function()
		on = not on
		tween(track, 0.2, {BackgroundColor3 = on and WHITE or LINE})
		tween(knob, 0.2, {Position = UDim2.fromOffset(on and 20 or 2, 2), BackgroundColor3 = on and BLACK or WHITE})
		task.spawn(callback, on)
	end)
end
local function Button(col, name, desc, callback)
	local c = card(col, 48)
	text(c, name, desc or "")
	local btn = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ""}, c)
	btn.Activated:Connect(function()
		tween(c, 0.15, {BackgroundColor3 = HOVER})
		task.delay(0.15, function() tween(c, 0.2, {BackgroundColor3 = CARD}) end)
		task.spawn(callback)
	end)
end
local function Slider(col, name, desc, min, max, default, callback)
	local c = card(col, 64)
	text(c, name, desc or "")
	local v = default
	local value = label(c, tostring(v), {Size = UDim2.new(1, -12, 0, 18), Position = UDim2.fromOffset(0, 6), TextXAlignment = Enum.TextXAlignment.Right, TextSize = 11})
	local track = new("Frame", {Size = UDim2.new(1, -24, 0, 6), Position = UDim2.fromOffset(12, 46), BackgroundColor3 = LINE}, c)
	round(track, 3)
	local fill = new("Frame", {Size = UDim2.new((v - min) / (max - min), 0, 1, 0), BackgroundColor3 = WHITE}, track)
	round(fill, 3)
	local dragging = false
	local function set(x)
		local pct = math.clamp(x / track.AbsoluteSize.X, 0, 1)
		v = math.floor(min + (max - min) * pct + 0.5)
		fill.Size = UDim2.new(pct, 0, 1, 0)
		value.Text = tostring(v)
		callback(v)
	end
	track.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			set(i.Position.X - track.AbsolutePosition.X)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			set(i.Position.X - track.AbsolutePosition.X)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)
end
local function Dropdown(col, name, options, selected, callback)
	local c = card(col, 48)
	text(c, name, options[selected] or "")
	local idx = selected
	local btn = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ""}, c)
	btn.Activated:Connect(function()
		idx = idx % #options + 1
		-- update desc label
		for _, ch in ipairs(c:GetChildren()) do
			if ch:IsA("TextLabel") and ch.TextSize == 10 then ch.Text = options[idx] end
		end
		callback(options[idx], idx)
	end)
end

local function setOpen(state)
	main.Visible = state
	if state then
		main.Size = UDim2.fromOffset(10, 10)
		tween(main, 0.4, {Size = UDim2.fromOffset(720, 480)}, Enum.EasingStyle.Back)
	end
end
openBtn.Activated:Connect(function() setOpen(not main.Visible) end)
closeBtn.Activated:Connect(function() setOpen(false) end)
UIS.InputBegan:Connect(function(i, g)
	if g then return end
	if i.KeyCode == Enum.KeyCode.RightControl then setOpen(not main.Visible) end
end)

-- Create tabs
local tFarm = addTab("Farming")
local tSub = addTab("Sub Farm")
local tSec = addTab("Secret")
local tXmas = addTab("Christmas")
local tLair = addTab("Lair")
local tSea = addTab("Sea")
local tRaid = addTab("Raid/Fruit")
local tVolc = addTab("Volcanic")
local tRace = addTab("Race")
local tEsp = addTab("ESP")
local tTravel = addTab("Travel")
local tShop = addTab("Shop")
local tStatus = addTab("Status")
local tPvp = addTab("PvP")
local tSet = addTab("Settings")
local tHelp = addTab("Help")

--------------------------------------------------------------------
-- FARMING
--------------------------------------------------------------------
Section(tFarm.left, "Farm")
Dropdown(tFarm.left, "Weapon", {"Melee","Sword","Blox Fruit","Gun"}, 1, function(v) C.Weapon = v end)
Toggle(tFarm.left, "Auto Farm Level", "Quest estável por level", function(v)
	C.AutoFarmLevel = v
	if v then task.spawn(AutoFarmLevelLoop) end
end)
Toggle(tFarm.left, "Auto Farm Nearest", "Mob mais próximo", function(v)
	C.AutoNearest = v
	if v then
		task.spawn(function()
			while C.AutoNearest do
				pcall(function()
					local best, bd = nil, 1e9
					local hrp = GetHRP()
					local enemies = workspace:FindFirstChild("Enemies")
					if enemies and hrp then
						for _, m in ipairs(enemies:GetChildren()) do
							if m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
								local p = m:FindFirstChild("HumanoidRootPart")
								if p then
									local d = (p.Position - hrp.Position).Magnitude
									if d < bd then bd, best = d, m end
								end
							end
						end
					end
					if best then Attack(best) end
				end)
				task.wait(0.25)
			end
		end)
	end
end)
Toggle(tFarm.left, "Auto Farm Bone", "Farm bones", function(v) C.AutoBone = v end)
Toggle(tFarm.right, "Auto Chest", "Coletar baús", function(v)
	C.AutoChest = v
	if v then CollectByName({"chest","Chest"}, "AutoChest") end
end)
Toggle(tFarm.right, "Auto Berry", "Coletar berries", function(v)
	C.AutoBerry = v
	if v then CollectByName({"berry","Berry"}, "AutoBerry") end
end)
Toggle(tFarm.right, "Auto Materials", "Farm materiais", function(v) C.AutoMaterials = v end)
Button(tFarm.right, "Refresh Boss Spawn", "Lista bosses vivos", function()
	local list = {}
	local enemies = workspace:FindFirstChild("Enemies")
	if enemies then
		for _, m in ipairs(enemies:GetChildren()) do
			if m:FindFirstChild("Humanoid") and m.Humanoid.MaxHealth >= 10000 and m.Humanoid.Health > 0 then
				table.insert(list, m.Name)
			end
		end
	end
	Notify("Boss Spawn", #list > 0 and table.concat(list, ", ") or "None")
end)
Dropdown(tFarm.right, "Select Boss", {"Any","Elite Hunter","Cake Prince","Dough King","Rip Indra","Darkbeard","Soul Reaper","Tyrant"}, 1, function(v) C.SelectBoss = v end)
Toggle(tFarm.right, "Auto Farm Boss", "Farm boss selecionado", function(v)
	C.AutoFarmBoss = v
	if v then
		task.spawn(function()
			while C.AutoFarmBoss do
				pcall(function()
					local enemies = workspace:FindFirstChild("Enemies")
					if not enemies then return end
					for _, m in ipairs(enemies:GetChildren()) do
						if m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
							local n = m.Name
							if C.SelectBoss == "Any" then
								if m.Humanoid.MaxHealth >= 10000 then Attack(m) break end
							elseif string.lower(n):find(string.lower(C.SelectBoss):sub(1, 5)) then
								Attack(m) break
							end
						end
					end
				end)
				task.wait(0.25)
			end
		end)
	end
end)

--------------------------------------------------------------------
-- SUB FARM
--------------------------------------------------------------------
Section(tSub.left, "Elite / Bosses")
Toggle(tSub.left, "Auto Elite Hunter", "", function(v) C.AutoElite = v end)
Toggle(tSub.left, "Auto Elite Hunter Hop", "", function(v) C.AutoEliteHop = v end)
Toggle(tSub.left, "Auto Rip Indra", "", function(v) C.AutoRipIndra = v end)
Toggle(tSub.left, "Auto Rip Indra Hop", "", function(v) C.AutoRipIndraHop = v end)
Toggle(tSub.left, "Auto Darkbeard", "", function(v) C.AutoDarkbeard = v end)
Section(tSub.right, "Items")
Toggle(tSub.right, "Auto Yama", "", function(v) C.AutoYama = v end)
Toggle(tSub.right, "Auto Tushita", "", function(v) C.AutoTushita = v end)
Toggle(tSub.right, "Auto CDK", "", function(v) C.AutoCDK = v end)
Toggle(tSub.right, "Auto Shark Anchor", "Magnet + Anchored Terrorshark", function(v)
	C.AutoSharkAnchor = v
	if v then task.spawn(SharkAnchorLoop) end
end)
Toggle(tSub.right, "Auto Skull Guitar", "", function(v) C.AutoSkullGuitar = v end)
Toggle(tSub.right, "Auto Buy Legendary Sword", "", function(v) C.AutoLegendarySword = v end)
Toggle(tSub.right, "Auto TTK", "", function(v) C.AutoTTK = v end)

--------------------------------------------------------------------
-- SECRET
--------------------------------------------------------------------
Section(tSec.left, "Secret Quest")
Toggle(tSec.left, "Auto Secret Quest", "39 quests novas", function(v) C.AutoSecretQuest = v end)
Toggle(tSec.left, "Auto Secret Quest Hop", "", function(v) C.AutoSecretHop = v end)

--------------------------------------------------------------------
-- CHRISTMAS
--------------------------------------------------------------------
Section(tXmas.left, "Natal")
Button(tXmas.left, "Tween North Pole", "", function() if TweenNorthPole then task.spawn(TweenNorthPole) end end)
Toggle(tXmas.left, "Auto Deliver Presents", "Entrar nas chaminés", function(v)
	C.AutoDeliverPresents = v
	if v and DeliverPresentsLoop then task.spawn(DeliverPresentsLoop) end
end)
Toggle(tXmas.left, "Auto Break Gift Boxes", "", function(v)
	C.AutoBreakGifts = v
	if v and BreakGiftsLoop then task.spawn(BreakGiftsLoop) end
end)
Toggle(tXmas.right, "Auto Collect Free Fruit", "", function(v) C.AutoFreeFruit = v if v then CollectByName({"fruit","Fruit"}, "AutoFreeFruit") end end)
Toggle(tXmas.right, "Auto Ornaments", "", function(v) C.AutoOrnaments = v end)
Toggle(tXmas.right, "Auto Stockings", "", function(v) C.AutoStockings = v end)
Toggle(tXmas.right, "Auto Candy", "", function(v) C.AutoCandy = v end)
Toggle(tXmas.right, "Auto Krampus", "", function(v) C.AutoKrampus = v end)
Toggle(tXmas.right, "Auto Fully Christmas", "", function(v)
	C.AutoFullChristmas = v
	if v and FullChristmasLoop then task.spawn(FullChristmasLoop) end
end)

--------------------------------------------------------------------
-- LAIR
--------------------------------------------------------------------
Section(tLair.left, "Lair Dungeon (Update 31)")
Dropdown(tLair.left, "Select Lair", {"Any","Skyward","Demonic","Crystal","Burning"}, 1, function(v) C.SelectLair = v end)
Toggle(tLair.left, "Auto Find Lair", "Danger 6 · ilha com shrine", function(v)
	C.AutoFindLair = v
	if v then task.spawn(FindLairLoop) end
end)
Toggle(tLair.left, "Auto Enter Portal", "Dark Mirror + portal violeta", function(v)
	C.AutoEnterPortal = v
	if v then task.spawn(EnterPortalLoop) end
end)
Toggle(tLair.left, "Auto Collect Keys", "2 chaves nas salas", function(v)
	C.AutoLairKeys = v
	if v then task.spawn(LairKeysLoop) end
end)
Toggle(tLair.right, "Auto Kill Lair Boss", "Porta + boss", function(v)
	C.AutoLairBoss = v
	if v then task.spawn(LairBossLoop) end
end)
Toggle(tLair.right, "Auto Full Lair Farm", "Faz TUDO sozinho", function(v)
	C.AutoFullLair = v
	if v then task.spawn(LairFullLoop) end
end)
Button(tLair.right, "Reset Lair Phase", "Reinicia state machine", function()
	Lair.Phase = "find"
	Lair.Keys = 0
	Notify("Lair", "Phase reset → find")
end)

--------------------------------------------------------------------
-- SEA (Update 31)
--------------------------------------------------------------------
Section(tSea.left, "Setup")
Dropdown(tSea.left, "Danger Level", {"Danger 1","Danger 2","Danger 3","Danger 4","Danger 5","Danger 6 (????)"}, 1, function(v) C.SeaZone = v end)
Dropdown(tSea.left, "Boat", {"Beast Hunter","Guardian","Brigade","Grand Brigade","Miracle","The Sentinel","Sloop","Dinghy"}, 1, function(v) C.SeaBoat = v end)
Dropdown(tSea.left, "Weapon", {"Melee","Sword","Blox Fruit","Gun","Skull Guitar","Dragonstorm"}, 1, function(v) C.SeaWeapon = v end)
Toggle(tSea.left, "Use Skills", "Skills no sea event", function(v) C.SeaSkills = v end)
Button(tSea.left, "Spawn / Sit Boat", "", function()
	task.spawn(function()
		if SeaSpawnBoat then SeaSpawnBoat() end
		task.wait(1.2)
		if SeaSitBoat and SeaSitBoat() then Notify("Boat", "OK") else Notify("Boat", "Não encontrado") end
	end)
end)
Section(tSea.left, "Safety")
Toggle(tSea.left, "Dodge Terror Shark", "", function(v)
	C.AutoDodgeTerror = v
	if v then
		task.spawn(function()
			while C.AutoDodgeTerror do
				pcall(function()
					for _, m in ipairs(SeaScanTargets and SeaScanTargets({"terror"}) or {}) do
						local p = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart", true)
						if p and GetHRP() and (p.Position - GetHRP().Position).Magnitude < 200 then
							SeaDodgeAway(p.Position, 150)
						end
					end
				end)
				task.wait(0.4)
			end
		end)
	end
end)
Toggle(tSea.left, "Dodge Sea Beast (boat)", "", function(v) C.AutoDodgeBeast = v end)
Toggle(tSea.left, "Escape Rough Sea", "", function(v) C.AutoEscapeRough = v end)
Toggle(tSea.left, "Float Boat", "", function(v)
	C.AutoFloatBoat = v
	if v then
		task.spawn(function()
			while C.AutoFloatBoat do
				pcall(function()
					local boat = SeaFindBoat and SeaFindBoat()
					local part = boat and SeaBoatPart and SeaBoatPart(boat)
					if part then
						local pos = part.Position
						local y = C.BoatHeight or 20
						part.CFrame = CFrame.new(pos.X, y, pos.Z)
					end
				end)
				task.wait(0.35)
			end
		end)
	end
end)
Slider(tSea.left, "Boat Height", "Altura Y", 5, 80, 20, function(v) C.BoatHeight = v end)
Toggle(tSea.left, "Reset se barco morrer", "", function(v) C.AutoResetBoatDead = v end)

Section(tSea.right, "Farm")
Toggle(tSea.right, "Auto Sea Event", "Update 31 · M1 no Sea Beast", function(v)
	C.AutoSeaEvent = v
	if v then
		task.spawn(function()
			while C.AutoSeaEvent do
				pcall(function()
					local kinds = {"sea beast","seabeast","beast","terror","shark","piranha","ship"}
					local targets = SeaScanTargets and SeaScanTargets(kinds) or {}
					if #targets > 0 then
						if SeaAttackTarget then SeaAttackTarget(targets[1]) else Attack(targets[1]) end
					else
						local hrp = GetHRP()
						if hrp then TweenTo(hrp.CFrame * CFrame.new(0, 20, -40)) end
					end
				end)
				task.wait(0.25)
			end
		end)
	end
end)
Section(tSea.right, "Kitsune")
Toggle(tSea.right, "Find Kitsune Island", "", function(v) C.AutoFindKitsune = v end)
Toggle(tSea.right, "Trade Azure Ember", "", function(v) C.AutoTradeAzure = v end)
Toggle(tSea.right, "Collect Azure Ember", "", function(v) C.AutoCollectAzure = v if v then CollectByName({"azure","ember"}, "AutoCollectAzure") end end)
Toggle(tSea.right, "Tween Kitsune Spawn", "", function(v) C.AutoTweenKitsune = v end)
Section(tSea.right, "Leviathan")
Toggle(tSea.right, "Find Leviathan", "", function(v) C.AutoFindLevi = v end)
Toggle(tSea.right, "Attack Leviathan", "", function(v)
	C.AutoAttackLevi = v
	if v then
		task.spawn(function()
			while C.AutoAttackLevi do
				pcall(function()
					local t = SeaScanTargets and SeaScanTargets({"leviathan","segment"}) or {}
					if #t > 0 then if SeaAttackTarget then SeaAttackTarget(t[1]) else Attack(t[1]) end end
				end)
				task.wait(0.25)
			end
		end)
	end
end)
Toggle(tSea.right, "Multi Segments", "", function(v) C.AutoLeviSegments = v end)
Toggle(tSea.right, "M1 Dragonstorm", "", function(v)
	C.AutoM1Dragonstorm = v
	if v then task.spawn(function() while C.AutoM1Dragonstorm do pcall(function() Equip("Dragonstorm") local t = LP.Character and LP.Character:FindFirstChildOfClass("Tool") if t then t:Activate() end end) task.wait(0.12) end end) end
end)
Toggle(tSea.right, "Fruit M1", "", function(v) C.AutoFruitM1 = v end)
Toggle(tSea.right, "M1 Skull Guitar", "", function(v) C.AutoM1SkullGuitar = v end)
Toggle(tSea.right, "Harpoon Levi Heart", "", function(v) C.AutoShootLeviHeart = v end)
Toggle(tSea.right, "Deliver Tiki / Hydra", "", function(v) C.AutoDeliverBoat = v end)
Button(tSea.right, "Tween Frozen Dimension", "", function()
	task.spawn(function()
		for _, obj in ipairs(workspace:GetDescendants()) do
			if string.lower(obj.Name):find("frozen") then
				local p = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
				if p then TweenTo(p.CFrame) return end
			end
		end
		Notify("Frozen", "Não encontrada — Danger 6")
	end)
end)

--------------------------------------------------------------------
-- RAID / FRUIT
--------------------------------------------------------------------
Section(tRaid.left, "Fruits")
Toggle(tRaid.left, "Auto Random Fruit", "", function(v)
	C.AutoRandomFruit = v
	if v then task.spawn(function() while C.AutoRandomFruit do Comm("Cousin", "Buy") task.wait(5) end end) end
end)
Toggle(tRaid.left, "Auto Store Fruit", "", function(v)
	C.AutoStoreFruit = v
	if v then
		task.spawn(function()
			while C.AutoStoreFruit do
				for _, tool in ipairs(LP.Backpack:GetChildren()) do
					if tool:IsA("Tool") and tool.Name:find("Fruit") then
						Comm("StoreFruit", tool:GetAttribute("OriginalName") or tool.Name, tool)
					end
				end
				task.wait(3)
			end
		end)
	end
end)
Toggle(tRaid.left, "Tween to Fruit Spawn", "", function(v)
	C.AutoTweenFruit = v
	if v then
		task.spawn(function()
			while C.AutoTweenFruit do
				pcall(function()
					for _, obj in ipairs(workspace:GetDescendants()) do
						if obj:IsA("Tool") and obj.Name:find("Fruit") and obj:FindFirstChild("Handle") then
							TweenTo(obj.Handle.CFrame)
						end
					end
				end)
				task.wait(1.5)
			end
		end)
	end
end)
Toggle(tRaid.left, "Notifier Fruit Spawn", "", function(v) C.AutoNotifyFruit = v end)
Toggle(tRaid.left, "Auto Use Fruit", "", function(v) C.AutoUseFruit = v end)
Section(tRaid.right, "Raid")
Dropdown(tRaid.right, "Select Raid", {"Flame","Ice","Quake","Light","Dark","String","Rumble","Magma","Human: Buddha","Sand","Bird: Phoenix","Dough"}, 1, function(v) C.SelectedRaid = v end)
Toggle(tRaid.right, "Auto Raid", "", function(v)
	C.AutoRaid = v
	if v then
		task.spawn(function()
			while C.AutoRaid do
				Comm("RaidsNpc", "Select", C.SelectedRaid)
				Comm("RaidsNpc", "Init")
				task.wait(5)
			end
		end)
	end
end)
Toggle(tRaid.right, "Auto Buy Chip", "", function(v)
	C.AutoBuyChip = v
	if v then task.spawn(function() while C.AutoBuyChip do Comm("RaidsNpc", "Buy") task.wait(8) end end) end
end)
Toggle(tRaid.right, "Auto Awaken Fruit", "", function(v)
	C.AutoAwaken = v
	if v then task.spawn(function() while C.AutoAwaken do Comm("Awakener", "Check") Comm("Awakener", "Awaken") task.wait(5) end end) end
end)

--------------------------------------------------------------------
-- VOLCANIC
--------------------------------------------------------------------
Section(tVolc.left, "Dojo / Draco")
Toggle(tVolc.left, "Auto Dojo Trainer", "Yellow/Green/Red/Black = mar", function(v)
	C.AutoDojo = v
	if v then task.spawn(DojoTrainerLoop) end
end)
Toggle(tVolc.left, "Auto Dragon Hunter", "", function(v) C.AutoDragonHunter = v end)
Toggle(tVolc.left, "Auto Draco V2", "", function(v) C.AutoDracoV2 = v end)
Toggle(tVolc.left, "Auto Draco V3", "", function(v) C.AutoDracoV3 = v end)
Toggle(tVolc.left, "Auto Draco Trial", "", function(v) C.AutoDracoTrial = v end)
Button(tVolc.left, "Tween Draco Door", "Volcanic", function()
	task.spawn(function()
		for _, obj in ipairs(workspace:GetDescendants()) do
			local n = string.lower(obj.Name)
			if n:find("draco") and n:find("door") then
				local p = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
				if p then TweenTo(p.CFrame) return end
			end
		end
	end)
end)
Section(tVolc.right, "Prehistoric")
Dropdown(tVolc.right, "Weapon Golem", {"Melee","Sword","Blox Fruit","Gun","Skull Guitar"}, 1, function(v) C.GolemWeapon = v end)
Toggle(tVolc.right, "Skills Patch Volcanic", "", function(v) C.VolcanicSkills = v end)
Toggle(tVolc.right, "M1 Skull Guitar Volcanic", "", function(v) C.AutoM1SkullVolcanic = v end)
Toggle(tVolc.right, "Auto Event Volcanic", "", function(v) C.AutoVolcanic = v end)
Toggle(tVolc.right, "Craft Volcanic Magnet", "", function(v) C.AutoCraftVolcanicMagnet = v end)
Toggle(tVolc.right, "Find Prehistoric", "", function(v) C.AutoFindPrehistoric = v end)
Toggle(tVolc.right, "Event Prehistoric", "", function(v) C.AutoEventPrehistoric = v end)
Toggle(tVolc.right, "Collect Bone", "", function(v) C.AutoCollectBone = v if v then CollectByName({"bone"}, "AutoCollectBone") end end)
Toggle(tVolc.right, "Collect Dragon Egg", "", function(v) C.AutoCollectDragonEgg = v if v then CollectByName({"egg","dragon"}, "AutoCollectDragonEgg") end end)
Toggle(tVolc.right, "Fully Prehistoric", "", function(v) C.AutoFullyPrehistoric = v end)

--------------------------------------------------------------------
-- RACE
--------------------------------------------------------------------
Section(tRace.left, "Race")
Toggle(tRace.left, "Auto Race V2", "", function(v) C.AutoRaceV2 = v end)
Toggle(tRace.left, "Auto Race V3", "", function(v) C.AutoRaceV3 = v end)
Toggle(tRace.right, "Auto Race V4", "", function(v) C.AutoRaceV4 = v end)
Toggle(tRace.right, "Auto Trial", "", function(v) C.AutoTrial = v end)

--------------------------------------------------------------------
-- ESP / STATS
--------------------------------------------------------------------
Section(tEsp.left, "ESP")
Toggle(tEsp.left, "ESP Player", "", function(v) C.EspPlayer = v end)
Toggle(tEsp.left, "ESP Boss", "", function(v) C.EspBoss = v end)
Toggle(tEsp.right, "ESP Fruit", "", function(v) C.EspFruit = v end)
Toggle(tEsp.right, "ESP Chest", "", function(v) C.EspChest = v end)
Toggle(tEsp.right, "Auto Stats", "", function(v) C.AutoStats = v end)

--------------------------------------------------------------------
-- TRAVEL
--------------------------------------------------------------------
Section(tTravel.left, "Server")
Button(tTravel.left, "Server Hop filtrado", "Settings: min/max", function() ServerHopFiltered() end)
Button(tTravel.left, "Server Hop livre", "", function() if ServerHop then ServerHop() end end)
Button(tTravel.left, "Rejoin", "", function() game:GetService("TeleportService"):Teleport(game.PlaceId, LP) end)
Button(tTravel.right, "Tween North Pole", "", function() if TweenNorthPole then task.spawn(TweenNorthPole) end end)

--------------------------------------------------------------------
-- SHOP
--------------------------------------------------------------------
Section(tShop.left, "Haki / Moves")
Button(tShop.left, "Buy Buso", "", function() Comm("BuyHaki", "Buso") end)
Button(tShop.left, "Buy Geppo", "", function() Comm("BuyHaki", "Geppo") end)
Button(tShop.right, "Buy Soru", "", function() Comm("BuyHaki", "Soru") end)
Button(tShop.right, "Buy Legendary Sword", "", function() Comm("LegendarySwordDealer", "1") end)

--------------------------------------------------------------------
-- STATUS SERVER (LIVE)
--------------------------------------------------------------------
Section(tStatus.left, "Monitor")
Toggle(tStatus.left, "Status Live", "Scan automático", function(v)
	C.StatusLive = v
	if v then task.spawn(StatusLiveLoop) end
end)
Toggle(tStatus.left, "Notify Bosses", "", function(v) C.StatusNotifyBoss = v end)
Toggle(tStatus.left, "Notify Islands", "", function(v) C.StatusNotifyIsland = v end)
Slider(tStatus.left, "Scan Interval", "segundos", 3, 30, C.StatusInterval or 8, function(v) C.StatusInterval = v end)
Button(tStatus.left, "Check Now", "Bosses + Ilhas", function() StatusCheckNow() end)
Section(tStatus.right, "Bosses / Ilhas")
Button(tStatus.right, "Elite Hunter", "Checar", function()
	local f = StatusScanBosses()
	Notify("Elite Hunter", f["Elite Hunter"] and ("HP "..f["Elite Hunter"]) or "Não")
end)
Button(tStatus.right, "Tyrant / Dough / Cake / Indra", "Checar", function()
	local f = StatusScanBosses()
	local parts = {}
	for _, n in ipairs({"Tyrant of the Skies","Dough King","Cake Prince","Rip Indra","Darkbeard"}) do
		if f[n] then table.insert(parts, n) end
	end
	Notify("Bosses", (#parts>0) and table.concat(parts, ", ") or "Nenhum")
end)
Button(tStatus.right, "Mirage / Kitsune / Frozen", "Checar", function()
	local f = StatusScanIslands()
	local parts = {}
	for _, n in ipairs({"Mirage Island","Kitsune Island","Frozen Dimension"}) do
		if f[n] then table.insert(parts, n) end
	end
	Notify("Ilhas", (#parts>0) and table.concat(parts, ", ") or "Nenhuma")
end)
Button(tStatus.right, "Prehistoric / Lair", "Checar", function()
	local f = StatusScanIslands()
	local parts = {}
	for _, n in ipairs({"Prehistoric Island","Volcanic Island","Lair Island"}) do
		if f[n] then table.insert(parts, n) end
	end
	Notify("Ilhas", (#parts>0) and table.concat(parts, ", ") or "Nenhuma")
end)

--------------------------------------------------------------------
-- PVP
--------------------------------------------------------------------
Section(tPvp.left, "Combat")
Toggle(tPvp.left, "Aimbot", "", function(v) C.Aimbot = v end)
Toggle(tPvp.left, "Silent Aim", "", function(v) C.SilentAim = v end)

--------------------------------------------------------------------
-- SETTINGS
--------------------------------------------------------------------
Section(tSet.left, "Combat / Move")
Toggle(tSet.left, "Fast Attack", "", function(v)
	C.FastAttack = v
	if v and FastAttackLoop then task.spawn(FastAttackLoop) end
end)
Toggle(tSet.left, "Bring Mob", "", function(v) C.Bring = v end)
Slider(tSet.left, "Tween Speed", "Windy style", 50, 1000, C.TweenSpeed or 190, function(v) C.TweenSpeed = v end)
Section(tSet.right, "Config")
Button(tSet.right, "Save Config", "NextorHub_Config.json", function() SaveConfig() end)
Button(tSet.right, "Load Config", "Aplicar salvo", function() LoadConfig() end)
Section(tSet.right, "Server Hop filtrado")
Slider(tSet.right, "Hop Min Players", "", 0, 12, C.HopMinPlayers or 1, function(v) C.HopMinPlayers = v end)
Slider(tSet.right, "Hop Max Players", "", 1, 12, C.HopMaxPlayers or 8, function(v) C.HopMaxPlayers = v end)
Toggle(tSet.right, "Avoid Full Servers", "", function(v) C.HopAvoidFull = v end)
Button(tSet.right, "Server Hop filtrado", "Usa min/max players", function() ServerHopFiltered() end)
Button(tSet.right, "Server Hop livre", "Qualquer server", function() if ServerHop then ServerHop() end end)
Button(tSet.right, "Copy Support", "Nextor Hub", function() if setclipboard then setclipboard("Nextor Hub") end end)


--------------------------------------------------------------------
-- HELP / GUIDE
--------------------------------------------------------------------
Section(tHelp.left, "Farming")
Button(tHelp.left, "Auto Farm Level", "Pega quest do seu level e farm o mob certo", function()
	Notify("Farm Level", "Usa QuestTable · StartQuest · ataca só o mob da quest · reinicia se travar")
end)
Button(tHelp.left, "Auto Farm Nearest", "Mata o inimigo mais perto de você", function()
	Notify("Nearest", "Scan Enemies · escolhe menor distância · Attack")
end)
Button(tHelp.left, "Auto Bone / Chest / Berry", "Coleta bones, baús e berries no mapa", function()
	Notify("Collect", "Tween até o item · toque/proximity · hop opcional")
end)
Button(tHelp.left, "Auto Materials + Boss", "Farm material escolhido e bosses selecionados", function()
	Notify("Mats/Boss", "Select material/boss · refresh spawn · farm até dropar")
end)

Section(tHelp.left, "Sub Farm")
Button(tHelp.left, "Elite / Indra / Darkbeard", "Farm bosses especiais (+ hop se ligado)", function()
	Notify("Sub Farm", "Detecta spawn · tween · kill · hop se Auto*Hop")
end)
Button(tHelp.left, "Yama / Tushita / CDK", "Quests e itens lendários", function()
	Notify("Swords", "Faz a rota de quest de cada arma")
end)
Button(tHelp.left, "Shark Anchor", "Monster Magnet + Anchored Terrorshark", function()
	Notify("Shark Anchor", "Craft magnet · Danger 2-6 · mata Anchored (195k) · drop 100%")
end)
Button(tHelp.left, "Skull Guitar", "Farm da Skull Guitar", function()
	Notify("Skull Guitar", "Materiais + rota da quest da guitar")
end)

Section(tHelp.left, "Secret / Christmas / Lair")
Button(tHelp.left, "Secret Quest", "39 quests secretas novas", function()
	Notify("Secret", "Auto completa as secret quests · hop opcional")
end)
Button(tHelp.left, "Christmas Event", "Presentes, gift boxes, Krampus, free fruit", function()
	Notify("Natal", "Chaminés North Pole · boxes · ornaments · stockings · boss")
end)
Button(tHelp.left, "Lair Dungeon", "Danger 6 · 2 keys · boss · relics/shards", function()
	Notify("Lair", "Find island → mirror/portal → 2 keys → boss door → kill → exit")
end)

Section(tHelp.right, "Sea Event")
Button(tHelp.right, "Sea Event geral", "Zona, barco, skills, dodge, float", function()
	Notify("Sea", "Select zone/boat · dodge Terror/Sea Beast · float height · reset se barco morrer")
end)
Button(tHelp.right, "Kitsune Island", "Achar, Azure ember, trade, tween spawn", function()
	Notify("Kitsune", "Find island · collect/trade Azure · tween quando spawnar")
end)
Button(tHelp.right, "Leviathan", "Segments, heart, M1s, delivery", function()
	Notify("Levi", "Find · multi segments · shoot heart · M1 Dragonstorm/Fruit/Skull · delivery Tiki/Hydra")
end)

Section(tHelp.right, "Raid / Fruit / Volcanic")
Button(tHelp.right, "Raid and Fruits", "Random fruit, store, raid, chip, awaken", function()
	Notify("Raid/Fruit", "Notifier spawn · tween fruit · store · select raid · buy chip · instant 4/5 · awaken")
end)
Button(tHelp.right, "Dojo Trainer", "Faixas White→Black (mar nas Yellow/Green/Red/Black)", function()
	Notify("Dojo", "Yellow=5 sea · Green=Danger4 boat · Red=Terrorshark · Black=Prehistoric bones")
end)
Button(tHelp.right, "Volcanic / Prehistoric", "Magnet, golem, bones, egg, full island", function()
	Notify("Volcanic", "Craft magnet · find prehistoric · event · collect bone/egg · fully island")
end)
Button(tHelp.right, "Draco V2/V3/Trial", "Upgrade da race Draco", function()
	Notify("Draco", "V2 Fire Flowers · V3 Terrorshark · Trial door no volcanic")
end)

Section(tHelp.right, "Status / Settings / Hop")
Button(tHelp.right, "Status Live", "Avisa quando boss/ilha spawnar", function()
	Notify("Status", "Scan Elite/Tyrant/Dough/Cake/Indra + Mirage/Kitsune/Frozen/Prehistoric/Lair")
end)
Button(tHelp.right, "Config Save/Load", "Salva toggles em arquivo local", function()
	Notify("Config", "NextorHub_Config.json · carrega ao abrir o script")
end)
Button(tHelp.right, "Server Hop filtrado", "Hop com min/max players", function()
	Notify("Hop", "Settings: Min/Max players · evita cheio · pega 1 dos 3 mais vazios")
end)
Button(tHelp.right, "Fast Attack / Bring / Tween", "Combate e movimento", function()
	Notify("Settings", "Fast Attack=hit rápido · Bring=puxa mob · Tween Speed=velocidade do voo")
end)

Section(tHelp.left, "Como usar")
Button(tHelp.left, "1. Ligue Settings", "Fast Attack + Bring + Tween ~190-250", function()
	Notify("Dica", "Settings → Fast Attack ON · Bring ON · Tween 190-250")
end)
Button(tHelp.left, "2. Farm Level", "Farming → Auto Farm Level", function()
	Notify("Dica", "Melhor do 1 ao max · deixe Bring ligado")
end)
Button(tHelp.left, "3. Eventos", "Sea / Lair / Christmas um de cada vez", function()
	Notify("Dica", "Não ligue vários farms de mar juntos pra não conflitar tween")
end)
Button(tHelp.right, "Suporte", "Nextor Hub · Update 31", function()
	Notify("Nextor Hub", "Blox Fruits · Lair · Sea · Dojo · Shark Anchor · Status Live")
	if setclipboard then setclipboard("Nextor Hub") end
end)

-- open first tab
select(tabs[1])
pcall(LoadConfig)
Notify("Nextor Hub", "Interface própria carregada · Update 31 Sea")
print("[Nextor Hub] Custom UI loaded")
