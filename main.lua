
-- إعدادات السكربت
local Settings = {
    Enabled = false,
    AimPart = "Head",
    PredictionAmount = 0.22, 
    FOV = 250
}

-- إنشاء الواجهة (UI)
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local ToggleAimbot = Instance.new("TextButton")
local OpenCloseBtn = Instance.new("TextButton")
local StatusLabel = Instance.new("TextLabel")

-- إعدادات الـ ScreenGui
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.Name = "AliAimbotUI"

-- زر الفتح والإغلاق (الصغير اللي بيضل عالشاشة)
OpenCloseBtn.Name = "OpenCloseBtn"
OpenCloseBtn.Parent = ScreenGui
OpenCloseBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
OpenCloseBtn.Position = UDim2.new(0, 10, 0.4, 0)
OpenCloseBtn.Size = UDim2.new(0, 50, 0, 50)
OpenCloseBtn.Text = "Menu"
OpenCloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenCloseBtn.Draggable = true

-- القائمة الرئيسية (الجدول)
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 2
MainFrame.Position = UDim2.new(0.3, 0, 0.3, 0)
MainFrame.Size = UDim2.new(0, 200, 0, 150)
MainFrame.Visible = false -- بتبلش مخفية
MainFrame.Draggable = true

-- العنوان
Title.Parent = MainFrame
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Title.Text = "Ali Aimbot - V2"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)

-- زر تشغيل الإيم بوت داخل الجدول
ToggleAimbot.Parent = MainFrame
ToggleAimbot.Position = UDim2.new(0.1, 0, 0.3, 0)
ToggleAimbot.Size = UDim2.new(0.8, 0, 0, 40)
ToggleAimbot.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
ToggleAimbot.Text = "Aimbot: OFF"
ToggleAimbot.TextColor3 = Color3.fromRGB(255, 255, 255)

-- نص الحالة
StatusLabel.Parent = MainFrame
StatusLabel.Position = UDim2.new(0, 0, 0.7, 0)
StatusLabel.Size = UDim2.new(1, 0, 0, 30)
StatusLabel.Text = "Status: Waiting..."
StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
StatusLabel.BackgroundTransparency = 1

-- برمجة الأزرار
OpenCloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

ToggleAimbot.MouseButton1Click:Connect(function()
    Settings.Enabled = not Settings.Enabled
    if Settings.Enabled then
        ToggleAimbot.Text = "Aimbot: ON"
        ToggleAimbot.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        StatusLabel.Text = "Status: Active"
    else
        ToggleAimbot.Text = "Aimbot: OFF"
        ToggleAimbot.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        StatusLabel.Text = "Status: Paused"
    end
end)

-- كود الإيم بوت المطور مع التسبيق (نفس اللي جربناه)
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
        local distance = (targetPart.Position - Camera.CFrame.Position).Magnitude
        
        -- تسبيق الحركة
        local predict = targetPart.Position + (targetVelocity * Settings.PredictionAmount * (distance / 100))
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, predict)
    end
end)
