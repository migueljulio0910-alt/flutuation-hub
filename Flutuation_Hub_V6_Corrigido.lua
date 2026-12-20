-- Flutuation Hub V6 - treino visual de NPCs
-- Uso: LocalScript em StarterPlayer > StarterPlayerScripts no SEU jogo.
-- Crie Workspace > TrainingTargets e coloque Models de NPCs com Humanoid e
-- HumanoidRootPart (ou Head). Este script apenas destaca/seleciona visualmente.
-- Nao controla camera, personagem, armas ou disparos.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("FlutuationHub")
if oldGui then oldGui:Destroy() end

local state = {
    fovOn = true,
    percent = 35,
    espOn = false,
    targetOn = true,
    fovColor = Color3.fromRGB(0, 170, 255),
}

local gui = Instance.new("ScreenGui")
gui.Name = "FlutuationHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 20
gui.Parent = playerGui

local function corner(object, radius)
    local item = Instance.new("UICorner")
    item.CornerRadius = UDim.new(0, radius)
    item.Parent = object
end

local function stroke(object, color, thickness)
    local item = Instance.new("UIStroke")
    item.Color = color
    item.Thickness = thickness
    item.Parent = object
    return item
end

-- FOV central
local fov = Instance.new("Frame")
fov.Name = "FOVCircle"
fov.AnchorPoint = Vector2.new(0.5, 0.5)
fov.Position = UDim2.fromScale(0.5, 0.5)
fov.Size = UDim2.fromOffset(140, 140)
fov.BackgroundTransparency = 1
fov.Parent = gui
corner(fov, 999)
local fovStroke = stroke(fov, state.fovColor, 2)

-- Painel principal
local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.Size = UDim2.fromOffset(290, 330)
panel.Position = UDim2.new(0, 18, 0.2, 0)
panel.BackgroundColor3 = Color3.fromRGB(8, 8, 32)
panel.Parent = gui
corner(panel, 14)
stroke(panel, Color3.fromRGB(115, 0, 255), 2)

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
close.Name = "Close"
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -40, 0, 9)
close.BackgroundColor3 = Color3.fromRGB(80, 20, 100)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBold
close.TextSize = 15
close.Parent = panel
corner(close, 8)

local reopen = Instance.new("TextButton")
reopen.Name = "Reopen"
reopen.Size = UDim2.fromOffset(44, 44)
reopen.Position = UDim2.new(0, 18, 0.2, 0)
reopen.BackgroundColor3 = Color3.fromRGB(10, 10, 45)
reopen.Text = "FH"
reopen.TextColor3 = Color3.fromRGB(0, 190, 255)
reopen.Font = Enum.Font.GothamBold
reopen.TextSize = 14
reopen.Visible = false
reopen.Parent = gui
corner(reopen, 10)
stroke(reopen, Color3.fromRGB(115, 0, 255), 2)

close.Activated:Connect(function()
    panel.Visible = false
    reopen.Visible = true
end)

reopen.Activated:Connect(function()
    panel.Visible = true
    reopen.Visible = false
end)

local function makeButton(text, y)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -28, 0, 36)
    button.Position = UDim2.fromOffset(14, y)
    button.BackgroundColor3 = Color3.fromRGB(22, 18, 62)
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.Parent = panel
    corner(button, 9)
    stroke(button, Color3.fromRGB(90, 0, 210), 1)
    return button
end

local fovButton = makeButton("FOV: ON", 52)
local targetButton = makeButton("SELECAO DE ALVO: ON", 94)
local espButton = makeButton("ESP NPC: OFF", 136)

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

local slider = Instance.new("TextButton")
slider.Name = "FOVSlider"
slider.Size = UDim2.new(1, -28, 0, 14)
slider.Position = UDim2.fromOffset(14, 211)
slider.BackgroundColor3 = Color3.fromRGB(65, 60, 95)
slider.Text = ""
slider.AutoButtonColor = false
slider.Active = true
slider.Parent = panel
corner(slider, 8)

