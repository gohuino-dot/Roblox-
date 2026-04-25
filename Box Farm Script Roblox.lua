-- StarterPlayerScripts/AutoLooper.client.lua

local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

local SEARCH_RADIUS = 18
local TOOL_INDEX = 2
local SPEED_BONUS = 10

local pos1 = nil
local pos2 = nil
local placingMode = nil
local running = false
local runToken = 0

local baseSpeed = nil

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "AutoLooperGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local panelOpen = false

local function makeCorner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function makeStroke(parent, color, transparency, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Transparency = transparency
	s.Thickness = thickness
	s.Parent = parent
	return s
end

local function makeGradient(parent, c1, c2)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, c1),
		ColorSequenceKeypoint.new(1, c2),
	})
	g.Rotation = 90
	g.Parent = parent
	return g
end

-- Menu button shadow
local menuShadow = Instance.new("Frame")
menuShadow.Name = "MenuShadow"
menuShadow.Size = UDim2.fromOffset(46, 46)
menuShadow.Position = UDim2.fromOffset(23, 23)
menuShadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
menuShadow.BackgroundTransparency = 0.55
menuShadow.BorderSizePixel = 0
menuShadow.Parent = gui
makeCorner(menuShadow, 14)

-- Menu button
local menuBtn = Instance.new("TextButton")
menuBtn.Name = "MenuButton"
menuBtn.Size = UDim2.fromOffset(44, 44)
menuBtn.Position = UDim2.fromOffset(20, 20)
menuBtn.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
menuBtn.BorderSizePixel = 0
menuBtn.Text = "☰"
menuBtn.TextColor3 = Color3.fromRGB(245, 247, 255)
menuBtn.TextSize = 18
menuBtn.Font = Enum.Font.GothamBold
menuBtn.AutoButtonColor = false
menuBtn.Parent = gui
makeCorner(menuBtn, 14)
makeStroke(menuBtn, Color3.fromRGB(72, 84, 110), 0.4, 1)
makeGradient(menuBtn, Color3.fromRGB(21, 24, 33), Color3.fromRGB(14, 16, 22))

-- Main panel shadow
local shadow = Instance.new("Frame")
shadow.Name = "Shadow"
shadow.Size = UDim2.fromOffset(338, 262)
shadow.Position = UDim2.fromOffset(23, 75)
shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
shadow.BackgroundTransparency = 0.55
shadow.BorderSizePixel = 0
shadow.Visible = false
shadow.Parent = gui
makeCorner(shadow, 18)

-- Main panel
local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(330, 254)
main.Position = UDim2.fromOffset(20, 72)
main.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
main.BorderSizePixel = 0
main.Visible = false
main.Parent = gui
makeCorner(main, 18)
makeStroke(main, Color3.fromRGB(72, 84, 110), 0.4, 1)
makeGradient(main, Color3.fromRGB(21, 24, 33), Color3.fromRGB(14, 16, 22))

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 54)
header.BackgroundTransparency = 1
header.Parent = main

