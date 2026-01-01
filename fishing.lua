-- 💰 CURRENCY & ECONOMY SCANNER
-- Mobile Version
-- loadstring(game:HttpGet("YOUR_GITHUB_URL"))()

local plr = game.Players.LocalPlayer
local rs = game:GetService("ReplicatedStorage")
local ws = game:GetService("Workspace")

-- نظام المسح الشامل
local CurrencyScanner = {
    foundCurrencies = {},
    foundRemotes = {},
    foundData = {},
    scanComplete = false,
    
    -- 1. البحث عن أنواع العملات
    scanCurrencyTypes = function(self)
        print("🔍 يبحث عن أنواع العملات...")
        
        -- قائمة العملات المعروفة في Blox Fruits
        local knownCurrencies = {
            "Beli", "Fragments", "Candy", "ChristmasCandy", "HallowCandy",
            "Money", "Cash", "Coins", "Tokens", "Gems", "Diamonds",
            "Robux", "Premium", "Points", "XP", "Experience"
        }
        
        -- البحث في leaderstats
        for _, player in pairs(game.Players:GetPlayers()) do
            local stats = player:FindFirstChild("leaderstats")
            if stats then
                for _, stat in pairs(stats:GetChildren()) do
                    if stat:IsA("IntValue") or stat:IsA("NumberValue") then
                        local name = stat.Name:lower()
                        for _, currency in pairs(knownCurrencies) do
                            if name:find(currency:lower()) then
                                table.insert(self.foundCurrencies, {
                                    type = "PlayerStat",
                                    name = stat.Name,
                                    player = player.Name,
                                    value = stat.Value,
                                    path = stat:GetFullName()
                                })
                            end
                        end
                    end
                end
            end
        end
        
        -- البحث في DataStores
        local dataStores = {
            rs:FindFirstChild("Data"),
            rs:FindFirstChild("PlayerData"),
            rs:FindFirstChild("UserData"),
            rs:FindFirstChild("SaveData")
        }
        
        for _, dataStore in pairs(dataStores) do
            if dataStore then
                for _, data in pairs(dataStore:GetDescendants()) do
                    if data:IsA("Folder") or data:IsA("ModuleScript") then
                        local name = data.Name:lower()
                        for _, currency in pairs(knownCurrencies) do
                            if name:find(currency:lower()) then
                                table.insert(self.foundCurrencies, {
                                    type = "DataStore",
                                    name = data.Name,
                                    path = data:GetFullName()
                                })
                            end
                        end
                    end
                end
            end
        end
    end,
    
    -- 2. البحث عن الـ Remotes المالية
    scanMoneyRemotes = function(self)
        print("🔍 يبحث عن Remotes مالية...")
        
        -- كلمات البحث عن العمليات المالية
        local moneyKeywords = {
            "money", "cash", "beli", "fragments", "coins",
            "currency", "add", "remove", "give", "take",
            "purchase", "buy", "sell", "trade", "shop",
            "reward", "claim", "collect", "earn", "gain"
        }
        
        -- البحث في كل الـ Remotes
        for _, obj in pairs(rs:GetDescendants()) do
            if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                local name = obj.Name:lower()
                
                for _, keyword in pairs(moneyKeywords) do
                    if name:find(keyword) then
                        table.insert(self.foundRemotes, {
                            type = obj.ClassName,
                            name = obj.Name,
                            path = obj:GetFullName(),
                            fullPath = obj:GetFullName()
                        })
                        break
                    end
                end
            end
        end
    end,
    
    -- 3. البحث عن أنظمة المتاجر
    scanShopSystems = function(self)
        print("🔍 يبحث عن أنظمة المتاجر...")
        
        local shopKeywords = {
            "shop", "store", "market", "vendor", "merchant",
            "buy", "sell", "trade", "purchase", "commerce"
        }
        
        -- البحث عن مجلدات المتاجر
        for _, obj in pairs(rs:GetDescendants()) do
            if obj:IsA("Folder") or obj:IsA("Model") then
                local name = obj.Name:lower()
                
                for _, keyword in pairs(shopKeywords) do
                    if name:find(keyword) then
                        table.insert(self.foundData, {
                            type = "ShopSystem",
                            name = obj.Name,
                            path = obj:GetFullName(),
                            children = #obj:GetChildren()
                        })
                        break
                    end
                end
            end
        end
    end,
    
    -- 4. البحث عن أنظمة المكافآت
    scanRewardSystems = function(self)
        print("🔍 يبحث عن أنظمة المكافآت...")
        
        local rewardKeywords = {
            "reward", "prize", "gift", "present", "bonus",
            "daily", "login", "quest", "mission", "task",
            "achievement", "milestone", "reward", "loot"
        }
        
        -- البحث في ReplicatedStorage
        for _, obj in pairs(rs:GetDescendants()) do
            local name = obj.Name:lower()
            
            for _, keyword in pairs(rewardKeywords) do
                if name:find(keyword) then
                    table.insert(self.foundData, {
                        type = "RewardSystem",
                        name = obj.Name,
                        path = obj:GetFullName(),
                        class = obj.ClassName
                    })
                    break
                end
            end
        end
    end,
    
    -- 5. البحث عن أنظمة الـ Gamepass
    scanGamepassSystems = function(self)
        print("🔍 يبحث عن أنظمة Gamepass...")
        
        local gamepassKeywords = {
            "gamepass", "premium", "exclusive", "vip", "pro",
            "unlock", "purchase", "buy", "paid", "premium"
        }
        
        for _, obj in pairs(rs:GetDescendants()) do
            local name = obj.Name:lower()
            
            for _, keyword in pairs(gamepassKeywords) do
                if name:find(keyword) then
                    table.insert(self.foundData, {
                        type = "GamepassSystem",
                        name = obj.Name,
                        path = obj:GetFullName(),
                        class = obj.ClassName
                    })
                    break
                end
            end
        end
    end,
    
    -- 6. تنفيذ المسح الكامل
    executeFullScan = function(self)
        print("🚀 بدء المسح الشامل للأنظمة المالية...")
        
        self.foundCurrencies = {}
        self.foundRemotes = {}
        self.foundData = {}
        
        self:scanCurrencyTypes()
        task.wait(0.5)
        
        self:scanMoneyRemotes()
        task.wait(0.5)
        
        self:scanShopSystems()
        task.wait(0.5)
        
        self:scanRewardSystems()
        task.wait(0.5)
        
        self:scanGamepassSystems()
        
        self.scanComplete = true
        
        return self:generateReport()
    end,
    
    -- 7. إنشاء التقرير
    generateReport = function(self)
        local report = "💰 تقرير الأنظمة المالية:\n\n"
        
        report = report .. "🎯 العملات الموجودة (" .. #self.foundCurrencies .. "):\n"
        for i, currency in ipairs(self.foundCurrencies) do
            report = report .. i .. ". " .. currency.name .. " (" .. currency.type .. ")\n"
            report = report .. "   ↳ " .. currency.path .. "\n"
            if currency.value then
                report = report .. "   ↳ القيمة: " .. currency.value .. "\n"
            end
            report = report .. "\n"
        end
        
        report = report .. "\n🔌 Remotes مالية (" .. #self.foundRemotes .. "):\n"
        for i, remote in ipairs(self.foundRemotes) do
            report = report .. i .. ". " .. remote.name .. " (" .. remote.type .. ")\n"
            report = report .. "   ↳ " .. remote.path .. "\n\n"
        end
        
        report = report .. "\n🏪 أنظمة متاجر (" .. #self.foundData .. "):\n"
        for i, system in ipairs(self.foundData) do
            report = report .. i .. ". " .. system.name .. " (" .. system.type .. ")\n"
            report = report .. "   ↳ " .. system.path .. "\n\n"
        end
        
        report = report .. "\n📊 الإحصائيات:\n"
        report = report .. "• العملات: " .. #self.foundCurrencies .. "\n"
        report = report .. "• Remotes: " .. #self.foundRemotes .. "\n"
        report = report .. "• الأنظمة: " .. #self.foundData .. "\n"
        report = report .. "• المسح: " .. (self.scanComplete and "مكتمل ✅" or "غير مكتمل ❌")
        
        return report
    end,
    
    -- 8. نسخ التقرير للحافظة
    copyToClipboard = function(self)
        if not self.scanComplete then
            return false, "❌ المسح غير مكتمل"
        end
        
        local report = self:generateReport()
        
        if setclipboard then
            setclipboard(report)
            return true, "✅ تم نسخ التقرير للحافظة!"
        elseif writeclipboard then
            writeclipboard(report)
            return true, "✅ تم نسخ التقرير للحافظة!"
        else
            return false, "❌ النسخ للحافظة غير متاح"
        end
    end
}

