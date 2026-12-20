-- Flutuation Hub v5 | Triggerbot + ESP + mira silenciosa (Delta / MVSD)
local function svc(n) local s = game:GetService(n) return (cloneref and cloneref(s)) or s end
local Players, RunService, UIS, Workspace = svc("Players"), svc("RunService"), svc("UserInputService"), svc("Workspace")
local GuiService = svc("GuiService")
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

-- ===== v5: mira silenciosa (camera nao gira) + auto tiro/faca + log de remotes =====
local token = {}
getgenv().FlutuationToken = token

local VIM
pcall(function() VIM = svc("VirtualInputManager") end)
local PlayerGui = LP:WaitForChild("PlayerGui")
local mouse = LP:GetMouse()

local aimPart, aimPos, myPos = nil, nil, Vector3.new(0, 0, 0)
local logOn, logLines = false, {}

local function centerOf(obj)
	local sg = obj:FindFirstAncestorOfClass("ScreenGui")
	local inset = (sg and not sg.IgnoreGuiInset) and GuiService:GetGuiInset() or Vector2.new(0, 0)
	local c = obj.AbsolutePosition + obj.AbsoluteSize / 2
	return c.X + inset.X, c.Y + inset.Y
end

local function tapScreen(x, y)
	if not VIM then return false end
	return pcall(function()
		VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
		task.wait(0.05)
		VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
	end)
end

local function tapTouch(x, y)
	if not VIM then return false end
	return pcall(function()
		VIM:SendTouchEvent(9, 0, x, y)
		task.wait(0.05)
		VIM:SendTouchEvent(9, 2, x, y)
	end)
end

local function isShown(o)
	if not o or not o.Parent then return false end
	local cur = o
	while cur and cur ~= PlayerGui do
		if cur:IsA("GuiObject") and not cur.Visible then return false end
		if cur:IsA("ScreenGui") and not cur.Enabled then return false end
		cur = cur.Parent
	end
	return o.AbsoluteSize.X > 0
end

-- acha botoes do jogo pelo texto ("Lancar" e "Modo de Lancamento")
local btnCache = {}
local function findByText(key, needles)
	local c = btnCache[key]
	if c and c.obj and c.obj.Parent then return c.obj end
	if c and tick() - c.t < 1 then return nil end
	btnCache[key] = { t = tick() }
	for _, o in ipairs(PlayerGui:GetDescendants()) do
		if (o:IsA("TextButton") or o:IsA("TextLabel")) and type(o.Text) == "string" and o.Text ~= "" then
			local t = string.lower(o.Text)
			for _, n in ipairs(needles) do
				if string.find(t, n, 1, true) then
					btnCache[key] = { t = tick(), obj = o }
					return o
				end
			end
		end
	end
	return nil
end

local function pressButton(obj)
	local btn = obj:IsA("GuiButton") and obj or obj:FindFirstAncestorWhichIsA("GuiButton")
	if btn and getconnections then
		for _, name in ipairs({ "Activated", "MouseButton1Click", "MouseButton1Down", "TouchTap" }) do
			local fired = false
			pcall(function()
				local list = getconnections(btn[name])
				if list and #list > 0 then
					for _, c in ipairs(list) do pcall(function() c:Fire() end) end
					fired = true
				end
			end)
			if fired then return true end
		end
	end
	local x, y = centerOf(btn or obj)
	return tapTouch(x, y) or tapScreen(x, y)
end

local function isKnifeName(n)
	n = string.lower(n)
	return string.find(n, "knife", 1, true) or string.find(n, "faca", 1, true) or string.find(n, "blade", 1, true)
end

local function lead(part)
	local cam = Workspace.CurrentCamera
	local pos = part.Position
	local dist = (pos - cam.CFrame.Position).Magnitude
	local vel = Vector3.new(0, 0, 0)
	pcall(function() vel = part.AssemblyLinearVelocity end)
	return pos + vel * math.clamp(dist / 120, 0, 0.35)
end

