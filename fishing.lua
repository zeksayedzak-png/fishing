-- Global Inspector for Mobile
-- تشغيل: loadstring(game:HttpGet("https://pastebin.com/raw/yourlink"))()

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "🔍 _G Inspector - Mobile",
    LoadingTitle = "جاري تحميل المفتش...",
    LoadingSubtitle = "خاص بالفحص الأمني",
    ConfigurationSaving = { Enabled = false }
})

-- تبويب _G الرئيسي
local GTab = Window:CreateTab("_G Inspector", nil)
local ScanBtn = GTab:CreateSection("المسح")

-- زر مسح _G
GTab:CreateButton({
    Name = "🔍 مسح _G بالكامل",
    Callback = function()
        local ResultsTab = Window:CreateTab("📊 نتائج _G", nil)
        
        local count = 0
        local tablesFound = 0
        local functionsFound = 0
        
        -- مسح كل المفاتيح في _G
        for key, value in pairs(_G) do
            count = count + 1
            local valueType = typeof(value)
            
            if valueType == "table" then
                tablesFound = tablesFound + 1
                
                -- إنشاء قسم للجدول
                local tableSection = ResultsTab:CreateSection("📁 جدول: " .. key)
                
                -- محاولة عرض محتويات الجدول
                local success, subKeys = pcall(function()
                    local keys = {}
                    for k, v in pairs(value) do
                        table.insert(keys, tostring(k) .. " = " .. tostring(v))
                    end
                    return keys
                end)
                
                if success and #subKeys > 0 then
                    for i, item in ipairs(subKeys) do
                        if i <= 20 then  -- عرض أول 20 عنصر فقط
                            ResultsTab:CreateLabel("  ├─ " .. item)
                        end
                    end
                    if #subKeys > 20 then
                        ResultsTab:CreateLabel("  └─ ... و " .. (#subKeys-20) .. " أكثر")
                    end
                end
                
            elseif valueType == "function" then
                functionsFound = functionsFound + 1
                ResultsTab:CreateLabel("🔧 دالة: " .. key .. "()")
                
            elseif valueType == "string" then
                if #tostring(value) < 50 then
                    ResultsTab:CreateLabel("📝 نص: " .. key .. " = '" .. value .. "'")
                else
                    ResultsTab:CreateLabel("📝 نص: " .. key .. " = [طويل " .. #value .. " حرف]")
                end
                
            elseif valueType == "number" then
                ResultsTab:CreateLabel("🔢 رقم: " .. key .. " = " .. value)
                
            elseif valueType == "boolean" then
                ResultsTab:CreateLabel("⚡ منطقي: " .. key .. " = " .. tostring(value))
                
            else
                ResultsTab:CreateLabel("❓ " .. valueType .. ": " .. key)
            end
        end
        
        -- عرض الإحصاءات
        local StatsSection = ResultsTab:CreateSection("📈 الإحصاءات")
        ResultsTab:CreateLabel("🔑 إجمالي المفاتيح: " .. count)
        ResultsTab:CreateLabel("📁 الجداول: " .. tablesFound)
        ResultsTab:CreateLabel("🔧 الدوال: " .. functionsFound)
        
        -- زر التصدير
        ResultsTab:CreateButton({
            Name = "💾 تصدير النتائج",
            Callback = function()
                local export = "-- _G Dump - " .. os.date("%Y-%m-%d %H:%M:%S") .. "\n\n"
                
                for key, value in pairs(_G) do
                    export = export .. key .. " = " .. tostring(value) .. " [" .. typeof(value) .. "]\n"
                end
                
                setclipboard(export)
                Rayfield:Notify({
                    Title = "تم",
                    Content = "نسخت النتائج للحافظة",
                    Duration = 3
                })
            end
        })
    end
})

-- تبويب البحث المتقدم
local SearchTab = Window:CreateTab("بحث متقدم", nil)

local searchTerm = ""
SearchTab:CreateInput({
    Name = "🔎 البحث في _G",
    PlaceholderText = "أدخل كلمة للبحث",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        searchTerm = Text:lower()
    end
})

SearchTab:CreateButton({
    Name = "🔍 بحث",
    Callback = function()
        if searchTerm == "" then return end
        
        local SearchResults = Window:CreateTab("نتائج البحث: " .. searchTerm, nil)
        local found = 0
        
        for key, value in pairs(_G) do
            if string.find(key:lower(), searchTerm) then
                found = found + 1
                SearchResults:CreateLabel("🎯 " .. key .. " = " .. tostring(value) .. " [" .. typeof(value) .. "]")
                
                -- إذا كان جدول، ابحث في محتوياته أيضاً
                if typeof(value) == "table" then
                    pcall(function()
                        for k, v in pairs(value) do
                            if string.find(tostring(k):lower(), searchTerm) or 
                               string.find(tostring(v):lower(), searchTerm) then
                                SearchResults:CreateLabel("  ├─ " .. tostring(k) .. " = " .. tostring(v))
                            end
                        end
                    end)
                end
            end
        end
        
        if found == 0 then
            SearchResults:CreateLabel("❌ لا توجد نتائج")
        else
            SearchResults:CreateLabel("✅ وجدت: " .. found .. " نتيجة")
        end
    end
})

-- تبويب الأوامر التنفيذية
local ExecTab = Window:CreateTab("أوامر تنفيذية", nil)

local commandInput = ""
ExecTab:CreateInput({
    Name = "⚡ تنفيذ في _G",
    PlaceholderText = "_G.Players = nil",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        commandInput = Text
    end
})

ExecTab:CreateButton({
    Name = "▶️ تنفيذ",
    Callback = function()
        if commandInput == "" then return end
        
        local success, result = pcall(function()
            return loadstring("return " .. commandInput)()
        end)
        
        if not success then
            -- جرب كبيان تنفيذي
            success, result = pcall(function()
                loadstring(commandInput)()
                return "تم التنفيذ"
            end)
        end
        
        Rayfield:Notify({
            Title = success and "✅ نجاح" or "❌ فشل",
            Content = tostring(result),
            Duration = 5
        })
    end
})

-- أمثلة سريعة
ExecTab:CreateSection("أمثلة:")
ExecTab:CreateButton({
    Name = "مسح _G بالكامل",
    Callback = function()
        for k, v in pairs(_G) do
            if k ~= "_G" and k ~= "script" then
                _G[k] = nil
            end
        end
        Rayfield:Notify({
            Title = "تم",
            Content = "تم مسح _G",
            Duration = 3
        })
    end
})

ExecTab:CreateButton({
    Name = "إضافة متغير اختباري",
    Callback = function()
        _G.TEST_VAR = "Hello from Inspector!"
        Rayfield:Notify({
            Title = "تم",
            Content = "تم إضافة _G.TEST_VAR",
            Duration = 3
        })
    end
})

-- تبويب المراقبة
local MonitorTab = Window:CreateTab("مراقبة حية", nil)

local monitoring = false
local monitorData = {}

MonitorTab:CreateButton({
    Name = "👁️ بدء المراقبة",
    Callback = function()
        monitoring = true
        monitorData = {}
        
        -- نسخ _G الحالي
        for k, v in pairs(_G) do
            monitorData[k] = {value = v, type = typeof(v)}
        end
        
        Rayfield:Notify({
            Title = "بدء المراقبة",
            Content = "جاري تتبع التغييرات في _G",
            Duration = 3
        })
        
        -- تحديث دوري
        while monitoring do
            wait(2)
            
            local changes = 0
            for k, v in pairs(_G) do
                if not monitorData[k] then
                    changes = changes + 1
                    print("➕ إضافة جديدة:", k, "=", v)
                elseif monitorData[k].value ~= v then
                    changes = changes + 1
                    print("✏️ تغيير:", k, "من", monitorData[k].value, "إلى", v)
                end
            end
            
            -- تحقق من الحذف
            for k, v in pairs(monitorData) do
                if _G[k] == nil then
                    changes = changes + 1
                    print("🗑️ حذف:", k)
                end
            end
            
            if changes > 0 then
                Rayfield:Notify({
                    Title = "تغييرات في _G",
                    Content = changes .. " تغيير تم اكتشافه",
                    Duration = 2
                })
            end
            
            -- تحديث البيانات
            monitorData = {}
            for k, v in pairs(_G) do
                monitorData[k] = {value = v, type = typeof(v)}
            end
        end
    end
})

MonitorTab:CreateButton({
    Name = "⏹️ إيقاف المراقبة",
    Callback = function()
        monitoring = false
        Rayfield:Notify({
            Title = "توقيف",
            Content = "تم إيقاف المراقبة",
            Duration = 3
        })
    end
})

-- تبويب النصائح الأمنية
local TipsTab = Window:CreateTab("نصائح أمنية", nil)

local tips = {
    "🔒 _G يمكن لأي سكريبت تعديله",
    "👁️ أي بيانات في _G مرئية للجميع", 
    "💉 لا تضع بيانات حساسة في _G",
    "🎯 ابحث عن: PlayerData, Money, Admin",
    "⚠️ المتغيرات التي تبدأ بشرطة سفلية (_) تكون مخفية عادة",
    "🔍 استخدم require() بدل _G للبيانات الآمنة",
    "📊 عدد كبير من الجداول في _G يشير إلى نظام معقد",
    "🎣 احذر من الدوال التي تمت إضافتها حديثاً"
}

for _, tip in ipairs(tips) do
    TipsTab:CreateLabel(tip)
end

Rayfield:Notify({
    Title = "_G Inspector جاهز",
    Content = "استخدم زر المسح لرؤية كل شيء",
    Duration = 5
})

print("✅ _G Inspector loaded successfully!")
