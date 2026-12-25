--[[
    Nextor Hub | Blox Fruits
    Interface: Wand UI (PlockScripts / Redz V5)
    Tabs:
      Farming | Stack Farm | Secret Quest | Sea Event | Raid and Fruits
      Race V4 | Volcanic and Dojo | ESP | Event | Travel | PvP
      Shop | Status Server | Hop Server | Settings Farm
]]

repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer

-- ==================== WAND UI ====================
local okLib, Library = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/PlockScripts/WandUI/refs/heads/main/redz-V5-remake/main.luau"))()
end)
if not okLib or not Library then
    warn("[Nextor] Falha ao carregar Wand UI:", Library)
    return
end

local Window = Library:MakeWindow({
    Title = "Nextor Hub",
    SubTitle = "Blox Fruits | Wand UI",
    ScriptFolder = "NextorHub"
})

-- Botao abrir/fechar com icone
pcall(function()
    local mini = Window:NewMinimizer({ KeyCode = Enum.KeyCode.LeftControl })
    if mini and mini.CreateMobileMinimizer then
        mini:CreateMobileMinimizer({
            Image = "rbxassetid://75192365425664",
            Size = UDim2.fromOffset(50, 50),
        })
    end
end)

-- Compat: mantem API estilo Banana (AddTab / AddLeftGroupbox / AddToggle{Text=...})
local function makeElementProxy(tab)
    local proxy = {}
    function proxy:AddToggle(cfg)
        cfg = cfg or {}
        local name = cfg.Text or cfg.Title or cfg.Name or "Toggle"
        return tab:AddToggle({
            Name = name,
            Title = name,
            Default = cfg.Default == true,
            Callback = cfg.Callback or function() end,
        })
    end
    function proxy:AddDropdown(cfg)
        cfg = cfg or {}
        local name = cfg.Text or cfg.Title or cfg.Name or "Dropdown"
        local opts = cfg.Options or cfg.Values or cfg.List or {}
        return tab:AddDropdown({
            Name = name,
            Title = name,
            Options = opts,
            Default = cfg.Default,
            Callback = cfg.Callback or function() end,
        })
    end
    function proxy:AddSlider(cfg)
        cfg = cfg or {}
        local name = cfg.Text or cfg.Title or cfg.Name or "Slider"
        return tab:AddSlider({
            Name = name,
            Title = name,
            Min = cfg.Min or 0,
            Max = cfg.Max or 100,
            Increment = cfg.Increment or 1,
            Default = cfg.Default or cfg.Min or 0,
            Callback = cfg.Callback or function() end,
        })
    end
    function proxy:AddButton(cfg)
        cfg = cfg or {}
        local name = cfg.Text or cfg.Title or cfg.Name or "Button"
        return tab:AddButton({
            Name = name,
            Title = name,
            Callback = cfg.Callback or cfg.Func or function() end,
        })
    end
    function proxy:AddLabel(text)
        return tab:AddParagraph(tostring(text or ""), "")
    end
    return proxy
end

function Window:AddTab(name)
    local tab = self:MakeTab({ Title = tostring(name), Name = tostring(name) })
    function tab:AddLeftGroupbox(sectionName)
        self:AddSection(sectionName or "")
        return makeElementProxy(self)
    end
    function tab:AddRightGroupbox(sectionName)
        self:AddSection(sectionName or "")
        return makeElementProxy(self)
    end
    return tab
end

-- Notify compat
function Library:Notify(a, b, c)
    local title, desc, dur = "Nextor", "", 3
    if type(a) == "table" then
        title = a.Title or title
        desc = a.Description or a.Content or ""
        dur = a.Duration or 3
    else
        title = tostring(a or title)
        desc = tostring(b or "")
        dur = c or 3
    end
    pcall(function()
        Window:Notify({ Title = title, Description = desc, Duration = dur })
    end)
end

-- ==================== SERVICES ====================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HRP = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

LocalPlayer.CharacterAdded:Connect(function(char)
    Character = char
    HRP = char:WaitForChild("HumanoidRootPart")
    Humanoid = char:WaitForChild("Humanoid")
end)

-- ==================== CONFIG ====================
getgenv().Nextor = getgenv().Nextor or {
    AutoFarmLevel = false,
    AutoFarmNearest = false,
    FastAttack = false,
    BringMob = false,
    AutoBone = false,
    AutoRandomBone = false,
    AutoChest = false,
    AutoChestHop = false,
    AutoBerry = false,
    AutoBerryHop = false,
    AutoMaterials = false,
    AutoBoss = false,
    StackFarm = false,
    SecretQuest = false,
    SecretQuestHop = false,
    SeaEvent = false,
    AutoRaid = false,
    AutoFruit = false,
    RaceV4 = false,
    Dojo = false,
    AutoBuyBuso = false,
    TweenSpeed = 250,
    SelectedWeapon = "Melee",
    SelectedMaterial = "Leather",
    SelectedBoss = "None",
    SelectedBoat = "Pirate",
    SelectedChip = "Flame",
    SafeHealth = 30,
}
local CFG = getgenv().Nextor

-- ==================== SECRET QUESTS (39 + Finale) ====================
local SecretQuests = {
    -- Middle Town
    {Island = "Middle Town", Name = "Early Access", Type = "Puzzle"},
    {Island = "Middle Town", Name = "Lookout Duty", Type = "Puzzle"},
    {Island = "Middle Town", Name = "X Marks the Spot", Type = "Puzzle"},
    -- Jungle
    {Island = "Jungle", Name = "Zipline Repair", Type = "Puzzle"},
    {Island = "Jungle", Name = "The Thieving Monkey", Type = "Mob", Target = "Thieving Monkey"},
    {Island = "Jungle", Name = "Awakened Gorilla King", Type = "Boss", Target = "Gorilla King"},
    -- Pirate Village
    {Island = "Pirate Village", Name = "Free the Windmill", Type = "Puzzle"},
    {Island = "Pirate Village", Name = "Tavern Brawl", Type = "Mob"},
    {Island = "Pirate Village", Name = "Awakened Chef", Type = "Boss", Target = "Chef"},
    -- Desert
    {Island = "Desert", Name = "Save Hasan", Type = "Puzzle"},
    {Island = "Desert", Name = "Rune Cleanup", Type = "Puzzle"},
    {Island = "Desert", Name = "Prickly Harvest", Type = "Puzzle"},
    -- Frozen Village
    {Island = "Frozen Village", Name = "Breaking the Ice", Type = "Puzzle"},
    {Island = "Frozen Village", Name = "Build A Snowman", Type = "Puzzle"},
    {Island = "Frozen Village", Name = "Awakened Yeti", Type = "Boss", Target = "Yeti"},
    -- Marine Fortress
    {Island = "Marine Fortress", Name = "Raise the Flag", Type = "Puzzle"},
    {Island = "Marine Fortress", Name = "Pirate Raid", Type = "Mob"},
    {Island = "Marine Fortress", Name = "Awakened Vice Admiral", Type = "Boss", Target = "Vice Admiral"},
    -- Lower Skylands
    {Island = "Sky Island 1", Name = "Missing Lightning Bolt", Type = "Puzzle"},
    {Island = "Sky Island 1", Name = "Return the Treasure", Type = "Puzzle"},
    {Island = "Sky Island 1", Name = "Unexpected Guest", Type = "Boss"},
    -- Prison
    {Island = "Prison", Name = "Prison Break", Type = "Puzzle"},
    {Island = "Prison", Name = "Mysterious Key", Type = "Puzzle"},
    {Island = "Prison", Name = "Awakened Warden", Type = "Boss", Target = "Warden"},
    -- Colosseum
    {Island = "Colosseum", Name = "Gladiatorial Combat", Type = "Mob"},
    {Island = "Colosseum", Name = "Previous Champions", Type = "Puzzle"},
    {Island = "Colosseum", Name = "Crowded Colosseum", Type = "Mob"},
    -- Magma Village
    {Island = "Magma Village", Name = "Magma Nest", Type = "Puzzle"},
    {Island = "Magma Village", Name = "Magma Ore Extraction", Type = "Puzzle"},
    {Island = "Magma Village", Name = "Awakened Magma General", Type = "Boss", Target = "Magma Admiral"},
    -- Underwater City
    {Island = "Underwater City", Name = "Ride the Bubble", Type = "Puzzle"},
    {Island = "Underwater City", Name = "Scattered Light", Type = "Puzzle"},
    {Island = "Underwater City", Name = "Awakened Fishman Lord", Type = "Boss", Target = "Fishman Lord"},
    -- Upper Skylands
    {Island = "Sky Island 2", Name = "The Old Temple", Type = "Puzzle"},
    {Island = "Sky Island 2", Name = "Awakened Sky Warlord", Type = "Boss", Target = "Wysper"},
    {Island = "Sky Island 2", Name = "Awakened Lightning God", Type = "Boss", Target = "Thunder God"},
    -- Fountain City
    {Island = "Fountain City", Name = "Pipe Repairs", Type = "Puzzle"},
    {Island = "Fountain City", Name = "Sewer Gang", Type = "Mob"},
    {Island = "Fountain City", Name = "Awakened Cyborg", Type = "Boss", Target = "Cyborg"},
}

-- Posicoes aproximadas das ilhas (First Sea)
local IslandCFrames = {
    ["Middle Town"] = CFrame.new(0, 10, 0),
    ["Jungle"] = CFrame.new(-1600, 36, 150),
    ["Pirate Village"] = CFrame.new(-1100, 15, 3850),
    ["Desert"] = CFrame.new(1100, 15, 4250),
    ["Frozen Village"] = CFrame.new(1100, 15, -1100),
    ["Marine Fortress"] = CFrame.new(-4500, 100, 4300),
    ["Sky Island 1"] = CFrame.new(-4800, 720, -2600),
    ["Prison"] = CFrame.new(4850, 15, 850),
    ["Colosseum"] = CFrame.new(-1500, 15, -3000),
    ["Magma Village"] = CFrame.new(-5200, 15, 8500),
    ["Underwater City"] = CFrame.new(61160, 15, 1700),
    ["Sky Island 2"] = CFrame.new(-4600, 850, -2100),
    ["Fountain City"] = CFrame.new(5200, 15, 4000),
}

-- ==================== REMOTES ====================
local function FireRemote(...)
    pcall(function()
        ReplicatedStorage.Remotes.CommF_:InvokeServer(...)
    end)
end

-- ==================== TWEEN ====================
local TweenConn
local function StopTween()
    if TweenConn then TweenConn:Disconnect() TweenConn = nil end
    if HRP then
        pcall(function()
            HRP.Anchored = false
            HRP.AssemblyLinearVelocity = Vector3.zero
        end)
    end
end

local function TweenTo(cf, speed)
    speed = speed or CFG.TweenSpeed
    if not HRP then return end
    StopTween()
    local dist = (HRP.Position - cf.Position).Magnitude
    if dist < 3 then HRP.CFrame = cf return end
    local t = math.clamp(dist / speed, 0.1, 8)
    local tw = TweenService:Create(HRP, TweenInfo.new(t, Enum.EasingStyle.Linear), {CFrame = cf})
    HRP.Anchored = true
    tw:Play()
    TweenConn = tw.Completed:Connect(function()
        if HRP then HRP.Anchored = false end
        TweenConn = nil
    end)
end

-- ==================== FAST ATTACK ====================
local AttackConn
local function StartFastAttack()
    if AttackConn then return end
    AttackConn = RunService.Heartbeat:Connect(function()
        if not CFG.FastAttack then return end
        pcall(function()
            local tool = Character and Character:FindFirstChildOfClass("Tool")
            if tool then tool:Activate() end
        end)
    end)
end
local function StopFastAttack()
    if AttackConn then AttackConn:Disconnect() AttackConn = nil end
end

-- ==================== BRING ====================
local function BringMobs(radius, count)
    if not CFG.BringMob or not HRP then return end
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return end
    local n = 0
    for _, mob in ipairs(enemies:GetChildren()) do
        if n >= (count or 8) then break end
        local mhrp = mob:FindFirstChild("HumanoidRootPart")
        local hum = mob:FindFirstChild("Humanoid")
        if mhrp and hum and hum.Health > 0 then
            if (mhrp.Position - HRP.Position).Magnitude <= (radius or 350) then
                pcall(function()
                    mhrp.CFrame = HRP.CFrame * CFrame.new(0, 0, -5)
                    mhrp.AssemblyLinearVelocity = Vector3.zero
                end)
                n = n + 1
            end
        end
    end
end

-- ==================== EQUIP ====================
local function EquipWeapon(wt)
    wt = wt or CFG.SelectedWeapon
    pcall(function()
        for _, tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if tool:IsA("Tool") then
                local n = tool.Name:lower()
                if wt == "Melee" and (n:find("combat") or n:find("black leg") or n:find("electro") or n:find("fishman") or n:find("dragon") or n:find("superhuman") or n:find("death step") or n:find("sharkman") or n:find("electric claw") or n:find("godhuman") or n:find("sanguine")) then
                    Humanoid:EquipTool(tool) return
                elseif wt == "Sword" and (n:find("sword") or n:find("katana") or n:find("cutlass") or n:find("trident") or n:find("dual") or n:find("tushita") or n:find("yama") or n:find("shisui")) then
                    Humanoid:EquipTool(tool) return
                elseif wt == "Gun" and (n:find("gun") or n:find("rifle") or n:find("cannon") or n:find("kabucha")) then
                    Humanoid:EquipTool(tool) return
                elseif wt == "Fruit" and (tool:GetAttribute("OriginalName") or n:find("fruit")) then
                    Humanoid:EquipTool(tool) return
                end
            end
        end
    end)
