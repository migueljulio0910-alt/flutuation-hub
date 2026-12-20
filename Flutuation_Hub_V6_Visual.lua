-- Flutuation Hub V6 - interface visual para seu proprio jogo
-- Coloque como LocalScript em StarterPlayerScripts.
-- Recursos: painel fixo, FOV visual ajustavel, cores e ESP de aliados/inimigos.
-- A classificacao de equipe usa Player.Team; configure Teams no Roblox Studio.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("FlutuationHub")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "FlutuationHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local state = {
    fovVisible = true,
    fovSize = 200,
    fovColor = Color3.fromRGB(0, 170, 255),
    espEnabled = false,
}

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function outline(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness
    s.Parent = obj
    return s
end

-- FOV visual fixo no centro da tela
local fov = Instance.new("Frame")
fov.Name = "FOVCircle"
fov.AnchorPoint = Vector2.new(0.5, 0.5)
fov.Position = UDim2.fromScale(0.5, 0.5)
fov.Size = UDim2.fromOffset(state.fovSize, state.fovSize)
fov.BackgroundTransparency = 1
fov.Parent = gui
corner(fov, 1000)
local fovStroke = outline(fov, state.fovColor, 2)

-- Painel fixo
local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.Size = UDim2.fromOffset(285, 330)
panel.Position = UDim2.new(0, 18, 0.22, 0)
panel.BackgroundColor3 = Color3.fromRGB(5, 5, 28)
panel.Parent = gui
corner(panel, 16)
outline(panel, Color3.fromRGB(115, 0, 255), 3)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 42)
title.Position = UDim2.fromOffset(10, 5)
title.BackgroundTransparency = 1
title.Text = "FLUTUATION HUB"
title.TextColor3 = Color3.fromRGB(0, 170, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.Parent = panel

local function makeButton(text, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -30, 0, 38)
    b.Position = UDim2.fromOffset(15, y)
    b.BackgroundColor3 = Color3.fromRGB(18, 15, 55)
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.Parent = panel
    corner(b, 12)
    outline(b, Color3.fromRGB(95, 0, 220), 1.5)
    b.Activated:Connect(callback)
    return b
end

local fovButton
fovButton = makeButton("FOV: ON", 55, function()
    state.fovVisible = not state.fovVisible
    fov.Visible = state.fovVisible
    fovButton.Text = state.fovVisible and "FOV: ON" or "FOV: OFF"
end)

local espButton
espButton = makeButton("ESP: OFF", 101, function()
    state.espEnabled = not state.espEnabled
    espButton.Text = state.espEnabled and "ESP: ON" or "ESP: OFF"
end)

local sizeLabel = Instance.new("TextLabel")
sizeLabel.Size = UDim2.new(1, -30, 0, 24)
sizeLabel.Position = UDim2.fromOffset(15, 150)
sizeLabel.BackgroundTransparency = 1
sizeLabel.Text = "Tamanho FOV: 200"
sizeLabel.TextColor3 = Color3.fromRGB(210, 210, 255)
sizeLabel.Font = Enum.Font.GothamBold
sizeLabel.TextSize = 14
sizeLabel.TextXAlignment = Enum.TextXAlignment.Left
sizeLabel.Parent = panel

-- Slider de tamanho do FOV
local sliderBack = Instance.new("Frame")
sliderBack.Size = UDim2.new(1, -30, 0, 12)
sliderBack.Position = UDim2.fromOffset(15, 181)
sliderBack.BackgroundColor3 = Color3.fromRGB(65, 60, 95)
sliderBack.Parent = panel
corner(sliderBack, 8)

local sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(0.35, 0, 1, 0)
sliderFill.BackgroundColor3 = Color3.fromRGB(0, 190, 180)
sliderFill.Parent = sliderBack
corner(sliderFill, 8)

local knob = Instance.new("TextButton")
knob.Size = UDim2.fromOffset(20, 26)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.Position = UDim2.new(0.35, 0, 0.5, 0)
knob.BackgroundColor3 = Color3.new(1, 1, 1)
knob.Text = ""
knob.Parent = sliderBack
corner(knob, 7)

local sliding = false
local function setSlider(x)
    local left = sliderBack.AbsolutePosition.X
    local width = sliderBack.AbsoluteSize.X
    local alpha = math.clamp((x - left) / width, 0, 1)
    local size = math.floor(60 + alpha * 340)
    sliderFill.Size = UDim2.new(alpha, 0, 1, 0)
    knob.Position = UDim2.new(alpha, 0, 0.5, 0)
    state.fovSize = size
    fov.Size = UDim2.fromOffset(size, size)
    sizeLabel.Text = "Tamanho FOV: " .. size
end

knob.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        sliding = true
    end
end)
sliderBack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        sliding = true
        setSlider(input.Position.X)
    end
