-- Переменные настроек
local Keybind = Enum.KeyCode.X -- Клавиша для включения/выключения
local FlingPower = 999999 -- Мощность флинга (лучше не трогать)

-- Сервисы
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- Состояние
local FlingActive = false
local Connection = nil

-- Функция для уведомлений
local function Notify(title, text)
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = title,
        Text = text,
        Duration = 3
    })
end

-- Основная логика флинга
local function StartFling()
    Connection = RunService.Heartbeat:Connect(function()
        if not FlingActive then return end
        
        local character = LocalPlayer.Character
        local hrp = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        
        if hrp and humanoid and humanoid.Health > 0 then
            -- Хитрый трюк: заставляем физический движок думать, что мы движемся с огромной скоростью
            local oldVelocity = hrp.Velocity
            
            -- Применяем дикое вращение и линейный импульс
            hrp.Velocity = Vector3.new(FlingPower, FlingPower, FlingPower)
            hrp.RotVelocity = Vector3.new(FlingPower, FlingPower, FlingPower)
            
            -- Возвращаем физику обратно на следующем кадре, чтобы самого не кикнуло за телепорт
            RunService.RenderStepped:Wait()
            if hrp and hrp.Parent then
                hrp.Velocity = oldVelocity
            end
        end
    end)
end

-- Переключение режима
local function ToggleFling()
    FlingActive = not FlingActive
    if FlingActive then
        Notify("Touch Fling", "АКТИВИРОВАН. Подойди к кому-нибудь.")
        if not Connection then StartFling() end
    else
        Notify("Touch Fling", "ДЕАКТИВИРОВАН.")
        if Connection then
            Connection:Disconnect()
            Connection = nil
        end
    end
end

-- Отслеживание нажатия клавиши
game:GetService("UserInputService").InputBegan:Connect(function(input, gpe)
    if gpe then return end -- Игнорируем, если игрок пишет в чат
    if input.KeyCode == Keybind then
        ToggleFling()
    end
end)

Notify("Touch Fling загружен", "Нажми [".. Keybind.Name .."], чтобы включить/выключить.")