-- 📱 واجهة المسح
local ui = Instance.new("ScreenGui")
ui.Name = "CurrencyScannerUI"
ui.ResetOnSpawn = false

local main = Instance.new("Frame")
main.Size = UDim2.new(0.45, 0, 0.4, 0)
main.Position = UDim2.new(0.5, 0, 0.1, 0)
main.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
main.Active = true
main.Draggable = true

local title = Instance.new("TextLabel")
title.Text = "💰 CURRENCY SCANNER"
title.Size = UDim2.new(1, 0, 0.15, 0)
title.BackgroundColor3 = Color3.fromRGB(0, 150, 200)

local scanBtn = Instance.new("TextButton")
scanBtn.Text = "🔍 بدء المسح الشامل"
scanBtn.Size = UDim2.new(0.9, 0, 0.2, 0)
scanBtn.Position = UDim2.new(0.05, 0, 0.2, 0)
scanBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)

local copyBtn = Instance.new("TextButton")
copyBtn.Text = "📋 نسخ التقرير"
copyBtn.Size = UDim2.new(0.9, 0, 0.2, 0)
copyBtn.Position = UDim2.new(0.05, 0, 0.45, 0)
copyBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 200)
copyBtn.Visible = false

local resultsBox = Instance.new("TextLabel")
resultsBox.Text = "اضغط 'بدء المسح' لبدء البحث..."
resultsBox.Size = UDim2.new(0.9, 0, 0.4, 0)
resultsBox.Position = UDim2.new(0.05, 0, 0.7, 0)
resultsBox.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
resultsBox.TextColor3 = Color3.new(1, 1, 1)
resultsBox.TextWrapped = true
resultsBox.TextXAlignment = Enum.TextXAlignment.Left
resultsBox.TextYAlignment = Enum.TextYAlignment.Top
resultsBox.ClipsDescendants = true