end

-- ==================== QUEST ====================
local QuestTable = {
    {Level=1, Name="Bandit", Quest="BanditQuest1"},
    {Level=10, Name="Monkey", Quest="JungleQuest"},
    {Level=15, Name="Gorilla", Quest="JungleQuest"},
    {Level=30, Name="Pirate", Quest="BuggyQuest1"},
    {Level=40, Name="Brute", Quest="BuggyQuest1"},
    {Level=60, Name="Desert Bandit", Quest="DesertQuest"},
    {Level=90, Name="Snow Bandit", Quest="SnowQuest"},
    {Level=100, Name="Snowman", Quest="SnowQuest"},
    {Level=120, Name="Chief Petty Officer", Quest="MarineQuest2"},
    {Level=150, Name="Sky Bandit", Quest="SkyQuest"},
    {Level=175, Name="Dark Master", Quest="SkyQuest"},
    {Level=190, Name="Prisoner", Quest="PrisonerQuest"},
    {Level=250, Name="Toga Warrior", Quest="ColosseumQuest"},
    {Level=300, Name="Military Soldier", Quest="MagmaQuest"},
    {Level=375, Name="Fishman Warrior", Quest="FishmanQuest"},
    {Level=450, Name="God's Guard", Quest="SkyExp1Quest"},
    {Level=525, Name="Shanda", Quest="SkyExp2Quest"},
    {Level=625, Name="Royal Soldier", Quest="FountainQuest"},
    {Level=700, Name="Raider", Quest="Area1Quest"},
    {Level=875, Name="Swan Pirate", Quest="Area2Quest"},
    {Level=1000, Name="Factory Staff", Quest="FactoryQuest"},
    {Level=1100, Name="Marine Captain", Quest="MarineQuest3"},
    {Level=1250, Name="Zombie", Quest="ZombieQuest"},
    {Level=1350, Name="Vampire", Quest="VampireQuest"},
    {Level=1500, Name="Snow Trooper", Quest="SnowQuest2"},
    {Level=1600, Name="Arctic Warrior", Quest="SnowQuest2"},
    {Level=1750, Name="Lab Subordinate", Quest="IceQuest"},
    {Level=1900, Name="Horned Warrior", Quest="FireQuest"},
    {Level=2000, Name="Magma Ninja", Quest="FireQuest"},
    {Level=2100, Name="Pirate Millionaire", Quest="PiratePortQuest"},
    {Level=2300, Name="Pistol Billionaire", Quest="PiratePortQuest"},
    {Level=2400, Name="Dragon Crew Warrior", Quest="DragonCrewQuest"},
    {Level=2500, Name="Dragon Crew Archer", Quest="DragonCrewQuest"},
    {Level=2600, Name="Female Islander", Quest="IslandQuest"},
}

local function GetLevel()
    local lv = 1
    pcall(function() lv = LocalPlayer.Data.Level.Value end)
    return lv
end

local function GetQuestData()
    local lv = GetLevel()
    local sel = QuestTable[1]
    for _, q in ipairs(QuestTable) do
        if lv >= q.Level then sel = q else break end
    end
    return sel
end

local function GetNearestEnemy(nameFilter)
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return nil end
    local closest, dist = nil, math.huge
    for _, mob in ipairs(enemies:GetChildren()) do
        local mhrp = mob:FindFirstChild("HumanoidRootPart")
        local hum = mob:FindFirstChild("Humanoid")
        if mhrp and hum and hum.Health > 0 then
            if not nameFilter or mob.Name:find(nameFilter) then
                local d = (mhrp.Position - HRP.Position).Magnitude
                if d < dist then closest = mob dist = d end
            end
        end
    end
    return closest
end

-- ==================== AUTO FARM ====================
local FarmThread
local function StartAutoFarm()
    if FarmThread then return end
    FarmThread = task.spawn(function()
        while CFG.AutoFarmLevel do
            pcall(function()
                local quest = GetQuestData()
                if not quest then task.wait(1) return end
                FireRemote("StartQuest", quest.Quest, 1)
                EquipWeapon(CFG.SelectedWeapon)
                local target = GetNearestEnemy(quest.Name)
                if target and target:FindFirstChild("HumanoidRootPart") then
                    TweenTo(target.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4), CFG.TweenSpeed)
                    if CFG.BringMob then BringMobs(350, 8) end
                    if CFG.FastAttack then StartFastAttack() end
                else
                    task.wait(0.5)
                end
            end)
            task.wait(0.15)
        end
        StopTween()
        StopFastAttack()
        FarmThread = nil
    end)
end

local function StopAutoFarm()
    CFG.AutoFarmLevel = false
    StopTween()
    StopFastAttack()
end

-- ==================== EXTRA FARM LOOPS ====================
local function CollectChests()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if not CFG.AutoChest then break end
        if obj:IsA("Model") or obj:IsA("BasePart") or obj:IsA("MeshPart") then
            local n = obj.Name:lower()
            if n:find("chest") then
                local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
                if part then
                    TweenTo(part.CFrame, CFG.TweenSpeed)
                    task.wait(0.3)
                    pcall(function()
                        firetouchinterest(HRP, part, 0)
                        firetouchinterest(HRP, part, 1)
                    end)
                    for _, p in ipairs(obj:GetDescendants()) do
                        if p:IsA("ProximityPrompt") then
                            pcall(function() fireproximityprompt(p) end)
                        end
                    end
                end
            end
        end
    end
end

local function CollectBerries()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if not CFG.AutoBerry then break end
        local n = obj.Name:lower()
        if n:find("berry") or n:find("fruit") then
            local part = obj:IsA("BasePart") and obj or (obj:IsA("Model") and obj:FindFirstChildWhichIsA("BasePart"))
            if part and HRP then
                local d = (part.Position - HRP.Position).Magnitude
                if d < 3000 then
                    TweenTo(part.CFrame, CFG.TweenSpeed)
                    task.wait(0.25)
                    pcall(function()
                        firetouchinterest(HRP, part, 0)
                        firetouchinterest(HRP, part, 1)
                    end)
                end
            end
        end
    end
end

local BoneIslands = {
    CFrame.new(-9500, 15, 5500), -- Castle / Bone area 3rd sea-ish
    CFrame.new(-9650, 15, 5700),
}

local function FarmBones()
    EquipWeapon(CFG.SelectedWeapon)
    if CFG.FastAttack then StartFastAttack() end
    local target = GetNearestEnemy("Skeleton") or GetNearestEnemy("Bone") or GetNearestEnemy(nil)
    if target and target:FindFirstChild("HumanoidRootPart") then
        TweenTo(target.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4), CFG.TweenSpeed)
        if CFG.BringMob then BringMobs(350, 8) end
    else
        -- vai para area de bones se nao achar
        if CFG.AutoRandomBone then
            local cf = BoneIslands[math.random(1, #BoneIslands)]
            TweenTo(cf, CFG.TweenSpeed)
        end
    end
end

local MaterialMobs = {
    ["Leather"] = "Bandit",
    ["Scrap Metal"] = "Factory Staff",
    ["Angel Wings"] = "God's Guard",
    ["Fish Tail"] = "Fishman Warrior",
    ["Magma Ore"] = "Military Soldier",
    ["Mystic Droplet"] = "Water Fighter",
    ["Vampire Fang"] = "Vampire",
    ["Gunpowder"] = "Pistol Billionaire",
    ["Mini Tusk"] = "Mythological Pirate",
    ["Conjured Cocoa"] = "Cocoa Warrior",
    ["Demonic Wisp"] = "Demonic Soul",
    ["Dragon Scale"] = "Dragon Crew Warrior",
    ["Meteorite"] = "Forest Pirate",
    ["Bones"] = "Skeleton",
}

local function FarmMaterials()
    local mobName = MaterialMobs[CFG.SelectedMaterial] or "Bandit"
    EquipWeapon(CFG.SelectedWeapon)
    if CFG.FastAttack then StartFastAttack() end
    local target = GetNearestEnemy(mobName)
    if target and target:FindFirstChild("HumanoidRootPart") then
        TweenTo(target.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4), CFG.TweenSpeed)
        if CFG.BringMob then BringMobs(350, 8) end
    end
end

local function FarmBoss()
    if CFG.SelectedBoss == "None" then return end
    EquipWeapon(CFG.SelectedWeapon)
    if CFG.FastAttack then StartFastAttack() end
    local target = GetNearestEnemy(CFG.SelectedBoss)
    if target and target:FindFirstChild("HumanoidRootPart") then
        TweenTo(target.HumanoidRootPart.CFrame * CFrame.new(0, 0, 5), CFG.TweenSpeed)
        if CFG.BringMob then BringMobs(400, 6) end
    end
end

local function FarmNearest()
    EquipWeapon(CFG.SelectedWeapon)
    if CFG.FastAttack then StartFastAttack() end
    local target = GetNearestEnemy(nil)
    if target and target:FindFirstChild("HumanoidRootPart") then
        TweenTo(target.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4), CFG.TweenSpeed)
        if CFG.BringMob then BringMobs(350, 8) end
    end
end

-- Loop secundario para farm extras
task.spawn(function()
    local chestEmpty = 0
    local berryEmpty = 0
    while true do
        pcall(function()
            if CFG.AutoFarmNearest and not CFG.AutoFarmLevel then
                FarmNearest()
            end
            if CFG.AutoBone or CFG.AutoRandomBone then
                FarmBones()
            end
            if CFG.AutoMaterials then
                FarmMaterials()
            end
            if CFG.AutoBoss and CFG.SelectedBoss ~= "None" then
                FarmBoss()
            end
            if CFG.AutoChest then
                CollectChests()
                chestEmpty = chestEmpty + 1
                if CFG.AutoChestHop and chestEmpty >= 15 then
                    chestEmpty = 0
                    HopServer()
                end
            else
                chestEmpty = 0
            end
            if CFG.AutoBerry then
                CollectBerries()
                berryEmpty = berryEmpty + 1
                if CFG.AutoBerryHop and berryEmpty >= 15 then
                    berryEmpty = 0
                    HopServer()
                end
            else
                berryEmpty = 0
            end
        end)
        task.wait(0.35)
    end
end)

-- ==================== HOP ====================
local function HopServer()
    pcall(function()
        local placeId = game.PlaceId
        local servers = {}
        local data = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100"))
        for _, v in ipairs(data.data or {}) do
            if v.playing < v.maxPlayers and v.id ~= game.JobId then
                table.insert(servers, v.id)
            end
        end
        if #servers > 0 then
            TeleportService:TeleportToPlaceInstance(placeId, servers[math.random(1, #servers)], LocalPlayer)
        end
    end)
end

-- ==================== AUTO SECRET QUEST ====================
local SecretThread
local SecretIndex = 1
local SecretDone = {}

local function IsSecretDone(name)
    return SecretDone[name] == true
end

local function MarkSecretDone(name)
    SecretDone[name] = true
end

local function FindNPC(namePart)
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("HumanoidRootPart") then
            if obj.Name:lower():find((namePart or ""):lower()) then
                return obj
            end
        end
        if obj:IsA("ProximityPrompt") and obj.Parent then
            local parent = obj.Parent
            if parent.Name:lower():find((namePart or ""):lower()) then
                return parent
            end
        end
    end
    return nil
end

local function AttackTarget(targetName)
    EquipWeapon(CFG.SelectedWeapon)
    if CFG.FastAttack then StartFastAttack() end
    local t = GetNearestEnemy(targetName)
    if t and t:FindFirstChild("HumanoidRootPart") then
        TweenTo(t.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4), CFG.TweenSpeed)
        if CFG.BringMob then BringMobs(350, 6) end
        return true
    end
    return false
end

local function TryStartSecret(questName)
    -- Tenta iniciar via remote comum
    pcall(function()
        FireRemote("StartQuest", questName, 1)
    end)
    pcall(function()
        FireRemote("SecretQuest", questName)
    end)
    pcall(function()
        FireRemote("IslandSecret", questName)
    end)
end

local function ProcessSecretQuest(quest)
    if IsSecretDone(quest.Name) then return true end

    -- Vai para a ilha
    local cf = IslandCFrames[quest.Island]
    if cf and HRP then
        local dist = (HRP.Position - cf.Position).Magnitude
        if dist > 80 then
            TweenTo(cf, CFG.TweenSpeed)
            task.wait(1.5)
        end
    end

    TryStartSecret(quest.Name)

    if quest.Type == "Boss" or quest.Type == "Mob" then
        local target = quest.Target or quest.Name
        local found = AttackTarget(target)
        if not found then
            -- Tenta qualquer inimigo na area
            local any = GetNearestEnemy(nil)
            if any and any:FindFirstChild("HumanoidRootPart") then
                TweenTo(any.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4), CFG.TweenSpeed)
                if CFG.BringMob then BringMobs(350, 6) end
                if CFG.FastAttack then StartFastAttack() end
            end
        end
        -- Marca parcialmente (bosses despertados sao timed)
        task.wait(2)
        return false
    elseif quest.Type == "Puzzle" then
        -- Puzzles: tenta interagir com prompts proximos e NPCs
        pcall(function()
            for _, prompt in ipairs(workspace:GetDescendants()) do
                if prompt:IsA("ProximityPrompt") and prompt.Enabled then
                    local p = prompt.Parent
                    if p and p:IsA("BasePart") then
                        local d = (p.Position - HRP.Position).Magnitude
                        if d < 60 then
                            TweenTo(p.CFrame * CFrame.new(0, 3, 0), CFG.TweenSpeed)
                            task.wait(0.4)
                            pcall(function() fireproximityprompt(prompt) end)
                        end
                    end
                end
            end
        end)
        -- Tenta falar com NPC da ilha
        local npc = FindNPC("Quest") or FindNPC("Adventurer") or FindNPC("Captain") or FindNPC("Merchant")
        if npc and npc:FindFirstChild("HumanoidRootPart") then
            TweenTo(npc.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3), CFG.TweenSpeed)
            task.wait(0.5)
            pcall(function()
                FireRemote("TalkNPC", npc.Name)
            end)
        end
        task.wait(1.5)
        -- Nao marca puzzle como done automaticamente (precisa verificar progresso real)
        return false
    end
    return false