-- ===== log de remotes (para eu ajustar o tiro) =====
local function fmt(v)
	local t = typeof(v)
	if t == "Vector3" then return string.format("V3(%.1f,%.1f,%.1f)", v.X, v.Y, v.Z)
	elseif t == "CFrame" then local p = v.Position return string.format("CF(%.1f,%.1f,%.1f)", p.X, p.Y, p.Z)
	elseif t == "Instance" then return v.ClassName .. ":" .. v.Name
	elseif t == "string" then return '"' .. string.sub(v, 1, 30) .. '"'
	elseif t == "number" or t == "boolean" or t == "nil" then return tostring(v)
	end
	return t
end
local lastLine = ""
local function addLog(self, args, n, changed)
	local parts = {}
	for i = 1, n do parts[i] = fmt(args[i]) end
	local line = self.Name .. " [" .. self.ClassName .. "] (" .. table.concat(parts, ", ") .. ")" .. (changed and " *redirecionado*" or "")
	if line == lastLine then return end
	lastLine = line
	table.insert(logLines, string.format("%.1f ", tick() % 1000) .. line)
	if #logLines > 120 then table.remove(logLines, 1) end
end

-- ===== mira silenciosa =====
local aimWords = { "shoot", "fire", "gun", "throw", "knife", "hit", "attack", "bullet", "cast", "launch", "stab", "slash", "damage", "revolver", "weapon", "projectile", "lan" }
local function looksAimRemote(name)
	name = string.lower(name)
	for _, k in ipairs(aimWords) do
		if string.find(name, k, 1, true) then return true end
	end
	return false
end

local function retarget(args, n)
	local changed = false
	local eye = myPos + Vector3.new(0, 1.5, 0)
	for i = 1, n do
		local v = args[i]
		local t = typeof(v)
		if t == "Vector3" then
			local m = v.Magnitude
			if math.abs(m - 1) < 0.05 then
				args[i] = (aimPos - eye).Unit
				changed = true
			elseif (v - myPos).Magnitude > 12 then
				args[i] = aimPos
				changed = true
			end
		elseif t == "CFrame" then
			local p = v.Position
			if (p - myPos).Magnitude > 12 then
				args[i] = CFrame.new(aimPos)
			else
				args[i] = CFrame.lookAt(p, aimPos)
			end
			changed = true
		end
	end
	return changed
end

local hooked = false
if hookmetamethod and getnamecallmethod and newcclosure and checkcaller then
	local okHook = pcall(function()
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
			local method = getnamecallmethod()
			if getgenv().FlutuationToken == token and not checkcaller() then
				if method == "FireServer" or method == "InvokeServer" then
					local args = table.pack(...)
					local changed = false
					if aimPos and looksAimRemote(self.Name) then
						changed = retarget(args, args.n)
					end
					if logOn then addLog(self, args, args.n, changed) end
					if changed then return oldNamecall(self, table.unpack(args, 1, args.n)) end
				elseif aimPos and method == "Raycast" and self.ClassName == "Workspace" then
					local origin, dir, params = ...
					if typeof(origin) == "Vector3" and typeof(dir) == "Vector3" and dir.Magnitude >= 100 then
						local d = aimPos - origin
						if d.Magnitude > 1 then
							return oldNamecall(self, origin, d.Unit * math.max(dir.Magnitude, d.Magnitude + 5), params)
						end
					end
				elseif aimPos and (method == "ScreenPointToRay" or method == "ViewportPointToRay") then
					local r = oldNamecall(self, ...)
					return Ray.new(r.Origin, (aimPos - r.Origin).Unit)
				end
			end
			return oldNamecall(self, ...)
		end))
		local oldIndex
		oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
			if aimPos and self == mouse and getgenv().FlutuationToken == token and not checkcaller() then
				if key == "Hit" then return CFrame.new(aimPos) end
				if key == "Target" then return aimPart end
			end
			return oldIndex(self, key)
		end))
	end)
	hooked = okHook
end

-- ===== mini painel do log (fica embaixo do painel principal) =====
local logPanel = Instance.new("Frame")
logPanel.Size = UDim2.new(1, 0, 0, 44)
logPanel.Position = UDim2.new(0, 0, 1, 8)
logPanel.BackgroundColor3 = Color3.fromRGB(8, 8, 40)
logPanel.Parent = main
corner(logPanel, 12)
stroke(logPanel, Color3.fromRGB(110, 40, 255), 2)

