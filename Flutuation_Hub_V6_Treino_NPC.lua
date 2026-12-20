-- Flutuation Hub V6 - treino visual de alvos
-- Uso: LocalScript em StarterPlayerScripts no SEU jogo (Roblox Studio).
-- Crie uma pasta Workspace.TrainingTargets e coloque NPCs de treino nela.
-- Este script apenas identifica/realça o NPC mais próximo do centro do FOV.
-- Não mira, atira ou controla armas automaticamente.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local old = playerGui:FindFirstChild("FlutuationHub")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "FlutuationHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local state = { fovOn = true, percent = 35, espOn = false, targetOn = true }
local selectedNPC = nil
local selectedHighlight = nil

local function addCorner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function addStroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness
    s.Parent = obj
    return s
end

-- Círculo visual central
local fov = Instance.new("Frame")
fov.Name = "FOVCircle"
fov.AnchorPoint = Vector2.new(0.5, 0.5)
fov.Position = UDim2.fromScale(0.5, 0.5)
fov.Size = UDim2.fromOffset(140, 140)
fov.BackgroundTransparency = 1
fov.Parent = gui
addCorner(fov, 999)
local fovStroke = addStroke(fov, Color3.fromRGB(0, 170, 255), 2)

-- Painel
local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.Size = UDim2.fromOffset(290, 330)
panel.Position = UDim2.new(0, 18, 0.2, 0)
panel.BackgroundColor3 = Color3.fromRGB(8, 8, 32)
panel.Parent = gui
addCorner(panel, 14)
addStroke(panel, Color3.fromRGB(115, 0, 255), 2)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -55, 0, 42)
title.Position = UDim2.fromOffset(12, 4)
title.BackgroundTransparency = 1
title.Text = "FLUTUATION HUB"
title.TextColor3 = Color3.fromRGB(0, 190, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 19
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -40, 0, 9)
close.BackgroundColor3 = Color3.fromRGB(80, 20, 100)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBold
close.TextSize = 15
close.Parent = panel
addCorner(close, 8)

local reopen = Instance.new("TextButton")
reopen.Size = UDim2.fromOffset(44, 44)
reopen.Position = UDim2.new(0, 18, 0.2, 0)
reopen.BackgroundColor3 = Color3.fromRGB(10, 10, 45)
reopen.Text = "FH"
reopen.TextColor3 = Color3.fromRGB(0, 190, 255)
reopen.Font = Enum.Font.GothamBold
reopen.TextSize = 14
reopen.Visible = false
reopen.Parent = gui
addCorner(reopen, 10)
addStroke(reopen, Color3.fromRGB(115, 0, 255), 2)

close.Activated:Connect(function()
    panel.Visible = false
    reopen.Visible = true
end)
reopen.Activated:Connect(function()
    panel.Visible = true
    reopen.Visible = false
end)

local function makeButton(text, y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -28, 0, 36)
    b.Position = UDim2.fromOffset(14, y)
    b.BackgroundColor3 = Color3.fromRGB(22, 18, 62)
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Parent = panel
    addCorner(b, 9)
    addStroke(b, Color3.fromRGB(90, 0, 210), 1)
    return b
end

local fovButton = makeButton("FOV: ON", 52)
fovButton.Activated:Connect(function()
    state.fovOn = not state.fovOn
    fov.Visible = state.fovOn
    fovButton.Text = state.fovOn and "FOV: ON" or "FOV: OFF"
end)

local targetButton = makeButton("SELEÇÃO DE ALVO: ON", 94)
targetButton.Activated:Connect(function()
    state.targetOn = not state.targetOn
    targetButton.Text = state.targetOn and "SELEÇÃO DE ALVO: ON" or "SELEÇÃO DE ALVO: OFF"
end)

local espButton = makeButton("ESP NPC: OFF", 136)
espButton.Activated:Connect(function()
    state.espOn = not state.espOn
    espButton.Text = state.espOn and "ESP NPC: ON" or "ESP NPC: OFF"
end)