end

local function StartAutoSecret()
    if SecretThread then return end
    SecretThread = task.spawn(function()
        SecretIndex = 1
        local stuckCount = 0
        local lastIndex = 0

        while CFG.SecretQuest do
            pcall(function()
                -- Pula quests ja concluidas
                while SecretIndex <= #SecretQuests and IsSecretDone(SecretQuests[SecretIndex].Name) do
                    SecretIndex = SecretIndex + 1
                end

                if SecretIndex > #SecretQuests then
                    -- Todas tentadas: tenta Finale ou reinicia / hop
                    if CFG.SecretQuestHop then
                        HopServer()
                        return
                    end
                    SecretIndex = 1
                    task.wait(3)
                    return
                end

                local quest = SecretQuests[SecretIndex]
                ProcessSecretQuest(quest)

                if SecretIndex == lastIndex then
                    stuckCount = stuckCount + 1
                else
                    stuckCount = 0
                    lastIndex = SecretIndex
                end

                -- Avanca apos algumas tentativas na mesma quest
                if stuckCount >= 8 then
                    -- Nao forca done, so avanca para nao travar
                    SecretIndex = SecretIndex + 1
                    stuckCount = 0
                    if CFG.SecretQuestHop and SecretIndex % 5 == 0 then
                        -- Hop periodico se estiver travando em bosses timed
                        HopServer()
                        return
                    end
                end
            end)
            task.wait(0.8)
        end

        StopTween()
        StopFastAttack()
        SecretThread = nil
    end)
end

local function StopAutoSecret()
    CFG.SecretQuest = false
    StopTween()
    StopFastAttack()
end

-- Anti AFK
LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

-- ==================== ESP / TRAVEL / PVP / SEA EVENT (novo) ====================
CFG.SelectedSeaEvent = CFG.SelectedSeaEvent or "Sea Beast"
CFG.SeaWeapon = CFG.SeaWeapon or "Melee"
CFG.SeaZone = CFG.SeaZone or "Zone 5"
CFG.SeaSkillKeys = CFG.SeaSkillKeys or { Z = false, X = false, C = false, V = false, F = false }

local function Notify(title, desc, dur)
    pcall(function() Library:Notify({ Title = title, Description = desc, Duration = dur or 3 }) end)
end

-- repete uma função enquanto CFG[flagKey] estiver ligado
local function LoopWhile(flagKey, interval, fn)
    task.spawn(function()
        while CFG[flagKey] do
            pcall(fn)
            task.wait(interval)
        end
    end)
end

-- guarda só o valor do toggle em CFG[key] (controles que ainda não têm lógica própria)
local function Flag(key)
    return function(v) CFG[key] = v end
end

local function GetLocations()
    local wo = workspace:FindFirstChild("_WorldOrigin")
    return wo and wo:FindFirstChild("Locations")
end

local function PartPos(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst.Position end
    local ok, p = pcall(function() return inst:GetPivot().Position end)
    return ok and p or nil
end

-- ---------- ESP ----------
local ESP = { on = {}, objs = {}, color = Color3.fromRGB(255, 255, 255) }
local ESPColors = {
    White = Color3.fromRGB(255, 255, 255), Red = Color3.fromRGB(255, 70, 70),
    Green = Color3.fromRGB(80, 255, 120), Blue = Color3.fromRGB(80, 140, 255),
    Yellow = Color3.fromRGB(255, 220, 60), Cyan = Color3.fromRGB(60, 235, 255),
    Magenta = Color3.fromRGB(255, 90, 220), Orange = Color3.fromRGB(255, 150, 50),
}

local espGui = Instance.new("Folder")
espGui.Name = "NextorESP"
do
    local ok = pcall(function() espGui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
    if not ok or not espGui.Parent then espGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
end

local function EspRoot(inst)
    if inst:IsA("BasePart") then return inst end
    return inst:FindFirstChild("HumanoidRootPart") or inst:FindFirstChild("Handle")
        or inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)
end

local PvP = { idx = 0, target = nil }

local EspFinders = {}
EspFinders.Players = function()
    local out = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            table.insert(out, { inst = p.Character, label = p.DisplayName, hl = true })
        end
    end
    return out
end
EspFinders.Chests = function()
    local out = {}
    local function add(o)
        if (o:IsA("Model") or o:IsA("BasePart")) and o.Name:lower():find("chest") then
            table.insert(out, { inst = o, label = "Chest", hl = true })
        end
    end
    for _, o in ipairs(workspace:GetChildren()) do add(o) end
    local cm = workspace:FindFirstChild("ChestModels")
    if cm then for _, o in ipairs(cm:GetChildren()) do add(o) end end
    return out
end
EspFinders.Fruits = function()
    local out = {}
    for _, o in ipairs(workspace:GetChildren()) do
        if (o:IsA("Tool") or o:IsA("Model")) and o.Name:find("Fruit") and o:FindFirstChild("Handle") then
            table.insert(out, { inst = o, label = o.Name, hl = true })
        end
    end
    return out
end
EspFinders.Flowers = function()
    local out = {}
    for name, label in pairs({ Flower1 = "Blue Flower", Flower2 = "Red Flower" }) do
        local o = workspace:FindFirstChild(name)
        if o then table.insert(out, { inst = o, label = label, hl = true }) end
    end
    return out
end
EspFinders.Islands = function()
    local out = {}
    local locs = GetLocations()
    if locs then
        for _, o in ipairs(locs:GetChildren()) do
            table.insert(out, { inst = o, label = o.Name, hl = false })
        end
    end
    return out
end
EspFinders.NPCs = function()
    local out = {}
    local npcs = workspace:FindFirstChild("NPCs")
    if npcs then
        for _, o in ipairs(npcs:GetChildren()) do
            table.insert(out, { inst = o, label = o.Name, hl = false })
        end
    end
    return out
end
EspFinders.Boats = function()
    local out = {}
    local boats = workspace:FindFirstChild("Boats")
    if boats then
        for _, o in ipairs(boats:GetChildren()) do
            table.insert(out, { inst = o, label = o.Name, hl = true })
        end
    end
    return out
end
EspFinders.SeaMonsters = function()
    local out = {}
    local function add(o)
        local n = o.Name:lower()
        if n:find("seabeast") or n:find("sea beast") or n:find("terror") or n:find("piranha")
            or n:find("leviathan") or n:find("shark") then
            if o:IsA("Model") then table.insert(out, { inst = o, label = o.Name, hl = true }) end
        end
    end
    local sb = workspace:FindFirstChild("SeaBeasts")
    if sb then for _, o in ipairs(sb:GetChildren()) do add(o) end end
    local en = workspace:FindFirstChild("Enemies")
    if en then for _, o in ipairs(en:GetChildren()) do add(o) end end
    return out
end
EspFinders.Target = function()
    local out = {}
    local c = PvP.target and PvP.target.Character
    if c and c:FindFirstChild("HumanoidRootPart") then
        table.insert(out, { inst = c, label = "TARGET: " .. PvP.target.DisplayName, hl = true })
    end
    return out
end

local function EspUpdate()
    for cat, finder in pairs(EspFinders) do
        local objs = ESP.objs[cat]
        if not objs then objs = {} ESP.objs[cat] = objs end
        local seen = {}
        if ESP.on[cat] then
            local ok, list = pcall(finder)
            if ok and list then
                for _, t in ipairs(list) do
                    seen[t.inst] = true
                    local e = objs[t.inst]
                    if not e then
                        local root = EspRoot(t.inst)
                        if root then
                            e = { root = root, text = t.label }
                            if t.hl then
                                local h = Instance.new("Highlight")
                                h.Adornee = t.inst
                                h.FillTransparency = 0.8
                                h.OutlineTransparency = 0
                                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                h.Parent = espGui
                                e.hl = h
                            end
                            local b = Instance.new("BillboardGui")
                            b.Adornee = root
                            b.AlwaysOnTop = true
                            b.Size = UDim2.fromOffset(160, 22)
                            b.StudsOffset = Vector3.new(0, 3, 0)
                            b.Parent = espGui
                            local l = Instance.new("TextLabel")
                            l.Size = UDim2.fromScale(1, 1)
                            l.BackgroundTransparency = 1
                            l.Font = Enum.Font.GothamBold
                            l.TextSize = 12
                            l.TextStrokeTransparency = 0.4
                            l.Parent = b
                            e.bb, e.label = b, l
                            objs[t.inst] = e
                        end
                    end
                    if e and e.label then
                        local d = HRP and (e.root.Position - HRP.Position).Magnitude or 0
                        e.label.Text = e.text .. " [" .. math.floor(d) .. "m]"
                        e.label.TextColor3 = ESP.color
                        if e.hl then
                            e.hl.FillColor = ESP.color
                            e.hl.OutlineColor = ESP.color
                        end
                    end
                end
            end
        end
        for inst, e in pairs(objs) do
            if not seen[inst] or not inst.Parent then
                if e.hl then e.hl:Destroy() end
                if e.bb then e.bb:Destroy() end
                objs[inst] = nil
            end
        end
    end
end

local function EspSet(cat, v)
    ESP.on[cat] = v and true or false
    pcall(EspUpdate)
end

task.spawn(function()
    while task.wait(1) do pcall(EspUpdate) end
end)

-- ---------- TRAVEL ----------
local TravelIslandNames = {}
do
    local locs = GetLocations()
    if locs then
        for _, o in ipairs(locs:GetChildren()) do table.insert(TravelIslandNames, o.Name) end
    end
    if #TravelIslandNames == 0 then
        for name in pairs(IslandCFrames) do table.insert(TravelIslandNames, name) end
    end
    table.sort(TravelIslandNames)
    if #TravelIslandNames == 0 then TravelIslandNames = { "None" } end
end

local TravelNPCNames = {}
do
    local npcs = workspace:FindFirstChild("NPCs")
    if npcs then
        for _, o in ipairs(npcs:GetChildren()) do table.insert(TravelNPCNames, o.Name) end
    end
    table.sort(TravelNPCNames)
    if #TravelNPCNames == 0 then TravelNPCNames = { "None" } end
end

CFG.SelectedIsland = CFG.SelectedIsland or TravelIslandNames[1]
CFG.SelectedNPC = CFG.SelectedNPC or TravelNPCNames[1]

local function IslandCF(name)
    local locs = GetLocations()
    local p = PartPos(locs and locs:FindFirstChild(name))
    if p then return CFrame.new(p + Vector3.new(0, 80, 0)) end
    return IslandCFrames[name]
end

local function GoToIsland(name, instant)
    local cf = IslandCF(name)
    if not cf then
        Notify("Travel", "Island not found: " .. tostring(name), 3)
        return
    end
    if instant then
        StopTween()
        if HRP then HRP.CFrame = cf end
    else
        TweenTo(cf, CFG.TweenSpeed)
    end
end

local function GoToNPC(name)
    local npcs = workspace:FindFirstChild("NPCs")
    local p = PartPos(npcs and npcs:FindFirstChild(name))
    if not p then
        Notify("Travel", "NPC not found: " .. tostring(name), 3)
        return
    end
    TweenTo(CFrame.new(p + Vector3.new(0, 3, 0)), CFG.TweenSpeed)
end

-- ---------- EVENTO DE NATAL ----------
-- Os nomes dos objetos do evento dentro do jogo não são públicos, então as funções
-- procuram por palavras-chave no nome (gift, present, candy, elf, krampus, santa...).
-- Use "Scan Event Objects" na aba Event para ver no console o que existe de verdade.
local SeasonEvents = {
    Christmas = {
        island = { "north pole", "northpole", "christmas", "bloxmas", "xmas" },
        items = { "gift", "present", "gift box", "wrapped" },
        candy = { "candy", "christmas candy" },
        mobs = { "elf", "krampus", "runaway", "present goon", "goon" },
        npcs = { "santa", "elf", "tree elf" },
        tree = { "christmas tree", "xmas tree", "tree" },
        chimney = { "chimney", "fireplace", "chamine" },
        stocking = { "stocking", "christmas stocking" },
        ornament = { "ornament", "christmas ornament" },
        portal = { "krampus portal", "portal" },
    },
}
CFG.SeasonEvent = "Christmas"

local function EventPresent(name)
    local locs = GetLocations()
    return locs ~= nil and locs:FindFirstChild(name) ~= nil
end

local function NameHas(name, keys)
    local n = string.lower(name)
    for _, k in ipairs(keys) do
        if string.find(n, k, 1, true) then return true end
    end
    return false
end

-- anda até o ponto e espera chegar (ou o tempo acabar)
local function TweenAndWait(cf, timeout)
    TweenTo(cf, CFG.TweenSpeed)
    local t0 = tick()
    while HRP and (HRP.Position - cf.Position).Magnitude > 8 and tick() - t0 < (timeout or 10) do
        task.wait(0.1)
    end
end

-- procura objetos pelo nome em todo o mapa (com cache de 6s, porque varrer o mapa é pesado)
local ItemScanCache = {}
local function ScanEventItems(keys)
    local ck = table.concat(keys, "|")
    local c = ItemScanCache[ck]
    if c and tick() - c.at < 6 then return c.list end
    local out = {}
    if #keys > 0 then
        local mine = LocalPlayer.Character
        for _, o in ipairs(workspace:GetDescendants()) do
            if (o:IsA("BasePart") or o:IsA("Model") or o:IsA("Tool")) and NameHas(o.Name, keys) then
                local p = o.Parent
                local inner = p and p ~= workspace and NameHas(p.Name, keys)
                if not inner and not (mine and o:IsDescendantOf(mine)) then
                    table.insert(out, o)
                    if #out >= 60 then break end
                end
            end
        end
    end
    ItemScanCache[ck] = { at = tick(), list = out }
    return out
end

local EventVisited = setmetatable({}, { __mode = "k" })

local function CollectEventItem(o)
    local part = o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart", true)
    if not part or not part.Parent or not HRP then return end
    TweenAndWait(part.CFrame, 12)
    pcall(function()
        firetouchinterest(HRP, part, 0)
        firetouchinterest(HRP, part, 1)
    end)
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("ProximityPrompt") then pcall(fireproximityprompt, d) end
    end
end

-- liga um loop que coleta tudo que combinar com as palavras-chave
local function EventCollectLoop(flagKey, keysFn)
    LoopWhile(flagKey, 1, function()
        for _, o in ipairs(ScanEventItems(keysFn())) do
            if not CFG[flagKey] then break end
            local seen = EventVisited[o]
            if o.Parent and (not seen or tick() - seen > 20) then
                EventVisited[o] = tick()
                CollectEventItem(o)
                task.wait(0.2)
            end
        end
    end)
end

local function FindEventIslandCF(keys)
    local locs = GetLocations()
    if locs then
        for _, o in ipairs(locs:GetChildren()) do
            if NameHas(o.Name, keys) then
                local p = PartPos(o)
                if p then return CFrame.new(p + Vector3.new(0, 80, 0)), o.Name end
            end
        end
    end
    return nil
end

local function GoEventIsland(keys)
    local cf, name = FindEventIslandCF(keys)
    if cf then
        TweenTo(cf, CFG.TweenSpeed)
        return true
    end
    Notify("Event", "North Pole not found. Is the event active on this server?", 4)
    return false
end

local function FindEventMob(keys)
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies or not HRP then return nil end
    local best, bestD
    for _, mob in ipairs(enemies:GetChildren()) do
        local r = mob:FindFirstChild("HumanoidRootPart")
        local h = mob:FindFirstChildOfClass("Humanoid")
        if r and h and h.Health > 0 and NameHas(mob.Name, keys) then
            local d = (r.Position - HRP.Position).Magnitude
            if not bestD or d < bestD then best, bestD = mob, d end
        end
    end
    return best
end

-- um passo de farm: ataca o mob do evento, ou vai para a ilha do evento se não achar nenhum
local function FarmEventMobs(mobKeys, islandKeys)
    EquipWeapon(CFG.SelectedWeapon)
    if CFG.FastAttack then StartFastAttack() end
    local mob = FindEventMob(mobKeys)
    if mob then
        TweenTo(mob.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4), CFG.TweenSpeed)
        if CFG.BringMob then BringMobs(350, 6) end
        return
    end
    local cf = FindEventIslandCF(islandKeys)
    if cf and HRP and (HRP.Position - cf.Position).Magnitude > 150 then
        TweenTo(cf, CFG.TweenSpeed)
    end
