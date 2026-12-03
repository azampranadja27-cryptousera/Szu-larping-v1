--[[
    SZU V17 | BLUE DIVINE
    LocalScript: StarterPlayer > StarterPlayerScripts

    IMPORTANT:
    Put the genuine Roblox Valkyrie accessory model in ReplicatedStorage
    and name it exactly: SZU_Valkyrie_Asset
    This script clones that asset locally. It does not create a fake helmet,
    grant a Limited item, or change server-owned avatar inventory.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local GUI_NAME = "SZU_V17_BLUE_DIVINE"
local ASSET_NAME = "SZU_Valkyrie_Asset"
local AURA_NAME = "SZU_V17_BLUE_AURA"

local BLUE = Color3.fromRGB(35, 130, 255)
local LIGHT = Color3.fromRGB(135, 210, 255)
local NAVY = Color3.fromRGB(7, 18, 40)
local PANEL = Color3.fromRGB(12, 32, 65)
local WHITE = Color3.fromRGB(240, 248, 255)

local character
local valkyrieOn = false
local auraOn = false
local statusLabel
local dragConnection
local activeDrag = false
local dragStart
local panelStart
local dragInput

local function removeValkyrie(char)
    char = char or character
    if not char then return end
    local existing = char:FindFirstChild("SZU_V17_VALKYRIE")
    if existing then existing:Destroy() end
end

local function buildValkyrie(char)
    if not char or not char.Parent then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    local template = ReplicatedStorage:FindFirstChild(ASSET_NAME)
    if not template then
        warn("[SZU V17] Genuine Valkyrie asset missing. Add it to ReplicatedStorage as " .. ASSET_NAME)
        if statusLabel then statusLabel.Text = "ERROR: VALKYRIE ASSET MISSING" end
        return
    end

    removeValkyrie(char)

    local clone = template:Clone()
    clone.Name = "SZU_V17_VALKYRIE"

    local accessory
    if clone:IsA("Accessory") then
        accessory = clone
    else
        accessory = clone:FindFirstChildWhichIsA("Accessory", true)
    end

    if not accessory then
        clone:Destroy()
        warn("[SZU V17] Asset must be an Accessory.")
        return
    end

    if accessory ~= clone then
        accessory = accessory:Clone()
        clone:Destroy()
    end

    accessory.Name = "SZU_V17_VALKYRIE"
    humanoid:AddAccessory(accessory)
end

local function removeAura(char)
    char = char or character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local aura = root and root:FindFirstChild(AURA_NAME)
    if aura then aura:Destroy() end
end

local function addAura(char)
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    removeAura(char)

    local attachment = Instance.new("Attachment")
    attachment.Name = AURA_NAME
    attachment.Parent = root

    local emitter = Instance.new("ParticleEmitter")
    emitter.Name = "BlueDivineParticles"
    emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    emitter.Color = ColorSequence.new(LIGHT, BLUE)
    emitter.LightEmission = 0.8
    emitter.Rate = 22
    emitter.Lifetime = NumberRange.new(0.7, 1.3)
    emitter.Speed = NumberRange.new(0.35, 1)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.RotSpeed = NumberRange.new(-70, 70)
    emitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.16),
        NumberSequenceKeypoint.new(0.55, 0.10),
        NumberSequenceKeypoint.new(1, 0)
    })
    emitter.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.12),
        NumberSequenceKeypoint.new(1, 1)
    })
    emitter.Parent = attachment

    local light = Instance.new("PointLight")
    light.Name = "BlueDivineLight"
    light.Color = LIGHT
    light.Brightness = 1
    light.Range = 10
    light.Parent = attachment
end

local function updateStatus()
    if statusLabel then
        statusLabel.Text = "VALKYRIE  " .. (valkyrieOn and "ON" or "OFF")
            .. "    |    AURA  " .. (auraOn and "ON" or "OFF")
    end
end

local function makeButton(parent, text, order, callback)
    local button = Instance.new("TextButton")
    button.Name = "Action" .. order
    button.LayoutOrder = order
    button.Size = UDim2.new(1, -8, 0, 42)
    button.BackgroundColor3 = Color3.fromRGB(15, 48, 91)
    button.BorderSizePixel = 0
    button.AutoButtonColor = true
    button.Font = Enum.Font.GothamBold
    button.Text = text
    button.TextColor3 = WHITE
    button.TextSize = 12
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = button

    local stroke = Instance.new("UIStroke")
    stroke.Color = BLUE
    stroke.Transparency = 0.2
    stroke.Thickness = 1
    stroke.Parent = button

    button.Activated:Connect(callback)
