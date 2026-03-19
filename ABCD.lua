--[[
  Название: Old Rust ALPHA Toolkit
  Автор: КРОНОС / Проект ОЛИМП
  Описание: Техническая демонстрация методов модификации для исследования уязвимостей
--]]

local player = game:GetService("Players").LocalPlayer
local camera = workspace.CurrentCamera
local runService = game:GetService("RunService")
local userInput = game:GetService("UserInputService")
local lighting = game:GetService("Lighting")
local mouse = player:GetMouse()
local workspace = game:GetService("Workspace")

-- =============================================
-- 1. РАСШИРЕННАЯ КОНФИГУРАЦИЯ
-- =============================================
local Settings = {
    Aimbot = {
        SilentAim = { Enabled = false, Key = Enum.KeyCode.Q, FOV = 180, Smoothing = 0 },
        AutoFire = { Enabled = false, Key = Enum.KeyCode.E },
        Hitbox = "Head", -- "Head", "Torso", "Random", "Nearest", "Limb"
        HitChance = 100,
        PowerShoot = { Enabled = false, Multiplier = 10 }, -- Увеличение урона
        InstaHit = { Enabled = false }, -- Мгновенная регистрация попадания
        RecoilControl = { Enabled = false, Intensity = 0 }, -- Контроль отдачи
        NoRecoil = { Enabled = false },
        NoSpread = { Enabled = false },
        Manipulator = { Enabled = false, Type = "Silent" }, -- Манипуляция выстрелами
    },
    
    Visuals = {
        Chams = {
            Enabled = false,
            Players = { Enabled = true, Type = "Glow", Color = Color3.fromRGB(255, 0, 0), VisibleColor = Color3.fromRGB(0, 255, 0) },
            Bots = { Enabled = true, Type = "Solid", Color = Color3.fromRGB(255, 0, 0) },
            Items = { Enabled = true, Type = "Ghost", Color = Color3.fromRGB(0, 255, 255) },
            Hands = { Enabled = false, Type = "Glow", Color = Color3.fromRGB(255, 255, 0) },
            Weapons = { Enabled = false, Type = "Solid", Color = Color3.fromRGB(255, 0, 255) },
            LocalPlayer = { Enabled = false, Type = "Glow", Color = Color3.fromRGB(0, 255, 255) },
        },
        DebugCamera = { Enabled = false, Key = Enum.KeyCode.F1 }, -- Свободная камера
        BulletTracer = { Enabled = false, Color = Color3.fromRGB(255, 255, 0), Length = 10, Time = 0.5 },
        Ambience = { Enabled = false, AmbientColor = Color3.fromRGB(100, 100, 255), OutdoorAmbient = Color3.fromRGB(150, 150, 150) },
        TextureChanger = { Enabled = false, CustomTextures = {} }, -- Кастомизация текстур
        CloudChanger = { Enabled = false, Type = "Storm", Density = 0.8 }, -- "Clear", "Storm", "Cloudy"
        StarChanger = { Enabled = false, Density = 0.5, Twinkle = true },
    },
    
    Movement = {
        Spider = { Enabled = false, Key = Enum.KeyCode.Z, WallClimb = true, Speed = 16 }, -- Лазание по стенам
        FlyHack = { Enabled = false, Key = Enum.KeyCode.X, Speed = 50 },
        AntiFlyHack = { Enabled = false }, -- Защита от анти-чита полета
    },
    
    Menu = {
        OpenKey = Enum.KeyCode.RightShift,
        Colors = {
            Background = Color3.fromRGB(30, 30, 30),
            Text = Color3.fromRGB(255, 255, 255),
            Accent = Color3.fromRGB(0, 120, 255),
        }
    }
}

-- =============================================
-- 2. УЛУЧШЕННАЯ СИСТЕМА CHAMS
-- =============================================
local ChamsHandler = {}