end

-- ---------- LOGICAS NATAL 2026 ----------
local function InteractNearbyPrompts(radius)
    radius = radius or 25
    if not HRP then return end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            local part = d.Parent
            if part and part:IsA("BasePart") then
                if (part.Position - HRP.Position).Magnitude <= radius then
                    pcall(function() fireproximityprompt(d) end)
                end
            end
        end
    end
end

local function TalkToNPC(nameKeys)
    local npc = nil
    for _, key in ipairs(nameKeys) do
        npc = FindNPC(key)
        if npc then break end
    end
    if not npc then
        for _, o in ipairs(workspace:GetDescendants()) do
            if o:IsA("Model") and o:FindFirstChild("HumanoidRootPart") and NameHas(o.Name, nameKeys) then
                npc = o
                break
            end
        end
    end
    if npc and npc:FindFirstChild("HumanoidRootPart") then
        TweenAndWait(npc.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3), 10)
        InteractNearbyPrompts(15)
        pcall(function() FireRemote("TalkNPC", npc.Name) end)
        return true
    end
    return false
end

-- Entrega de presentes: pega gift do Santa e desce chamine
local function DeliverPresentsStep()
    -- 1) tenta pegar presentes do Santa
    TalkToNPC({ "santa", "santa claus" })
    pcall(function() FireRemote("Christmas", "GetGifts") end)
    pcall(function() FireRemote("Event", "Christmas", "GetGifts") end)

    -- 2) procura chimney e entra
    local chimneys = ScanEventItems(SeasonEvents.Christmas.chimney)
    if #chimneys == 0 then
        -- fallback: procura parts com nome chimney
        for _, o in ipairs(workspace:GetDescendants()) do
            if o:IsA("BasePart") and NameHas(o.Name, SeasonEvents.Christmas.chimney) then
                table.insert(chimneys, o)
                if #chimneys >= 10 then break end
            end
        end
    end

    if #chimneys > 0 then
        local ch = chimneys[math.random(1, #chimneys)]
        local part = ch:IsA("BasePart") and ch or ch:FindFirstChildWhichIsA("BasePart", true)
        if part then
            -- sobe no telhado / chamine
            TweenAndWait(part.CFrame * CFrame.new(0, 6, 0), 12)
            task.wait(0.3)
            -- desce
            if HRP then
                HRP.CFrame = part.CFrame * CFrame.new(0, -5, 0)
            end
            task.wait(0.5)
            InteractNearbyPrompts(20)
            pcall(function() FireRemote("Christmas", "Deliver") end)
            pcall(function() FireRemote("Event", "DeliverGift") end)
            task.wait(0.8)
            -- sobe de volta
            if part and HRP then
                TweenAndWait(part.CFrame * CFrame.new(0, 8, 0), 8)
            end
        end
    else
        -- se nao achou chimney, vai pro north pole
        GoEventIsland(SeasonEvents.Christmas.island)
    end
end

-- Quebra gift boxes (sai elf/goon + ornaments/stockings)
local function BreakGiftBoxesStep()
    EquipWeapon(CFG.SelectedWeapon)
    if CFG.FastAttack then StartFastAttack() end
    local boxes = ScanEventItems(SeasonEvents.Christmas.items)
    for _, o in ipairs(boxes) do
        if not (CFG.XmasBreakBoxes or CFG.XmasStockings or CFG.XmasOrnaments) then break end
        local part = o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart", true)
        if part and part.Parent then
            TweenAndWait(part.CFrame * CFrame.new(0, 2, 3), 10)
            -- ataca / toca
            pcall(function()
                firetouchinterest(HRP, part, 0)
                firetouchinterest(HRP, part, 1)
            end)
            InteractNearbyPrompts(12)
            -- se spawnar mob, mata
            local mob = FindEventMob({ "elf", "goon", "runaway", "present" })
            if mob and mob:FindFirstChild("HumanoidRootPart") then
                TweenTo(mob.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4), CFG.TweenSpeed)
                if CFG.BringMob then BringMobs(200, 4) end
                task.wait(1)
            end
            task.wait(0.3)
        end
    end
    -- coleta stockings / ornaments no chao
    for _, keys in ipairs({ SeasonEvents.Christmas.stocking, SeasonEvents.Christmas.ornament }) do
        for _, o in ipairs(ScanEventItems(keys)) do
            CollectEventItem(o)
        end
    end
end

-- Abre portal do Krampus (Tree Elf: 10 stockings + 30 ornaments)
local function OpenKrampusPortalStep()
    -- tenta entregar itens ao Tree Elf
    local ok = TalkToNPC({ "tree elf", "elf" })
    pcall(function() FireRemote("Christmas", "OpenPortal") end)
    pcall(function() FireRemote("Event", "KrampusPortal") end)
    pcall(function() FireRemote("StartQuest", "Krampus", 1) end)
    if not ok then
        -- perto da arvore
        local tree = ScanEventItems(SeasonEvents.Christmas.tree)[1]
        local p = PartPos(tree)
        if p then
            TweenAndWait(CFrame.new(p + Vector3.new(0, 3, 6)), 10)
            InteractNearbyPrompts(20)
        else
            GoEventIsland(SeasonEvents.Christmas.island)
        end
    end
end

-- Free fruit: fica na arvore (presente gigante a cada hora 25-27 dez)
local function StayTreeFreeFruitStep()
    local tree = ScanEventItems(SeasonEvents.Christmas.tree)[1]
    local p = PartPos(tree)
    local cf
    if p then
        cf = CFrame.new(p + Vector3.new(0, 6, 8))
    else
        cf = FindEventIslandCF(SeasonEvents.Christmas.island)
    end
    if cf and HRP then
        if (HRP.Position - cf.Position).Magnitude > 40 then
            TweenTo(cf, CFG.TweenSpeed)
        end
        -- coleta presente gigante se aparecer
        for _, o in ipairs(ScanEventItems({ "giant gift", "giant present", "free fruit", "big gift" })) do
            CollectEventItem(o)
        end
        InteractNearbyPrompts(25)
    end
end

local function EventSet(field)
    local set = SeasonEvents[CFG.SeasonEvent] or SeasonEvents.Christmas
    return set[field] or {}
end

local function EventItemKeys()
    local keys = {}
    for _, k in ipairs(EventSet("items")) do table.insert(keys, k) end
    for _, k in ipairs(EventSet("candy")) do table.insert(keys, k) end
    return keys
end

EspFinders.EventItems = function()
    local out = {}
    for _, o in ipairs(ScanEventItems(EventItemKeys())) do
        table.insert(out, { inst = o, label = o.Name, hl = true })
    end
    return out
end

-- lista no console tudo que parece ser de evento (para ajustar as palavras-chave)
local function ScanEventObjects()
    local keys = { "christmas", "xmas", "north pole", "santa", "krampus", "elf", "gift", "present", "candy", "event" }
    local lines = {}
    local function add(o)
        if #lines < 80 then table.insert(lines, o.ClassName .. "  " .. o:GetFullName()) end
    end
    local locs = GetLocations()
    if locs then for _, o in ipairs(locs:GetChildren()) do if NameHas(o.Name, keys) then add(o) end end end
    local npcs = workspace:FindFirstChild("NPCs")
    if npcs then for _, o in ipairs(npcs:GetChildren()) do if NameHas(o.Name, keys) then add(o) end end end
    local en = workspace:FindFirstChild("Enemies")
    if en then for _, o in ipairs(en:GetChildren()) do if NameHas(o.Name, keys) then add(o) end end end
    for _, o in ipairs(workspace:GetDescendants()) do
        if #lines >= 80 then break end
        if (o:IsA("Model") or o:IsA("BasePart") or o:IsA("Tool")) and NameHas(o.Name, keys) then add(o) end
    end
    print("[Nextor] Event scan: " .. #lines .. " objects")
    for _, l in ipairs(lines) do print("[Nextor]   " .. l) end
    Notify("Event Scan", #lines .. " objects found (see the console)", 5)
end

-- ---------- PVP ----------
local function PvPList()
    local t = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(t, p) end
    end
    table.sort(t, function(a, b) return a.Name < b.Name end)
    return t
end

local function PvPSelect(p)
    PvP.target = p
    pcall(EspUpdate)
    Notify("PvP", "Selected: " .. p.DisplayName .. " (@" .. p.Name .. ")", 3)
end

local function PvPStep(dir)
    local t = PvPList()
    if #t == 0 then
        Notify("PvP", "No other players in the server", 3)
        return
    end
    PvP.idx = math.clamp(PvP.idx, 0, #t)
    if PvP.idx == 0 and dir < 0 then PvP.idx = 1 end
    PvP.idx = ((PvP.idx - 1 + dir) % #t) + 1
    PvPSelect(t[PvP.idx])
end

local function PvPNearest()
    local t = PvPList()
    local best, bestD, bestI
    for i, p in ipairs(t) do
        local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if r and HRP then
            local d = (r.Position - HRP.Position).Magnitude
            if not bestD or d < bestD then best, bestD, bestI = p, d, i end
        end
    end
    if best then
        PvP.idx = bestI
        PvPSelect(best)
    else
        Notify("PvP", "No player found nearby", 3)
    end
end

local function PvPTargetRoot()
    local c = PvP.target and PvP.target.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function SetSpectate(on)
    CFG.Spectate = on
    local cam = workspace.CurrentCamera
    if not on then
        pcall(function() cam.CameraSubject = Humanoid end)
        return
    end
    LoopWhile("Spectate", 0.5, function()
        local c = PvP.target and PvP.target.Character
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        if hum then cam.CameraSubject = hum end
    end)
end

-- ==================== TABS ====================
local TabFarming = Window:AddTab("Farming")
local TabStack = Window:AddTab("Stack Farm")
local TabSecret = Window:AddTab("Secret Quest")
local TabSea = Window:AddTab("Sea Event")
local TabRaid = Window:AddTab("Raid and Fruits")
local TabRace = Window:AddTab("Race V4")
local TabDojo = Window:AddTab("Volcanic and Dojo")
local TabEsp = Window:AddTab("ESP")
local TabEvent = Window:AddTab("Event")
local TabTravel = Window:AddTab("Travel")
local TabPvp = Window:AddTab("PvP")
local TabShop = Window:AddTab("Shop")
local TabStatus = Window:AddTab("Status Server")
local TabHop = Window:AddTab("Hop Server")
local TabSettings = Window:AddTab("Settings Farm")

-- ========== FARMING ==========
do
    local left = TabFarming:AddLeftGroupbox("Auto Farm")
    left:AddDropdown({
        Text = "Select Weapon",
        Default = "Melee",
        List = {"Melee", "Sword", "Gun", "Fruit"},
        Callback = function(v) CFG.SelectedWeapon = v end
    })
    left:AddToggle({
        Text = "Auto Farm Level",
        Default = false,
        Callback = function(v)
            CFG.AutoFarmLevel = v
            if v then StartAutoFarm() else StopAutoFarm() end
        end
    })
    left:AddToggle({
        Text = "Auto Farm Nearest",
        Default = false,
        Callback = function(v) CFG.AutoFarmNearest = v end
    })

    local bone = TabFarming:AddLeftGroupbox("Bone")
    bone:AddToggle({
        Text = "Auto Farm Bone",
        Default = false,
        Callback = function(v) CFG.AutoBone = v end
    })
    bone:AddToggle({
        Text = "Auto Random Bone",
        Default = false,
        Callback = function(v) CFG.AutoRandomBone = v end
    })

    local chestBerry = TabFarming:AddRightGroupbox("Chest / Berry")
    chestBerry:AddToggle({
        Text = "Auto Chest",
        Default = false,
        Callback = function(v) CFG.AutoChest = v end
    })
    chestBerry:AddToggle({
        Text = "Auto Chest Hop",
        Default = false,
        Callback = function(v) CFG.AutoChestHop = v end
    })
    chestBerry:AddToggle({
        Text = "Auto Berry",
        Default = false,
        Callback = function(v) CFG.AutoBerry = v end
    })
    chestBerry:AddToggle({
        Text = "Auto Berry Hop",
        Default = false,
        Callback = function(v) CFG.AutoBerryHop = v end
    })

    local right = TabFarming:AddRightGroupbox("Materials / Boss")
    right:AddToggle({
        Text = "Auto Farm Materials",
        Default = false,
        Callback = function(v) CFG.AutoMaterials = v end
    })
    right:AddDropdown({
        Text = "Select Materials",
        Default = "Leather",
        List = {
            "Leather", "Scrap Metal", "Angel Wings", "Fish Tail",
            "Magma Ore", "Mystic Droplet", "Vampire Fang", "Gunpowder",
            "Mini Tusk", "Conjured Cocoa", "Demonic Wisp", "Dragon Scale",
            "Meteorite", "Bones"
        },
        Callback = function(v) CFG.SelectedMaterial = v end
    })
    right:AddToggle({
        Text = "Auto Farm Boss",
        Default = false,
        Callback = function(v) CFG.AutoBoss = v end
    })
    right:AddDropdown({
        Text = "Select Boss Spawn",
        Default = "None",
        List = {
            "None", "Saber Expert", "The Saw", "Greybeard", "Diamond",
            "Jeremy", "Fajita", "Smoke Admiral", "Awakened Ice Admiral",
            "Tide Keeper", "Stone", "Island Empress", "Kilo Admiral",
            "Captain Elephant", "Beautiful Pirate", "Cake Queen"
        },
        Callback = function(v) CFG.SelectedBoss = v end
    })
    right:AddButton({
        Text = "Refresh Boss Spawn",
        Callback = function()
            pcall(function()
                FireRemote("Cousin", "Buy")
            end)
            Library:Notify("Boss Spawn", "Lista atualizada / tentando spawn", 3)
        end
    })
    right:AddToggle({ Text = "Auto Quest", Default = true, Callback = function() end })
end

-- ========== STACK FARM ==========
do
    local box = TabStack:AddLeftGroupbox("Stack Farm")
    box:AddToggle({ Text = "Enable Stack Farm", Default = false, Callback = function(v) CFG.StackFarm = v end })
    box:AddToggle({ Text = "Stack Bone", Default = false, Callback = function() end })
    box:AddToggle({ Text = "Stack Cake", Default = false, Callback = function() end })
    box:AddToggle({ Text = "Stack Ectoplasm", Default = false, Callback = function() end })

    local bosses = TabStack:AddLeftGroupbox("Bosses")
    bosses:AddToggle({ Text = "Auto Elite Hunter", Default = false, Callback = function() end })
    bosses:AddToggle({ Text = "Auto Elite Hunter Hop", Default = false, Callback = function() end })
    bosses:AddToggle({ Text = "Auto Farm Rip Indra", Default = false, Callback = function() end })
    bosses:AddToggle({ Text = "Auto Farm Rip Indra Hop", Default = false, Callback = function() end })
    bosses:AddToggle({ Text = "Auto Farm Darkbeard", Default = false, Callback = function() end })
    bosses:AddToggle({ Text = "Auto Farm Darkbeard Hop", Default = false, Callback = function() end })
    bosses:AddToggle({ Text = "Cake Prince", Default = false, Callback = function() end })
    bosses:AddToggle({ Text = "Dough King", Default = false, Callback = function() end })
    bosses:AddToggle({ Text = "Tyrant of the Skies", Default = false, Callback = function() end })

    local swords = TabStack:AddRightGroupbox("Swords / Items")
    swords:AddToggle({ Text = "Auto Yama", Default = false, Callback = function() end })
    swords:AddToggle({ Text = "Auto Tushita", Default = false, Callback = function() end })
    swords:AddToggle({ Text = "Auto CDK", Default = false, Callback = function() end })
    swords:AddToggle({ Text = "Auto Buy Legendary Sword", Default = false, Callback = function() end })
    swords:AddToggle({ Text = "Auto TTK", Default = false, Callback = function() end })
    swords:AddToggle({ Text = "Auto Shark Anchor", Default = false, Callback = function() end })
    swords:AddToggle({ Text = "Auto Skull Guitar", Default = false, Callback = function() end })
    swords:AddToggle({ Text = "Auto Farm Materials Skull Guitar", Default = false, Callback = function() end })
end

-- ========== SECRET QUEST ==========
do
    local box = TabSecret:AddLeftGroupbox("Secret Quest")
    box:AddToggle({
        Text = "Auto Secret Quest",
        Default = false,
        Callback = function(v)
            CFG.SecretQuest = v
            if v then
                StartAutoSecret()
            else
                StopAutoSecret()
            end
        end
    })
    box:AddToggle({
        Text = "Auto Secret Quest Hop",
        Default = false,
        Callback = function(v)
            CFG.SecretQuestHop = v
        end
    })
    box:AddLabel("Faz as 39 Island Secrets do First Sea")
    box:AddLabel("Bosses despertados = hop se nao spawnar")
    box:AddLabel("Puzzles: interage com prompts/NPCs")

    local list = TabSecret:AddRightGroupbox("Lista das 39")
    list:AddLabel("Middle Town: Early Access, Lookout, X Marks")
    list:AddLabel("Jungle: Zipline, Thieving Monkey, Gorilla King")
    list:AddLabel("Pirate: Windmill, Tavern Brawl, Chef")
    list:AddLabel("Desert: Hasan, Runes, Prickly Harvest")
    list:AddLabel("Frozen: Ice, Snowman, Yeti")
    list:AddLabel("Marine: Flag, Pirate Raid, Vice Admiral")
    list:AddLabel("Sky Low: Lightning, Treasure, Guest")
    list:AddLabel("Prison: Break, Key, Warden")
    list:AddLabel("Colosseum: Combat, Champions, Crowded")
    list:AddLabel("Magma: Nest, Ore, Magma General")
    list:AddLabel("Underwater: Bubble, Light, Fishman Lord")
    list:AddLabel("Sky Up: Temple, Sky Warlord, Lightning God")
    list:AddLabel("Fountain: Pipes, Sewer Gang, Cyborg")
end

-- ========== SEA EVENT ==========
do
    local box = TabSea:AddLeftGroupbox("Sea Event")
    box:AddToggle({ Text = "Auto Sea Event", Default = false, Callback = function(v) CFG.SeaEvent = v end })
    box:AddDropdown({
        Text = "Select Sea Event",
        Default = CFG.SelectedSeaEvent,
        List = {"Sea Beast", "Terrorshark", "Piranha", "Ship Raid", "Leviathan", "Kitsune Island"},
        Callback = function(v) CFG.SelectedSeaEvent = v end
    })
    box:AddDropdown({
        Text = "Select Weapon",
        Default = CFG.SeaWeapon,
        List = {"Melee", "Sword", "Gun", "Fruit"},
        Callback = function(v) CFG.SeaWeapon = v end
    })
    box:AddDropdown({
        Text = "Select Zone",
        Default = CFG.SeaZone,
        List = {"Zone 1", "Zone 2", "Zone 3", "Zone 4", "Zone 5", "Zone 6"},
        Callback = function(v) CFG.SeaZone = v end
    })
    box:AddDropdown({
        Text = "Select Boat",
        Default = "Pirate",
        List = {"Pirate", "Marine", "Grand Brigade", "Swan Ship", "Beast Hunter", "Dinghy", "The Sentinel"},
        Callback = function(v) CFG.SelectedBoat = v end
    })
    box:AddToggle({ Text = "Auto Spawn Boat", Default = false, Callback = function() end })
    box:AddToggle({ Text = "Attack Sea Beast", Default = false, Callback = function() end })
    box:AddToggle({ Text = "Attack Leviathan", Default = false, Callback = function() end })
    box:AddToggle({ Text = "Collect Chests", Default = false, Callback = function() end })

    local skills = TabSea:AddLeftGroupbox("Skills In Sea Events")
    for _, key in ipairs({ "Z", "X", "C", "V", "F" }) do
        skills:AddToggle({
            Text = "Use Skill " .. key,
            Default = false,
            Callback = function(v) CFG.SeaSkillKeys[key] = v end
        })
    end

    local safe = TabSea:AddRightGroupbox("Dodge / Safety")
    safe:AddToggle({ Text = "Auto Dodge Terror Shark", Default = false, Callback = Flag("AutoDodgeTerrorShark") })
    safe:AddToggle({ Text = "Auto Dodge Sea Beast", Default = false, Callback = Flag("AutoDodgeSeaBeast") })
    safe:AddToggle({ Text = "Auto Escape Rough Sea", Default = false, Callback = Flag("AutoEscapeRoughSea") })
    safe:AddToggle({ Text = "Auto Reset Character Boat Dead", Default = false, Callback = Flag("AutoResetBoatDead") })

    local kit = TabSea:AddRightGroupbox("Kitsune Island")
    kit:AddToggle({
        Text = "Auto Find Kitsune Island",
        Default = false,
        Callback = function(v)
            CFG.AutoFindKitsune = v
            if v then
                local announced = false
                LoopWhile("AutoFindKitsune", 3, function()
                    local present = EventPresent("Kitsune Island")
                    if present and not announced then Notify("Kitsune Island", "Kitsune Island spawned!", 6) end
                    announced = present
                end)
            end
        end
    })
    kit:AddToggle({
        Text = "Tween Kitsune Island Spawn",
        Default = false,
        Callback = function(v)
            CFG.TweenKitsune = v
            if v then
                LoopWhile("TweenKitsune", 2, function()
                    local cf = IslandCF("Kitsune Island")
                    if cf and HRP and (HRP.Position - cf.Position).Magnitude > 60 then
                        TweenTo(cf, CFG.TweenSpeed)
                    end
                end)
            else
                StopTween()
            end
        end
    })
    kit:AddToggle({ Text = "Auto Collect Azure Ember", Default = false, Callback = Flag("AutoCollectAzureEmber") })
    kit:AddToggle({ Text = "Auto Trade Azure Ember", Default = false, Callback = Flag("AutoTradeAzureEmber") })

    local lev = TabSea:AddRightGroupbox("Leviathan")
    lev:AddToggle({ Text = "Auto Find Leviathan", Default = false, Callback = Flag("AutoFindLeviathan") })
    lev:AddToggle({ Text = "Auto Attack Leviathan", Default = false, Callback = Flag("AutoAttackLeviathan") })
    lev:AddToggle({ Text = "Auto Segments Leviathan", Default = false, Callback = Flag("AutoSegmentsLeviathan") })

    local m1 = TabSea:AddRightGroupbox("Auto Use M1")
    m1:AddToggle({ Text = "Auto Use M1 Dragonstorm", Default = false, Callback = Flag("AutoM1Dragonstorm") })
    m1:AddToggle({ Text = "Auto Use M1 Skull Guitar", Default = false, Callback = Flag("AutoM1SkullGuitar") })
    m1:AddToggle({ Text = "Auto Use M1 Fruit", Default = false, Callback = Flag("AutoM1Fruit") })

    local sail = TabSea:AddRightGroupbox("Auto Sail Boat")
    sail:AddToggle({ Text = "Auto Sail Boat Tiki", Default = false, Callback = Flag("AutoSailTiki") })
    sail:AddToggle({ Text = "Auto Sail Boat Hydra Island", Default = false, Callback = Flag("AutoSailHydra") })
end

-- ========== RAID AND FRUITS ==========
-- Logicas de Fruit / Raid
local function FindNearestFruit()
    local best, bestD
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Tool") or (obj:IsA("Model") and obj.Name:lower():find("fruit")) then
            local n = obj.Name:lower()
            if n:find("fruit") or n:find("-fruit") then
                local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart") or obj:FindFirstChild("Handle")
                if part and HRP then
                    local d = (part.Position - HRP.Position).Magnitude
                    if not bestD or d < bestD then best, bestD = obj, d end
                end
            end
        end
    end
    -- pasta comum de fruits spawnados
    local folder = workspace:FindFirstChild("Fruit") or workspace:FindFirstChild("Fruits") or workspace:FindFirstChild("SpawnedFruits")
    if folder then
        for _, obj in ipairs(folder:GetChildren()) do
            local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart") or obj:FindFirstChild("Handle")
            if part and HRP then
                local d = (part.Position - HRP.Position).Magnitude
                if not bestD or d < bestD then best, bestD = obj, d end
            end
        end
    end
    return best
end

local function TweenToFruit()
    local f = FindNearestFruit()
    if f then
        local part = f:IsA("BasePart") and f or f:FindFirstChildWhichIsA("BasePart") or f:FindFirstChild("Handle")
        if part then
            TweenTo(part.CFrame, CFG.TweenSpeed)
            task.wait(0.3)
            pcall(function()
                firetouchinterest(HRP, part, 0)
                firetouchinterest(HRP, part, 1)
            end)
            return true
        end
    end
    return false
end

local function StoreFruit()
    pcall(function() FireRemote("StoreFruit") end)
    pcall(function()
        for _, tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:lower():find("fruit") then
                FireRemote("StoreFruit", tool.Name)
            end
        end
    end)
    pcall(function()
        local char = LocalPlayer.Character
        if char then
            for _, tool in ipairs(char:GetChildren()) do
                if tool:IsA("Tool") and tool.Name:lower():find("fruit") then
                    FireRemote("StoreFruit", tool.Name)
                end
            end
        end
    end)
end

local function RandomFruit()
    pcall(function() FireRemote("Cousin", "Buy") end)
    pcall(function() FireRemote("BuyFruit", "Random") end)
    pcall(function() FireRemote("PurchaseRandomFruit") end)
end

local LastFruitNotify = 0
local KnownFruits = {}
local function FruitSpawnNotifier()
    local f = FindNearestFruit()
    if f and not KnownFruits[f] then
        KnownFruits[f] = true
        if tick() - LastFruitNotify > 3 then
            LastFruitNotify = tick()
            Notify("Fruit Spawn", "Fruit found: " .. tostring(f.Name), 5)
        end
    end
end

local function BuyRaidChip()
    local chip = CFG.SelectedChip or "Flame"
    pcall(function() FireRemote("RaidsNpc", "Select", chip) end)
    pcall(function() FireRemote("RaidsNpc", "Ticket") end)
    pcall(function() FireRemote("BuyChip", chip) end)
    pcall(function() FireRemote("RaidsNpc", "Buy") end)
end

local function StartRaid()
    BuyRaidChip()
    pcall(function() FireRemote("RaidsNpc", "Select", CFG.SelectedChip or "Flame") end)
    pcall(function() FireRemote("RaidsNpc", "Start") end)
    pcall(function() FireRemote("Awakener", "Check") end)
    pcall(function() FireRemote("Awakener", "Awaken") end)
end

local function RaidInstantKill()
    -- Ilhas 4 e 5 do raid: mata inimigos rapido
    EquipWeapon(CFG.SelectedWeapon)
    if CFG.FastAttack then StartFastAttack() end
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, mob in ipairs(enemies:GetChildren()) do
            local hum = mob:FindFirstChildOfClass("Humanoid")
            local r = mob:FindFirstChild("HumanoidRootPart")
            if hum and r and hum.Health > 0 then
                TweenTo(r.CFrame * CFrame.new(0, 0, 3), CFG.TweenSpeed)
                if CFG.BringMob then BringMobs(400, 10) end
                -- tenta one-shot via remote comum de raids
                pcall(function() FireRemote("Awakener", "Check") end)
                break
            end
        end
    end
    -- avanca ilhas
    pcall(function() FireRemote("RaidsNpc", "NextIsland") end)
end

do
    local box = TabRaid:AddLeftGroupbox("Auto Raid")
    box:AddDropdown({
        Text = "Select Raid",
        Default = "Flame",
        List = {"Flame", "Ice", "Quake", "Light", "Dark", "String", "Rumble", "Magma", "Human: Buddha", "Sand", "Bird: Phoenix", "Dough"},
        Callback = function(v) CFG.SelectedChip = v end
    })
    box:AddToggle({
        Text = "Auto Raid",
        Default = false,
        Callback = function(v)
            CFG.AutoRaid = v
            if v then
                LoopWhile("AutoRaid", 1, function()
                    -- se nao esta em raid, inicia
                    local inRaid = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
                    StartRaid()
                    task.wait(1)
                    RaidInstantKill()
                end)
            else
                StopTween(); StopFastAttack()
            end
        end
    })
    box:AddToggle({
        Text = "Instant Kill Island 4 and 5",
        Default = false,
        Callback = function(v)
            CFG.RaidInstantKill = v
            if v then
                LoopWhile("RaidInstantKill", 0.35, function()
                    RaidInstantKill()
                end)
            else
                StopTween(); StopFastAttack()
            end
        end
    })
    box:AddToggle({
        Text = "Auto Buy Chip Fruit",
        Default = false,
        Callback = function(v)
            CFG.AutoBuyChip = v
            if v then
                LoopWhile("AutoBuyChip", 3, function()
                    BuyRaidChip()
                end)
            end
        end
    })
    box:AddToggle({ Text = "Auto Awaken", Default = false, Callback = function(v)
        CFG.AutoAwaken = v
        if v then
            LoopWhile("AutoAwaken", 2, function()
                pcall(function() FireRemote("Awakener", "Check") end)
                pcall(function() FireRemote("Awakener", "Awaken") end)
            end)
        end
    end })

    local box2 = TabRaid:AddRightGroupbox("Fruits")
    box2:AddToggle({
        Text = "Auto Random Fruit",
        Default = false,
        Callback = function(v)
            CFG.AutoRandomFruit = v
            if v then
                LoopWhile("AutoRandomFruit", 5, function() RandomFruit() end)
            end
        end
    })
    box2:AddToggle({
        Text = "Auto Tween to Fruit Spawn",
        Default = false,
        Callback = function(v)
            CFG.AutoTweenFruit = v
            if v then
                LoopWhile("AutoTweenFruit", 1, function()
                    if not TweenToFruit() then task.wait(2) end
                end)
            else
                StopTween()
            end
        end
    })
    box2:AddToggle({
        Text = "Auto Store Fruit in Inventory",
        Default = false,
        Callback = function(v)
            CFG.AutoStoreFruit = v
            if v then
                LoopWhile("AutoStoreFruit", 2, function() StoreFruit() end)
            end
        end
    })
    box2:AddToggle({
        Text = "Notifier Fruit Spawn",
        Default = false,
        Callback = function(v)
            CFG.FruitNotifier = v
            if v then
                LoopWhile("FruitNotifier", 2, function() FruitSpawnNotifier() end)
            end
        end
    })
    box2:AddToggle({
        Text = "Auto Find Fruit",
        Default = false,
        Callback = function(v)
            CFG.AutoFruit = v
            if v then
                LoopWhile("AutoFruit", 1, function()
                    if TweenToFruit() then
                        task.wait(0.5)
                        StoreFruit()
                    end
                end)
            else
                StopTween()
            end
        end
    })
    box2:AddButton({
        Text = "Tween to Nearest Fruit",
        Callback = function()
            if not TweenToFruit() then
                Notify("Fruit", "Nenhuma fruit encontrada", 3)
            end
        end
    })
end

-- ========== RACE V4 ==========
do
    local box = TabRace:AddLeftGroupbox("Race V4")
    box:AddToggle({ Text = "Auto Race V4", Default = false, Callback = function(v) CFG.RaceV4 = v end })
    box:AddToggle({ Text = "Auto Train Race", Default = false, Callback = function() end })
    box:AddToggle({ Text = "Auto Trial", Default = false, Callback = function() end })
    box:AddToggle({ Text = "Auto Temple", Default = false, Callback = function() end })
    box:AddButton({ Text = "Tween to Temple of Time", Callback = function() end })

    local box2 = TabRace:AddRightGroupbox("Evolve")
    box2:AddToggle({ Text = "Auto Race V2", Default = false, Callback = function() end })
    box2:AddToggle({ Text = "Auto Race V3", Default = false, Callback = function() end })
end

-- ========== VOLCANIC AND DOJO ==========
do
    local dojo = TabDojo:AddLeftGroupbox("Dragon Dojo")
    dojo:AddToggle({
        Text = "Auto Dojo",
        Default = false,
        Callback = function(v)
            CFG.Dojo = v
            if v then
                LoopWhile("Dojo", 0.4, function()
                    EquipWeapon(CFG.SelectedWeapon)
                    if CFG.FastAttack then StartFastAttack() end
                    -- tenta quest / treino do dojo
                    pcall(function() FireRemote("StartQuest", "DojoQuest", 1) end)
                    local t = GetNearestEnemy("Dojo") or GetNearestEnemy("Trainer") or GetNearestEnemy("Dragon")
                    if t and t:FindFirstChild("HumanoidRootPart") then
                        TweenTo(t.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4), CFG.TweenSpeed)
                        if CFG.BringMob then BringMobs(300, 6) end
                    else
                        TweenTo(CFrame.new(5800, 40, -5600), CFG.TweenSpeed)
                    end
                end)
            else
                StopTween(); StopFastAttack()
            end
        end
    })
    dojo:AddToggle({
        Text = "Auto Dojo Trainer",
        Default = false,
        Callback = function(v)
            CFG.DojoTrainer = v
            if v then
                LoopWhile("DojoTrainer", 0.4, function()
                    EquipWeapon(CFG.SelectedWeapon)
                    if CFG.FastAttack then StartFastAttack() end
                    local t = GetNearestEnemy("Trainer") or GetNearestEnemy("Dojo")
                    if t and t:FindFirstChild("HumanoidRootPart") then
                        TweenTo(t.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4), CFG.TweenSpeed)
                    end
                end)
            else StopTween(); StopFastAttack() end
        end
    })
    dojo:AddToggle({
        Text = "Auto Dragon Hunter",
        Default = false,
        Callback = function(v)
            CFG.DragonHunter = v
            if v then
                LoopWhile("DragonHunter", 0.4, function()
                    EquipWeapon(CFG.SelectedWeapon)
                    if CFG.FastAttack then StartFastAttack() end
                    pcall(function() FireRemote("StartQuest", "DragonHunter", 1) end)
                    local t = GetNearestEnemy("Dragon") or GetNearestEnemy("Hydra")
                    if t and t:FindFirstChild("HumanoidRootPart") then
                        TweenTo(t.HumanoidRootPart.CFrame * CFrame.new(0, 8, 10), CFG.TweenSpeed)
                    end
                end)
            else StopTween(); StopFastAttack() end
        end
    })
    dojo:AddToggle({
        Text = "Auto Upgrade Draco V2",
        Default = false,
        Callback = function(v)
            CFG.DracoV2 = v
            if v then
                LoopWhile("DracoV2", 2, function()
                    pcall(function() FireRemote("UpgradeRace", "Draco", "V2") end)
                    pcall(function() FireRemote("BuyRace", "Draco") end)
                    pcall(function() FireRemote("RaceChange", "Draco") end)
                end)
            end
        end
    })
    dojo:AddToggle({
        Text = "Auto Upgrade Draco V3",
        Default = false,
        Callback = function(v)
            CFG.DracoV3 = v
            if v then
                LoopWhile("DracoV3", 2, function()
                    pcall(function() FireRemote("UpgradeRace", "Draco", "V3") end)
                    pcall(function() FireRemote("BuyRace", "Draco") end)
                end)
            end
        end
    })
    dojo:AddToggle({
        Text = "Auto Draco Trial",
        Default = false,
        Callback = function(v)
            CFG.DracoTrial = v
            if v then
                LoopWhile("DracoTrial", 0.5, function()
                    EquipWeapon(CFG.SelectedWeapon)
                    if CFG.FastAttack then StartFastAttack() end
                    pcall(function() FireRemote("StartTrial", "Draco") end)
                    pcall(function() FireRemote("Trial", "Draco") end)
                    local t = GetNearestEnemy(nil)
                    if t and t:FindFirstChild("HumanoidRootPart") then
                        TweenTo(t.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4), CFG.TweenSpeed)
                    else
                        TweenTo(CFrame.new(5700, 40, -5500), CFG.TweenSpeed)
                    end
                end)
            else StopTween(); StopFastAttack() end
        end
    })
    dojo:AddToggle({ Text = "Auto Dragon Talon", Default = false, Callback = function(v)
        CFG.DragonTalon = v
        if v then
            LoopWhile("DragonTalon", 3, function()
                pcall(function() FireRemote("BuyDragonTalon") end)
                pcall(function() FireRemote("BuyBlackLeg") end)
            end)
        end
    end })
    dojo:AddToggle({ Text = "Auto Quest Dojo", Default = false, Callback = function(v)
        CFG.DojoQuest = v
        if v then
            LoopWhile("DojoQuest", 2, function()
                pcall(function() FireRemote("StartQuest", "DojoQuest", 1) end)
            end)
        end
    end })
    dojo:AddButton({
        Text = "Tween to Door Draco Trial in Volcanic",
        Callback = function()
            TweenTo(CFrame.new(5700, 40, -5500), CFG.TweenSpeed)
        end
    })
    dojo:AddButton({
        Text = "Tween to Dojo",
        Callback = function()
            TweenTo(CFrame.new(5800, 40, -5600), CFG.TweenSpeed)
        end
    })

    local volc = TabDojo:AddRightGroupbox("Volcanic Event")
    volc:AddDropdown({
        Text = "Select Weapon Kill Golem",
        Default = "Melee",
        List = {"Melee", "Sword", "Gun", "Fruit", "Skull Guitar"},
        Callback = function(v) CFG.GolemWeapon = v end
    })
    volc:AddDropdown({
        Text = "Select Weapon Skills Patch Volcanic",
        Default = "Melee",
        List = {"Melee", "Sword", "Gun", "Fruit", "Dragon Storm", "Skull Guitar"},
        Callback = function(v) CFG.VolcanicWeapon = v end
    })
    volc:AddToggle({
        Text = "Auto Event Volcanic",
        Default = false,
        Callback = function(v)
            CFG.AutoVolcanic = v
            if v then
                LoopWhile("AutoVolcanic", 0.4, function()
                    EquipWeapon(CFG.VolcanicWeapon or CFG.SelectedWeapon)
                    if CFG.FastAttack then StartFastAttack() end
                    local t = GetNearestEnemy("Volcanic") or GetNearestEnemy("Lava") or GetNearestEnemy("Golem") or GetNearestEnemy(nil)
                    if t and t:FindFirstChild("HumanoidRootPart") then
                        TweenTo(t.HumanoidRootPart.CFrame * CFrame.new(0, 0, 5), CFG.TweenSpeed)
                        if CFG.BringMob then BringMobs(350, 6) end
                    else
                        TweenTo(CFrame.new(5600, 30, -5400), CFG.TweenSpeed)
                    end
                end)
            else StopTween(); StopFastAttack() end
        end
    })
    volc:AddToggle({
        Text = "Auto Fully Volcanic Island",
        Default = false,
        Callback = function(v)
            CFG.FullyVolcanic = v
            if v then
                LoopWhile("FullyVolcanic", 0.35, function()
                    EquipWeapon(CFG.VolcanicWeapon or CFG.SelectedWeapon)
                    if CFG.FastAttack then StartFastAttack() end
                    -- farm geral da ilha
                    local t = GetNearestEnemy(nil)
                    if t and t:FindFirstChild("HumanoidRootPart") then
                        TweenTo(t.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4), CFG.TweenSpeed)
                        if CFG.BringMob then BringMobs(400, 8) end
                    end
                    -- coleta itens proximos
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if not CFG.FullyVolcanic then break end
                        local n = obj.Name:lower()
                        if n:find("egg") or n:find("bone") or n:find("magnet") or n:find("ember") then
                            local part = obj:IsA("BasePart") and obj or (obj:IsA("Model") and obj:FindFirstChildWhichIsA("BasePart"))
                            if part and HRP and (part.Position - HRP.Position).Magnitude < 200 then
                                TweenTo(part.CFrame, CFG.TweenSpeed)
                                task.wait(0.2)
                                pcall(function()
                                    firetouchinterest(HRP, part, 0)
                                    firetouchinterest(HRP, part, 1)
                                end)
                            end
                        end
                    end
                end)
            else StopTween(); StopFastAttack() end
        end
    })
    volc:AddToggle({
        Text = "Auto Find Prehistoric",
        Default = false,
        Callback = function(v)
            CFG.FindPrehistoric = v
            if v then
                LoopWhile("FindPrehistoric", 1.5, function()
                    local found
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        local n = obj.Name:lower()
                        if n:find("prehistoric") or n:find("dinosaur") or n:find("fossil") then
                            local part = obj:IsA("BasePart") and obj or (obj:IsA("Model") and obj:FindFirstChild("HumanoidRootPart"))
                            if part then
                                TweenTo(part.CFrame * CFrame.new(0, 5, 0), CFG.TweenSpeed)
                                found = true
                                Notify("Prehistoric", "Encontrado: " .. obj.Name, 4)
                                break
                            end
                        end
                    end
                    if not found and CFG.SecretQuestHop then HopServer() end
                end)
            end
        end
    })
    volc:AddToggle({
        Text = "Auto Craft Volcanic Magnet",
        Default = false,
        Callback = function(v)
            CFG.CraftMagnet = v
            if v then
                LoopWhile("CraftMagnet", 3, function()
                    pcall(function() FireRemote("CraftItem", "Volcanic Magnet") end)
                    pcall(function() FireRemote("Craft", "VolcanicMagnet") end)
                    pcall(function() FireRemote("BuyItem", "Volcanic Magnet") end)
                end)
            end
        end
    })
    volc:AddToggle({
        Text = "Auto Collect Bone",
        Default = false,
        Callback = function(v)
            CFG.CollectVolcBone = v
            if v then
                LoopWhile("CollectVolcBone", 0.5, function()
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if not CFG.CollectVolcBone then break end
                        if obj.Name:lower():find("bone") then
                            local part = obj:IsA("BasePart") and obj or (obj:IsA("Model") and obj:FindFirstChildWhichIsA("BasePart"))
                            if part and HRP then
                                TweenTo(part.CFrame, CFG.TweenSpeed)
                                task.wait(0.2)
                                pcall(function()
                                    firetouchinterest(HRP, part, 0)
                                    firetouchinterest(HRP, part, 1)
                                end)
                            end
                        end
                    end
                    -- tambem farm skeleton
                    EquipWeapon(CFG.SelectedWeapon)
                    local t = GetNearestEnemy("Skeleton") or GetNearestEnemy("Bone")
                    if t and t:FindFirstChild("HumanoidRootPart") then
                        if CFG.FastAttack then StartFastAttack() end
                        TweenTo(t.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4), CFG.TweenSpeed)
                    end
                end)
            else StopTween() end
        end
    })
    volc:AddToggle({
        Text = "Auto Collect Dragon Egg",
        Default = false,
        Callback = function(v)
            CFG.CollectDragonEgg = v
            if v then
                LoopWhile("CollectDragonEgg", 0.6, function()
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if not CFG.CollectDragonEgg then break end
                        local n = obj.Name:lower()
                        if n:find("dragon egg") or n:find("dragonegg") or (n:find("egg") and n:find("dragon")) then
                            local part = obj:IsA("BasePart") and obj or (obj:IsA("Model") and obj:FindFirstChildWhichIsA("BasePart"))
                            if part then
                                TweenTo(part.CFrame, CFG.TweenSpeed)
                                task.wait(0.25)
                                pcall(function()
                                    firetouchinterest(HRP, part, 0)
                                    firetouchinterest(HRP, part, 1)
                                end)
                                for _, p in ipairs(obj:GetDescendants()) do
                                    if p:IsA("ProximityPrompt") then pcall(fireproximityprompt, p) end
                                end
                            end
                        end
                    end
                end)
            end
        end
    })
    volc:AddToggle({
        Text = "Kill Golem",
        Default = false,
        Callback = function(v)
            CFG.KillGolem = v
            if v then
                LoopWhile("KillGolem", 0.35, function()
                    EquipWeapon(CFG.GolemWeapon or CFG.SelectedWeapon)
                    if CFG.FastAttack then StartFastAttack() end
                    local t = GetNearestEnemy("Golem") or GetNearestEnemy("Volcanic Golem")
                    if t and t:FindFirstChild("HumanoidRootPart") then
                        TweenTo(t.HumanoidRootPart.CFrame * CFrame.new(0, 0, 6), CFG.TweenSpeed)
                    else
                        TweenTo(CFrame.new(5600, 30, -5400), CFG.TweenSpeed)
                    end
                end)
            else StopTween(); StopFastAttack() end
        end
    })
    volc:AddToggle({
        Text = "Kill Volcanic Mobs",
        Default = false,
        Callback = function(v)
            CFG.KillVolcMobs = v
            if v then
                LoopWhile("KillVolcMobs", 0.35, function()
                    EquipWeapon(CFG.VolcanicWeapon or CFG.SelectedWeapon)
                    if CFG.FastAttack then StartFastAttack() end
                    local t = GetNearestEnemy("Volcanic") or GetNearestEnemy("Lava") or GetNearestEnemy(nil)
                    if t and t:FindFirstChild("HumanoidRootPart") then
                        TweenTo(t.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4), CFG.TweenSpeed)
                        if CFG.BringMob then BringMobs(350, 8) end
                    end
                end)
            else StopTween(); StopFastAttack() end
        end
    })
    volc:AddButton({
        Text = "Tween to Volcanic",
        Callback = function()
            TweenTo(CFrame.new(5600, 30, -5400), CFG.TweenSpeed)
        end
    })
