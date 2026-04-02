-- Ali Table + Aimbot

-- ⚙️ Settings
local S = {
    E = false,
    P = "Head",
    F = 150
}

local G = game
local Players = G:GetService("Players")
local RunService = G:GetService("RunService")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera

-- 🖥️ UI
local gui = Instance.new("ScreenGui", G:GetService("CoreGui"))

-- زر المينيو
local open = Instance.new("TextButton", gui)
open.Size = UDim2.new(0,60,0,60)
open.Position = UDim2.new(0,10,0.4,0)
open.Text = "Menu"
open.BackgroundColor3 = Color3.fromRGB(45,45,45)
open.TextColor3 = Color3.fromRGB(255,255,255)
open.Draggable = true

-- الجدول
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0,250,0,200)
frame.Position = UDim2.new(0.3,0,0.3,0)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.Visible = false
frame.Draggable = true

-- العنوان
local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,30)
title.BackgroundColor3 = Color3.fromRGB(20,20,20)
title.Text = "Ali Aimbot"
title.TextColor3 = Color3.fromRGB(255,255,255)

-- زر Aimbot
local toggle = Instance.new("TextButton", frame)
toggle.Position = UDim2.new(0.1,0,0.3,0)
toggle.Size = UDim2.new(0.8,0,0,40)
toggle.Text = "Aimbot: OFF"
toggle.BackgroundColor3 = Color3.fromRGB(200,0,0)
toggle.TextColor3 = Color3.fromRGB(255,255,255)

-- فتح/سكر
open.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible
end)

-- تشغيل/ايقاف
toggle.MouseButton1Click:Connect(function()
    S.E = not S.E
    toggle.Text = S.E and "Aimbot: ON" or "Aimbot: OFF"
    toggle.BackgroundColor3 = S.E and Color3.fromRGB(0,200,0) or Color3.fromRGB(200,0,0)
end)

-- 🎯 اختيار الهدف
local function GetTarget()
    local closest = nil
    local dist = S.F
    
    for _,v in pairs(Players:GetPlayers()) do
        if v ~= LP and v.Character and v.Character:FindFirstChild("Humanoid") then
            
            local part = v.Character:FindFirstChild(S.P)
            if part then
                local pos, visible = Cam:WorldToViewportPoint(part.Position)
                
                if visible then
                    local mag = (Vector2.new(pos.X,pos.Y) - Vector2.new(Cam.ViewportSize.X/2,Cam.ViewportSize.Y/2)).Magnitude
                    
                    if mag < dist then
                        closest = v
                        dist = mag
                    end
                end
            end
        end
    end
    
    return closest
end

-- 🔥 الإيمبوت
RunService.RenderStepped:Connect(function()
    if not S.E then return end
    
    local target = GetTarget()
    if target and target.Character then
        
        local part = target.Character:FindFirstChild(S.P)
        local hrp = target.Character:FindFirstChild("HumanoidRootPart")
        
        if not part or not hrp then return end
        
        local velocity = hrp.Velocity
        local speed = velocity.Magnitude
        local distance = (part.Position - Cam.CFrame.Position).Magnitude
        
        local prediction
        
        if speed < 5 then
            prediction = 0.12
        elseif speed < 20 then
            prediction = 0.25
        elseif speed < 50 then
            prediction = 0.4
        else
            prediction = 0.75
        end
        
        prediction = prediction * (distance / 100)
        
        local predictPos = part.Position + (velocity * prediction)
        
        Cam.CFrame = Cam.CFrame:Lerp(
            CFrame.new(Cam.CFrame.Position, predictPos),
            0.3
        )
    end
end)
