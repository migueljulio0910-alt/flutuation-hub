-- Flutuation Hub V6 - Interface visual fixa
-- LocalScript para Roblox Studio
-- Esta versão contém apenas painel e círculo FOV visuais.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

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
    color = Color3.fromRGB(110, 200, 255),
}

local function addCorner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = object
end

local function addStroke(object, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness
    s.Parent = object
    return s
end

-- Círculo FOV: fixo no centro da tela, sem seguir a câmera.
local fovCircle = Instance.new("Frame")
fovCircle.Name = "FOVCircle"
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.fromScale(0.5, 0.5)
fovCircle.Size = UDim2.fromOffset(state.fovSize, state.fovSize)
fovCircle.BackgroundTransparency = 1
fovCircle.Parent = gui
addCorner(fovCircle, 1000)
local fovOutline = addStroke(fovCircle, state.color, 2)

-- Painel: posição fixa, sem código de arrastar.
local main = Instance.new("Frame")
main.Name = "MainPanel"
main.Size = UDim2.fromOffset(260, 220)
main.Position = UDim2.fromOffset(60, 140)
main.BackgroundColor3 = Color3.fromRGB(10, 10, 38)
main.Parent = gui
addCorner(main, 14)
addStroke(main, Color3.fromRGB(110, 40, 255), 2)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 42)
title.Position = UDim2.fromOffset(8, 4)
title.BackgroundTransparency = 1
title.Text = "FLUTUATION HUB V6"
title.TextColor3 = state.color
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.Parent = main

local function makeButton(text, y)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -28, 0, 34)
    button.Position = UDim2.fromOffset(14, y)
    button.BackgroundColor3 = Color3.fromRGB(22, 22, 68)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 13
    button.Text = text
    button.Parent = main
    addCorner(button, 8)
    addStroke(button, Color3.fromRGB(90, 70, 190), 1)
    return button
end

local fovButton = makeButton("FOV VISUAL: ON", 54)
fovButton.Activated:Connect(function()
    state.fovVisible = not state.fovVisible
    fovCircle.Visible = state.fovVisible
    fovButton.Text = state.fovVisible and "FOV VISUAL: ON" or "FOV VISUAL: OFF"
end)

local colorLabel = Instance.new("TextLabel")
colorLabel.Size = UDim2.new(1, -20, 0, 24)
colorLabel.Position = UDim2.fromOffset(10, 98)
colorLabel.BackgroundTransparency = 1
colorLabel.Text = "COLOR FOV"
colorLabel.TextColor3 = state.color
colorLabel.Font = Enum.Font.GothamBold
colorLabel.TextSize = 13
colorLabel.Parent = main

local colors = {
    {name = "Azul", color = Color3.fromRGB(110, 200, 255)},
    {name = "Vermelho", color = Color3.fromRGB(255, 65, 65)},
    {name = "Verde", color = Color3.fromRGB(70, 220, 120)},
    {name = "Amarelo", color = Color3.fromRGB(255, 220, 70)},
    {name = "Branco", color = Color3.fromRGB(255, 255, 255)},
    -- Opção invisível: não aplica cor ao contorno do FOV.
    {name = "Nenhuma", color = nil},
}

local selectedMark
for i, item in ipairs(colors) do
    local dot = Instance.new("TextButton")
    dot.Name = item.name
    dot.Size = UDim2.fromOffset(29, 29)
    dot.Position = UDim2.fromOffset(13 + (i - 1) * 39, 132)
    dot.BackgroundTransparency = item.color == nil and 1 or 0
    if item.color then
        dot.BackgroundColor3 = item.color
    end
    dot.Text = ""
    dot.AutoButtonColor = item.color ~= nil
    dot.Parent = main

    -- Cores normais são bolinhas; a última opção fica invisível,
    -- mas mantém uma área quadrada clicável.
    if item.color then
        addCorner(dot, 100)
    end

    dot.Activated:Connect(function()
        state.color = item.color
        fovOutline.Transparency = item.color == nil and 1 or 0
        if item.color then
            fovOutline.Color = item.color
            title.TextColor3 = item.color
            colorLabel.TextColor3 = item.color
        end

        if selectedMark then selectedMark:Destroy() end
        selectedMark = Instance.new("Frame")
        selectedMark.Name = "SelectedColor"
        selectedMark.Size = UDim2.fromOffset(35, 35)
        selectedMark.Position = UDim2.fromOffset(10 + (i - 1) * 39, 129)
        selectedMark.BackgroundTransparency = 1
        selectedMark.Parent = main
        selectedMark.ZIndex = dot.ZIndex + 1
        local outline = Instance.new("UIStroke")
        outline.Color = Color3.fromRGB(210, 210, 230)
        outline.Thickness = 1.5
        outline.Parent = selectedMark
        -- O quadrado de seleção não bloqueia o clique.
        selectedMark.Active = false
    end)
end

local note = Instance.new("TextLabel")
note.Size = UDim2.new(1, -20, 0, 35)
note.Position = UDim2.fromOffset(10, 174)
note.BackgroundTransparency = 1
note.Text = "Painel e FOV permanecem fixos na tela."
note.TextColor3 = Color3.fromRGB(190, 190, 205)
note.Font = Enum.Font.Gotham
note.TextSize = 10
note.TextWrapped = true
note.Parent = main