local sizeLabel = Instance.new("TextLabel")
sizeLabel.Size = UDim2.new(1, -28, 0, 24)
sizeLabel.Position = UDim2.fromOffset(14, 181)
sizeLabel.BackgroundTransparency = 1
sizeLabel.Text = "FOV: 35%"
sizeLabel.TextColor3 = Color3.fromRGB(220, 220, 255)
sizeLabel.Font = Enum.Font.GothamBold
sizeLabel.TextSize = 14
sizeLabel.TextXAlignment = Enum.TextXAlignment.Left
sizeLabel.Parent = panel

local slider = Instance.new("Frame")
slider.Size = UDim2.new(1, -28, 0, 12)
slider.Position = UDim2.fromOffset(14, 211)
slider.BackgroundColor3 = Color3.fromRGB(65, 60, 95)
slider.Active = true
slider.Parent = panel
addCorner(slider, 8)

local fill = Instance.new("Frame")
fill.Size = UDim2.new(0.35, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(0, 190, 180)
fill.Parent = slider
addCorner(fill, 8)

local knob = Instance.new("Frame")
knob.Size = UDim2.fromOffset(18, 24)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.Position = UDim2.new(0.35, 0, 0.5, 0)
knob.BackgroundColor3 = Color3.new(1, 1, 1)
knob.Parent = slider
addCorner(knob, 6)

local function setPercent(x)
    local width = math.max(1, slider.AbsoluteSize.X)
    local alpha = math.clamp((x - slider.AbsolutePosition.X) / width, 0, 1)
    state.percent = math.floor(alpha * 100 + 0.5)
    fill.Size = UDim2.new(alpha, 0, 1, 0)
    knob.Position = UDim2.new(alpha, 0, 0.5, 0)
    sizeLabel.Text = "FOV: " .. state.percent .. "%"
    local radius = math.floor(math.min(camera.ViewportSize.X, camera.ViewportSize.Y) * 0.5 * state.percent / 100)
    fov.Size = UDim2.fromOffset(radius * 2, radius * 2)
    fov.Visible = state.fovOn and state.percent > 0
end

local dragging = false
slider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        setPercent(input.Position.X)
    end
end)
knob.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        setPercent(input.Position.X)
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        setPercent(input.Position.X)
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local colorTitle = Instance.new("TextLabel")
colorTitle.Size = UDim2.new(1, -28, 0, 24)
colorTitle.Position = UDim2.fromOffset(14, 238)
colorTitle.BackgroundTransparency = 1
colorTitle.Text = "COLOR FOV"
colorTitle.TextColor3 = Color3.fromRGB(0, 190, 255)
colorTitle.Font = Enum.Font.GothamBold
colorTitle.TextSize = 16
colorTitle.TextXAlignment = Enum.TextXAlignment.Left
colorTitle.Parent = panel

local colors = {
    {"Azul", Color3.fromRGB(0, 170, 255)},
    {"Amarelo", Color3.fromRGB(255, 225, 0)},
    {"Roxo", Color3.fromRGB(125, 0, 255)},
    {"Rosa", Color3.fromRGB(255, 35, 160)},
    {"Cinza invisível", Color3.fromRGB(100, 100, 100)},
}
for i, item in ipairs(colors) do
    local dot = Instance.new("TextButton")
    dot.Size = UDim2.fromOffset(34, 34)
    dot.Position = UDim2.fromOffset(14 + (i - 1) * 48, 266)
    dot.BackgroundColor3 = item[2]
    dot.Text = ""
    dot.Parent = panel
    addCorner(dot, 999)
    dot.Activated:Connect(function()
        if item[1] == "Cinza invisível" then
            fov.Visible = false
            state.fovOn = false
            fovButton.Text = "FOV: OFF"
        else
            fovStroke.Color = item[2]
            state.fovOn = true
            fov.Visible = state.percent > 0
            fovButton.Text = "FOV: ON"
        end
    end)