local fill = Instance.new("Frame")
fill.Name = "Fill"
fill.Size = UDim2.new(0.35, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(0, 190, 180)
fill.Parent = slider
corner(fill, 8)

local knob = Instance.new("Frame")
knob.Name = "Knob"
knob.Size = UDim2.fromOffset(18, 24)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.Position = UDim2.new(0.35, 0, 0.5, 0)
knob.BackgroundColor3 = Color3.new(1, 1, 1)
knob.Parent = slider
corner(knob, 6)

local function getCamera()
    return workspace.CurrentCamera
end

local function updateFOVSize()
    local camera = getCamera()
    if not camera then return end
    local radius = math.floor(math.min(camera.ViewportSize.X, camera.ViewportSize.Y) * 0.5 * state.percent / 100)
    fov.Size = UDim2.fromOffset(radius * 2, radius * 2)
    fov.Visible = state.fovOn and state.percent > 0
end

local function setPercentFromX(x)
    local width = slider.AbsoluteSize.X
    if width <= 0 then return end
    local alpha = math.clamp((x - slider.AbsolutePosition.X) / width, 0, 1)
    state.percent = math.floor(alpha * 100 + 0.5)
    fill.Size = UDim2.new(alpha, 0, 1, 0)
    knob.Position = UDim2.new(alpha, 0, 0.5, 0)
    sizeLabel.Text = "FOV: " .. state.percent .. "%"
    updateFOVSize()
end

local dragging = false
slider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        setPercentFromX(input.Position.X)
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        setPercentFromX(input.Position.X)
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

fovButton.Activated:Connect(function()
    state.fovOn = not state.fovOn
    fovButton.Text = state.fovOn and "FOV: ON" or "FOV: OFF"
    updateFOVSize()
end)

targetButton.Activated:Connect(function()
    state.targetOn = not state.targetOn
    targetButton.Text = state.targetOn and "SELECAO DE ALVO: ON" or "SELECAO DE ALVO: OFF"
end)

espButton.Activated:Connect(function()
    state.espOn = not state.espOn
    espButton.Text = state.espOn and "ESP NPC: ON" or "ESP NPC: OFF"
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
    {name = "Azul", color = Color3.fromRGB(0, 170, 255)},
    {name = "Amarelo", color = Color3.fromRGB(255, 225, 0)},
    {name = "Roxo", color = Color3.fromRGB(125, 0, 255)},
    {name = "Rosa", color = Color3.fromRGB(255, 35, 160)},
}
for index, item in ipairs(colors) do
    local dot = Instance.new("TextButton")
    dot.Size = UDim2.fromOffset(34, 34)
    dot.Position = UDim2.fromOffset(14 + (index - 1) * 48, 266)
    dot.BackgroundColor3 = item.color
    dot.Text = ""
    dot.Parent = panel
    corner(dot, 999)
    dot.Activated:Connect(function()
        state.fovColor = item.color
        fovStroke.Color = item.color
        state.fovOn = true
        fovButton.Text = "FOV: ON"
        updateFOVSize()
    end)
end

local invisibleButton = Instance.new("TextButton")
invisibleButton.Name = "InvisibleFOV"
invisibleButton.Size = UDim2.fromOffset(34, 34)
invisibleButton.Position = UDim2.fromOffset(206, 266)
invisibleButton.BackgroundTransparency = 1
invisibleButton.Text = "/"
invisibleButton.TextColor3 = Color3.fromRGB(160, 160, 160)
invisibleButton.Font = Enum.Font.GothamBold
invisibleButton.TextSize = 24
invisibleButton.Parent = panel
invisibleButton.Activated:Connect(function()
    state.fovOn = false
    fovButton.Text = "FOV: OFF"
    updateFOVSize()
end)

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

local targetHighlight
local espHighlights = {}

local function clearTarget()
    if targetHighlight then
        targetHighlight:Destroy()
        targetHighlight = nil
    end
end

local function getFolder()
    return workspace:FindFirstChild("TrainingTargets")
end

local function getRoot(model)
    return model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
end

local function chooseTarget()
    if not state.targetOn or state.percent <= 0 then
        clearTarget()
        targetLabel.Text = state.targetOn and "Alvo: aumente o FOV" or "Alvo: selecao desligada"
        return
    end

    local camera = getCamera()
    local folder = getFolder()
    if not camera or not folder then
        clearTarget()
        targetLabel.Text = "Alvo: crie Workspace.TrainingTargets"
        return
    end

    local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    local radius = math.min(camera.ViewportSize.X, camera.ViewportSize.Y) * 0.5 * state.percent / 100
    local bestModel, bestDistance = nil, radius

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
                        bestModel = npc
                    end
                end
            end
        end
    end

    if targetHighlight and targetHighlight.Adornee ~= bestModel then
        clearTarget()
    end
    if bestModel and not targetHighlight then
        targetHighlight = Instance.new("Highlight")
        targetHighlight.Name = "FlutuationSelectedNPC"
        targetHighlight.FillColor = Color3.fromRGB(0, 220, 255)
        targetHighlight.OutlineColor = Color3.new(1, 1, 1)
        targetHighlight.FillTransparency = 0.55
        targetHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        targetHighlight.Adornee = bestModel
        targetHighlight.Parent = gui
    end

    targetLabel.Text = bestModel and ("Alvo: " .. bestModel.Name) or "Alvo: nenhum no FOV"
end

local function updateESP()
    local folder = getFolder()
    local seen = {}

    if folder and state.espOn then
        for _, npc in ipairs(folder:GetChildren()) do
            if npc:IsA("Model") then
                seen[npc] = true
                if not espHighlights[npc] then
                    local h = Instance.new("Highlight")
                    h.Name = "FlutuationNPCESP"
                    h.FillColor = Color3.fromRGB(255, 55, 55)
                    h.OutlineColor = Color3.new(1, 1, 1)
                    h.FillTransparency = 0.75
                    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    h.Adornee = npc
                    h.Parent = gui
                    espHighlights[npc] = h
                end
            end
        end
    end

    for npc, highlight in pairs(espHighlights) do
        if not state.espOn or not seen[npc] or not npc.Parent then
            highlight:Destroy()
            espHighlights[npc] = nil
        end
    end
end

RunService.RenderStepped:Connect(function()
    updateFOVSize()
    chooseTarget()
    updateESP()
end)

task.defer(function()
    task.wait()
    setPercentFromX(slider.AbsolutePosition.X + slider.AbsoluteSize.X * 0.35)
end)

print("Flutuation Hub V6 visual de treino carregado.")
