local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local currentLang = "RU"
local elements = {}

local translations = {
    RU = {
        title = "💎 BabFT Stealer v1.0 | Fixed",
        steal_tab = "Кража",
        settings_tab = "Настройки",
        select_player = "Выберите игрока",
        refresh_btn = "🔄 Обновить список игроков",
        steal_btn = "🏴‍☠️ СКОПИРОВАТЬ КОРАБЛЬ",
        lang_label = "Язык / Language",
        success = "Успешно!",
        copied = "Корабль скопирован прямо к тебе!",
        error = "Ошибка",
        no_player = "Сначала выберите игрока!",
        no_blocks = "Рядом с игроком не найдено блоков корабля."
    },
    EN = {
        title = "💎 BabFT Stealer v1.0 | Fixed",
        steal_tab = "Steal",
        settings_tab = "Settings",
        select_player = "Select player",
        refresh_btn = "🔄 Refresh Player List",
        steal_btn = "🏴‍☠️ STEAL BOAT",
        lang_label = "Language / Язык",
        success = "Success!",
        copied = "The boat has been fully copied to you!",
        error = "Error",
        no_player = "Select a player first!",
        no_blocks = "No boat blocks found near the player."
    }
}

local Window = Rayfield:CreateWindow({
   Name = translations[currentLang].title,
   LoadingTitle = "Запуск финального метода...",
   ConfigurationSaving = { Enabled = false },
   KeySystem = false
})

local StealTab = Window:CreateTab("🛸 " .. translations[currentLang].steal_tab)
local SettingsTab = Window:CreateTab("⚙️ " .. translations[currentLang].settings_tab)

local selectedPlayer = nil

local function getPlayerNames()
    local players = {}
    for _, p in pairs(game:GetService("Players"):GetPlayers()) do
        if p ~= game:GetService("Players").LocalPlayer then
            table.insert(players, p.Name)
        end
    end
    return players
end

elements.PlayerDropdown = StealTab:CreateDropdown({
   Name = translations[currentLang].select_player,
   Options = getPlayerNames(),
   CurrentOption = {""},
   MultipleOptions = false,
   Callback = function(Option)
       selectedPlayer = Option[1]
   end,
})

elements.RefreshBtn = StealTab:CreateButton({
   Name = translations[currentLang].refresh_btn,
   Callback = function()
       elements.PlayerDropdown:Refresh(getPlayerNames(), true)
   end,
})

-- НЕУБИВАЕМЫЙ МЕТОД: СКАНИРОВАНИЕ ВОКРУГ ТЕЛА ИГРОКА
local function bruteForceSteal(targetName)
    local target = game:GetService("Players"):FindFirstChild(targetName)
    local lp = game:GetService("Players").LocalPlayer
    
    if not target or not target.Character or not target.Character:FindFirstChild("HumanoidRootPart") then
        Rayfield:Notify({Title = translations[currentLang].error, Content = "Игрок мертв или еще не заспавнился!", Duration = 3})
        return
    end
    
    if not lp.Character or not lp.Character:FindFirstChild("HumanoidRootPart") then return end
    
    -- Запоминаем твою стартовую позицию
    local myOldCFrame = lp.Character.HumanoidRootPart.CFrame
    local targetPos = target.Character.HumanoidRootPart.Position
    
    -- ТП к игроку для прогрузки блоков на телефоне
    lp.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame + Vector3.new(0, 15, 0)
    task.wait(0.7) -- даем телефону время прогрузить окружение
    
    local stolenModel = Instance.new("Model", workspace)
    stolenModel.Name = "StolenBoat_" .. target.Name
    
    local count = 0
    
    -- Ищем абсолютно все блоки в радиусе 150 метров вокруг игрока
    for _, part in pairs(workspace:GetDescendants()) do
        if part:IsA("BasePart") and part.Name ~= "Hitbox" then
            -- Проверяем расстояние от блока до игрока
            local distance = (part.Position - targetPos).Magnitude
            
            if distance <= 150 then
                -- Исключаем самого игрока и других персонажей
                local isCharacter = part:FindFirstChildWhichIsA("Humanoid") or part.Parent:FindFirstChildWhichIsA("Humanoid") or part.Parent.Parent:FindFirstChildWhichIsA("Humanoid")
                
                -- Проверяем, принадлежит ли блок игроку (игра ставит тег Owner на парт)
                local hasOwner = part:FindFirstChild("Owner") and part.Owner.Value == target.Name
                local isFolder = part.Parent and (part.Parent.Name == target.Name or part.Parent.Name == "Parts")
                
                if (hasOwner or isFolder or part.Name == "Block") and not isCharacter then
                    count = count + 1
                    
                    -- Создаем чистый новый блок, обходя защиту на клонирование
                    local newPart = Instance.new("Part")
                    newPart.Size = part.Size
                    newPart.Color = part.Color
                    newPart.Material = part.Material
                    newPart.Transparency = part.Transparency
                    newPart.CFrame = part.CFrame
                    
                    -- Рассчитываем смещение блока от игрока и переносим к твоей начальной позиции
                    local offset = part.Position - targetPos
                    newPart.Position = myOldCFrame.Position + offset + Vector3.new(0, 10, 0)
                    
                    newPart.Anchored = true
                    newPart.CanCollide = true
                    newPart.Parent = stolenModel
                end
            end
        end
    end
    
    -- Возвращаем тебя обратно на место
    lp.Character.HumanoidRootPart.CFrame = myOldCFrame
    
    if count > 0 then
        Rayfield:Notify({Title = translations[currentLang].success, Content = translations[currentLang].copied .. " Блоков: " .. tostring(count), Duration = 5})
    else
        stolenModel:Destroy()
        Rayfield:Notify({Title = translations[currentLang].error, Content = translations[currentLang].no_blocks, Duration = 4})
    end
end

elements.StealBtn = StealTab:CreateButton({
   Name = translations[currentLang].steal_btn,
   Callback = function()
       if selectedPlayer and selectedPlayer ~= "" then
           bruteForceSteal(selectedPlayer)
       else
           Rayfield:Notify({Title = translations[currentLang].error, Content = translations[currentLang].no_player, Duration = 3})
       end
   end,
})

-- Смена языка
local function switchLanguage(newLang)
    currentLang = newLang
    local t = translations[currentLang]
    if elements.PlayerDropdown then elements.PlayerDropdown:Set({Name = t.select_player}) end
    if elements.RefreshBtn then elements.RefreshBtn.Text = t.refresh_btn end
    if elements.StealBtn then elements.StealBtn.Text = t.steal_btn end
end

SettingsTab:CreateDropdown({
   Name = translations[currentLang].lang_label,
   Options = {"Русский (RU)", "English (EN)"},
   CurrentOption = {currentLang == "RU" and "Русский (RU)" or "English (EN)"},
   MultipleOptions = false,
   Callback = function(Option)
       if Option[1] == "Русский (RU)" then switchLanguage("RU") else switchLanguage("EN") end
   end,
})
