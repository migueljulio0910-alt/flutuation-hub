-- Flutuation Hub | Triggerbot + ESP (Delta)
local function svc(n) local s = game:GetService(n) return (cloneref and cloneref(s)) or s end
local Players, RunService, UIS, Workspace = svc("Players"), svc("RunService"), svc("UserInputService"), svc("Workspace")
local LP = Players.LocalPlayer

if getgenv().FlutuationCleanup then pcall(getgenv().FlutuationCleanup) end

local state = { trigger = false, esp = false, fov = 15, color = Color3.fromRGB(0, 170, 255) }
local conns, highlights = {}, {}

-- GUI root
local gui = Instance.new("ScreenGui")
gui.Name = "FlutuationHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local ok = pcall(function() gui.Parent = (gethui and gethui()) or svc("CoreGui") end)
if not ok or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

local function corner(o, r) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r) c.Parent = o end
local function stroke(o, col, t) local s = Instance.new("UIStroke") s.Color = col s.Thickness = t s.Parent = o return s end

-- Circulo FOV (centro da tela)
local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.fromScale(0.5, 0.5)
fovCircle.BackgroundTransparency = 1
fovCircle.Parent = gui
corner(fovCircle, 1000)
local fovStroke = stroke(fovCircle, state.color, 2)

local function maxRadius()
	local v = Workspace.CurrentCamera.ViewportSize
	return math.sqrt(v.X ^ 2 + v.Y ^ 2) / 2 -- 100 = enche a tela toda
end
local function currentRadius() return (state.fov / 100) * maxRadius() end
local function updateFov()
	local d = math.max(currentRadius() * 2, 2)
	fovCircle.Size = UDim2.fromOffset(d, d)
	if state.color then fovStroke.Color = state.color end
	fovStroke.Transparency = state.color == nil and 1 or 0
end

-- Painel principal
local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(250, 270)
main.Position = UDim2.fromOffset(15, 60)
main.BackgroundColor3 = Color3.fromRGB(8, 8, 40)
main.Active = true
main.Draggable = true
main.Parent = gui
corner(main, 14)
stroke(main, Color3.fromRGB(110, 40, 255), 3)

local function makeToggle(text, y, key)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -24, 0, 38)
	b.Position = UDim2.fromOffset(12, y)
	b.BackgroundColor3 = Color3.fromRGB(14, 14, 60)
	b.Text = ""
	b.AutoButtonColor = false
	b.Parent = main
	corner(b, 12)
	stroke(b, Color3.fromRGB(110, 40, 255), 1.5)
	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(22, 22)
	dot.Position = UDim2.fromOffset(14, 8)
	dot.Parent = b
	corner(dot, 11)
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.new(1, -50, 1, 0)
	lbl.Position = UDim2.fromOffset(46, 0)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 18
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = b
	local function refresh()
		local on = state[key]
		local col = on and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50)
		dot.BackgroundColor3 = col
		lbl.TextColor3 = col
		lbl.Text = text .. (on and ":ON" or ": OFF")
	end
	refresh()
	b.Activated:Connect(function() state[key] = not state[key] refresh() end)
end
makeToggle("TRIGERBOT", 12, "trigger")
makeToggle("ESP", 58, "esp")

-- Slider FOV
local sl = Instance.new("TextLabel")
sl.BackgroundTransparency = 1
sl.Position = UDim2.fromOffset(14, 106)
sl.Size = UDim2.new(1, -28, 0, 20)
sl.Font = Enum.Font.GothamBold
sl.TextSize = 16
sl.TextColor3 = Color3.fromRGB(150, 150, 255)
sl.TextXAlignment = Enum.TextXAlignment.Left
sl.Text = "Auto Shoot FOV"
sl.Parent = main
local val = Instance.new("TextLabel")
val.BackgroundTransparency = 1
val.Position = UDim2.fromOffset(14, 106)
val.Size = UDim2.new(1, -28, 0, 20)
val.Font = Enum.Font.GothamBold
val.TextSize = 16
val.TextColor3 = Color3.new(1, 1, 1)
val.TextXAlignment = Enum.TextXAlignment.Right
val.Parent = main

local bar = Instance.new("Frame")
bar.Position = UDim2.fromOffset(14, 134)
bar.Size = UDim2.new(1, -28, 0, 12)
bar.BackgroundColor3 = Color3.fromRGB(40, 40, 80)
bar.Parent = main
corner(bar, 6)
local fill = Instance.new("Frame")
fill.BackgroundColor3 = Color3.fromRGB(0, 190, 170)
fill.Parent = bar
corner(fill, 6)
local knob = Instance.new("Frame")
knob.Size = UDim2.fromOffset(18, 26)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.BackgroundColor3 = Color3.new(1, 1, 1)
knob.ZIndex = 3
knob.Parent = bar
corner(knob, 8)

local function setFov(v)
	state.fov = math.clamp(math.floor(v + 0.5), 0, 100)
	fill.Size = UDim2.new(state.fov / 100, 0, 1, 0)
	knob.Position = UDim2.new(state.fov / 100, 0, 0.5, 0)
	val.Text = tostring(state.fov)
	updateFov()
end
setFov(state.fov)

local dragging = false
local function fromInput(pos)
	setFov(math.clamp((pos.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1) * 100)
end
bar.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true main.Draggable = false fromInput(i.Position)
	end
end)
table.insert(conns, UIS.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
		fromInput(i.Position)
	end
end))
table.insert(conns, UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false main.Draggable = true
	end
end))

-- Cores
local ct = Instance.new("TextLabel")
ct.BackgroundTransparency = 1
ct.Position = UDim2.fromOffset(0, 158)
ct.Size = UDim2.new(1, 0, 0, 24)
ct.Font = Enum.Font.GothamBold
ct.TextSize = 20
ct.TextColor3 = Color3.fromRGB(0, 170, 255)
ct.Text = "Color FOV"
ct.Parent = main