end)
UIS.InputChanged:Connect(function(input)
    if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        setSlider(input.Position.X)
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        sliding = false
    end
end)

local colorTitle = Instance.new("TextLabel")
colorTitle.Size = UDim2.new(1, -30, 0, 28)
colorTitle.Position = UDim2.fromOffset(15, 207)
colorTitle.BackgroundTransparency = 1
colorTitle.Text = "COLOR FOV"
colorTitle.TextColor3 = Color3.fromRGB(0, 170, 255)
colorTitle.Font = Enum.Font.GothamBold
colorTitle.TextSize = 20
colorTitle.Parent = panel

local colors = {
    {name = "Azul", color = Color3.fromRGB(0, 170, 255)},
    {name = "Amarelo", color = Color3.fromRGB(255, 225, 0)},
    {name = "Roxo", color = Color3.fromRGB(125, 0, 255)},
    {name = "Rosa", color = Color3.fromRGB(255, 35, 160)},
}
for i, item in ipairs(colors) do
    local dot = Instance.new("TextButton")
    dot.Size = UDim2.fromOffset(34, 34)
    dot.Position = UDim2.fromOffset(18 + (i - 1) * 52, 245)
    dot.BackgroundColor3 = item.color
    dot.Text = ""
    dot.Parent = panel
    corner(dot, 100)
    dot.Activated:Connect(function()
        state.fovColor = item.color
        fovStroke.Color = item.color
    end)
end

-- Opção invisível: botão transparente, mas clicável; oculta somente o círculo.
local invisible = Instance.new("TextButton")
invisible.Name = "InvisibleFOVOption"
invisible.Size = UDim2.fromOffset(34, 34)
invisible.Position = UDim2.fromOffset(226, 245)
invisible.BackgroundTransparency = 1
invisible.Text = ""
invisible.Parent = panel
invisible.Activated:Connect(function()
    state.fovVisible = false
    fov.Visible = false
    fovButton.Text = "FOV: OFF"
end)

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -20, 0, 24)
footer.Position = UDim2.new(0, 10, 1, -28)
footer.BackgroundTransparency = 1
footer.Text = "FLUTUATION HUB V6"
footer.TextColor3 = Color3.fromRGB(130, 130, 155)
footer.Font = Enum.Font.Gotham
footer.TextSize = 12
footer.Parent = panel

-- ESP visual: usa Teams configurados no seu proprio jogo.
local highlights = {}
local function clearHighlight(player)
    if highlights[player] then
        highlights[player]:Destroy()
        highlights[player] = nil
    end
end

local function updatePlayer(player)
    if player == localPlayer then return end
    if not state.espEnabled then
        clearHighlight(player)
        return
    end

    local character = player.Character
    if not character then
        clearHighlight(player)
        return
    end

    local sameTeam = localPlayer.Team ~= nil and player.Team == localPlayer.Team
    local h = highlights[player]
    if not h or h.Parent ~= character then
        clearHighlight(player)
        h = Instance.new("Highlight")
        h.Name = "FlutuationESP"
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Parent = character
        highlights[player] = h
    end

    local color = sameTeam and Color3.fromRGB(0, 255, 80) or Color3.fromRGB(255, 45, 45)
    h.FillColor = color
    h.OutlineColor = color
    h.FillTransparency = 0.65
    h.OutlineTransparency = 0
end

local function refreshESP()
    for _, p in ipairs(Players:GetPlayers()) do
        updatePlayer(p)
    end
end

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(0.5)
        updatePlayer(p)
    end)
end)
Players.PlayerRemoving:Connect(clearHighlight)

RunService.Heartbeat:Connect(function()
    if state.espEnabled then
        refreshESP()
    else
        for p in pairs(highlights) do
            clearHighlight(p)
        end
    end
end)

print("Flutuation Hub V6 visual carregado.")