-- شريط التمرير
local scrollBar = Instance.new("Frame")
scrollBar.Size = UDim2.new(0.05, 0, 0.4, 0)
scrollBar.Position = UDim2.new(0.95, 0, 0.7, 0)
scrollBar.BackgroundColor3 = Color3.fromRGB(100, 100, 100)

-- أحداث الأزرار
scanBtn.MouseButton1Click:Connect(function()
    scanBtn.Text = "⏳ جاري المسح..."
    resultsBox.Text = "🔍 يبحث عن العملات...\n🔌 يبحث عن Remotes...\n🏪 يبحث عن المتاجر..."
    
    task.spawn(function()
        local report = CurrencyScanner:executeFullScan()
        
        scanBtn.Text = "✅ المسح مكتمل"
        scanBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
        copyBtn.Visible = true
        
        -- عرض النتائج
        local stats = "📊 الإحصائيات:\n"
        stats = stats .. "• العملات: " .. #CurrencyScanner.foundCurrencies .. "\n"
        stats = stats .. "• Remotes: " .. #CurrencyScanner.foundRemotes .. "\n"
        stats = stats .. "• الأنظمة: " .. #CurrencyScanner.foundData .. "\n\n"
        stats = stats .. "🔍 تفاصيل في الحافظة..."
        
        resultsBox.Text = stats
        
        -- طباعة في الكونسول
        print("\n" .. string.rep("=", 50))
        print("💰 تقرير المسح المالي:")
        print(string.rep("=", 50))
        print(report)
    end)
end)

copyBtn.MouseButton1Click:Connect(function()
    copyBtn.Text = "⏳ جاري النسخ..."
    
    local success, message = CurrencyScanner:copyToClipboard()
    
    copyBtn.Text = message
    resultsBox.Text = resultsBox.Text .. "\n\n" .. message
    
    task.wait(2)
    copyBtn.Text = "📋 نسخ التقرير"
end)

-- التجميع
title.Parent = main
scanBtn.Parent = main
copyBtn.Parent = main
resultsBox.Parent = main
scrollBar.Parent = main
main.Parent = ui
ui.Parent = plr.PlayerGui

print("💰 CURRENCY SCANNER - READY!")
print("🔍 يبحث عن:")
print("   • العملات (Beli, Candy, Fragments)")
print("   • Remotes مالية")
print("   • أنظمة المتاجر")
print("   • أنظمة المكافآت")
print("   • أنظمة Gamepass")
