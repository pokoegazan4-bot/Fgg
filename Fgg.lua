--[[
    ═══════════════════════════════════════════════
    🔥 ULTIMATE SCRIPT INJECTOR v4.0 🔥
    Разработано: PRO Team
    ═══════════════════════════════════════════════
]]

-- ОСНОВНЫЕ НАСТРОЙКИ
local Config = {
    Theme = {
        Primary = Color3.fromRGB(255, 70, 70),
        Secondary = Color3.fromRGB(45, 45, 45),
        Background = Color3.fromRGB(20, 20, 20),
        Text = Color3.fromRGB(255, 255, 255),
        Accent = Color3.fromRGB(255, 200, 50),
        Success = Color3.fromRGB(0, 255, 100),
        Danger = Color3.fromRGB(255, 50, 50)
    },
    Keybinds = {
        OpenMenu = Enum.KeyCode.RightShift,
        CloseMenu = Enum.KeyCode.RightShift
    },
    Settings = {
        UpdateInterval = 0.1,
        MaxPlayers = 50,
        ESPDistance = 200
    }
}

-- ЗАГРУЗКА СЕРВИСОВ
local Services = {
    Players = game:GetService("Players"),
    RunService = game:GetService("RunService"),
    UserInputService = game:GetService("UserInputService"),
    TweenService = game:GetService("TweenService"),
    HttpService = game:GetService("HttpService"),
    StarterGui = game:GetService("StarterGui"),
    TeleportService = game:GetService("TeleportService"),
    VirtualInputManager = game:GetService("VirtualInputManager")
}

local Players = Services.Players
local LP = Players.LocalPlayer
local UIS = Services.UserInputService
local RunService = Services.RunService

-- ГЛОБАЛЬНЫЕ ПЕРЕМЕННЫЕ
local Char = LP.Character or LP.CharacterAdded:Wait()
local HRP = Char:WaitForChild("HumanoidRootPart")
local Hum = Char:WaitForChild("Humanoid")

-- Обновление персонажа при респавне
LP.CharacterAdded:Connect(function(character)
    Char = character
    HRP = character:WaitForChild("HumanoidRootPart")
    Hum = character:WaitForChild("Humanoid")
end)

-- СИСТЕМА УВЕДОМЛЕНИЙ
local function Notify(title, text, duration)
    if not text then
        text = title
        title = "⚠️ Уведомление"
    end
    
    duration = duration or 3
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "Notification"
    gui.Parent = game.CoreGui
    gui.ResetOnSpawn = false
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 350, 0, 60)
    frame.Position = UDim2.new(0.5, -175, 0.8, 0)
    frame.BackgroundColor3 = Config.Theme.Background
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    frame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame
    
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -20, 0.5, 0)
    titleLabel.Position = UDim2.new(0, 10, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.TextColor3 = Config.Theme.Accent
    titleLabel.Text = title
    titleLabel.Font = Enum.Font.SourceSansBold
    titleLabel.TextSize = 16
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = frame
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, -20, 0.5, 0)
    textLabel.Position = UDim2.new(0, 10, 0, 30)
    textLabel.BackgroundTransparency = 1
    textLabel.TextColor3 = Config.Theme.Text
    textLabel.Text = text
    textLabel.Font = Enum.Font.SourceSans
    textLabel.TextSize = 13
    textLabel.TextXAlignment = Enum.TextXAlignment.Left
    textLabel.Parent = frame
    
    frame:TweenPosition(UDim2.new(0.5, -175, 0.75, 0), "Out", "Quad", 0.3, true)
    
    task.delay(duration, function()
        frame:TweenPosition(UDim2.new(0.5, -175, 0.9, 0), "In", "Quad", 0.3, true)
        task.wait(0.4)
        gui:Destroy()
    end)
end