end

-- ========== ESP ==========
do
    local box = TabEsp:AddLeftGroupbox("ESP")
    box:AddDropdown({
        Text = "ESP Color",
        Default = "White",
        List = {"White", "Red", "Green", "Blue", "Yellow", "Cyan", "Magenta", "Orange"},
        Callback = function(v)
            ESP.color = ESPColors[v] or ESP.color
            pcall(EspUpdate)
        end
    })
    box:AddToggle({ Text = "ESP Players", Default = false, Callback = function(v) EspSet("Players", v) end })
    box:AddToggle({ Text = "ESP Chests", Default = false, Callback = function(v) EspSet("Chests", v) end })
    box:AddToggle({ Text = "ESP Fruits", Default = false, Callback = function(v) EspSet("Fruits", v) end })
    box:AddToggle({ Text = "ESP Flowers", Default = false, Callback = function(v) EspSet("Flowers", v) end })

    local box2 = TabEsp:AddRightGroupbox("World ESP")
    box2:AddToggle({ Text = "ESP Islands", Default = false, Callback = function(v) EspSet("Islands", v) end })
    box2:AddToggle({ Text = "ESP NPCs", Default = false, Callback = function(v) EspSet("NPCs", v) end })
    box2:AddToggle({ Text = "ESP Boats", Default = false, Callback = function(v) EspSet("Boats", v) end })
    box2:AddToggle({ Text = "ESP Sea Monsters", Default = false, Callback = function(v) EspSet("SeaMonsters", v) end })