local title = Instance.new("TextLabel")
title.Name = "Title"
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(16, 8)
title.Size = UDim2.new(1, -120, 0, 20)
title.Font = Enum.Font.GothamBold
title.Text = "AUTO LOOPER"
title.TextSize = 18
title.TextColor3 = Color3.fromRGB(245, 247, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.Name = "Subtitle"
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.fromOffset(16, 28)
subtitle.Size = UDim2.new(1, -32, 0, 16)
subtitle.Font = Enum.Font.Gotham
subtitle.Text = "Pos1 / Pos2 • Start / Stop • Auto tool + speed"
subtitle.TextSize = 12
subtitle.TextColor3 = Color3.fromRGB(154, 165, 190)
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = header

local statusCard = Instance.new("Frame")
statusCard.Name = "StatusCard"
statusCard.Position = UDim2.fromOffset(14, 62)
statusCard.Size = UDim2.new(1, -28, 0, 46)
statusCard.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
statusCard.BorderSizePixel = 0
statusCard.Parent = main
makeCorner(statusCard, 14)
makeStroke(statusCard, Color3.fromRGB(68, 82, 110), 0.55, 1)

local statusBar = Instance.new("Frame")
statusBar.Name = "StatusBar"
statusBar.Position = UDim2.fromOffset(10, 10)
statusBar.Size = UDim2.fromOffset(6, 26)
statusBar.BackgroundColor3 = Color3.fromRGB(91, 160, 255)
statusBar.BorderSizePixel = 0
statusBar.Parent = statusCard
makeCorner(statusBar, 999)

local status = Instance.new("TextLabel")
status.Name = "Status"
status.BackgroundTransparency = 1
status.Position = UDim2.fromOffset(24, 7)
status.Size = UDim2.new(1, -34, 1, -14)
status.Font = Enum.Font.GothamMedium
status.Text = "Выберите позиции"
status.TextSize = 13
status.TextColor3 = Color3.fromRGB(235, 239, 247)
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = statusCard

local buttonsFrame = Instance.new("Frame")
buttonsFrame.Name = "Buttons"
buttonsFrame.Position = UDim2.fromOffset(14, 120)
buttonsFrame.Size = UDim2.new(1, -28, 0, 94)
buttonsFrame.BackgroundTransparency = 1
buttonsFrame.Parent = main

local buttonsLayout = Instance.new("UIGridLayout")
buttonsLayout.CellPadding = UDim2.fromOffset(8, 8)
buttonsLayout.CellSize = UDim2.fromOffset(95, 43)
buttonsLayout.FillDirection = Enum.FillDirection.Horizontal
buttonsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
buttonsLayout.SortOrder = Enum.SortOrder.LayoutOrder
buttonsLayout.Parent = buttonsFrame

local function stylizeButton(btn, accentColor)
	btn.AutoButtonColor = false
	btn.BackgroundColor3 = Color3.fromRGB(28, 32, 43)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamSemibold
	btn.TextColor3 = Color3.fromRGB(246, 248, 255)
	btn.TextSize = 13
	btn.Parent = buttonsFrame
	makeCorner(btn, 12)
	local stroke = makeStroke(btn, accentColor, 0.7, 1)
	makeGradient(btn, btn.BackgroundColor3, Color3.fromRGB(36, 40, 54))

	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = Color3.fromRGB(34, 38, 52),
		}):Play()
		TweenService:Create(stroke, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Transparency = 0.45,
		}):Play()
	end)

	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = Color3.fromRGB(28, 32, 43),
		}):Play()
		TweenService:Create(stroke, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Transparency = 0.7,
		}):Play()
	end)
end

local btnPos1 = Instance.new("TextButton")
btnPos1.Name = "BtnPos1"
btnPos1.Text = "Точка 1"
stylizeButton(btnPos1, Color3.fromRGB(92, 160, 255))

local btnPos2 = Instance.new("TextButton")
btnPos2.Name = "BtnPos2"
btnPos2.Text = "Точка 2"
stylizeButton(btnPos2, Color3.fromRGB(132, 107, 255))

local btnStart = Instance.new("TextButton")
btnStart.Name = "BtnStart"
btnStart.Text = "Старт"
stylizeButton(btnStart, Color3.fromRGB(86, 212, 141))

local infoFrame = Instance.new("Frame")
infoFrame.Name = "InfoFrame"
infoFrame.Position = UDim2.fromOffset(14, 220)
infoFrame.Size = UDim2.new(1, -28, 0, 22)
infoFrame.BackgroundTransparency = 1
infoFrame.Parent = main

local infoLayout = Instance.new("UIListLayout")
infoLayout.FillDirection = Enum.FillDirection.Horizontal
infoLayout.Padding = UDim.new(0, 8)
infoLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
infoLayout.SortOrder = Enum.SortOrder.LayoutOrder
infoLayout.Parent = infoFrame

local function makeChip()
	local chip = Instance.new("TextLabel")
	chip.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
	chip.BorderSizePixel = 0
	chip.Font = Enum.Font.GothamMedium
	chip.TextSize = 11
	chip.TextColor3 = Color3.fromRGB(174, 184, 205)
	chip.Size = UDim2.fromOffset(145, 22)
	chip.Parent = infoFrame
	makeCorner(chip, 8)
	makeStroke(chip, Color3.fromRGB(68, 82, 110), 0.72, 1)
	return chip
