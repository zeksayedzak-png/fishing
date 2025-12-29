-- ================================================
-- ⚡ BLOX FRUITS AUTO FISHER v2.0
-- 🎯 SKIPS WAITING TIMES - MOBILE COMPATIBLE
-- ================================================

-- Mobile check
local IS_MOBILE = game:GetService("UserInputService").TouchEnabled
if IS_MOBILE then 
    task.wait(3) -- وقت تحميل أطول للجوال
    print("📱 Mobile mode detected")
end

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local plr = Players.LocalPlayer
local fishingActive = false

print("🎣 Blox Fruits Auto Fisher Loading...")

-- ================================================
-- ⚡ CORE FISHING FUNCTIONS
-- ================================================

local function FIND_FISHING_REMOTE()
    -- البحث عن RemoteEvent الخاص بالصيد
    local fishingRemotes = {}
    
    for _, obj in pairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") then
            local name = obj.Name:lower()
            if name:find("fish") or name:find("catch") or name:find("rod") then
                table.insert(fishingRemotes, obj)
            end
        end
    end
    
    -- Also check game.Workspace for fishing spots
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("RemoteEvent") and obj.Name:lower():find("fish") then
            table.insert(fishingRemotes, obj)
        end
    end
    
    return fishingRemotes
end

local function QUICK_FISH_CYCLE()
    if not fishingActive then return end
    
    print("⚡ Starting quick fishing cycle...")
    
    local remotes = FIND_FISHING_REMOTE()
    
    if #remotes == 0 then
        print("❌ No fishing remotes found")
        return false
    end
    
    -- استخدام أول Remote
    local fishingRemote = remotes[1]
    print("✅ Using fishing remote:", fishingRemote.Name)
    
    -- 1. Quick Cast (3 seconds instead of 20)
    task.spawn(function()
        local success = pcall(function()
            fishingRemote:FireServer({
                action = "cast",
                speed = "fast",
                player = plr
            })
        end)
        
        if success then
            print("🎣 Quick cast sent (3s)")
            task.wait(3) -- انتظار قصير
        end
    end)
    
    task.wait(3.5)
    
    -- 2. Quick Bite (1 second instead of 3-10)
    task.spawn(function()
        pcall(function()
            fishingRemote:FireServer({
                action = "bite",
                fishType = "random",
                instant = true
            })
            print("🐟 Quick bite (1s)")
        end)
    end)
    
    task.wait(1.5)
    
    -- 3. Quick Reel (1 second instead of 5)
    task.spawn(function()
        pcall(function()
            fishingRemote:FireServer({
                action = "reel",
                speed = "fast",
                success = true
            })
            print("🌀 Quick reel (1s)")
        end)
    end)
    
    print("✅ Fishing cycle completed in ~5 seconds")
    return true
end

-- ================================================
-- 📱 MOBILE-OPTIMIZED UI
-- ================================================