end

-- ========== EVENT ==========
do
    local xmas = TabEvent:AddLeftGroupbox("Christmas 2026 (Update 31)")
    xmas:AddToggle({
        Text = "Auto Deliver Presents (Chimney)",
        Default = false,
        Callback = function(v)
            CFG.XmasDeliver = v
            if v then
                LoopWhile("XmasDeliver", 1.2, function() DeliverPresentsStep() end)
            else
                StopTween()
            end
        end
    })
    xmas:AddToggle({
        Text = "Auto Break Gift Boxes",
        Default = false,
        Callback = function(v)
            CFG.XmasBreakBoxes = v
            if v then
                LoopWhile("XmasBreakBoxes", 0.8, function() BreakGiftBoxesStep() end)
            else
                StopTween(); StopFastAttack()
            end
        end
    })
    xmas:AddToggle({
        Text = "Auto Collect Stockings",
        Default = false,
        Callback = function(v)
            CFG.XmasStockings = v
            if v then
                LoopWhile("XmasStockings", 0.8, function()
                    BreakGiftBoxesStep()
                    EventCollectLoop("XmasStockings", function() return SeasonEvents.Christmas.stocking end)
                end)
            end
        end
    })
    xmas:AddToggle({
        Text = "Auto Collect Ornaments",
        Default = false,
        Callback = function(v)
            CFG.XmasOrnaments = v
            if v then
                LoopWhile("XmasOrnaments", 0.8, function()
                    BreakGiftBoxesStep()
                    for _, o in ipairs(ScanEventItems(SeasonEvents.Christmas.ornament)) do
                        CollectEventItem(o)
                    end
                end)
            end
        end
    })
    xmas:AddToggle({
        Text = "Auto Open Krampus Portal",
        Default = false,
        Callback = function(v)
            CFG.XmasPortal = v
            if v then
                LoopWhile("XmasPortal", 2, function() OpenKrampusPortalStep() end)
            else
                StopTween()
            end
        end
    })
    xmas:AddToggle({
        Text = "Auto Collect Gift Boxes",
        Default = false,
        Callback = function(v)
            CFG.XmasGifts = v
            if v then EventCollectLoop("XmasGifts", function() return SeasonEvents.Christmas.items end) end
        end
    })
    xmas:AddToggle({
        Text = "Auto Collect Candy",
        Default = false,
        Callback = function(v)
            CFG.XmasCandy = v
            if v then EventCollectLoop("XmasCandy", function() return SeasonEvents.Christmas.candy end) end
        end
    })
    xmas:AddToggle({
        Text = "Auto Farm Elves (Candy)",
        Default = false,
        Callback = function(v)
            CFG.XmasElves = v
            if v then
                LoopWhile("XmasElves", 0.3, function() FarmEventMobs({ "elf", "runaway" }, SeasonEvents.Christmas.island) end)
            else
                StopTween(); StopFastAttack()
            end
        end
    })
    xmas:AddToggle({
        Text = "Auto Kill Krampus",
        Default = false,
        Callback = function(v)
            CFG.XmasKrampus = v
            if v then
                LoopWhile("XmasKrampus", 0.3, function()
                    FarmEventMobs({ "krampus" }, SeasonEvents.Christmas.island)
                    -- tenta portal se nao achar
                    if not FindEventMob({ "krampus" }) then
                        OpenKrampusPortalStep()
                    end
                end)
            else
                StopTween(); StopFastAttack()
            end
        end
    })
    xmas:AddToggle({
        Text = "Stay at Tree (Free Fruit Hourly)",
        Default = false,
        Callback = function(v)
            CFG.XmasTreeStay = v
            if v then
                LoopWhile("XmasTreeStay", 1.5, function() StayTreeFreeFruitStep() end)
            else
                StopTween()
            end
        end
    })
    xmas:AddButton({ Text = "Tween to North Pole", Callback = function() GoEventIsland(SeasonEvents.Christmas.island) end })
    xmas:AddButton({
        Text = "Tween to Christmas Tree",
        Callback = function()
            local p = PartPos(ScanEventItems(SeasonEvents.Christmas.tree)[1])
            if p then TweenTo(CFrame.new(p + Vector3.new(0, 6, 8)), CFG.TweenSpeed) else Notify("Event", "Christmas tree not found", 3) end
        end
    })
    xmas:AddButton({
        Text = "Tween to Santa",
        Callback = function()
            if not TalkToNPC({ "santa", "santa claus" }) then
                Notify("Event", "Santa not found", 3)
            end
        end
    })
    xmas:AddButton({
        Text = "Tween to Tree Elf (Portal)",
        Callback = function()
            if not TalkToNPC({ "tree elf", "elf" }) then
                Notify("Event", "Tree Elf not found", 3)
            end
        end
    })

    local tools = TabEvent:AddRightGroupbox("Event Tools")
    tools:AddToggle({ Text = "ESP Gift Boxes / Candy", Default = false, Callback = function(v) EspSet("EventItems", v) end })
    tools:AddButton({
        Text = "Tween to Event NPC",
        Callback = function()
            local npcs = workspace:FindFirstChild("NPCs")
            local found
            if npcs then
                for _, o in ipairs(npcs:GetChildren()) do
                    if NameHas(o.Name, EventSet("npcs")) then found = o break end
                end
            end
            local p = PartPos(found)
            if p then TweenTo(CFrame.new(p + Vector3.new(0, 3, 0)), CFG.TweenSpeed) else Notify("Event", "Event NPC not found", 3) end
        end
    })
    tools:AddButton({ Text = "Scan Event Objects (console)", Callback = ScanEventObjects })
    tools:AddButton({ Text = "Stop Tween", Callback = StopTween })