end

local pos1Chip = makeChip()
local pos2Chip = makeChip()

local function refreshPointLabels()
	if pos1 then
		pos1Chip.Text = ("Pos1: %.1f, %.1f, %.1f"):format(pos1.X, pos1.Y, pos1.Z)
	else
		pos1Chip.Text = "Pos1: не задан"
	end

	if pos2 then
		pos2Chip.Text = ("Pos2: %.1f, %.1f, %.1f"):format(pos2.X, pos2.Y, pos2.Z)
	else
		pos2Chip.Text = "Pos2: не задан"
	end
end

local function setStatus(t, tint)
	print(t)
	status.Text = t
	statusBar.BackgroundColor3 = tint or Color3.fromRGB(91, 160, 255)
end

local function setStartVisual(isRunning)
	if isRunning then
		btnStart.Text = "Стоп"
		btnStart.BackgroundColor3 = Color3.fromRGB(178, 72, 72)
		btnStart.TextColor3 = Color3.fromRGB(255, 245, 245)
	else
		btnStart.Text = "Старт"
		btnStart.BackgroundColor3 = Color3.fromRGB(28, 32, 43)
		btnStart.TextColor3 = Color3.fromRGB(246, 248, 255)
	end
end

local function updateMenuVisual(open)
	menuBtn.Text = open and "×" or "☰"
end

local function setPanelOpen(state)
	panelOpen = state
	main.Visible = state
	shadow.Visible = state
	menuShadow.Visible = not state
	updateMenuVisual(state)
end

refreshPointLabels()
setStartVisual(false)
setStatus("Выберите позиции", Color3.fromRGB(91, 160, 255))
setPanelOpen(false)

-- Drag window
do
	local dragging = false
	local dragInput
	local dragStart
	local startPos

	local function update(input)
		local delta = input.Position - dragStart
		main.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
		shadow.Position = UDim2.fromOffset(main.Position.X.Offset + 3, main.Position.Y.Offset + 3)
	end

	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = main.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	header.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			update(input)
		end
	end)
end

menuBtn.MouseButton1Click:Connect(function()
	setPanelOpen(not panelOpen)
end)

-- MARKER
local function marker(name, pos)
	local old = workspace:FindFirstChild(name)
	if old then old:Destroy() end

	local p = Instance.new("Part")
	p.Name = name
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(1, 1, 1)
	p.Material = Enum.Material.Neon
	p.Anchored = true
	p.CanCollide = false
	p.Position = pos + Vector3.new(0, 1, 0)
	p.Color = name == "Pos1Marker" and Color3.fromRGB(92, 160, 255) or Color3.fromRGB(132, 107, 255)
	p.Parent = workspace
end

-- CHARACTER
local function getChar()
	local c = player.Character or player.CharacterAdded:Wait()
	return c, c:WaitForChild("Humanoid"), c:WaitForChild("HumanoidRootPart")
end

local function hardStopCharacter()
	local _, hum, root = getChar()
	hum:Move(Vector3.zero, true)
	hum:MoveTo(root.Position)
	hum.Jump = false
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

-- TOOL SYSTEM
local function getSecondTool()
	local backpack = player:WaitForChild("Backpack")
	local char = player.Character
	local tools = {}

	for _, v in ipairs(backpack:GetChildren()) do
		if v:IsA("Tool") then
			table.insert(tools, v)
		end
	end

	if char then
		for _, v in ipairs(char:GetChildren()) do
			if v:IsA("Tool") then
				table.insert(tools, v)
			end
		end
	end

	if #tools >= TOOL_INDEX then
		return tools[TOOL_INDEX]
	end

	return nil
end

local function ensureToolEquipped()
	local char, hum = getChar()
	local tool = getSecondTool()
	if not tool then return end
	if tool.Parent == char then return end
	hum:EquipTool(tool)
end

-- SPEED SYSTEM
local function maintainSpeed()
	local _, hum = getChar()

	if not baseSpeed then
		baseSpeed = hum.WalkSpeed
	end

	if hum.WalkSpeed ~= baseSpeed + SPEED_BONUS then
		baseSpeed = hum.WalkSpeed
		hum.WalkSpeed = baseSpeed + SPEED_BONUS
	end