-- БИБЛИОТЕКА СКРИПТОВ
local ScriptsLibrary = {
    -- ═══════════ ДВИЖЕНИЕ ═══════════
    Fly = {
        Name = "✈️ Полёт",
        Category = "Движение",
        Description = "Свободный полёт с управлением",
        Enabled = false,
        Speed = 50,
        Toggle = function()
            local self = ScriptsLibrary.Fly
            self.Enabled = not self.Enabled
            
            if self.Enabled then
                self:Start()
            else
                self:Stop()
            end
        end,
        Start = function()
            local self = ScriptsLibrary.Fly
            if self._connection then return end
            
            -- Проверяем наличие персонажа
            if not HRP or not HRP.Parent then
                Char = LP.Character
                if not Char then 
                    Notify("❌ Персонаж не найден")
                    self.Enabled = false
                    return 
                end
                HRP = Char:FindFirstChild("HumanoidRootPart")
                if not HRP then 
                    Notify("❌ HumanoidRootPart не найден")
                    self.Enabled = false
                    return 
                end
            end
            
            local bodyGyro = Instance.new("BodyGyro")
            bodyGyro.P = 9e4
            bodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
            bodyGyro.cframe = HRP.CFrame
            bodyGyro.Parent = HRP
            
            local bodyVelocity = Instance.new("BodyVelocity")
            bodyVelocity.velocity = Vector3.zero
            bodyVelocity.maxForce = Vector3.new(9e9, 9e9, 9e9)
            bodyVelocity.Parent = HRP
            
            self._bodyGyro = bodyGyro
            self._bodyVelocity = bodyVelocity
            
            self._connection = RunService.RenderStepped:Connect(function()
                if not self.Enabled then
                    self:Stop()
                    return
                end
                
                if not HRP or not HRP.Parent then
                    Char = LP.Character
                    if not Char then 
                        self:Stop()
                        return 
                    end
                    HRP = Char:FindFirstChild("HumanoidRootPart")
                    if not HRP then 
                        self:Stop()
                        return 
                    end
                    
                    -- Пересоздаём гироскоп и велосити для нового HRP
                    if self._bodyGyro then self._bodyGyro:Destroy() end
                    if self._bodyVelocity then self._bodyVelocity:Destroy() end
                    
                    local newGyro = Instance.new("BodyGyro")
                    newGyro.P = 9e4
                    newGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
                    newGyro.cframe = HRP.CFrame
                    newGyro.Parent = HRP
                    self._bodyGyro = newGyro
                    
                    local newVelocity = Instance.new("BodyVelocity")
                    newVelocity.velocity = Vector3.zero
                    newVelocity.maxForce = Vector3.new(9e9, 9e9, 9e9)
                    newVelocity.Parent = HRP
                    self._bodyVelocity = newVelocity
                    
                    bodyGyro = newGyro
                    bodyVelocity = newVelocity
                end
                
                local camera = workspace.CurrentCamera
                if not camera then return end
                
                bodyGyro.cframe = camera.CFrame
                local direction = Vector3.zero
                
                if UIS:IsKeyDown(Enum.KeyCode.W) then 
                    direction = direction + camera.CFrame.LookVector 
                end
                if UIS:IsKeyDown(Enum.KeyCode.S) then 
                    direction = direction - camera.CFrame.LookVector 
                end
                if UIS:IsKeyDown(Enum.KeyCode.A) then 
                    direction = direction - camera.CFrame.RightVector 
                end
                if UIS:IsKeyDown(Enum.KeyCode.D) then 
                    direction = direction + camera.CFrame.RightVector 
                end
                if UIS:IsKeyDown(Enum.KeyCode.Space) then 
                    direction = direction + Vector3.new(0, 1, 0) 
                end
                if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then 
                    direction = direction - Vector3.new(0, 1, 0) 
                end
                
                if direction.Magnitude > 0 then
                    bodyVelocity.velocity = direction.Unit * self.Speed
                else
                    bodyVelocity.velocity = Vector3.zero
                end
            end)
            
            Notify("✈️ Полёт активирован", "WASD - движение, Space/Shift - вверх/вниз")
        end,
        Stop = function()
            local self = ScriptsLibrary.Fly
            if self._connection then
                self._connection:Disconnect()
                self._connection = nil
            end
            if self._bodyGyro then
                self._bodyGyro:Destroy()
                self._bodyGyro = nil
            end
            if self._bodyVelocity then
                self._bodyVelocity:Destroy()
                self._bodyVelocity = nil
            end
            
            self.Enabled = false
            Notify("✈️ Полёт деактивирован")
        end,
        SpeedSlider = function(value)
            ScriptsLibrary.Fly.Speed = value
        end
    },
    
    SpeedHack = {
        Name = "🏃 Speed Hack",
        Category = "Движение",
        Description = "Увеличение скорости передвижения",
        Enabled = false,
        Speed = 30,
        Toggle = function()
            local self = ScriptsLibrary.SpeedHack
            self.Enabled = not self.Enabled
            
            if self.Enabled then
                if Hum and Hum.Parent then 
                    Hum.WalkSpeed = self.Speed 
                    Notify("🏃 Speed Hack активирован", "Скорость: " .. self.Speed)
                else
                    Notify("❌ Humanoid не найден")
                    self.Enabled = false
                end
            else
                if Hum and Hum.Parent then 
                    Hum.WalkSpeed = 16 
                end
                Notify("🏃 Speed Hack деактивирован")
            end
        end,
        SpeedSlider = function(value)
            ScriptsLibrary.SpeedHack.Speed = value
            if ScriptsLibrary.SpeedHack.Enabled and Hum and Hum.Parent then
                Hum.WalkSpeed = value
            end
        end
    },
    
    JumpHack = {
        Name = "⬆️ Super Jump",
        Category = "Движение",
        Description = "Сверхвысокие прыжки",
        Enabled = false,
        Power = 100,
        Toggle = function()
            local self = ScriptsLibrary.JumpHack
            self.Enabled = not self.Enabled
            
            if self.Enabled then
                if Hum and Hum.Parent then
                    Hum.JumpPower = self.Power
                    Notify("⬆️ Super Jump активирован", "Сила: " .. self.Power)
                else
                    Notify("❌ Humanoid не найден")
                    self.Enabled = false
                end
            else
                if Hum and Hum.Parent then
                    Hum.JumpPower = 50
                end
                Notify("⬆️ Super Jump деактивирован")
            end
        end,
        SpeedSlider = function(value)
            ScriptsLibrary.JumpHack.Power = value
            if ScriptsLibrary.JumpHack.Enabled and Hum and Hum.Parent then
                Hum.JumpPower = value
            end
        end
    },
    
    NoClip = {
        Name = "🔓 No Clip",
        Category = "Движение",
        Description = "Прохождение сквозь стены",
        Enabled = false,
        Toggle = function()
            local self = ScriptsLibrary.NoClip
            self.Enabled = not self.Enabled
            
            if self.Enabled then
                self:Start()
                Notify("🔓 No Clip активирован")
            else
                self:Stop()
                Notify("🔓 No Clip деактивирован")
            end
        end,
        Start = function()
            local self = ScriptsLibrary.NoClip
            if self._connection then return end
            
            self._connection = RunService.Stepped:Connect(function()
                if not self.Enabled then
                    self:Stop()
                    return
                end
                
                if not Char or not Char.Parent then
                    Char = LP.Character
                    if not Char then return end
                end
                
                for _, part in pairs(Char:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end)
        end,
        Stop = function()
            local self = ScriptsLibrary.NoClip
            if self._connection then
                self._connection:Disconnect()
                self._connection = nil
            end
            self.Enabled = false
        end
    },
    
    -- ═══════════ ВИЗУАЛ ═══════════
    ESP = {
        Name = "👁️ ESP",
        Category = "Визуал",
        Description = "Показывает игроков через стены",
        Enabled = false,
        Toggle = function()
            local self = ScriptsLibrary.ESP
            self.Enabled = not self.Enabled
            
            if self.Enabled then
                self:Start()
                Notify("👁️ ESP активирован")
            else
                self:Stop()
                Notify("👁️ ESP деактивирован")
            end
        end,
        Start = function()
            local self = ScriptsLibrary.ESP
            self:Refresh()
            
            if self._connections then
                self:Stop() -- Очищаем старые подключения
            end
            
            self._connections = {}
            
            -- Подписка на добавление игроков
            local conn1 = Players.PlayerAdded:Connect(function(player)
                if self.Enabled then
                    task.wait(1) -- Ждём загрузку персонажа
                    self:AddESP(player)
                end
            end)
            table.insert(self._connections, conn1)
            
            -- Подписка на удаление игроков
            local conn2 = Players.PlayerRemoving:Connect(function(player)
                if player.Character then
                    for _, child in pairs(player.Character:GetChildren()) do
                        if child.Name == "ESP_Billboard" or child.Name == "ESP_Highlight" or child.Name == "ESP_Tracer" then
                            child:Destroy()
                        end
                    end
                end
            end)
            table.insert(self._connections, conn2)
            
            -- Подписка на появление персонажа для существующих игроков
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LP then
                    local conn3 = player.CharacterAdded:Connect(function(character)
                        task.wait(0.5)
                        if self.Enabled then
                            self:AddESP(player)
                        end
                    end)
                    table.insert(self._connections, conn3)
                end
            end
        end,
        Refresh = function()
            local self = ScriptsLibrary.ESP
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LP then
                    self:AddESP(player)
                end
            end
        end,
        AddESP = function(player)
            local self = ScriptsLibrary.ESP
            
            if not player or player == LP then return end
            if not player.Character then return end
            
            local char = player.Character
            local head = char:FindFirstChild("Head")
            if not head then return end
            
            -- Удаляем старые ESP
            for _, child in pairs(char:GetChildren()) do
                if child.Name == "ESP_Billboard" or child.Name == "ESP_Highlight" or child.Name == "ESP_Tracer" then
                    child:Destroy()
                end
            end
            
            -- Billboard
            local billboard = Instance.new("BillboardGui")
            billboard.Name = "ESP_Billboard"
            billboard.Size = UDim2.new(0, 150, 0, 50)
            billboard.StudsOffset = Vector3.new(0, 2.5, 0)
            billboard.AlwaysOnTop = true
            billboard.Parent = head
            
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, 0, 1, 0)
            label.BackgroundTransparency = 1
            label.TextColor3 = Color3.fromRGB(255, 50, 50)
            label.TextStrokeTransparency = 0
            label.Text = player.Name
            label.Font = Enum.Font.SourceSansBold
            label.TextSize = 16
            label.Parent = billboard
            
            local healthLabel = Instance.new("TextLabel")
            healthLabel.Size = UDim2.new(1, 0, 0, 20)
            healthLabel.Position = UDim2.new(0, 0, 1, 0)
            healthLabel.BackgroundTransparency = 1
            healthLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
            healthLabel.Text = "❤️ 100"
            healthLabel.Font = Enum.Font.SourceSans
            healthLabel.TextSize = 12
            healthLabel.Parent = billboard
            
            -- Highlight
            local highlight = Instance.new("Highlight")
            highlight.Name = "ESP_Highlight"
            highlight.FillColor = Color3.fromRGB(255, 50, 50)
            highlight.FillTransparency = 0.5
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            highlight.OutlineTransparency = 0.2
            highlight.Parent = char
            
            -- Tracer line
            local tracer = Instance.new("Part")
            tracer.Name = "ESP_Tracer"
            tracer.Size = Vector3.new(0.1, 0.1, 1)
            tracer.Anchored = true
            tracer.CanCollide = false
            tracer.Material = Enum.Material.Neon
            tracer.BrickColor = BrickColor.new("Bright red")
            tracer.Transparency = 0.5
            tracer.Parent = char
            
            -- Обновление ESP
            local updateConnection
            updateConnection = RunService.RenderStepped:Connect(function()
                if not self.Enabled or not player.Character or not char.Parent or not head.Parent then
                    if updateConnection then updateConnection:Disconnect() end
                    if billboard and billboard.Parent then billboard:Destroy() end
                    if highlight and highlight.Parent then highlight:Destroy() end
                    if tracer and tracer.Parent then tracer:Destroy() end
                    return
                end
                
                local headPos = head.Position
                local camPos = workspace.CurrentCamera.CFrame.Position
                local distance = (headPos - camPos).Magnitude
                
                -- Обновление здоровья
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum and healthLabel and healthLabel.Parent then
                    local healthPercent = math.floor((hum.Health / hum.MaxHealth) * 100)
                    healthLabel.Text = "❤️ " .. healthPercent
                    
                    if healthPercent > 50 then
                        healthLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
                    elseif healthPercent > 25 then
                        healthLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
                    else
                        healthLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
                    end
                    
                    -- Обновление цвета Highlight в зависимости от здоровья
                    highlight.FillColor = Color3.fromRGB(
                        255 - (healthPercent * 2.55),
                        50 + (healthPercent * 2.05),
                        50
                    )
                end
                
                -- Обновление трассера
                if tracer and tracer.Parent then
                    if distance < Config.Settings.ESPDistance then
                        local midPoint = (camPos + headPos) / 2
                        local direction = (headPos - camPos).Unit
                        local length = (headPos - camPos).Magnitude
                        
                        tracer.Size = Vector3.new(0.1, 0.1, length)
                        tracer.CFrame = CFrame.lookAt(midPoint, headPos)
                        
                        local alpha = 1 - (distance / Config.Settings.ESPDistance)
                        tracer.Transparency = 0.2 + (1 - alpha) * 0.5
                    else
                        tracer.Transparency = 1
                    end
                end
            end)
        end,
        Stop = function()
            local self = ScriptsLibrary.ESP
            
            -- Отключаем все соединения
            if self._connections then
                for _, conn in pairs(self._connections) do
                    if conn then 
                        pcall(function() conn:Disconnect() end)
                    end
                end
                self._connections = {}
            end
            
            -- Удаляем все ESP объекты
            for _, player in pairs(Players:GetPlayers()) do
                if player.Character then
                    for _, child in pairs(player.Character:GetChildren()) do
                        if child.Name == "ESP_Billboard" or child.Name == "ESP_Highlight" or child.Name == "ESP_Tracer" then
                            pcall(function() child:Destroy() end)
                        end
                    end
                end
            end
            
            self.Enabled = false
        end
    },
    
    FullBright = {
        Name = "☀️ Full Bright",
        Category = "Визуал",
        Description = "Включает максимальную яркость",
        Enabled = false,
        Toggle = function()
            local self = ScriptsLibrary.FullBright
            self.Enabled = not self.Enabled
            
            if self.Enabled then
                game.Lighting.Brightness = 2
                game.Lighting.ExposureCompensation = 2
                game.Lighting.Ambient = Color3.fromRGB(255, 255, 255)
                game.Lighting.ClockTime = 12
                game.Lighting.FogEnd = 100000
                Notify("☀️ Full Bright активирован")
            else
                game.Lighting.Brightness = 0.5
                game.Lighting.ExposureCompensation = 0
                game.Lighting.Ambient = Color3.fromRGB(0, 0, 0)
                Notify("☀️ Full Bright деактивирован")
            end
        end
    },
    
    WalkOnWater = {
        Name = "🌊 Ходьба по воде",
        Category = "Визуал",
        Description = "Позволяет ходить по воде",
        Enabled = false,
        Toggle = function()
            local self = ScriptsLibrary.WalkOnWater
            self.Enabled = not self.Enabled
            
            if self.Enabled then
                self:Start()
            else
                self:Stop()
            end
        end,
        Start = function()
            local self = ScriptsLibrary.WalkOnWater
            local waterParts = {}
            
            -- Поиск воды в игре
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Material == Enum.Material.Water then
                    table.insert(waterParts, obj)
                end
            end
            
            if #waterParts == 0 then
                Notify("❌ Вода не найдена в игре")
                self.Enabled = false
                return
            end
            
            if self._connections then
                self:Stop()
            end
            
            self._connections = {}
            
            -- Создание невидимых платформ над водой
            for _, water in pairs(waterParts) do
                local platform = Instance.new("Part")
                platform.Name = "WaterPlatform"
                platform.Size = water.Size * 1.1
                platform.Position = water.Position + Vector3.new(0, 0.5, 0)
                platform.Anchored = true
                platform.CanCollide = true
                platform.Transparency = 1
                platform.Material = Enum.Material.Plastic
                platform.Parent = workspace
                
                local conn = RunService.RenderStepped:Connect(function()
                    if not self.Enabled then
                        if platform and platform.Parent then
                            platform:Destroy()
                        end
                        return
                    end
                    if platform and platform.Parent and water and water.Parent then
                        platform.Position = water.Position + Vector3.new(0, 0.5, 0)
                    end
                end)
                table.insert(self._connections, conn)
            end
            
            Notify("🌊 Ходьба по воде активирована")
        end,
        Stop = function()
            local self = ScriptsLibrary.WalkOnWater
            
            if self._connections then
                for _, conn in pairs(self._connections) do
                    if conn then 
                        pcall(function() conn:Disconnect() end)
                    end
                end
                self._connections = {}
            end
            
            -- Удаляем платформы
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj.Name == "WaterPlatform" then
                    pcall(function() obj:Destroy() end)
                end
            end
            
            self.Enabled = false
            Notify("🌊 Ходьба по воде деактивирована")
        end
    },
    
    -- ═══════════ ФЕРМА ═══════════
    AutoFarm = {
        Name = "🌾 Auto Farm",
        Category = "Ферма",
        Description = "Автоматический сбор ресурсов",
        Enabled = false,
        Radius = 30,
        Toggle = function()
            local self = ScriptsLibrary.AutoFarm
            self.Enabled = not self.Enabled
            
            if self.Enabled then
                self:Start()
            else
                self:Stop()
            end
        end,
        Start = function()
            local self = ScriptsLibrary.AutoFarm
            
            if self._running then return end
            
            local collected = 0
            self._running = true
            
            spawn(function()
                while self._running and self.Enabled do
                    task.wait(0.1)
                    
                    if not Char or not Char.Parent then
                        Char = LP.Character
                        if not Char then continue end
                        HRP = Char:FindFirstChild("HumanoidRootPart")
                        if not HRP then continue end
                    end
                    
                    local closest = nil
                    local minDist = math.huge
                    
                    -- Поиск ресурсов
                    for _, obj in pairs(workspace:GetDescendants()) do
                        if obj:IsA("BasePart") and obj.Parent then
                            local name = obj.Name:lower()
                            if name:find("coin") or name:find("gem") or name:find("ore") or name:find("resource") or name:find("collect") then
                                local dist = (HRP.Position - obj.Position).Magnitude
                                if dist < minDist and dist < self.Radius then
                                    minDist = dist
                                    closest = obj
                                end
                            end
                        end
                    end
                    
                    if closest and closest.Parent then
                        -- Телепорт к ресурсу
                        HRP.CFrame = CFrame.new(closest.Position + Vector3.new(0, 2, 0))
                        collected = collected + 1
                        
                        -- Периодическое уведомление
                        if collected % 10 == 0 then
                            Notify("🪙 Собрано ресурсов: " .. collected)
                        end
                        
                        task.wait(0.05)
                    end
                end
            end)
            
            Notify("🌾 Auto Farm активирован")
        end,
        Stop = function()
            local self = ScriptsLibrary.AutoFarm
            self._running = false
            self.Enabled = false
            Notify("🌾 Auto Farm деактивирован")
        end,
        SpeedSlider = function(value)
            ScriptsLibrary.AutoFarm.Radius = value
        end
    },
    
    AutoClick = {
        Name = "🖱️ Auto Clicker",
        Category = "Ферма",
        Description = "Автоматический клик",
        Enabled = false,
        Speed = 10,
        Toggle = function()
            local self = ScriptsLibrary.AutoClick
            self.Enabled = not self.Enabled
            
            if self.Enabled then
                self:Start()
            else
                self:Stop()
            end
        end,
        Start = function()
            local self = ScriptsLibrary.AutoClick
            
            if self._running then return end
            
            self._running = true
            
            spawn(function()
                while self._running and self.Enabled do
                    -- Используем VirtualInputManager для кликов
                    Services.VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                    task.wait(0.05)
                    Services.VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
                    
                    task.wait(1 / self.Speed - 0.05)
                end
            end)
            
            Notify("🖱️ Auto Clicker активирован", "Скорость: " .. self.Speed .. " кликов/сек")
        end,
        Stop = function()
            local self = ScriptsLibrary.AutoClick
            self._running = false
            self.Enabled = false
            Notify("🖱️ Auto Clicker деактивирован")
        end,
        SpeedSlider = function(value)
            ScriptsLibrary.AutoClick.Speed = value
        end
    },
    
    -- ═══════════ КОМБАТ ═══════════
    SilentAim = {
        Name = "🎯 Silent Aim",
        Category = "Комбат",
        Description = "Автоматическое прицеливание",
        Enabled = false,
        Toggle = function()
            local self = ScriptsLibrary.SilentAim
            self.Enabled = not self.Enabled
            
            if self.Enabled then
                self:Start()
            else
                self:Stop()
            end
        end,
        Start = function()
            local self = ScriptsLibrary.SilentAim
            
            if self._connection then return end
            
            self._connection = RunService.RenderStepped:Connect(function()
                if not self.Enabled then
                    self:Stop()
                    return
                end
                
                if not Char or not Char.Parent then
                    Char = LP.Character
                    if not Char then return end
                    HRP = Char:FindFirstChild("HumanoidRootPart")
                    if not HRP then return end
                end
                
                local nearest = nil
                local minDist = math.huge
                
                for _, player in pairs(Players:GetPlayers()) do
                    if player ~= LP and player.Character then
                        local targetHRP = player.Character:FindFirstChild("HumanoidRootPart")
                        local targetHum = player.Character:FindFirstChildOfClass("Humanoid")
                        
                        if targetHRP and targetHum and targetHum.Health > 0 then
                            local dist = (HRP.Position - targetHRP.Position).Magnitude
                            if dist < minDist and dist < 100 then
                                minDist = dist
                                nearest = targetHRP
                            end
                        end
                    end
                end
                
                if nearest then
                    -- Автоматическое прицеливание
                    local direction = (nearest.Position - HRP.Position).Unit
                    HRP.CFrame = CFrame.new(HRP.Position, HRP.Position + direction)
                end
            end)
            
            Notify("🎯 Silent Aim активирован")
        end,
        Stop = function()
            local self = ScriptsLibrary.SilentAim
            if self._connection then
                self._connection:Disconnect()
                self._connection = nil
            end
            self.Enabled = false
            Notify("🎯 Silent Aim деактивирован")
        end
    },
    
    KillAll = {
        Name = "⚔️ Kill All",
        Category = "Комбат",
        Description = "Убивает всех игроков",
        Toggle = function()
            local weapons = {}
            
            -- Поиск оружия в инвентаре
            for _, item in pairs(LP.Backpack:GetChildren()) do
                if item:IsA("Tool") and item:FindFirstChild("Handle") then
                    table.insert(weapons, item)
                end
            end
            
            -- Также проверяем персонажа
            if Char then
                for _, item in pairs(Char:GetChildren()) do
                    if item:IsA("Tool") and item:FindFirstChild("Handle") then
                        table.insert(weapons, item)
                    end
                end
            end
            
            if #weapons == 0 then
                Notify("❌ Оружие не найдено!", "Возьмите оружие в руки")
                return
            end
            
            -- Используем первое найденное оружие
            local weapon = weapons[1]
            
            if not Hum or not Hum.Parent then
                Notify("❌ Humanoid не найден")
                return
            end
            
            Hum:EquipTool(weapon)
            task.wait(0.2)
            
            local killed = 0
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LP and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                    local target = player.Character.HumanoidRootPart
                    local targetHum = player.Character:FindFirstChildOfClass("Humanoid")
                    
                    if targetHum and targetHum.Health > 0 then
                        -- Телепорт к игроку
                        HRP.CFrame = target.CFrame * CFrame.new(0, 0, 3)
                        task.wait(0.1)
                        
                        -- Использование оружия
                        weapon:Activate()
                        task.wait(0.1)
                        
                        -- Нанесение урона
                        targetHum.Health = 0
                        killed = killed + 1
                    end
                end
            end
            
            Notify("⚔️ Убито игроков: " .. killed)
        end
    },
    
    -- ═══════════ ТЕЛЕПОРТЫ ═══════════
    TeleportToCoin = {
        Name = "🎯 К монете",
        Category = "Телепорты",
        Description = "Телепорт к ближайшей монете",
        Toggle = function()
            if not HRP or not HRP.Parent then
                Notify("❌ Персонаж не найден")
                return
            end
            
            local nearest = nil
            local minDist = math.huge
            
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") then
                    local name = obj.Name:lower()
                    if name:find("coin") or name:find("gem") or name:find("ore") then
                        local dist = (HRP.Position - obj.Position).Magnitude
                        if dist < minDist then
                            minDist = dist
                            nearest = obj
                        end
                    end
                end
            end
            
            if nearest then
                HRP.CFrame = CFrame.new(
