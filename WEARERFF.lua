loadstring(game:HttpGet('https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source'))()
loadstring(game:HttpGet('https://raw.githubusercontent.com/gssuxc-crypto/skoziebaniychiter/refs/heads/main/SdotEdotC.lua'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local hrp = character:WaitForChild("HumanoidRootPart")

local spawnedEntities = Workspace:WaitForChild("SpawnedEntities")
local roomsFolder = Workspace:WaitForChild("Rooms")

local featuresEnabled = true
local featureGeneration = 0

local originalDrain
local originalCharge
local attributeConnection
local isSettingAttribute = false

local featureConnections = {}
local entityConnections = {}
local activeHighlights = {}
local processedEntities = {}
local watchedModels = {}
local detectedModels = {}

local function addFeatureConnection(connection)
	table.insert(featureConnections, connection)
	return connection
end

local function addEntityConnection(entity, connection)
	entityConnections[entity] = entityConnections[entity] or {}
	table.insert(entityConnections[entity], connection)
	return connection
end

local function disconnectEntity(entity)
	local connections = entityConnections[entity]

	if connections then
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end

		entityConnections[entity] = nil
	end
end

local function getMainPart(obj)
	if obj:IsA("BasePart") then
		return obj
	end

	if obj:IsA("Model") then
		return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
	end

	return nil
end

-- Сохранение и восстановление исходных атрибутов стамины

local function captureStamina()
	originalDrain = humanoid:GetAttribute("SprintDrainMulti")
	originalCharge = humanoid:GetAttribute("SprintChargeMulti")
end

local function restoreStamina()
	if attributeConnection then
		attributeConnection:Disconnect()
		attributeConnection = nil
	end

	isSettingAttribute = true

	humanoid:SetAttribute("SprintDrainMulti", originalDrain)
	humanoid:SetAttribute("SprintChargeMulti", originalCharge)

	isSettingAttribute = false
end

local function enableStamina()
	if attributeConnection then
		attributeConnection:Disconnect()
		attributeConnection = nil
	end

	isSettingAttribute = true

	humanoid:SetAttribute("SprintDrainMulti", 0)
	humanoid:SetAttribute("SprintChargeMulti", 1.3)

	isSettingAttribute = false

	attributeConnection = humanoid:GetAttributeChangedSignal("SprintChargeMulti"):Connect(function()
		if not featuresEnabled or isSettingAttribute then
			return
		end

		if humanoid:GetAttribute("SprintChargeMulti") ~= 1.3 then
			isSettingAttribute = true
			humanoid:SetAttribute("SprintChargeMulti", 1.3)
			isSettingAttribute = false
		end
	end)
end

captureStamina()
enableStamina()

-- Уведомление SHA2

local shadowGui = Instance.new("ScreenGui")
shadowGui.Name = "ShadowWarning"
shadowGui.ResetOnSpawn = false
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
	if not featuresEnabled then
		return
	end

	local generation = featureGeneration

	shadowText.Text = "SHA2!!!!!"
	shadowText.Visible = true
	shadowText.TextTransparency = 1

	task.spawn(function()
		for i = 1, 10 do
			if not featuresEnabled or generation ~= featureGeneration then
				return
			end

			shadowText.TextTransparency = 1 - i / 10
			task.wait(0.03)
		end

		task.wait(3)

		for i = 1, 10 do
			if not featuresEnabled or generation ~= featureGeneration then
				return
			end

			shadowText.TextTransparency = i / 10
			task.wait(0.03)
		end

		if generation == featureGeneration then
			shadowText.Visible = false
		end
	end)
end

-- Уведомления о входе игроков

local joinGui = Instance.new("ScreenGui")
joinGui.Name = "JoinNotification"
joinGui.ResetOnSpawn = false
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

local joinGeneration = 0

local function showJoinMessage(plr)
	joinGeneration += 1
	local generation = joinGeneration

	joinText.Text = plr.Name .. " joined the game"
	joinText.Visible = true
	joinText.Position = UDim2.new(0, 0, 0, -60)

	joinText:TweenPosition(
		UDim2.new(0, 0, 0, 0),
		"Out",
		"Quad",
		0.5,
		true
	)

	task.delay(20, function()
		if generation ~= joinGeneration then
			return
		end

		joinText:TweenPosition(
			UDim2.new(0, 0, 0, -60),
			"In",
			"Quad",
			0.5,
			true
		)

		task.wait(0.5)

		if generation == joinGeneration then
			joinText.Visible = false
		end
	end)
end

addFeatureConnection(Players.PlayerAdded:Connect(function(plr)
	if plr ~= player then
		showJoinMessage(plr)
	end
end))

-- Обнаружение специальных моделей в Workspace.
-- Эти уведомления работают независимо от переключателя X.

local function isSpecialModel(obj)
	if not obj:IsA("Model") then
		return false
	end

	if obj:GetAttribute("VoidIgnore") ~= nil then
		return true
	end

	local hasHumanoid = obj:FindFirstChildWhichIsA("Humanoid", true) ~= nil
	local hasRagdoll = obj:FindFirstChild("ragdoll v2", true) ~= nil

	return hasHumanoid and hasRagdoll
end

local function checkSpecialModel(obj)
	if not obj:IsA("Model") or not obj:IsDescendantOf(Workspace) then
		return
	end

	if isSpecialModel(obj) then
		if not detectedModels[obj] then
			detectedModels[obj] = true

			showJoinMessage({
				Name = obj.Name
			})
		end
	end
end

local function watchModel(obj)
	if not obj:IsA("Model") or watchedModels[obj] then
		return
	end

	local connections = {}

	watchedModels[obj] = connections

	table.insert(connections, obj:GetAttributeChangedSignal("VoidIgnore"):Connect(function()
		checkSpecialModel(obj)
	end))

	table.insert(connections, obj.DescendantAdded:Connect(function()
		checkSpecialModel(obj)
	end))

	table.insert(connections, obj.AncestryChanged:Connect(function()
		if obj:IsDescendantOf(Workspace) then
			checkSpecialModel(obj)
		else
			detectedModels[obj] = nil
		end
	end))

	checkSpecialModel(obj)
end

for _, obj in ipairs(Workspace:GetDescendants()) do
	if obj:IsA("Model") then
		watchModel(obj)
	end
end

addFeatureConnection(Workspace.DescendantAdded:Connect(function(obj)
	if obj:IsA("Model") then
		watchModel(obj)
	end

	local parent = obj.Parent

	while parent and parent ~= Workspace do
		if parent:IsA("Model") then
			checkSpecialModel(parent)
		end

		parent = parent.Parent
	end
end))

-- Удаление старого обработчика VoidAttackHandler

pcall(function()
	local overlay = playerGui:WaitForChild("GameOverlay", 5)

	if overlay and overlay:FindFirstChild("VoidAttackHandler") then
		overlay.VoidAttackHandler:Destroy()
	end
end)

-- Последние две комнаты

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

-- Очистка подсветки, созданной этим скриптом

local function removeHighlight(hl)
	if not hl or not hl.Parent then
		activeHighlights[hl] = nil
		return
	end

	local tween = activeHighlights[hl]

	if tween then
		tween:Cancel()
	end

	activeHighlights[hl] = nil
	hl:Destroy()
end

local function clearHighlights()
	for hl in pairs(activeHighlights) do
		removeHighlight(hl)
	end
end

-- SHA_M7: удаление звуков

local function silenceSHA(entity)
	local center = entity:FindFirstChild("Center")

	if not center then
		return
	end

	local global = center:FindFirstChild("Global")

	if global then
		local scary = global:FindFirstChild("Scary")

		if scary then
			scary:Destroy()
		end
	end

	local function removeSound(obj)
		if obj:IsA("Sound") then
			obj:Destroy()
		end
	end

	for _, obj in ipairs(center:GetChildren()) do
		removeSound(obj)
	end

	if global then
		for _, obj in ipairs(global:GetChildren()) do
			removeSound(obj)
		end
	end

	addEntityConnection(entity, center.ChildAdded:Connect(function(obj)
		if featuresEnabled then
			removeSound(obj)
		end
	end))

	if global then
		addEntityConnection(entity, global.ChildAdded:Connect(function(obj)
			if featuresEnabled then
				removeSound(obj)
			end
		end))
	end
end

-- Shadow2: автоматическое нажатие Q

local function startShadow2(entity)
	showShadow()

	local pressed = false

	local conn
	conn = RunService.Heartbeat:Connect(function()
		if not featuresEnabled or not entity.Parent then
			conn:Disconnect()
			return
		end

		local part = getMainPart(entity)

		if part and hrp and not hrp.Anchored then
			local distance = (hrp.Position - part.Position).Magnitude

			if distance <= 20 and not pressed then
				pressed = true

				VirtualInputManager:SendKeyEvent(
					true,
					Enum.KeyCode.Q,
					false,
					game
				)

				task.delay(0.05, function()
					VirtualInputManager:SendKeyEvent(
						false,
						Enum.KeyCode.Q,
						false,
						game
					)
				end)
			end
		end
	end)

	addEntityConnection(entity, conn)
end

-- Shadow1: подсветка шкафов

local function startShadow1(entity)
	local generation = featureGeneration
	local trackedHighlights = {}
	local checkedLockers = {}

	task.spawn(function()
		local startTime = os.clock()

		while featuresEnabled
			and generation == featureGeneration
			and entity.Parent
			and os.clock() - startTime < 5 do

			for _, room in ipairs(getLastTwoRooms()) do
				if not featuresEnabled or generation ~= featureGeneration then
					break
				end

				local hidingFolder = room:FindFirstChild("Hiding")

				if hidingFolder then
					for _, locker in ipairs(hidingFolder:GetChildren()) do
						if not checkedLockers[locker] then
							local hasAlienHighlight = false

							for _, descendant in ipairs(locker:GetDescendants()) do
								if descendant:IsA("Highlight")
									and not descendant:GetAttribute("CreatedByScript") then

									hasAlienHighlight = true
									break
								end
							end

							if not hasAlienHighlight and featuresEnabled then
								checkedLockers[locker] = true

								local hl = Instance.new("Highlight")
								hl.Name = "ScriptGreenHighlight"
								hl.Adornee = locker
								hl.FillColor = Color3.fromRGB(0, 255, 0)
								hl.OutlineColor = Color3.fromRGB(0, 255, 0)
								hl.FillTransparency = 1
								hl.OutlineTransparency = 1
								hl:SetAttribute("CreatedByScript", true)
								hl.Parent = locker

								activeHighlights[hl] = nil
								trackedHighlights[hl] = true

								local tweenIn = TweenService:Create(
									hl,
									TweenInfo.new(0.5),
									{
										FillTransparency = 0.5,
										OutlineTransparency = 0
									}
								)

								activeHighlights[hl] = tweenIn
								tweenIn:Play()

								task.spawn(function()
									while featuresEnabled
										and generation == featureGeneration
										and hl.Parent do

										local alienFound = false

										for _, desc in ipairs(locker:GetDescendants()) do
											if desc:IsA("Highlight")
												and desc ~= hl
												and not desc:GetAttribute("CreatedByScript") then

												alienFound = true
												break
											end
										end

										if alienFound then
											local tweenRed = TweenService:Create(
												hl,
												TweenInfo.new(0.2),
												{
													FillColor = Color3.fromRGB(255, 0, 0),
													OutlineColor = Color3.fromRGB(255, 0, 0),
													FillTransparency = 0.2,
													OutlineTransparency = 0
												}
											)

											activeHighlights[hl] = tweenRed
											tweenRed:Play()
											tweenRed.Completed:Wait()

											if not featuresEnabled
												or generation ~= featureGeneration then
												return
											end

											local tweenOut = TweenService:Create(
												hl,
												TweenInfo.new(0.4),
												{
													FillTransparency = 1,
													OutlineTransparency = 1
												}
											)

											activeHighlights[hl] = tweenOut
											tweenOut:Play()
											tweenOut.Completed:Wait()

											activeHighlights[hl] = nil

											if hl.Parent then
												hl:Destroy()
											end

											return
										end

										task.wait(0.1)
									end
								end)
							end
						end
					end
				end
			end

			task.wait(0.2)
		end

		if not featuresEnabled or generation ~= featureGeneration then
			return
		end

		task.wait(7)

		if not featuresEnabled or generation ~= featureGeneration then
			return
		end

		for hl in pairs(trackedHighlights) do
			if hl and hl.Parent then
				local tweenFade = TweenService:Create(
					hl,
					TweenInfo.new(0.5),
					{
						FillTransparency = 1,
						OutlineTransparency = 1
					}
				)

				activeHighlights[hl] = tweenFade
				tweenFade:Play()

				task.spawn(function()
					tweenFade.Completed:Wait()

					activeHighlights[hl] = nil

					if hl.Parent then
						hl:Destroy()
					end
				end)
			end
		end
	end)
end

-- Обработка сущностей

local function processEntity(child)
	if not featuresEnabled or processedEntities[child] then
		return
	end

	processedEntities[child] = true

	if child.Name == "SHA_M7" then
		silenceSHA(child)
	elseif child.Name == "Shadow2" then
		startShadow2(child)
	elseif child.Name == "Shadow1" then
		startShadow1(child)
	end

	addEntityConnection(child, child.Destroying:Connect(function()
		disconnectEntity(child)
		processedEntities[child] = nil
	end))
end

local function enableFeatures()
	featureGeneration += 1

	enableStamina()

	for _, child in ipairs(spawnedEntities:GetChildren()) do
		processEntity(child)
	end
end

local function disableFeatures()
	featureGeneration += 1

	restoreStamina()

	shadowText.Visible = false

	for entity in pairs(entityConnections) do
		disconnectEntity(entity)
	end

	table.clear(processedEntities)

	clearHighlights()
end

local function setFeaturesEnabled(state)
	if featuresEnabled == state then
		return
	end

	featuresEnabled = state

	if featuresEnabled then
		enableFeatures()
	else
		disableFeatures()
	end
end

addFeatureConnection(spawnedEntities.ChildAdded:Connect(function(child)
	if featuresEnabled then
		processEntity(child)
	end
end))

-- Переключение X

addFeatureConnection(UserInputService.InputBegan:Connect(function(input, processed)
	if processed or UserInputService:GetFocusedTextBox() then
		return
	end

	if input.KeyCode == Enum.KeyCode.X then
		setFeaturesEnabled(not featuresEnabled)
	end
end))

-- Возрождение игрока

addFeatureConnection(player.CharacterAdded:Connect(function(newChar)
	if featuresEnabled then
		restoreStamina()
	end

	character = newChar
	humanoid = character:WaitForChild("Humanoid")
	hrp = character:WaitForChild("HumanoidRootPart")

	captureStamina()

	if featuresEnabled then
		enableStamina()
	end
end))

-- Отключаем старый обработчик VoidAttackHandler, если он существует

pcall(function()
	local overlay = playerGui:FindFirstChild("GameOverlay")

	if overlay then
		local handler = overlay:FindFirstChild("VoidAttackHandler")

		if handler then
			handler:Destroy()
		end
	end
end)

enableFeatures()