local options = {
	{ Color3.fromRGB(0, 170, 255) }, { Color3.fromRGB(255, 230, 0) },
	{ Color3.fromRGB(120, 40, 255) }, { Color3.fromRGB(255, 40, 190) }, { nil },
}
local selectors = {}
for idx, opt in ipairs(options) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(34, 34)
	b.Position = UDim2.fromOffset(14 + (idx - 1) * 44, 190)
	b.Text = opt[1] and "" or "X"
	b.TextSize = 18
	b.TextColor3 = Color3.fromRGB(200, 200, 200)
	b.BackgroundColor3 = opt[1] or Color3.fromRGB(60, 60, 80)
	b.Parent = main
	corner(b, 17)
	local sel = stroke(b, Color3.new(1, 1, 1), 2)
	sel.Enabled = (idx == 1)
	selectors[idx] = sel
	b.Activated:Connect(function()
		for _, s in ipairs(selectors) do s.Enabled = false end
		sel.Enabled = true
		state.color = opt[1]
		updateFov()
	end)
end

local brand = Instance.new("TextLabel")
brand.BackgroundTransparency = 1
brand.Position = UDim2.new(0, 0, 1, -30)
brand.Size = UDim2.new(1, 0, 0, 20)
brand.Font = Enum.Font.GothamBold
brand.TextSize = 14
brand.TextColor3 = Color3.fromRGB(110, 110, 170)
brand.Text = "FLUTUATION HUB"
brand.Parent = main

-- Botao X (esconde) e botao flutuante para voltar
local reopen = Instance.new("TextButton")
reopen.Size = UDim2.fromOffset(46, 46)
reopen.Position = UDim2.fromOffset(15, 60)
reopen.BackgroundColor3 = Color3.fromRGB(8, 8, 40)
reopen.Text = "F"
reopen.Font = Enum.Font.GothamBold
reopen.TextSize = 22
reopen.TextColor3 = Color3.new(1, 1, 1)
reopen.Visible = false
reopen.Active = true
reopen.Parent = gui
corner(reopen, 23)
stroke(reopen, Color3.fromRGB(110, 40, 255), 2)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(36, 36)
closeBtn.Position = UDim2.new(0, 10, 1, -44)
closeBtn.BackgroundColor3 = Color3.new(1, 1, 1)
closeBtn.Text = "X"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 20
closeBtn.TextColor3 = Color3.fromRGB(60, 60, 60)
closeBtn.Parent = main
corner(closeBtn, 18)
closeBtn.Activated:Connect(function() main.Visible = false reopen.Visible = true end)
local function openPanel() main.Visible = true reopen.Visible = false end
reopen.MouseButton1Click:Connect(openPanel)
reopen.Activated:Connect(openPanel)
reopen.TouchTap:Connect(openPanel)

-- ESP (verde = meu time, vermelho = inimigo)
local function isEnemy(p)
	if p.Team and LP.Team then return p.Team ~= LP.Team end
	return true
end
local function clearEsp()
	for p, h in pairs(highlights) do pcall(function() h:Destroy() end) highlights[p] = nil end
end
task.spawn(function()
	while gui.Parent do
		if state.esp then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LP and p.Character then
					local h = highlights[p]
					if not h or not h.Parent or h.Adornee ~= p.Character then
						if h then h:Destroy() end
						h = Instance.new("Highlight")
						h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						h.FillTransparency = 0.5
						h.OutlineTransparency = 0
						h.Adornee = p.Character
						h.Parent = gui
						highlights[p] = h
					end
					local c = isEnemy(p) and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(0, 255, 0)
					h.FillColor = c
					h.OutlineColor = c
				end
			end
		else
			clearEsp()
		end
		task.wait(0.3)
	end
end)

-- Triggerbot (atira quando o inimigo esta dentro do circulo e visivel)
local lastShot = 0
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

table.insert(conns, RunService.Heartbeat:Connect(function()
	if not state.trigger or state.fov <= 0 then return end
	local cam = Workspace.CurrentCamera
	local myChar = LP.Character
	if not cam or not myChar then return end
	local center = cam.ViewportSize / 2
	local radius = currentRadius()
	rayParams.FilterDescendantsInstances = { myChar }

	for _, p in ipairs(Players:GetPlayers()) do
		local ch = p.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if p ~= LP and isEnemy(p) and hum and hum.Health > 0 then
			local part = ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart")
			if part then
				local pos, onScreen = cam:WorldToViewportPoint(part.Position)
				if onScreen and (Vector2.new(pos.X, pos.Y) - center).Magnitude <= radius then
					local dir = part.Position - cam.CFrame.Position
					local hit = Workspace:Raycast(cam.CFrame.Position, dir, rayParams)
					if hit and hit.Instance:IsDescendantOf(ch) then
						if tick() - lastShot >= 0.4 then
							lastShot = tick()
							local cx, cy = center.X, center.Y
							task.spawn(function()
								local sent = pcall(function()
									local vim = svc("VirtualInputManager")
									vim:SendMouseButtonEvent(cx, cy, 0, true, game, 0)
									task.wait(0.05)
									vim:SendMouseButtonEvent(cx, cy, 0, false, game, 0)
								end)
								if not sent then
									local tool = myChar:FindFirstChildOfClass("Tool")
									if tool then pcall(function() tool:Activate() end) end
								end
							end)
						end
						return
					end
				end
			end
		end
	end
end))

table.insert(conns, Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateFov))

getgenv().FlutuationCleanup = function()
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	clearEsp()
	pcall(function() gui:Destroy() end)
end
