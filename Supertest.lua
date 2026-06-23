-- === AMBER ALERT: ULTIMATE ENGINE V5 (LIVE GAMEPLAY) ===
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Интерфейс
local UI = Instance.new("ScreenGui", game.CoreGui)
local Frame = Instance.new("Frame", UI)
Frame.Size = UDim2.new(0, 190, 0, 480); Frame.Position = UDim2.new(0.02, 0, 0.1, 0)
Frame.BackgroundColor3 = Color3.fromRGB(15, 15, 15); Frame.Active = true; Frame.Draggable = true

-- Свернуть
local MinBtn = Instance.new("TextButton", Frame)
MinBtn.Size = UDim2.new(1, 0, 0, 25); MinBtn.Text = "СВЕРНУТЬ [-]"; MinBtn.BackgroundColor3 = Color3.fromRGB(100, 0, 0); MinBtn.TextColor3 = Color3.new(1,1,1)
MinBtn.MouseButton1Click:Connect(function() Frame.Visible = false end)

local OpenBtn = Instance.new("TextButton", UI)
OpenBtn.Size = UDim2.new(0, 50, 0, 50); OpenBtn.Position = UDim2.new(0, 10, 0, 10)
OpenBtn.Text = "MENU"; OpenBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0); OpenBtn.Visible = false
OpenBtn.MouseButton1Click:Connect(function() Frame.Visible = true; OpenBtn.Visible = false end)
MinBtn.MouseButton1Click:Connect(function() OpenBtn.Visible = true end)

local function CreateBtn(name, callback)
    local btn = Instance.new("TextButton", Frame)
    btn.Size = UDim2.new(0.9, 0, 0, 28); btn.Position = UDim2.new(0.05, 0, 0, 0)
    btn.Text = name; btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40); btn.TextColor3 = Color3.new(1,1,1)
    btn.MouseButton1Click:Connect(callback)
    Instance.new("UIListLayout", Frame).Padding = UDim.new(0, 2)
end

-- Настройки
_G.S = {ESP = false, Aim = "None", Farm = false, TP = false, Speed = false}

CreateBtn("ESP (Monsters)", function() _G.S.ESP = not _G.S.ESP end)
CreateBtn("Aim: Silent", function() _G.S.Aim = "Silent" end)
CreateBtn("Aim: Smooth", function() _G.S.Aim = "Smooth" end)
CreateBtn("Aim: OFF", function() _G.S.Aim = "None" end)
CreateBtn("Auto-Farm", function() _G.S.Farm = not _G.S.Farm end)
CreateBtn("Auto-TP (Safe)", function() _G.S.TP = not _G.S.TP end)
CreateBtn("Speed Boost", function() _G.S.Speed = not _G.S.Speed end)
CreateBtn("FPS Boost (Low Gfx)", function() settings().Rendering.QualityLevel = 1 end)

-- ЯДРО (Работает в игре постоянно)
RunService.RenderStepped:Connect(function()
    local Char = LocalPlayer.Character
    if not Char or not Char:FindFirstChild("HumanoidRootPart") then return end
    
    -- Speed
    Char.Humanoid.WalkSpeed = _G.S.Speed and 32 or 16

    for _, v in pairs(workspace:GetChildren()) do
        if v:FindFirstChild("Humanoid") and v ~= Char and not Players:GetPlayerFromCharacter(v) then
            local Hrp = v:FindFirstChild("HumanoidRootPart")
            if not Hrp then continue end
            local Dist = (Hrp.Position - Char.HumanoidRootPart.Position).Magnitude
            
            -- ESP (Живая работа)
            if _G.S.ESP then
                if not Hrp:FindFirstChild("ESP_Tag") then
                    local bbg = Instance.new("BillboardGui", Hrp); bbg.Name = "ESP_Tag"; bbg.Size = UDim2.new(0, 200, 0, 50); bbg.AlwaysOnTop = true
                    local lbl = Instance.new("TextLabel", bbg); lbl.Size = UDim2.new(1,0,1,0); lbl.BackgroundTransparency = 1; lbl.TextScaled = true
                end
                Hrp.ESP_Tag.TextLabel.Text = "MONSTER ["..math.floor(Dist).."m]"
                Hrp.ESP_Tag.TextLabel.TextColor3 = Dist < 20 and Color3.new(1,0,0) or Color3.new(0,1,0)
            elseif Hrp:FindFirstChild("ESP_Tag") then Hrp.ESP_Tag:Destroy() end

            -- Aim Logic
            if _G.S.Aim ~= "None" and Dist < 60 then
                if _G.S.Aim == "Silent" then 
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, Hrp.Position)
                elseif _G.S.Aim == "Smooth" then 
                    Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, Hrp.Position), 0.1) 
                end
            end
            
            -- TP
            if _G.S.TP and Dist < 12 then
                Char.HumanoidRootPart.CFrame = CFrame.new(math.random(-100, 100), 5, math.random(-100, 100))
            end
        end
    end
    
    -- Farm
    if _G.S.Farm then
        for _, v in pairs(workspace:GetChildren()) do
            if v.Name:lower():find("apple") then Char.HumanoidRootPart.CFrame = v.CFrame break end
        end
    end
end)
