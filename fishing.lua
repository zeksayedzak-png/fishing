-- ================================================
-- ⚠️ BLOX FRUITS FISHING TOOL - USE AT YOUR OWN RISK
-- 🎯 Reduces fishing time significantly
-- 📱 Mobile: loadstring(game:HttpGet(""))()
-- ================================================

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local plr = Players.LocalPlayer

print("⚡ Fishing Tool Loaded - USE CAREFULLY")

-- ================================================
-- ⚡ MAIN FISHING MODULE
-- ================================================

local FAST_FISH = {
    -- إعدادات الوقت السريع
    Settings = {
        castDelay = 3,      -- 3 ثواني بدل 20
        biteDelay = 1,      -- 1 ثانية بدل 3-10
        reelDelay = 1       -- 1 ثانية بدل 5
    },
    
    -- البحث عن أدوات الصيد
    FindFishingTools = function()
        local tools = {}
        
        -- البحث عن سنارة
        for _, tool in pairs(Workspace:GetDescendants()) do
            if tool.Name:find("Fishing") or tool.Name:find("Rod") then
                if tool:IsA("Tool") then
                    table.insert(tools, tool)
                end
            end
        end
        
        return tools
    end,
    
    -- تفعيل الصيد السريع
    ActivateFastFishing = function()
        print("🎯 Activating fast fishing mode...")
        
        -- 1. البحث عن Remote الخاص بالصيد
        local fishingRemote = nil
        for _, remote in pairs(ReplicatedStorage:GetDescendants()) do
            if remote:IsA("RemoteEvent") then
                local name = remote.Name:lower()
                if name:find("fish") or name:find("cast") or name:find("catch") then
                    fishingRemote = remote
                    break
                end
            end
        end
        
        if not fishingRemote then
            print("❌ No fishing remote found!")
            return false
        end
        
        print("✅ Found fishing remote: " .. fishingRemote.Name)
        
        -- 2. محاكاة عملية الصيد السريعة
        local function quickFish()
            -- إرسال طلب الصيد
            local success = pcall(function()
                fishingRemote:FireServer({
                    action = "cast",
                    player = plr,
                    fastMode = true
                })
            end)
            
            if success then
                -- انتظار قصير
                task.wait(FAST_FISH.Settings.castDelay)
                
                -- محاكاة التقاط السمكة
                fishingRemote:FireServer({
                    action = "catch",
                    fishId = math.random(1, 100),
                    instant = true
                })
                
                print("✅ Quick fish completed in " .. FAST_FISH.Settings.castDelay + FAST_FISH.Settings.biteDelay .. "s")
                return true
            end
            
            return false
        end
        
        return quickFish
    end
}

-- ================================================
-- 📱 MOBILE COMPATIBLE UI
-- ================================================

local function CREATE_FISHING_UI()
    local gui = Instance.new("ScreenGui")
    gui.Name = "FastFishUI"
    gui.Parent = plr.PlayerGui
    
    -- إطار رئيسي (نصف صغير)
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0.25, 0, 0.15, 0) -- نصف حجم عادي
    main.Position = UDim2.new(0.37, 0, 0.02, 0) -- أعلى الشاشة
    main.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    main.BorderSizePixel = 2
    main.BorderColor3 = Color3.fromRGB(0, 200, 100)
    
    -- عنوان صغير
    local title = Instance.new("TextLabel")
    title.Text = "⚡ FAST FISH"
    title.Size = UDim2.new(1, 0, 0.3, 0)
    title.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 12 -- أصغر
    
    -- زر التشغيل
    local button = Instance.new("TextButton")
    button.Text = "🎣 START (3s)"
    button.Size = UDim2.new(0.9, 0, 0.5, 0)
    button.Position = UDim2.new(0.05, 0, 0.35, 0)
    button.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 10
    
    -- حالة التشغيل
    local status = Instance.new("TextLabel")
    status.Text = "Ready"
    status.Size = UDim2.new(1, 0, 0.2, 0)
    status.Position = UDim2.new(0, 0, 0.85, 0)
    status.BackgroundTransparency = 1
    status.TextColor3 = Color3.fromRGB(150, 255, 150)
    status.TextSize = 9
    status.Font = Enum.Font.Gotham
    
    -- تجميع الواجهة
    title.Parent = main
    button.Parent = main
    status.Parent = main
    main.Parent = gui
    
    -- تفعيل الزر
    local isFishing = false
    button.MouseButton1Click:Connect(function()
        if isFishing then return end
        
        isFishing = true
        button.Text = "⏳ FISHING..."
        status.Text = "Starting fast fishing..."
        
        task.spawn(function()
            local fishFunction = FAST_FISH.ActivateFastFishing()
            
            if fishFunction then
                -- تشغيل دورة صيد سريعة
                for i = 1, 5 do -- 5 محاولات
                    if not isFishing then break end
                    
                    status.Text = "Fish " .. i .. "/5"
                    local success = fishFunction()
                    
                    if success then
                        button.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
                        task.wait(1) -- انتظار بين المحاولات
                    else
                        button.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
                        break
                    end
                end
            end
            
            button.Text = "🎣 START (3s)"
            status.Text = "Complete"
            isFishing = false
            
            task.wait(2)
            status.Text = "Ready"
            button.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        end)
    end)
    
    return gui
end

-- ================================================
-- 🚀 التشغيل التلقائي
-- ================================================

print("\n" .. string.rep("⚠️", 30))
print("🎣 FAST FISHING TOOL ACTIVATED")
print("⚡ Fishing time reduced to 3-5 seconds")
print("📱 Mobile compatible")
print(string.rep("⚠️", 30))
print("\n⛔ USE AT YOUR OWN RISK!")
print("⛔ May result in ban!")
print("⛔ For testing purposes only!")

-- انتظار ثم تحميل الواجهة
task.wait(1)
CREATE_FISHING_UI()

print("\n✅ Tool loaded successfully!")
print("🎣 Click START to begin fast fishing")