end

-- PATHFINDING
local function moveTo(target, token)
	local _, hum, root = getChar()

	local path = PathfindingService:CreatePath()
	path:ComputeAsync(root.Position, target)

	if path.Status ~= Enum.PathStatus.Success then
		hum:MoveTo(target)
		hum.MoveToFinished:Wait()
		hardStopCharacter()
		return
	end

	for _, wp in ipairs(path:GetWaypoints()) do
		if not running or token ~= runToken then return end

		if wp.Action == Enum.PathWaypointAction.Jump then
			hum.Jump = true
		end

		hum:MoveTo(wp.Position)
		hum.MoveToFinished:Wait()
	end

	hardStopCharacter()
end

-- PROMPTS
local function getPromptPos(prompt)
	local parent = prompt.Parent
	if parent:IsA("BasePart") then
		return parent.Position
	elseif parent:IsA("Attachment") then
		return parent.WorldPosition
	end
end

local function nearestPrompt(origin)
	local best, dist = nil, math.huge

	for _, v in ipairs(workspace:GetDescendants()) do
		if v:IsA("ProximityPrompt") and v.Enabled then
			local p = getPromptPos(v)
			if p then
				local d = (p - origin).Magnitude
				if d < SEARCH_RADIUS and d < dist then
					dist = d
					best = v
				end
			end
		end
	end

	return best
end

local function activate(prompt)
	if not prompt then return end
	prompt:InputHoldBegin()
	task.wait(math.max(prompt.HoldDuration, 0.2))
	prompt:InputHoldEnd()
end

-- LOOP
local function loop(token)
	while running and token == runToken do
		moveTo(pos1, token)

		local _, _, root = getChar()
		local p1 = nearestPrompt(root.Position)
		if p1 then
			setStatus("Активирую у Pos1", Color3.fromRGB(92, 160, 255))
			activate(p1)
		end

		moveTo(pos2, token)

		local _, _, root2 = getChar()
		local p2 = nearestPrompt(root2.Position)
		if p2 then
			setStatus("Активирую у Pos2", Color3.fromRGB(132, 107, 255))
			activate(p2)
		end
	end
end

-- BUTTONS
btnPos1.MouseButton1Click:Connect(function()
	placingMode = "Pos1"
	setStatus("Кликни по миру для Pos1", Color3.fromRGB(92, 160, 255))
end)

btnPos2.MouseButton1Click:Connect(function()
	placingMode = "Pos2"
	setStatus("Кликни по миру для Pos2", Color3.fromRGB(132, 107, 255))
end)

btnStart.MouseButton1Click:Connect(function()
	if running then
		running = false
		runToken += 1
		setStartVisual(false)
		hardStopCharacter()
		setStatus("Стоп", Color3.fromRGB(255, 124, 124))
		return
	end

	if not pos1 or not pos2 then
		setStatus("Сначала задай точки", Color3.fromRGB(255, 184, 92))
		return
	end

	running = true
	runToken += 1
	setStartVisual(true)
	setStatus("Запуск...", Color3.fromRGB(86, 212, 141))

	local token = runToken
	task.spawn(function()
		loop(token)
	end)
end)

-- SET POSITION
mouse.Button1Down:Connect(function()
	if not placingMode then return end

	local hit = mouse.Hit
	if not hit then
		setStatus("Не удалось получить точку", Color3.fromRGB(255, 184, 92))
		return
	end

	local pos = hit.Position

	if placingMode == "Pos1" then
		pos1 = pos
		marker("Pos1Marker", pos)
		setStatus("Pos1 задан", Color3.fromRGB(92, 160, 255))
	elseif placingMode == "Pos2" then
		pos2 = pos
		marker("Pos2Marker", pos)
		setStatus("Pos2 задан", Color3.fromRGB(132, 107, 255))
	end

	refreshPointLabels()
	placingMode = nil
end)

-- SUPPORT LOOP
task.spawn(function()
	while true do
		task.wait(0.5)
		pcall(ensureToolEquipped)
		pcall(maintainSpeed)
	end
end)