function ChamsHandler.ApplyChams(part, settings)
    if not part or not part:IsA("BasePart") then return end
    
    -- Сохраняем оригинальные свойства
    if not part:GetAttribute("OriginalMaterial") then
        part:SetAttribute("OriginalMaterial", part.Material.Name)
        part:SetAttribute("OriginalColor", part.Color)
        part:SetAttribute("OriginalTransparency", part.Transparency)
    end
    
    -- Применяем эффекты в зависимости от типа
    if settings.Type == "Glow" then
        -- Эффект свечения (через материал Neon и высокую яркость)
        part.Material = Enum.Material.Neon
        part.Color = settings.Color
        part.Transparency = 0.3
        -- Добавляем подсветку
        local highlight = Instance.new("Highlight")
        highlight.Parent = part
        highlight.FillColor = settings.Color
        highlight.FillTransparency = 0.5
        highlight.OutlineColor = settings.Color
        highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    elseif settings.Type == "Ghost" then
        -- Полупрозрачный призрачный эффект
        part.Material = Enum.Material.Glass
        part.Color = settings.Color
        part.Transparency = 0.7
        part.Reflectance = 0.3
    elseif settings.Type == "Solid" then
        -- Сплошной цвет с возможностью видеть сквозь стены
        part.Material = Enum.Material.SmoothPlastic
        part.Color = settings.Color
        part.Transparency = 0.2
        -- Отключаем проверку глубины (через Highlight)
        local highlight = Instance.new("Highlight")
        highlight.Parent = part
        highlight.FillColor = settings.Color
        highlight.FillTransparency = 0.3
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    end
end

function ChamsHandler.ResetChams(part)
    if not part then return end
    
    -- Восстанавливаем оригинальные свойства
    local originalMaterial = part:GetAttribute("OriginalMaterial")
    local originalColor = part:GetAttribute("OriginalColor")
    local originalTransparency = part:GetAttribute("OriginalTransparency")
    
    if originalMaterial then
        part.Material = Enum.Material[originalMaterial]
    end
    if originalColor then
        part.Color = originalColor
    end
    if originalTransparency then
        part.Transparency = originalTransparency
    end
    
    -- Удаляем Highlight
    for _, child in ipairs(part:GetChildren()) do
        if child:IsA("Highlight") then
            child:Destroy()
        end
    end
end