local function smallBtn(text, x, w)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(w, 30)
	b.Position = UDim2.fromOffset(x, 7)
	b.BackgroundColor3 = Color3.fromRGB(14, 14, 60)
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.TextColor3 = Color3.new(1, 1, 1)
	b.AutoButtonColor = true
	b.Parent = logPanel
	corner(b, 8)
	return b
end
local logBtn = smallBtn("LOG: OFF", 8, 112)
local copyBtn = smallBtn("COPIAR LOG", 128, 114)
logBtn.Activated:Connect(function()
	logOn = not logOn
	logBtn.Text = logOn and "LOG: ON" or "LOG: OFF"
	logBtn.TextColor3 = logOn and Color3.fromRGB(0, 255, 0) or Color3.new(1, 1, 1)
end)
copyBtn.Activated:Connect(function()
	local txt = table.concat(logLines, "\n")
	local done = false
	if setclipboard then done = pcall(setclipboard, txt) end
	if writefile then pcall(writefile, "flutuation_log.txt", txt) end
	copyBtn.Text = done and "COPIADO!" or (#logLines .. " linhas")
	task.delay(1.5, function() copyBtn.Text = "COPIAR LOG" end)
end)

-- ===== loop principal: escolhe alvo, mira silenciosa e atira =====
local lastShot, busy, throwOn = 0, false, false
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

table.insert(conns, RunService.Heartbeat:Connect(function()
	local cam = Workspace.CurrentCamera
	local myChar = LP.Character
	local root = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if root then myPos = root.Position end

	-- reseta o estado do modo de lancamento quando o botao some
	local mb = btnCache.mode and btnCache.mode.obj
	if mb and not isShown(mb) then throwOn = false end

	aimPart, aimPos = nil, nil
	if not state.trigger or state.fov <= 0 or not cam or not myChar then return end
	local center = cam.ViewportSize / 2
	local radius = currentRadius()
	rayParams.FilterDescendantsInstances = { myChar }

	-- inimigo visivel mais perto do centro, dentro do circulo
	local bestPart, bestDist = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		local ch = p.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if p ~= LP and isEnemy(p) and hum and hum.Health > 0 then
			local part = ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart")
			if part then
				local pos, onScreen = cam:WorldToViewportPoint(part.Position)
				local d = (Vector2.new(pos.X, pos.Y) - center).Magnitude
				if onScreen and d <= radius and d < bestDist then
					local hit = Workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, rayParams)
					if hit and hit.Instance:IsDescendantOf(ch) then
						bestPart, bestDist = part, d
					end
				end
			end
		end
	end
	if not bestPart then return end
	aimPart, aimPos = bestPart, lead(bestPart)

	if busy then return end
	local launchBtn = findByText("launch", { "lan\xC3\xA7ar", "lancar", "throw" })
	local modeBtn = findByText("mode", { "lan\xC3\xA7amento", "lancamento" })
	local launchShown = launchBtn ~= nil and isShown(launchBtn)
	local modeShown = modeBtn ~= nil and isShown(modeBtn)
	local tool = myChar:FindFirstChildOfClass("Tool")
	local knifeMode = launchShown or modeShown or (tool ~= nil and isKnifeName(tool.Name) ~= nil)
	if not knifeMode then throwOn = false end

	if tick() - lastShot < (knifeMode and 0.9 or 0.4) then return end
	lastShot = tick()
	busy = true
	local cx, cy = center.X, center.Y
	task.spawn(function()
		pcall(function()
			if knifeMode then
				if launchShown then
					pressButton(launchBtn)
				else
					if modeShown and not throwOn then
						pressButton(modeBtn)
						throwOn = true
						task.wait(0.15)
					end
					if not tapScreen(cx, cy) and tool then pcall(function() tool:Activate() end) end
				end
			else
				if not tapScreen(cx, cy) and tool then pcall(function() tool:Activate() end) end
			end
		end)
		task.wait(0.1)
		busy = false
	end)
end))

table.insert(conns, Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateFov))

getgenv().FlutuationCleanup = function()
	getgenv().FlutuationToken = nil
	aimPart, aimPos = nil, nil
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	clearEsp()
	pcall(function() gui:Destroy() end)
end