end

-- ========== TRAVEL ==========
do
    local box = TabTravel:AddLeftGroupbox("Islands")
    box:AddDropdown({
        Text = "Select Island",
        Default = CFG.SelectedIsland,
        List = TravelIslandNames,
        Callback = function(v) CFG.SelectedIsland = v end
    })
    box:AddButton({ Text = "Tween to Island", Callback = function() GoToIsland(CFG.SelectedIsland, false) end })
    box:AddButton({ Text = "Teleport to Island", Callback = function() GoToIsland(CFG.SelectedIsland, true) end })
    box:AddButton({ Text = "Stop Tween", Callback = StopTween })

    local box2 = TabTravel:AddRightGroupbox("NPCs")
    box2:AddDropdown({
        Text = "Select NPC",
        Default = CFG.SelectedNPC,
        List = TravelNPCNames,
        Callback = function(v) CFG.SelectedNPC = v end
    })
    box2:AddButton({ Text = "Tween to NPC", Callback = function() GoToNPC(CFG.SelectedNPC) end })

    local box3 = TabTravel:AddRightGroupbox("Change Sea")
    box3:AddButton({ Text = "Travel to First Sea", Callback = function() FireRemote("TravelMain") end })
    box3:AddButton({ Text = "Travel to Second Sea", Callback = function() FireRemote("TravelDressrosa") end })
    box3:AddButton({ Text = "Travel to Third Sea", Callback = function() FireRemote("TravelZou") end })
