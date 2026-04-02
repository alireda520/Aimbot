-- إنشاء واجهة التحكم
local ScreenGui = Instance.new("ScreenGui")
local ToggleButton = Instance.new("TextButton")

ScreenGui.Parent = game:GetService("CoreGui")
ToggleButton.Parent = ScreenGui
ToggleButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
ToggleButton.Position = UDim2.new(0.1, 0, 0.1, 0)
ToggleButton.Size = UDim2.new(0, 100, 0, 40)
ToggleButton.Text = "Aimbot: ON"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Draggable = true

-- إعدادات التسبيق (هون السر)
local Settings = {
    Enabled = true,
    AimPart = "Head",
    -- هيدي القيمة بتحدد قديه يسبق الرصاصة (عدلها إذا الرصاص لسه بيجي ورا)
    PredictionVelocity = 0.185, 
    FOV = 200
}

ToggleButton.MouseButton1Click:Connect(function()
    Settings.Enabled = not Settings.Enabled
    ToggleButton.Text = Settings.Enabled and "Aimbot: ON" or "Aimbot: OFF"
    ToggleButton.BackgroundColor3 = Settings.Enabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
end)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local function GetClosestPlayer()
    local closestTarget = nil
    local shortestDistance = Settings.FOV
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
            local pos, onScreen = Camera:WorldToViewportPoint(v.Character[Settings.AimPart].Position)
            if onScreen then
                local distance = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                if distance < shortestDistance then
                    closestTarget = v
                    shortestDistance = distance
                end
            end
        end
    end
    return closestTarget
end

RunService.RenderStepped:Connect(function()
    if not Settings.Enabled then return end
    local target = GetClosestPlayer()
    
    if target and target.Character and target.Character:FindFirstChild(Settings.AimPart) then
        local targetPart = target.Character[Settings.AimPart]
        local targetVelocity = target.Character.HumanoidRootPart.Velocity
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        
        if myRoot then
            -- حساب المسافة بينك وبين الخصم
            local distance = (targetPart.Position - myRoot.Position).Magnitude
            
            -- معادلة التسبيق: الموقع الحالي + (السرعة * المسافة * معامل التنبؤ)
            -- هيدا بيخلي الإيم يوجه "قدام" اللاعب بمقدار حركته
            local predictedPosition = targetPart.Position + (targetVelocity * (distance / 1000) * Settings.PredictionVelocity)
            
            -- إذا كان الخصم في سيارة (سرعة عالية)، بنزيد التسبيق شوي زيادة
            if targetVelocity.Magnitude > 40 then
                predictedPosition = targetPart.Position + (targetVelocity * (distance / 1000) * (Settings.PredictionVelocity * 1.25))
            end

            -- توجيه الكاميرا للموقع "المتوقع" وليس الموقع الحالي
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, predictedPosition)
        end
    end
end)
