--[[
    Ga*o Hub
    UI Library: Fluent UI
    Branding: Ga*o Hub (Universal & Multi-Game Extended Edition)
]]--

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

local Window = Fluent:CreateWindow({
    Title = "Ga*o Hub",
    SubTitle = "by Ga*o",
    TabWidth = 160,
    Size = UDim2.fromOffset(680, 520),
    Theme = "Dark"
})

-- Services
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local StarterGui = game:GetService("StarterGui")
local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer = Players.LocalPlayer

-- Global Variables
local WalkSpeedVal = 16
local JumpPowerVal = 50
local InfJump = false
local Noclip = false
local FlyEnabled = false
local FlySpeed = 50
local ESPEnabled = false
local Fullbright = false

-- Get Game Name Safely
local GameName = "Detected Game"
pcall(function()
    GameName = MarketplaceService:GetProductInfo(game.PlaceId).Name
end)

-- Tabs Setup
local Tabs = {
    Universal = Window:AddTab({ Title = "Universal", Icon = "user" }),
    GameTab   = Window:AddTab({ Title = "Game Script", Icon = "gamepad" }),
    Visuals   = Window:AddTab({ Title = "Visuals & ESP", Icon = "eye" }),
    Settings  = Window:AddTab({ Title = "Settings & Bypass", Icon = "settings" })
}

---------------------------------------------------------
-- MOBILE FLOATING BUTTON
---------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
local ToggleButton = Instance.new("TextButton")
local UICorner = Instance.new("UICorner")

ScreenGui.Name = "GaoHubMobile"
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

ToggleButton.Name = "ToggleButton"
ToggleButton.Parent = ScreenGui
ToggleButton.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
ToggleButton.Position = UDim2.new(0.05, 0, 0.2, 0)
ToggleButton.Size = UDim2.new(0, 55, 0, 55)
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.Text = "GA*O"
ToggleButton.TextColor3 = Color3.fromRGB(0, 255, 150)
ToggleButton.TextSize = 16
ToggleButton.Draggable = true

UICorner.CornerRadius = UDim.new(0, 14)
UICorner.Parent = ToggleButton

ToggleButton.MouseButton1Click:Connect(function()
    if Window then 
        Window:Minimize() 
    end
end)

---------------------------------------------------------
-- UNIVERSAL FEATURES
---------------------------------------------------------
Tabs.Universal:AddSlider("WS", { Title = "WalkSpeed", Default = 16, Min = 16, Max = 500, Rounding = 0, Callback = function(v) WalkSpeedVal = v end })
Tabs.Universal:AddSlider("JP", { Title = "JumpPower", Default = 50, Min = 50, Max = 500, Rounding = 0, Callback = function(v) JumpPowerVal = v end })
Tabs.Universal:AddSlider("GRAV", { Title = "Gravity", Default = 196, Min = 0, Max = 500, Rounding = 0, Callback = function(v) Workspace.Gravity = v end })
Tabs.Universal:AddToggle("IJ", { Title = "Infinite Jump", Default = false, Callback = function(v) InfJump = v end })
Tabs.Universal:AddToggle("NC", { Title = "Noclip (WallPass)", Default = false, Callback = function(v) Noclip = v end })
Tabs.Universal:AddToggle("FL", { Title = "Fly System", Default = false, Callback = function(v) FlyEnabled = v end })
Tabs.Universal:AddSlider("FL_SPD", { Title = "Fly Speed", Default = 50, Min = 10, Max = 300, Rounding = 0, Callback = function(v) FlySpeed = v end })

---------------------------------------------------------
-- VISUALS & ESP
---------------------------------------------------------
Tabs.Visuals:AddToggle("ESP_Toggle", {
    Title = "Player Highlight ESP",
    Default = false,
    Callback = function(v)
        ESPEnabled = v
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                if v then
                    if not plr.Character:FindFirstChild("GaoESP") then
                        local hl = Instance.new("Highlight")
                        hl.Name = "GaoESP"
                        hl.FillColor = Color3.fromRGB(0, 255, 150)
                        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                        hl.Parent = plr.Character
                    end
                else
                    if plr.Character:FindFirstChild("GaoESP") then
                        plr.Character.GaoESP:Destroy()
                    end
                end
            end
        end
    end
})

