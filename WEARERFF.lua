loadstring(game:HttpGet('https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local hrp = character:WaitForChild("HumanoidRootPart")
local playerGui = player:WaitForChild("PlayerGui")

player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    hrp = character:WaitForChild("HumanoidRootPart")
end)

pcall(function()
    if character:FindFirstChild("HideClient") then
        character.HideClient:Destroy()
    end
end)

humanoid:SetAttribute("SprintDrainMulti", 0)
humanoid:SetAttribute("SprintChargeMulti", 1.3)

local isSettingAttribute = false
humanoid:GetAttributeChangedSignal("SprintChargeMulti"):Connect(function()
    if isSettingAttribute then return end
    if humanoid:GetAttribute("SprintChargeMulti") ~= 1.3 then
        isSettingAttribute = true
        humanoid:SetAttribute("SprintChargeMulti", 1.3)
        isSettingAttribute = false
    end
end)

-- Вызываем внешний скрипт ESP и терминалов
loadstring(game:HttpGet('https://raw.githubusercontent.com/gssuxc-crypto/skoziebaniychiter/refs/heads/main/NewestSEC.lua'))()

-- Уведомление SHA2
local shadowGui = Instance.new("ScreenGui")
shadowGui.Name = "ShadowWarning"
shadowGui.Parent = playerGui

local shadowText = Instance.new("TextLabel")
shadowText.Size = UDim2.new(0.5, 0, 0.2, 0)
shadowText.Position = UDim2.new(0.25, 0, 0.4, 0)
shadowText.BackgroundTransparency = 1
shadowText.TextColor3 = Color3.fromRGB(255, 0, 0)
shadowText.TextScaled = true
shadowText.Font = Enum.Font.Code
shadowText.Visible = false
shadowText.Parent = shadowGui

local function showShadow()
    shadowText.Text = "SHA2!!!!!"
    shadowText.Visible = true
    shadowText.TextTransparency = 1

    for i = 1, 10 do
        shadowText.TextTransparency -= 0.1
        task.wait(0.03)
    end

    task.delay(3, function()
        for i = 1, 10 do
            shadowText.TextTransparency += 0.1
            task.wait(0.03)
        end
        shadowText.Visible = false
    end)
end

-- Уведомление о входе игроков
local joinGui = Instance.new("ScreenGui")
joinGui.Name = "JoinNotification"
joinGui.Parent = playerGui

local joinText = Instance.new("TextLabel")
joinText.Size = UDim2.new(1, 0, 0, 50)
joinText.Position = UDim2.new(0, 0, 0, -60)
joinText.BackgroundTransparency = 0.3
joinText.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
joinText.TextColor3 = Color3.fromRGB(255, 255, 255)
joinText.TextScaled = true
joinText.Font = Enum.Font.Code
joinText.Visible = false
joinText.Parent = joinGui

local function showJoinMessage(plr)
    joinText.Text = plr.Name .. " joined the game"
    joinText.Visible = true
    joinText:TweenPosition(UDim2.new(0, 0, 0, 0), "Out", "Quad", 0.5, true)

    task.delay(20, function()
        joinText:TweenPosition(UDim2.new(0, 0, 0, -60), "In", "Quad", 0.5, true)
        task.wait(0.5)
        joinText.Visible = false
    end)
end

Players.PlayerAdded:Connect(function(plr)
    if plr ~= player then
        showJoinMessage(plr)
    end
end)

-- Удаление оверлея без ошибок
pcall(function()
    local overlay = playerGui:WaitForChild("GameOverlay", 5)
    if overlay and overlay:FindFirstChild("VoidAttackHandler") then
        overlay.VoidAttackHandler:Destroy()
    end
end)

-- Функция для получения главной части модели
local function getMainPart(obj)
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
    end
    return nil
end

local spawnedEntities = Workspace:WaitForChild("SpawnedEntities", 5)
local roomsFolder = Workspace:WaitForChild("Rooms", 5)

if not spawnedEntities or not roomsFolder then
    warn("Не найдены SpawnedEntities или Rooms в Workspace!")
    return
end

-- Функция для получения последних двух комнат
local function getLastTwoRooms()
    local rooms = roomsFolder:GetChildren()
    table.sort(rooms, function(a, b)
        local numA = tonumber(a.Name:match("%d+")) or 0
        local numB = tonumber(b.Name:match("%d+")) or 0
        return numA < numB
    end)
    
    local lastTwo = {}
    local count = #rooms
    if count >= 1 then
        table.insert(lastTwo, rooms[count])
    end
    if count >= 2 then
        table.insert(lastTwo, rooms[count - 1])
    end
    return lastTwo
end

-- Обработка спавна сущностей в Workspace.SpawnedEntities
spawnedEntities.ChildAdded:Connect(function(child)
    -- SHA_M7 — глушим скримеры и звуки
    if child.Name == "SHA_M7" then
        pcall(function()
            child.Center.Global.Scary:Destroy()
        end)

        for _, s in ipairs(child.Center:GetChildren()) do
            if s:IsA("Sound") then
                s:Destroy()
            end
        end

        child.Center.ChildAdded:Connect(function(s)
            if s:IsA("Sound") then
                s:Destroy()
            end
        end)

        child.Center.Global.ChildAdded:Connect(function(s)
            if s:IsA("Sound") then
                s:Destroy()
            end
        end)
    end

    -- Shadow2 — автонажатие Q в радиусе 20 студов
    if child.Name == "Shadow2" then
        showShadow()

        local pressed = false
        local conn
        conn = RunService.Heartbeat:Connect(function()
            if not child or not child.Parent then
                if conn then conn:Disconnect() end
                return
            end

            local part = getMainPart(child)
            if part and hrp then
                local distance = (hrp.Position - part.Position).Magnitude
                if distance <= 20 and not hrp.Anchored and not pressed then
                    pressed = true
                    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
                    task.wait(0.05)
                    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Q, false, game)
                end
            end
        end)

        child.Destroying:Connect(function()
            if conn then conn:Disconnect() end
        end)
    end

    -- Shadow1 — подсветка шкафов в последних двух комнатах
    if child.Name == "Shadow1" then
        task.spawn(function()
            local startTime = os.clock()
            local trackedHighlights = {} 
            local checkedLockers = {} 

            while os.clock() - startTime < 5 do
                local targetRooms = getLastTwoRooms()

                for _, room in ipairs(targetRooms) do
                    local hidingFolder = room:FindFirstChild("Hiding")
                    if hidingFolder then
                        for _, locker in ipairs(hidingFolder:GetChildren()) do
                            if not checkedLockers[locker] then
                                local hasAlienHighlight = false

                                for _, descendant in ipairs(locker:GetDescendants()) do
                                    if descendant:IsA("Highlight") then
                                        if not descendant:GetAttribute("CreatedByScript") then
                                            hasAlienHighlight = true
                                            break
                                        end
                                    end
                                end

                                if not hasAlienHighlight then
                                    checkedLockers[locker] = true

                                    local hl = Instance.new("Highlight")
                                    hl.Name = "ScriptGreenHighlight"
                                    hl.Adornee = locker
                                    hl.FillColor = Color3.fromRGB(0, 255, 0)
                                    hl.OutlineColor = Color3.fromRGB(0, 255, 0)
                                    hl.FillTransparency = 1
                                    hl.OutlineTransparency = 1
                                    hl.Parent = locker
                                    hl:SetAttribute("CreatedByScript", true)

                                    table.insert(trackedHighlights, hl)

                                    local tweenIn = TweenService:Create(hl, TweenInfo.new(0.5), {
                                        FillTransparency = 0.5,
                                        OutlineTransparency = 0
                                    })
                                    tweenIn:Play()

                                    task.spawn(function()
                                        local connection
                                        connection = RunService.Heartbeat:Connect(function()
                                            if not hl or not hl.Parent then
                                                if connection then connection:Disconnect() end
                                                return
                                            end

                                            local alienFound = false
                                            for _, desc in ipairs(locker:GetDescendants()) do
                                                if desc:IsA("Highlight") and desc ~= hl and not desc:GetAttribute("CreatedByScript") then
                                                    alienFound = true
                                                    break
                                                end
                                            end

                                            if alienFound then
                                                if connection then connection:Disconnect() end

                                                local tweenRed = TweenService:Create(hl, TweenInfo.new(0.2), {
                                                    FillColor = Color3.fromRGB(255, 0, 0),
                                                    OutlineColor = Color3.fromRGB(255, 0, 0),
                                                    FillTransparency = 0.2,
                                                    OutlineTransparency = 0
                                                })
                                                tweenRed:Play()

                                                tweenRed.Completed:Wait()

                                                local tweenOut = TweenService:Create(hl, TweenInfo.new(0.4), {
                                                    FillTransparency = 1,
                                                    OutlineTransparency = 1
                                                })
                                                tweenOut:Play()

                                                tweenOut.Completed:Wait()
                                                hl:Destroy()
                                            end
                                        end)
                                    end)
                                end
                            end
                        end
                    end
                end

                task.wait(0.2)
            end

            task.wait(7)

            for _, hl in ipairs(trackedHighlights) do
                if hl and hl.Parent then
                    local tweenFade = TweenService:Create(hl, TweenInfo.new(0.5), {
                        FillTransparency = 1,
                        OutlineTransparency = 1
                    })
                    tweenFade:Play()
                    tweenFade.Completed:Connect(function()
                        hl:Destroy()
                    end)
                end
            end
        end)
    end
end)