function ChamsHandler.Process()
    if not Settings.Visuals.Chams.Enabled then
        -- Очистка всех эффектов
        for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
            if plr.Character then
                for _, part in ipairs(plr.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        ChamsHandler.ResetChams(part)
                    end
                end
            end
        end
        return
    end
    
    -- Применяем Chams к игрокам
    if Settings.Visuals.Chams.Players.Enabled then
        for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
            if plr ~= player and plr.Character then
                for _, part in ipairs(plr.Character:GetDescendants()) do
                    if part:IsA("BasePart") and not part:IsA("MeshPart") then
                        ChamsHandler.ApplyChams(part, Settings.Visuals.Chams.Players)
                    end
                end
            end
        end
    end
    
    -- Применяем Chams к локальному игроку
    if Settings.Visuals.Chams.LocalPlayer.Enabled and player.Character then
        for _, part in ipairs(player.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                ChamsHandler.ApplyChams(part, Settings.Visuals.Chams.LocalPlayer)
            end
        end
    end
    
    -- Применяем Chams к предметам
    if Settings.Visuals.Chams.Items.Enabled then
        for _, item in ipairs(workspace:GetDescendants()) do
            if item:IsA("Tool") or item:IsA("Part") and item:FindFirstChild("Pickup") then
                for _, part in ipairs(item:GetDescendants()) do
                    if part:IsA("BasePart") then
                        ChamsHandler.ApplyChams(part, Settings.Visuals.Chams.Items)
                    end
                end
            end
        end
    end
    
    -- Применяем Chams к оружию
    if Settings.Visuals.Chams.Weapons.Enabled and player.Character then
        local tool = player.Character:FindFirstChildOfClass("Tool")
        if tool then
            for _, part in ipairs(tool:GetDescendants()) do
                if part:IsA("BasePart") then
                    ChamsHandler.ApplyChams(part, Settings.Visuals.Chams.Weapons)
                end
            end
        end
    end
end

-- =============================================
-- 3. РАСШИРЕННЫЙ AIMBOT (Power Shoot / Insta Hit)
-- =============================================
local Aimbot = {}

function Aimbot.GetTarget()
    local closest = nil
    local shortestDist = math.huge
    local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    
    for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
        if plr ~= player and plr.Character and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 then
            local targetPart = Aimbot.GetHitboxPart(plr.Character)
            if targetPart then
                local screenPos, onScreen = Aimbot.WorldToScreen(targetPart.Position)
                if onScreen then
                    local dist = (screenPos - center).Magnitude
                    if dist < shortestDist and dist < Settings.Aimbot.SilentAim.FOV then
                        shortestDist = dist
                        closest = plr
                    end
                end
            end
        end
    end
    return closest
end

function Aimbot.GetHitboxPart(character)
    if not character then return nil end
    
    if Settings.Aimbot.Hitbox == "Head" then
        return character:FindFirstChild("Head")
    elseif Settings.Aimbot.Hitbox == "Torso" then
        return character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
    elseif Settings.Aimbot.Hitbox == "Random" then
        local parts = {"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg"}
        for _, partName in ipairs(parts) do
            local part = character:FindFirstChild(partName)
            if part then return part end
        end
    elseif Settings.Aimbot.Hitbox == "Limb" then
        local limbs = {"Left Arm", "Right Arm", "Left Leg", "Right Leg"}
        for _, limbName in ipairs(limbs) do
            local limb = character:FindFirstChild(limbName)
            if limb then return limb end
        end
    end
    return character:FindFirstChild("HumanoidRootPart")
end

function Aimbot.WorldToScreen(worldPos)
    local vector, onScreen = camera:WorldToViewportPoint(worldPos)
    return Vector2.new(vector.X, vector.Y), onScreen
end

function Aimbot.SilentAim()
    if not Settings.Aimbot.SilentAim.Enabled then return end
    
    local target = Aimbot.GetTarget()
    if target and target.Character then
        local hitPart = Aimbot.GetHitboxPart(target.Character)
        if hitPart then
            -- Silent Aim для Old Rust
            -- В старых версиях Rust использовалась система Raycast
            -- Здесь мы подменяем направление выстрела
            
            -- Проверка на InstaHit (мгновенное попадание)
            if Settings.Aimbot.InstaHit.Enabled then
                -- Имитация попадания без проверки траектории
                -- В реальном эксплойте это может быть отправка фейкового пакета попадания
            end
            
            -- Power Shoot (увеличение урона)
            if Settings.Aimbot.PowerShoot.Enabled then
                -- Подмена значения урона при отправке пакета
            end
        end
    end
end

function Aimbot.RecoilControl()
    if not Settings.Aimbot.RecoilControl.Enabled then return end
    
    local character = player.Character
    if not character then return end
    
    local tool = character:FindFirstChildOfClass("Tool")
    if not tool then return end
    
    -- Поиск скриптов отвечающих за отдачу
    for _, script in ipairs(tool:GetDescendants()) do
        if script:IsA("LocalScript") and script:FindFirstChild("Recoil") then
            -- Отключение или модификация скрипта отдачи
            script.Disabled = true
        end
    end
    
    -- No Recoil / No Spread
    if Settings.Aimbot.NoRecoil.Enabled or Settings.Aimbot.NoSpread.Enabled then
        -- Модификация значений в конфигурации оружия
    end
end

function Aimbot.AutoFire()
    if not Settings.Aimbot.AutoFire.Enabled then return end
    
    local target = Aimbot.GetTarget()
    if target then
        -- Автоматическая стрельба при наведении
        -- В эксплойтах используется mouse1click() или виртуальное нажатие
        -- mouse1press() -- концептуально
    end
end

-- =============================================
-- 4. MOVEMENT ХАКИ (Spider / Fly / Anti-Fly)
-- =============================================
local Movement = {}

function Movement.Spider()
    if not Settings.Movement.Spider.Enabled then return end
    
    local character = player.Character
    if not character then return end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    
    if hrp and humanoid then
        -- Проверка на столкновение со стеной
        local ray = Ray.new(hrp.Position, camera.CFrame.LookVector * 3)
        local hit, position = workspace:FindPartOnRay(ray, character)
        
        if hit and Settings.Movement.Spider.WallClimb then
            -- Лазание по стене
            local wallNormal = (position - hrp.Position).Unit
            hrp.Velocity = wallNormal * Settings.Movement.Spider.Speed
            humanoid.AutoRotate = false
        else
            humanoid.AutoRotate = true
        end
    end
end

function Movement.FlyHack()
    if not Settings.Movement.FlyHack.Enabled then return end
    
    local character = player.Character
    if not character then return end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    
    if hrp and humanoid then
        humanoid.PlatformStand = true
        
        -- Управление полетом
        local moveDir = Vector3.new()
        if userInput:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + camera.CFrame.LookVector end
        if userInput:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - camera.CFrame.LookVector end
        if userInput:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - camera.CFrame.RightVector end
        if userInput:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + camera.CFrame.RightVector end
        if userInput:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
        if userInput:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir + Vector3.new(0, -1, 0) end
        
        hrp.Velocity = moveDir * Settings.Movement.FlyHack.Speed
    end
end

function Movement.AntiFlyHack()
    if not Settings.Movement.AntiFlyHack.Enabled then return end
    
    -- Обход анти-чита, который детектит полет
    -- В старом Rust были проверки на вертикальную скорость
    
    local character = player.Character
    if not character then return end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if hrp then
        -- Симуляция нормального падения для анти-чита
        if hrp.Velocity.Y < -50 then
            hrp.Velocity = Vector3.new(hrp.Velocity.X, -50, hrp.Velocity.Z)
        end
    end
end

-- =============================================
-- 5. ВИЗУАЛЬНЫЕ ЭФФЕКТЫ (Bullet Tracer / Debug Camera)
-- =============================================
local Visuals = {}

function Visuals.BulletTracer()
    if not Settings.Visuals.BulletTracer.Enabled then return end
    
    -- Отрисовка трассеров пуль
    -- В реальном скрипте здесь был бы перехват событий выстрела
    -- и отрисовка линий через Drawing
    
    -- Пример концепта:
    -- when bullet fired, create tracer from gun to hit point
end

function Visuals.DebugCamera()
    if not Settings.Visuals.DebugCamera.Enabled then return end
    
    -- Свободная камера (noclip камера)
    camera.CameraType = Enum.CameraType.Scriptable
    
    -- Управление камерой
    local speed = 50
    local moveDir = Vector3.new()
    
    if userInput:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + camera.CFrame.LookVector end
    if userInput:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - camera.CFrame.LookVector end
    if userInput:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - camera.CFrame.RightVector end
    if userInput:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + camera.CFrame.RightVector end
    if userInput:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
    if userInput:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir + Vector3.new(0, -1, 0) end
    
    camera.CFrame = camera.CFrame + moveDir * speed * 0.1
    
    -- Вращение камеры мышью
    local mouseDelta = userInput:GetMouseDelta()
    camera.CFrame = CFrame.new(camera.CFrame.Position) * CFrame.Angles(0, math.rad(-mouseDelta.X), 0) * CFrame.Angles(math.rad(-mouseDelta.Y), 0, 0)
else
    camera.CameraType = Enum.CameraType.Custom
end

-- =============================================
-- 6. ОКРУЖЕНИЕ (Cloud / Star / Texture Changer)
-- =============================================
local Environment = {}

function Environment.Update()
    -- Изменение освещения
    if Settings.Visuals.Ambience.Enabled then
        lighting.Ambient = Settings.Visuals.Ambience.AmbientColor
        lighting.OutdoorAmbient = Settings.Visuals.Ambience.OutdoorAmbient
        lighting.Brightness = 2
    else
        lighting.Ambient = Color3.fromRGB(127, 127, 127)
        lighting.OutdoorAmbient = Color3.fromRGB(127, 127, 127)
        lighting.Brightness = 1
    end
    
    -- Изменение облаков
    if Settings.Visuals.CloudChanger.Enabled then
        local clouds = lighting:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
        clouds.Parent = lighting
        
        if Settings.Visuals.CloudChanger.Type == "Storm" then
            clouds.Color = Color3.fromRGB(80, 80, 80)
            clouds.Density = 0.8
        elseif Settings.Visuals.CloudChanger.Type == "Cloudy" then
            clouds.Color = Color3.fromRGB(200, 200, 200)
            clouds.Density = 0.5
        elseif Settings.Visuals.CloudChanger.Type == "Clear" then
            clouds.Color = Color3.fromRGB(255, 255, 255)
            clouds.Density = 0.1
        end
    end
    
    -- Изменение звезд
    if Settings.Visuals.StarChanger.Enabled then
        -- В Roblox звезды обычно через Atmosphere
        local atmosphere = lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
        atmosphere.Parent = lighting
        
        atmosphere.Density = 0.1
        atmosphere.Offset = 0.5
        atmosphere.Color = Color3.fromRGB(200, 200, 255)
        atmosphere.Decay = Color3.fromRGB(50, 50, 100)
        
        -- Включение мерцания
        if Settings.Visuals.StarChanger.Twinkle then
            -- Имитация мерцания звезд через изменение Density
            atmosphere.Density = 0.1 + math.sin(tick() * 5) * 0.05
        end
    end
    
    -- Изменение текстур (кастомизация)
    if Settings.Visuals.TextureChanger.Enabled then
        -- Замена текстур на кастомные
        -- В реальном скрипте требуется доступ к ContentProvider
    end
end

-- =============================================
-- 7. СИСТЕМА БИНДОВ
-- =============================================
local Binds = {}

function Binds.Setup()
    userInput.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        -- Aimbot бинды
        if input.KeyCode == Settings.Aimbot.SilentAim.Key then
            Settings.Aimbot.SilentAim.Enabled = not Settings.Aimbot.SilentAim.Enabled
            print("🔫 Silent Aim:", Settings.Aimbot.SilentAim.Enabled and "ON" or "OFF")
        end
        
        if input.KeyCode == Settings.Aimbot.AutoFire.Key then
            Settings.Aimbot.AutoFire.Enabled = not Settings.Aimbot.AutoFire.Enabled
            print("🔥 Auto Fire:", Settings.Aimbot.AutoFire.Enabled and "ON" or "OFF")
        end
        
        -- Movement бинды
        if input.KeyCode == Settings.Movement.Spider.Key then
            Settings.Movement.Spider.Enabled = not Settings.Movement.Spider.Enabled
            print("🕷️ Spider:", Settings.Movement.Spider.Enabled and "ON" or "OFF")
        end
        
        if input.KeyCode == Settings.Movement.FlyHack.Key then
            Settings.Movement.FlyHack.Enabled = not Settings.Movement.FlyHack.Enabled
            if not Settings.Movement.FlyHack.Enabled and player.Character then
                local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    humanoid.PlatformStand = false
                end
            end
            print("🕊️ Fly Hack:", Settings.Movement.FlyHack.Enabled and "ON" or "OFF")
        end
        
        -- Visuals бинды
        if input.KeyCode == Settings.Visuals.DebugCamera.Key then
            Settings.Visuals.DebugCamera.Enabled = not Settings.Visuals.DebugCamera.Enabled
            if not Settings.Visuals.DebugCamera.Enabled then
                camera.CameraType = Enum.CameraType.Custom
            end
            print("📷 Debug Camera:", Settings.Visuals.DebugCamera.Enabled and "ON" or "OFF")
        end
        
        -- Меню
        if input.KeyCode == Settings.Menu.OpenKey then
            -- Здесь код открытия меню
            print("📋 Меню должно открыться")
        end
    end)
end

-- =============================================
-- 8. ГЛАВНЫЙ ЦИКЛ
-- =============================================
function MainLoop()
    -- Aimbot
    Aimbot.SilentAim()
    Aimbot.AutoFire()
    Aimbot.RecoilControl()
    
    -- Movement
    Movement.Spider()
    Movement.FlyHack()
    Movement.AntiFlyHack()
    
    -- Visuals
    ChamsHandler.Process()
    Visuals.DebugCamera()
    Visuals.BulletTracer()
    
    -- Environment
    Environment.Update()
end

-- Запуск
Binds.Setup()
runService.RenderStepped:Connect(MainLoop)
runService.Heartbeat:Connect(MainLoop)

print("✅ Old Rust ALPHA Toolkit загружен")
print("📌 Нажмите RightShift для меню")