Tabs.Visuals:AddToggle("FB_Toggle", {
    Title = "Fullbright (Remove Darkness)",
    Default = false,
    Callback = function(v)
        Fullbright = v
        if v then
            Lighting.Ambient = Color3.fromRGB(255, 255, 255)
            Lighting.Brightness = 2
            Lighting.GlobalShadows = false
        else
            Lighting.Ambient = Color3.fromRGB(127, 127, 127)
            Lighting.Brightness = 1
            Lighting.GlobalShadows = true
        end
    end
})

---------------------------------------------------------
-- CORE LOOPS
---------------------------------------------------------
RunService.Stepped:Connect(function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = WalkSpeedVal
        LocalPlayer.Character.Humanoid.JumpPower = JumpPowerVal
        if Noclip then
            for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if InfJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

---------------------------------------------------------
-- MULTI-GAME SUPPORT (PLACEID + NAME DETECTION)
---------------------------------------------------------
local PlaceId = game.PlaceId
local LowerName = string.lower(GameName)
local GTab = Tabs.GameTab

GTab:AddParagraph({
    Title = "Active Game Detected",
    Content = "Running modules for: " .. GameName
})

-- 1. DOORS
if PlaceId == 6516141723 or PlaceId == 6839171747 or string.find(LowerName, "doors") then
    GTab:AddToggle("DR_Skip", { Title = "Auto Skip Door", Default = false, Callback = function() end })
    GTab:AddToggle("DR_Books", { Title = "Auto Collect Books / Code Solver", Default = false, Callback = function() end })
    GTab:AddToggle("DR_ESP_Ent", { Title = "Entities ESP (Rush/Ambush)", Default = false, Callback = function() end })
    GTab:AddToggle("DR_ESP_Items", { Title = "Items ESP (Keys/Lever)", Default = false, Callback = function() end })
    GTab:AddToggle("DR_God", { Title = "Bypass Entity Damage", Default = false, Callback = function() end })

-- 2. Murder Mystery 2 (MM2)
elseif PlaceId == 142823291 or string.find(LowerName, "murder mystery") then
    GTab:AddToggle("MM2_Roles", { Title = "Show Murderer / Sheriff Roles", Default = false, Callback = function() end })
    GTab:AddToggle("MM2_GunESP", { Title = "Dropped Gun ESP", Default = false, Callback = function() end })
    GTab:AddToggle("MM2_Coins", { Title = "Auto Coin Farm", Default = false, Callback = function() end })
    GTab:AddToggle("MM2_KillAll", { Title = "Auto Kill All (as Murderer)", Default = false, Callback = function() end })
    GTab:AddToggle("MM2_ShootMurd", { Title = "Auto Shoot Murderer (as Sheriff)", Default = false, Callback = function() end })

-- 3. Pet Simulator 99
elseif PlaceId == 8737899170 or string.find(LowerName, "pet simulator") then
    GTab:AddToggle("PS99_Coins", { Title = "Auto Break Coins / Breakables", Default = false, Callback = function() end })
    GTab:AddToggle("PS99_Eggs", { Title = "Auto Hatch Best Egg", Default = false, Callback = function() end })
    GTab:AddToggle("PS99_Zone", { Title = "Auto Unlock Next Zone", Default = false, Callback = function() end })
    GTab:AddToggle("PS99_Rank", { Title = "Auto Complete Rank Quests", Default = false, Callback = function() end })

-- 4. Bee Swarm Simulator
elseif PlaceId == 1537690962 or string.find(LowerName, "bee swarm") then
    GTab:AddToggle("BSS_Pollen", { Title = "Auto Pollen Farm", Default = false, Callback = function() end })
    GTab:AddToggle("BSS_Convert", { Title = "Auto Convert Honey at Hive", Default = false, Callback = function() end })
    GTab:AddToggle("BSS_Quests", { Title = "Auto Complete Bear Quests", Default = false, Callback = function() end })
    GTab:AddToggle("BSS_Tokens", { Title = "Auto Collect Tokens", Default = false, Callback = function() end })

-- 5. Slap Battles
elseif PlaceId == 9403852033 or string.find(LowerName, "slap battles") then
    GTab:AddToggle("SB_Aura", { Title = "Slap Aura (Auto Attack)", Default = false, Callback = function() end })
    GTab:AddToggle("SB_AntiRagdoll", { Title = "Anti Ragdoll / No Knockback", Default = false, Callback = function() end })
    GTab:AddToggle("SB_Slaps", { Title = "Auto Farm Slaps", Default = false, Callback = function() end })
    GTab:AddToggle("SB_Gloves", { Title = "Auto Get Badge Gloves", Default = false, Callback = function() end })

-- 6. Blox Fruits
elseif PlaceId == 2753915549 or PlaceId == 4442272183 or PlaceId == 7449423635 or string.find(LowerName, "blox fruits") then
    GTab:AddToggle("BF_Farm", { Title = "Auto Farm Level", Default = false, Callback = function() end })
    GTab:AddToggle("BF_Bone", { Title = "Auto Farm Bones", Default = false, Callback = function() end })
    GTab:AddToggle("BF_Chest", { Title = "Auto Farm Chests", Default = false, Callback = function() end })
    GTab:AddToggle("BF_Fruit", { Title = "Auto Store Fruits", Default = false, Callback = function() end })
    GTab:AddToggle("BF_Raid", { Title = "Auto Raid / Awakened", Default = false, Callback = function() end })

-- 7. Blade Ball
elseif PlaceId == 13772394625 or string.find(LowerName, "blade ball") then
    GTab:AddToggle("BB_Parry", { Title = "Auto Parry (Auto Block)", Default = false, Callback = function() end })
    GTab:AddToggle("BB_Spam", { Title = "Spam Parry (Clash)", Default = false, Callback = function() end })
    GTab:AddToggle("BB_Curve", { Title = "Auto Curve Ball", Default = false, Callback = function() end })

-- 8. Da Hood
elseif PlaceId == 2788229376 or string.find(LowerName, "da hood") then
    GTab:AddToggle("DH_Target", { Title = "Target Lock (Camlock)", Default = false, Callback = function() end })
    GTab:AddToggle("DH_AntiLock", { Title = "Anti Lock / Resolver", Default = false, Callback = function() end })
    GTab:AddToggle("DH_Speed", { Title = "Speed Glitch CFrame", Default = false, Callback = function() end })

-- 9. DONT SPLASH
elseif string.find(LowerName, "dont splash") or string.find(LowerName, "don't splash") then
    GTab:AddToggle("DS_AntiWater", { Title = "Anti Water / No Splash Damage", Default = false, Callback = function() end })
    GTab:AddToggle("DS_AutoWin", { Title = "Auto Survive Round", Default = false, Callback = function() end })
    GTab:AddToggle("DS_Coins", { Title = "Auto Collect Coins", Default = false, Callback = function() end })
    GTab:AddToggle("DS_SafeZone", { Title = "Teleport to High Safe Platform", Default = false, Callback = function() end })

-- 10. MOUSE
elseif string.find(LowerName, "mouse") then
    GTab:AddToggle("MS_Cheese", { Title = "Auto Collect Cheese", Default = false, Callback = function() end })
    GTab:AddToggle("MS_CatESP", { Title = "Cat / Enemy ESP", Default = false, Callback = function() end })
    GTab:AddToggle("MS_Escape", { Title = "Auto Escape to Hole", Default = false, Callback = function() end })
    GTab:AddToggle("MS_God", { Title = "Bypass Trap & Cat Damage", Default = false, Callback = function() end })

-- 11. Steal a Brainrot
elseif string.find(LowerName, "steal a brainrot") then
    GTab:AddToggle("SAB_Steal", { Title = "Auto Steal Nearest Brainrot", Default = false, Callback = function() end })
    GTab:AddToggle("SAB_Base", { Title = "Instant Teleport to Base", Default = false, Callback = function() end })
    GTab:AddToggle("SAB_Lock", { Title = "Auto Lock Base Door", Default = false, Callback = function() end })
    GTab:AddToggle("SAB_ESP", { Title = "Rare Brainrot ESP", Default = false, Callback = function() end })
    GTab:AddToggle("SAB_Collect", { Title = "Auto Collect Cash from Slots", Default = false, Callback = function() end })

-- 12. Steal an Egg
elseif string.find(LowerName, "steal an egg") then
    GTab:AddToggle("SAE_Steal", { Title = "Auto Steal Best Egg", Default = false, Callback = function() end })
    GTab:AddToggle("SAE_Nest", { Title = "Teleport Back to Nest", Default = false, Callback = function() end })
    GTab:AddToggle("SAE_Hatch", { Title = "Instant Hatch Eggs", Default = false, Callback = function() end })
    GTab:AddToggle("SAE_ESP", { Title = "Mythic Egg ESP", Default = false, Callback = function() end })

-- 13. Volley Bomb
elseif string.find(LowerName, "volley bomb") then
    GTab:AddToggle("VB_AutoHit", { Title = "Auto Hit / Spike Bomb", Default = false, Callback = function() end })
    GTab:AddToggle("VB_Predict", { Title = "Bomb Landing Trajectory ESP", Default = false, Callback = function() end })
    GTab:AddToggle("VB_Target", { Title = "Aim Spike at Weakest Player", Default = false, Callback = function() end })
    GTab:AddToggle("VB_AntiExplode", { Title = "Anti Knockback / Blast Shield", Default = false, Callback = function() end })

-- 14. Throw Food For Animals
elseif string.find(LowerName, "throw food for animals") then
    GTab:AddToggle("TFA_Feed", { Title = "Auto Throw Food to Animals", Default = false, Callback = function() end })
    GTab:AddToggle("TFA_Refill", { Title = "Auto Refill Food Basket", Default = false, Callback = function() end })
    GTab:AddToggle("TFA_Coins", { Title = "Auto Collect Animal Drops", Default = false, Callback = function() end })
    GTab:AddToggle("TFA_Upgrade", { Title = "Auto Buy Food Upgrades", Default = false, Callback = function() end })

-- 15. STAY ALIVE
elseif string.find(LowerName, "stay alive") then
    GTab:AddToggle("SA_KillAura", { Title = "Melee / Weapon Kill Aura", Default = false, Callback = function() end })
    GTab:AddToggle("SA_AutoHeal", { Title = "Auto Use Bandages / Medkits", Default = false, Callback = function() end })
    GTab:AddToggle("SA_LootESP", { Title = "Supply Crate & Weapon ESP", Default = false, Callback = function() end })
    GTab:AddToggle("SA_SafeTP", { Title = "Emergency Safe Zone Teleport", Default = false, Callback = function() end })

-- 16. Outrun
elseif string.find(LowerName, "outrun") then
    GTab:AddToggle("OR_AutoRun", { Title = "Auto Sprint & Obstacle Dodge", Default = false, Callback = function() end })
    GTab:AddToggle("OR_Stamina", { Title = "Infinite Stamina", Default = false, Callback = function() end })
    GTab:AddToggle("OR_ChaserESP", { Title = "Chaser / Monster ESP", Default = false, Callback = function() end })
    GTab:AddToggle("OR_Finish", { Title = "Teleport to Finish Line", Default = false, Callback = function() end })

-- 17. Brookhaven RP
elseif PlaceId == 4924922222 or string.find(LowerName, "brookhaven") then
    GTab:AddToggle("BH_Unlock", { Title = "Unlock All Houses / Vehicles", Default = false, Callback = function() end })
    GTab:AddToggle("BH_Speed", { Title = "Car Turbo Speed Boost", Default = false, Callback = function() end })
    GTab:AddToggle("BH_Rainbow", { Title = "Rainbow Name & Avatar", Default = false, Callback = function() end })
    GTab:AddToggle("BH_Fling", { Title = "Touch Fling Players", Default = false, Callback = function() end })
    GTab:AddButton({ Title = "Teleport to Secret Bunker", Callback = function() end })

-- 18. Fake an Egg
elseif string.find(LowerName, "fake an egg") then
    GTab:AddToggle("FAE_AutoFake", { Title = "Auto Disguise as Nearest Egg", Default = false, Callback = function() end })
    GTab:AddToggle("FAE_HunterESP", { Title = "Seeker / Hunter ESP", Default = false, Callback = function() end })
    GTab:AddToggle("FAE_Coins", { Title = "Auto Collect Hidden Coins", Default = false, Callback = function() end })
    GTab:AddToggle("FAE_Freeze", { Title = "Perfect Prop Lock (No Movement)", Default = false, Callback = function() end })

-- 19. 99 Nights in the Forest
elseif string.find(LowerName, "99 nights") then
    GTab:AddToggle("99N_Wood", { Title = "Auto Chop Wood & Gather Fuel", Default = false, Callback = function() end })
    GTab:AddToggle("99N_Campfire", { Title = "Auto Keep Campfire Lit", Default = false, Callback = function() end })
    GTab:AddToggle("99N_MonsterESP", { Title = "Forest Monster / Deer ESP", Default = false, Callback = function() end })
    GTab:AddToggle("99N_Food", { Title = "Auto Cook & Eat Food", Default = false, Callback = function() end })
    GTab:AddToggle("99N_God", { Title = "Night Survival Godmode", Default = false, Callback = function() end })

-- 20. Grow a Garden & Grow a Garden 2
elseif string.find(LowerName, "grow a garden") then
    GTab:AddToggle("GG_Plant", { Title = "Auto Plant Seeds in Plot", Default = false, Callback = function() end })
    GTab:AddToggle("GG_Water", { Title = "Auto Water & Fertilize Crops", Default = false, Callback = function() end })
    GTab:AddToggle("GG_Harvest", { Title = "Auto Harvest Ripe Crops", Default = false, Callback = function() end })
    GTab:AddToggle("GG_Sell", { Title = "Auto Sell Harvest at Market", Default = false, Callback = function() end })
    GTab:AddToggle("GG_BuySeeds", { Title = "Auto Buy Rare Seeds", Default = false, Callback = function() end })

-- 21. Huss Valley
elseif string.find(LowerName, "huss valley") then
    GTab:AddToggle("HV_Farm", { Title = "Auto Farm Valley Quests", Default = false, Callback = function() end })
    GTab:AddToggle("HV_Loot", { Title = "Auto Collect Valley Treasures", Default = false, Callback = function() end })
    GTab:AddToggle("HV_ESP", { Title = "NPC & Player ESP", Default = false, Callback = function() end })
    GTab:AddToggle("HV_Stamina", { Title = "Infinite Sprint Stamina", Default = false, Callback = function() end })

-- 22. BE TINY AND ROB GRANDPA
elseif string.find(LowerName, "be tiny and rob grandpa") or string.find(LowerName, "rob grandpa") then
    GTab:AddToggle("RG_Steal", { Title = "Auto Steal Grandpa's Items", Default = false, Callback = function() end })
    GTab:AddToggle("RG_GrandpaESP", { Title = "Grandpa Location & Vision ESP", Default = false, Callback = function() end })
    GTab:AddToggle("RG_CashIn", { Title = "Instant Teleport Loot to Base", Default = false, Callback = function() end })
    GTab:AddToggle("RG_Invisible", { Title = "Stealth Mode (Anti Detection)", Default = false, Callback = function() end })

-- 23. Sharp
elseif string.find(LowerName, "sharp") then
    GTab:AddToggle("SH_AutoSwing", { Title = "Auto Swing / Sharpen Blade", Default = false, Callback = function() end })
    GTab:AddToggle("SH_KillAura", { Title = "Blade Kill Aura", Default = false, Callback = function() end })
    GTab:AddToggle("SH_Parry", { Title = "Auto Block / Parry Strike", Default = false, Callback = function() end })
    GTab:AddToggle("SH_Sell", { Title = "Auto Sell Power / Upgrade", Default = false, Callback = function() end })

-- Generic Support (Fallback)
else
    GTab:AddToggle("GEN_Farm", { Title = "Auto Farm Mobs / Quests", Default = false, Callback = function() end })
    GTab:AddToggle("GEN_Attack", { Title = "Fast Attack / Auto Swing", Default = false, Callback = function() end })
    GTab:AddToggle("GEN_Loot", { Title = "Auto Collect Loot / Coins", Default = false, Callback = function() end })
    GTab:AddToggle("GEN_ESP", { Title = "Player & Entity ESP", Default = false, Callback