end

local targetLabel = Instance.new("TextLabel")
targetLabel.Size = UDim2.new(1, -28, 0, 22)
targetLabel.Position = UDim2.new(0, 14, 1, -25)
targetLabel.BackgroundTransparency = 1
targetLabel.Text = "Alvo: nenhum"
targetLabel.TextColor3 = Color3.fromRGB(180, 230, 255)
targetLabel.Font = Enum.Font.Gotham
targetLabel.TextSize = 12
targetLabel.TextXAlignment = Enum.TextXAlignment.Left
targetLabel.Parent = panel

local function getTargetsFolder()
    return workspace:FindFirstChild("TrainingTargets")
end

local function getRoot(model)
    return model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
end

local function clearSelected()
    if selectedHighlight then
        selectedHighlight:Destroy()
        selectedHighlight = nil
    end
    selectedNPC = nil
end

local function chooseTarget()
    if not state.targetOn then
        clearSelected()
        targetLabel.Text = "Alvo: seleção desligada"
        return
    end

    local folder = getTargetsFolder()
    if not folder then
        clearSelected()
        targetLabel.Text = "Alvo: crie Workspace.TrainingTargets"
        return
    end

    local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    local radius = math.min(camera.ViewportSize.X, camera.ViewportSize.Y) * 0.5 * state.percent / 100
    local best, bestDistance = nil, radius

    for _, npc in ipairs(folder:GetChildren()) do
        if npc:IsA("Model") then
            local humanoid = npc:FindFirstChildOfClass("Humanoid")
            local root = getRoot(npc)
            if humanoid and humanoid.Health > 0 and root then
                local point, onScreen = camera:WorldToViewportPoint(root.Position)
                if onScreen and point.Z > 0 then
                    local distance = (Vector2.new(point.X, point.Y) - center).Magnitude
                    if distance <= bestDistance then
                        bestDistance = distance
                        best = npc
                    end
                end
            end
        end
    end

    if best ~= selectedNPC then
        clearSelected()
        selectedNPC = best
        if selectedNPC then
            selectedHighlight = Instance.new("Highlight")
            selectedHighlight.Name = "FlutuationSelectedNPC"
            selectedHighlight.FillColor = Color3.fromRGB(0, 220, 255)
            selectedHighlight.OutlineColor = Color3.new(1, 1, 1)
            selectedHighlight.FillTransparency = 0.55
            selectedHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            selectedHighlight.Adornee = selectedNPC
            selectedHighlight.Parent = gui
        end
    end

    if selectedNPC then
        targetLabel.Text = "Alvo: " .. selectedNPC.Name
    else
        targetLabel.Text = "Alvo: nenhum no FOV"
    end
end

local function updateNPCESP()
    local folder = getTargetsFolder()
    if not folder then return end
    for _, npc in ipairs(folder:GetChildren()) do
        if npc:IsA("Model") and npc ~= selectedNPC then
            local h = npc:FindFirstChild("FlutuationNPCESP")
            if state.espOn and not h then
                h = Instance.new("Highlight")
                h.Name = "FlutuationNPCESP"
                h.FillColor = Color3.fromRGB(255, 55, 55)
                h.OutlineColor = Color3.fromRGB(255, 255, 255)
                h.FillTransparency = 0.75
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.Adornee = npc
                h.Parent = gui
            elseif not state.espOn and h then
                h:Destroy()
            end
        end
    end
end

RunService.RenderStepped:Connect(function()
    camera = workspace.CurrentCamera
    if state.percent > 0 then
        local radius = math.floor(math.min(camera.ViewportSize.X, camera.ViewportSize.Y) * 0.5 * state.percent / 100)
        fov.Size = UDim2.fromOffset(radius * 2, radius * 2)
    end
    chooseTarget()
    updateNPCESP()
end)

setPercent(slider.AbsolutePosition.X + slider.AbsoluteSize.X * 0.35)
print("Flutuation Hub V6 - treino visual carregado.")