local function CREATE_FISHING_UI()
    -- تنظيف الواجهات القديمة
    pcall(function()
        for _, gui in pairs(plr.PlayerGui:GetChildren()) do
            if gui.Name:find("AutoFish") then
                gui:Destroy()
            end
        end
    end)
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "AutoFishMobile"
    gui.ResetOnSpawn = false
    
    -- الإطار الرئيسي (صغير)
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0.25, 0, 0.12, 0) -- أصغر حجماً
    main.Position = UDim2.new(0.02, 0, 0.15, 0) -- أعلى اليسار
    main.BackgroundColor3 = Color3.fromRGB(30, 40, 60)
    main.BorderColor3 = Color3.fromRGB(0, 200, 255)
    main.BorderSizePixel = 2
    
    -- العنوان الصغير
    local title = Instance.new("TextLabel")
    title.Text = "⚡ AUTO FISH"
    title.Size = UDim2.new(1, 0, 0.35, 0)
    title.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 12 -- أصغر
    
    -- زر التشغيل/الإيقاف
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Text = "🎣 START"
    toggleBtn.Size = UDim2.new(0.9, 0, 0.4, 0)
    toggleBtn.Position = UDim2.new(0.05, 0, 0.4, 0)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 0)
    toggleBtn.TextColor3 = Color3.new(1, 1, 1)
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextSize = 10
    
    -- حالة التشغيل
    local status = Instance.new("TextLabel")
    status.Text = "Ready"
    status.Size = UDim2.new(0.9, 0, 0.2, 0)
    status.Position = UDim2.new(0.05, 0, 0.82, 0)
    status.BackgroundTransparency = 1
    status.TextColor3 = Color3.fromRGB(150, 255, 150)
    status.Font = Enum.Font.Gotham
    status.TextSize = 8
    status.TextWrapped = true
    
    -- تجميع الواجهة
    title.Parent = main
    toggleBtn.Parent = main
    status.Parent = main
    main.Parent = gui
    gui.Parent = plr.PlayerGui
    
    -- ================================================
    -- زر التشغيل/الإيقاف
    -- ================================================
    
    toggleBtn.MouseButton1Click:Connect(function()
        fishingActive = not fishingActive
        
        if fishingActive then
            toggleBtn.Text = "⏹ STOP"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
            status.Text = "Fishing..."
            
            -- بدء الصيد التلقائي
            task.spawn(function()
                while fishingActive do
                    local success = QUICK_FISH_CYCLE()
                    
                    if not success then
                        status.Text = "No fish remotes"
                        fishingActive = false
                        toggleBtn.Text = "🎣 START"
                        toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 0)
                        break
                    end
                    
                    -- انتظار بين الدورات
                    task.wait(2)
                    
                    if fishingActive then
                        status.Text = "Cycle complete\nNext in 2s"
                    end
                end
            end)
            
        else
            toggleBtn.Text = "🎣 START"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 0)
            status.Text = "Stopped"
        end
    end)
    
    -- جعل الواجهة قابلة للسحب (للجوال)
    local dragging = false
    local dragStart = Vector2.new(0, 0)
    local startPos = main.Position
    
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end)
    
    title.InputEnded:Connect(function()
        dragging = false
    end)
    
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
    
    return gui
end

-- ================================================
-- 🔄 AUTO-FIND FISHING SPOT
-- ================================================

local function FIND_FISHING_SPOT()
    print("🔍 Searching for fishing spot...")
    
    -- البحث عن مناطق الصيد
    local fishingSpots = {}
    
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj.Name:find("Fish") or obj.Name:find("Water") or 
           obj.Name:find("Ocean") or obj.Name:find("Sea") then
            
            -- إذا كان له ClickDetector (مكان صيد)
            if obj:FindFirstChild("ClickDetector") then
                table.insert(fishingSpots, {
                    object = obj,
                    position = obj:GetPivot().Position
                })
            end
        end
    end
    
    if #fishingSpots > 0 then
        print("✅ Found", #fishingSpots, "fishing spots")
        return fishingSpots[1] -- إرجاع أول مكان
    end
    
    return nil
end

-- ================================================
-- 🚀 INITIALIZATION
-- ================================================

print("\n" .. string.rep("=", 40))
print("🎣 BLOX FRUITS AUTO FISHER v2.0")
print("⚡ Fishing time: ~5 seconds per cycle")
print("📱 Mobile Optimized")
print(string.rep("=", 40))

-- انتظار تحميل اللعبة
task.wait(IS_MOBILE and 4 or 2)

-- البحث عن مكان الصيد
local spot = FIND_FISHING_SPOT()
if spot then
    print("📍 Found fishing spot at:", 
          math.floor(spot.position.X), 
          math.floor(spot.position.Y), 
          math.floor(spot.position.Z))
else
    print("⚠️ No fishing spot found - Try near water")
end

-- تحميل الواجهة
CREATE_FISHING_UI()

print("\n✅ Auto Fisher Ready!")
print("🎣 Click START to begin quick fishing")
print("⚡ Each cycle takes ~5 seconds")

-- تصدير الدوال
_G.startFishing = function()
    fishingActive = true
    return QUICK_FISH_CYCLE()
end

_G.stopFishing = function()
    fishingActive = false
    return "Fishing stopped"
end

return {
    start = _G.startFishing,
    stop = _G.stopFishing,
    version = "2.0-mobile"
}