end

-- ========== PVP ==========
do
    local box = TabPvp:AddLeftGroupbox("Select Target")
    box:AddButton({ Text = "Next Player", Callback = function() PvPStep(1) end })
    box:AddButton({ Text = "Previous Player", Callback = function() PvPStep(-1) end })
    box:AddButton({ Text = "Nearest Player", Callback = PvPNearest })
    box:AddToggle({ Text = "Highlight Selected Player", Default = false, Callback = function(v) EspSet("Target", v) end })

    local box2 = TabPvp:AddRightGroupbox("Target Actions")
    box2:AddButton({
        Text = "Tween to Selected Player",
        Callback = function()
            local r = PvPTargetRoot()
            if r then TweenTo(r.CFrame * CFrame.new(0, 5, 0), CFG.TweenSpeed) else Notify("PvP", "Select a player first", 3) end
        end
    })
    box2:AddButton({
        Text = "Teleport to Selected Player",
        Callback = function()
            local r = PvPTargetRoot()
            if r and HRP then
                StopTween()
                HRP.CFrame = r.CFrame * CFrame.new(0, 5, 0)
            else
                Notify("PvP", "Select a player first", 3)
            end
        end
    })
    box2:AddToggle({ Text = "Spectate Selected Player", Default = false, Callback = SetSpectate })
    box2:AddButton({ Text = "Stop Tween", Callback = StopTween })
end

-- ========== SHOP ==========
do
    local box = TabShop:AddLeftGroupbox("Abilities")
    box:AddToggle({
        Text = "Auto Buy Buso",
        Default = false,
        Callback = function(v)
            CFG.AutoBuyBuso = v
            if v then
                task.spawn(function()
                    while CFG.AutoBuyBuso do
                        FireRemote("BuyHaki", "Buso")
                        task.wait(2)
                    end
                end)
            end
        end
    })
    box:AddToggle({
        Text = "Auto Buy Geppo",
        Default = false,
        Callback = function(v)
            if v then
                task.spawn(function()
                    while v do
                        FireRemote("BuyHaki", "Geppo")
                        task.wait(2)
                    end
                end)
            end
        end
    })
    box:AddToggle({ Text = "Auto Buy Soru", Default = false, Callback = function() end })
    box:AddToggle({ Text = "Auto Buy Observation", Default = false, Callback = function() end })

    local box2 = TabShop:AddRightGroupbox("Fighting Styles")
    box2:AddButton({ Text = "Buy Black Leg", Callback = function() FireRemote("BuyBlackLeg") end })
    box2:AddButton({ Text = "Buy Electro", Callback = function() FireRemote("BuyElectro") end })
    box2:AddButton({ Text = "Buy Fishman Karate", Callback = function() FireRemote("BuyFishmanKarate") end })
    box2:AddButton({ Text = "Buy Superhuman", Callback = function() FireRemote("BuySuperhuman") end })
    box2:AddButton({ Text = "Buy Death Step", Callback = function() FireRemote("BuyDeathStep") end })
    box2:AddButton({ Text = "Buy Sharkman Karate", Callback = function() FireRemote("BuySharkmanKarate") end })
    box2:AddButton({ Text = "Buy Electric Claw", Callback = function() FireRemote("BuyElectricClaw") end })
    box2:AddButton({ Text = "Buy Dragon Talon", Callback = function() FireRemote("BuyDragonTalon") end })
    box2:AddButton({ Text = "Buy Godhuman", Callback = function() FireRemote("BuyGodhuman") end })
    box2:AddButton({ Text = "Buy Sanguine Art", Callback = function() FireRemote("BuySanguineArt") end })
end

-- ========== STATUS SERVER (merged) ==========
do
    local box = TabStatus:AddLeftGroupbox("Player Status")
    local lvlLabel = box:AddLabel("Level: ...")
    local beliLabel = box:AddLabel("Beli: ...")
    local fragLabel = box:AddLabel("Fragments: ...")
    local raceLabel = box:AddLabel("Race: ...")

    task.spawn(function()
        while task.wait(2) do
            pcall(function()
                -- Labels em Banana UI podem nao ter .Text direto; tenta atualizar via notify periodico se necessario
            end)
        end
    end)

    local box2 = TabStatus:AddRightGroupbox("Server")
    box2:AddLabel("JobId: " .. game.JobId)
    box2:AddLabel("PlaceId: " .. tostring(game.PlaceId))
    box2:AddLabel("Players: " .. #Players:GetPlayers())
    box2:AddButton({
        Text = "Copy JobId",
        Callback = function()
            pcall(function() setclipboard(game.JobId) end)
            Library:Notify({ Title = "Server", Description = "JobId copiado!", Duration = 3 })
        end
    })
    box2:AddButton({
        Text = "Rejoin Server",
        Callback = function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end
    })
    box2:AddToggle({ Text = "Anti AFK", Default = true, Callback = function() end })
end

-- ========== HOP SERVER ==========
do
    local box = TabHop:AddLeftGroupbox("Server Hop")
    box:AddButton({
        Text = "Hop Server Now",
        Callback = function()
            Library:Notify({ Title = "Hop", Description = "Trocando de servidor...", Duration = 3 })
            HopServer()
        end
    })
    box:AddToggle({ Text = "Auto Hop (Low Players)", Default = false, Callback = function() end })
    box:AddToggle({ Text = "Hop on Fruit Found", Default = false, Callback = function() end })
    box:AddToggle({ Text = "Hop on Boss Spawn", Default = false, Callback = function() end })
end

-- ========== SETTINGS FARM (merged) ==========
do
    local box = TabSettings:AddLeftGroupbox("Combat Settings")
    box:AddToggle({
        Text = "Fast Attack",
        Default = false,
        Callback = function(v)
            CFG.FastAttack = v
            if v then StartFastAttack() else StopFastAttack() end
        end
    })
    box:AddToggle({
        Text = "Bring Mob",
        Default = false,
        Callback = function(v) CFG.BringMob = v end
    })
    box:AddSlider({
        Text = "Tween Speed",
        Min = 100,
        Max = 400,
        Default = 250,
        Callback = function(v) CFG.TweenSpeed = v end
    })
    box:AddSlider({
        Text = "Safe Health %",
        Min = 10,
        Max = 80,
        Default = 30,
        Callback = function(v) CFG.SafeHealth = v end
    })
    box:AddDropdown({
        Text = "Weapon Priority",
        Default = "Melee",
        List = {"Melee", "Sword", "Gun", "Fruit"},
        Callback = function(v) CFG.SelectedWeapon = v end
    })

    local box2 = TabSettings:AddRightGroupbox("Extras")
    box2:AddToggle({
        Text = "White Screen",
        Default = false,
        Callback = function(v)
            pcall(function()
                if v then
                    game:GetService("Lighting").Brightness = 0
                    game:GetService("Lighting").FogEnd = 0
                else
                    game:GetService("Lighting").Brightness = 2
                    game:GetService("Lighting").FogEnd = 100000
                end
            end)
        end
    })
    box2:AddToggle({ Text = "Auto Farm Mastery", Default = false, Callback = function() end })
end

Library:Notify({
    Title = "Nextor Hub",
    Description = "Wand UI carregada! Ctrl = minimizar",
    Duration = 5
})

print("[Nextor Hub] Wand UI loaded")