end

local function createGui()
    local old = playerGui:FindFirstChild(GUI_NAME)
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = GUI_NAME
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = playerGui

    local panel = Instance.new("Frame")
    panel.Name = "BlueDivinePanel"
    panel.Size = UDim2.fromOffset(286, 250)
    panel.Position = UDim2.new(0, 22, 0.4, 0)
    panel.BackgroundColor3 = NAVY
    panel.BorderSizePixel = 0
    panel.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = panel

    local outline = Instance.new("UIStroke")
    outline.Color = BLUE
    outline.Thickness = 1.5
    outline.Parent = panel

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, -24, 0, 34)
    title.Position = UDim2.fromOffset(12, 8)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBlack
    title.Text = "SZU  ▣"
    title.TextColor3 = WHITE
    title.TextSize = 21
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = panel

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -24, 0, 18)
    sub.Position = UDim2.fromOffset(12, 40)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.GothamMedium
    sub.Text = "BLUE DIVINE  •  V17"
    sub.TextColor3 = LIGHT
    sub.TextSize = 10
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = panel

    statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "Status"
    statusLabel.Size = UDim2.new(1, -24, 0, 22)
    statusLabel.Position = UDim2.fromOffset(12, 64)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = Enum.Font.GothamSemibold
    statusLabel.TextColor3 = LIGHT
    statusLabel.TextSize = 10
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.Parent = panel

    local list = Instance.new("ScrollingFrame")
    list.Name = "Menu"
    list.Size = UDim2.new(1, -20, 0, 128)
    list.Position = UDim2.fromOffset(10, 92)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.ScrollBarImageColor3 = BLUE
    list.CanvasSize = UDim2.fromOffset(0, 146)
    list.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 7)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = list

    makeButton(list, "VALKYRIE  •  ON / OFF", 1, function()
        valkyrieOn = not valkyrieOn
        if valkyrieOn then buildValkyrie(character) else removeValkyrie() end
        updateStatus()
    end)

    makeButton(list, "BLUE AURA  •  ON / OFF", 2, function()
        auraOn = not auraOn
        if auraOn then addAura(character) else removeAura() end
        updateStatus()
    end)

    makeButton(list, "RESET ALL VISUALS", 3, function()
        valkyrieOn = false
        auraOn = false
        removeValkyrie()
        removeAura()
        updateStatus()
    end)

    local footer = Instance.new("TextLabel")
    footer.Size = UDim2.new(1, -20, 0, 16)
    footer.Position = UDim2.new(0, 10, 1, -19)
    footer.BackgroundTransparency = 1
    footer.Font = Enum.Font.Gotham
    footer.Text = "LOCAL COSMETIC PREVIEW"
    footer.TextColor3 = LIGHT
    footer.TextSize = 9
    footer.Parent = panel

    -- Drag handling: one global connection only, avoiding connection buildup.
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            activeDrag = true
            dragStart = input.Position
            panelStart = panel.Position
        end
    end)

    title.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    if dragConnection then dragConnection:Disconnect() end
    dragConnection = UserInputService.InputChanged:Connect(function(input)
        if activeDrag and (input == dragInput
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(
                panelStart.X.Scale, panelStart.X.Offset + delta.X,
                panelStart.Y.Scale, panelStart.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            activeDrag = false
        end
    end)

    updateStatus()
end

local function onCharacterAdded(char)
    character = char
    local head = char:WaitForChild("Head", 10)
    local root = char:WaitForChild("HumanoidRootPart", 10)
    local humanoid = char:WaitForChild("Humanoid", 10)
    if not head or not root or not humanoid then return end
    task.wait(0.2)
    if character ~= char then return end
    if valkyrieOn then buildValkyrie(char) end
    if auraOn then addAura(char) end
end

createGui()
player.CharacterAdded:Connect(onCharacterAdded)
player.CharacterRemoving:Connect(function(char)
    removeValkyrie(char)
    removeAura(char)
end)

if player.Character then
    task.spawn(onCharacterAdded, player.Character)
end
