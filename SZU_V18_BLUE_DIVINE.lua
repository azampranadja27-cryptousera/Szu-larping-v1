--[[
    SZU V18 | BLUE DIVINE REBUILD
    Roblox Studio LocalScript:
    StarterPlayer > StarterPlayerScripts

    Genuine Valkyrie requirement:
    Put an Accessory named "SZU_Valkyrie_Asset" in ReplicatedStorage.
    It must contain a Handle and the correct attachment for your avatar rig.

    This is a local cosmetic preview only. It does not grant Limited items,
    change server-owned inventory, or modify other players.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local GUI_NAME = "SZU_V18_BLUE_DIVINE"
local ASSET_NAME = "SZU_Valkyrie_Asset"
local ACCESSORY_NAME = "SZU_V18_VALKYRIE"
local AURA_FOLDER_NAME = "SZU_V18_BLUE_AURA"

local COLORS = {
    navy = Color3.fromRGB(7, 16, 36),
    panel = Color3.fromRGB(12, 29, 58),
    row = Color3.fromRGB(17, 45, 82),
    blue = Color3.fromRGB(38, 135, 255),
    lightBlue = Color3.fromRGB(142, 211, 255),
    white = Color3.fromRGB(241, 248, 255),
    muted = Color3.fromRGB(166, 190, 220),
    green = Color3.fromRGB(105, 232, 170),
    red = Color3.fromRGB(255, 125, 125),
}

local character
local valkyrieEnabled = false
local auraEnabled = false
local statusLabel
local valkyrieBox
local auraBox
local connections = {}
local dragConnections = {}
local dragging = false
local dragStart
local panelStart
local currentPanel

local function keepConnection(connection, bucket)
    table.insert(bucket or connections, connection)
    return connection
end

local function disconnectAll(bucket)
    for _, connection in ipairs(bucket) do
        if connection and connection.Connected then
            connection:Disconnect()
        end
    end
    table.clear(bucket)
end

local function getCharacter()
    return character or player.Character
end

local function removeValkyrie(char)
    char = char or getCharacter()
    if not char then return end

    local existing = char:FindFirstChild(ACCESSORY_NAME)
    if existing then
        existing:Destroy()
    end
end

local function buildValkyrie(char)
    char = char or getCharacter()
    if not char or not char.Parent then return false end

    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid then return false end

    removeValkyrie(char)

    local template = ReplicatedStorage:FindFirstChild(ASSET_NAME)
    if not template then
        warn("[SZU V18] Missing ReplicatedStorage/" .. ASSET_NAME)
        if statusLabel then
            statusLabel.Text = "VALKYRIE ASSET NOT FOUND"
            statusLabel.TextColor3 = COLORS.red
        end
        return false
    end

    local accessory
    if template:IsA("Accessory") then
        accessory = template:Clone()
    else
        local nestedAccessory = template:FindFirstChildWhichIsA("Accessory", true)
        if nestedAccessory then
            accessory = nestedAccessory:Clone()
        end
    end

    if not accessory then
        warn("[SZU V18] Valkyrie asset must be an Accessory.")
        if statusLabel then
            statusLabel.Text = "ASSET IS NOT AN ACCESSORY"
            statusLabel.TextColor3 = COLORS.red
        end
        return false
    end

    local handle = accessory:FindFirstChild("Handle")
    if not handle or not handle:IsA("BasePart") then
        accessory:Destroy()
        warn("[SZU V18] Accessory needs a BasePart named Handle.")
        if statusLabel then
            statusLabel.Text = "VALKYRIE HANDLE MISSING"
            statusLabel.TextColor3 = COLORS.red
        end
        return false
    end

    accessory.Name = ACCESSORY_NAME
    local ok, err = pcall(function()
        humanoid:AddAccessory(accessory)
    end)

    if not ok then
        accessory:Destroy()
        warn("[SZU V18] Could not attach Valkyrie: " .. tostring(err))
        if statusLabel then
            statusLabel.Text = "VALKYRIE ATTACH FAILED"
            statusLabel.TextColor3 = COLORS.red
        end
        return false
    end

    return true
end

local function removeAura(char)
    char = char or getCharacter()
    if not char then return end

    local oldFolder = char:FindFirstChild(AURA_FOLDER_NAME)
    if oldFolder then
        oldFolder:Destroy()
    end
end

local function makeAuraEmitter(parent, offset)
    local attachment = Instance.new("Attachment")
    attachment.Name = "SZU_BlueAuraPoint"
    attachment.Position = offset
    attachment.Parent = parent

    local emitter = Instance.new("ParticleEmitter")
    emitter.Name = "BlueDivineParticles"
    emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    emitter.Color = ColorSequence.new(COLORS.lightBlue, COLORS.blue)
    emitter.LightEmission = 0.85
    emitter.Rate = 8
    emitter.Lifetime = NumberRange.new(0.55, 1.05)
    emitter.Speed = NumberRange.new(0.15, 0.55)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.RotSpeed = NumberRange.new(-45, 45)
    emitter.Acceleration = Vector3.new(0, 0.25, 0)
    emitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.12),
        NumberSequenceKeypoint.new(0.55, 0.075),
        NumberSequenceKeypoint.new(1, 0),
    })
    emitter.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.18),
        NumberSequenceKeypoint.new(1, 1),
    })
    emitter.Parent = attachment
end

local function addAura(char)
    char = char or getCharacter()
    if not char or not char.Parent then return false end

    removeAura(char)

    local folder = Instance.new("Folder")
    folder.Name = AURA_FOLDER_NAME
    folder.Parent = char

    -- Small emitters are distributed around the body so the glow feels
    -- like it comes from within the character, not from a ring around them.
    local bodyParts = {
        { "UpperTorso", Vector3.new(0, 0, 0) },
        { "Torso", Vector3.new(0, 0, 0) },
        { "LowerTorso", Vector3.new(0, 0, 0) },
        { "Head", Vector3.new(0, 0, 0) },
        { "LeftUpperArm", Vector3.new(0, 0, 0) },
        { "RightUpperArm", Vector3.new(0, 0, 0) },
        { "LeftUpperLeg", Vector3.new(0, 0, 0) },
        { "RightUpperLeg", Vector3.new(0, 0, 0) },
    }

    local usedParts = {}
    for _, item in ipairs(bodyParts) do
        local part = char:FindFirstChild(item[1])
        if part and part:IsA("BasePart") and not usedParts[part] then
            usedParts[part] = true
            makeAuraEmitter(part, item[2])
        end
    end

    -- R6 fallback parts
    if not usedParts[char:FindFirstChild("Torso")] then
        local torso = char:FindFirstChild("Torso")
        if torso and torso:IsA("BasePart") then
            makeAuraEmitter(torso, Vector3.zero)
        end
    end

    local root = char:FindFirstChild("HumanoidRootPart")
    if root then
        local lightAttachment = Instance.new("Attachment")
        lightAttachment.Name = "SZU_BlueAuraLightPoint"
        lightAttachment.Parent = root

        local light = Instance.new("PointLight")
        light.Name = "BlueDivineLight"
        light.Color = COLORS.lightBlue
        light.Brightness = 0.65
        light.Range = 9
        light.Shadows = false
        light.Parent = lightAttachment
    end

    return true
end

local function updateCheckbox(box, enabled)
    if not box then return end
    box.BackgroundColor3 = enabled and COLORS.blue or COLORS.navy
    box.Text = enabled and "✓" or ""
end

local function updateStatus()
    if valkyrieBox then updateCheckbox(valkyrieBox, valkyrieEnabled) end
    if auraBox then updateCheckbox(auraBox, auraEnabled) end

    if statusLabel then
        statusLabel.Text = "VALKYRIE " .. (valkyrieEnabled and "ON" or "OFF")
            .. "   •   AURA " .. (auraEnabled and "ON" or "OFF")
        statusLabel.TextColor3 = COLORS.lightBlue
    end
end

local function makeToggle(parent, labelText, order, callback)
    local row = Instance.new("TextButton")
    row.Name = "Toggle_" .. tostring(order)
    row.LayoutOrder = order
    row.Size = UDim2.new(1, -4, 0, 44)
    row.BackgroundColor3 = COLORS.row
    row.BorderSizePixel = 0
    row.AutoButtonColor = true
    row.Text = ""
    row.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = row

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(12, 0)
    label.Size = UDim2.new(1, -58, 1, 0)
    label.Font = Enum.Font.GothamBold
    label.Text = labelText
    label.TextColor3 = COLORS.white
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local box = Instance.new("TextLabel")
    box.Name = "Checkbox"
    box.Size = UDim2.fromOffset(22, 22)
    box.Position = UDim2.new(1, -34, 0.5, -11)
    box.BackgroundColor3 = COLORS.navy
    box.BorderSizePixel = 0
    box.Font = Enum.Font.GothamBlack
    box.Text = ""
    box.TextColor3 = COLORS.white
    box.TextSize = 16
    box.Parent = row

    local boxCorner = Instance.new("UICorner")
    boxCorner.CornerRadius = UDim.new(0, 3)
    boxCorner.Parent = box

    local boxStroke = Instance.new("UIStroke")
    boxStroke.Color = COLORS.lightBlue
    boxStroke.Thickness = 1
    boxStroke.Parent = box

    keepConnection(row.Activated:Connect(callback))
    return box
end

local function makeActionButton(parent, text, order, callback)
    local button = Instance.new("TextButton")
    button.Name = "Action_" .. tostring(order)
    button.LayoutOrder = order
    button.Size = UDim2.new(1, -4, 0, 42)
    button.BackgroundColor3 = Color3.fromRGB(23, 65, 115)
    button.BorderSizePixel = 0
    button.AutoButtonColor = true
    button.Font = Enum.Font.GothamBold
    button.Text = text
    button.TextColor3 = COLORS.white
    button.TextSize = 11
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = button

    local stroke = Instance.new("UIStroke")
    stroke.Color = COLORS.blue
    stroke.Transparency = 0.2
    stroke.Thickness = 1
    stroke.Parent = button

    keepConnection(button.Activated:Connect(callback))
end

local function createGui()
    disconnectAll(connections)
    disconnectAll(dragConnections)

    local old = playerGui:FindFirstChild(GUI_NAME)
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = GUI_NAME
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = playerGui

    local panel = Instance.new("Frame")
    panel.Name = "BlueDivinePanel"
    panel.Size = UDim2.fromOffset(292, 286)
    panel.Position = UDim2.new(0, 18, 0.38, 0)
    panel.BackgroundColor3 = COLORS.navy
    panel.BorderSizePixel = 0
    panel.Parent = gui
    currentPanel = panel

    local panelCorner = Instance.new("UICorner")
    panelCorner.CornerRadius = UDim.new(0, 12)
    panelCorner.Parent = panel

    local outline = Instance.new("UIStroke")
    outline.Color = COLORS.blue
    outline.Thickness = 1.5
    outline.Parent = panel

    local title = Instance.new("TextButton")
    title.Name = "DragHeader"
    title.Size = UDim2.new(1, -20, 0, 34)
    title.Position = UDim2.fromOffset(10, 8)
    title.BackgroundTransparency = 1
    title.AutoButtonColor = false
    title.Font = Enum.Font.GothamBlack
    title.Text = "SZU  ▣"
    title.TextColor3 = COLORS.white
    title.TextSize = 21
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = panel

    local subtitle = Instance.new("TextLabel")
    subtitle.Size = UDim2.new(1, -20, 0, 17)
    subtitle.Position = UDim2.fromOffset(10, 41)
    subtitle.BackgroundTransparency = 1
    subtitle.Font = Enum.Font.GothamMedium
    subtitle.Text = "BLUE DIVINE  •  V18 REBUILD"
    subtitle.TextColor3 = COLORS.lightBlue
    subtitle.TextSize = 10
    subtitle.TextXAlignment = Enum.TextXAlignment.Left
    subtitle.Parent = panel

    statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "Status"
    statusLabel.Size = UDim2.new(1, -20, 0, 20)
    statusLabel.Position = UDim2.fromOffset(10, 64)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = Enum.Font.GothamSemibold
    statusLabel.TextColor3 = COLORS.lightBlue
    statusLabel.TextSize = 10
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.Parent = panel

    local list = Instance.new("ScrollingFrame")
    list.Name = "Menu"
    list.Size = UDim2.new(1, -20, 0, 158)
    list.Position = UDim2.fromOffset(10, 91)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.ScrollBarImageColor3 = COLORS.blue
    list.ScrollingDirection = Enum.ScrollingDirection.Y
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.CanvasSize = UDim2.fromOffset(0, 0)
    list.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 7)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = list

    valkyrieBox = makeToggle(list, "VALKYRIE", 1, function()
        valkyrieEnabled = not valkyrieEnabled
        if valkyrieEnabled then
            local ok = buildValkyrie(getCharacter())
            if not ok then valkyrieEnabled = false end
        else
            removeValkyrie()
        end
        updateStatus()
    end)

    auraBox = makeToggle(list, "BLUE DIVINE AURA", 2, function()
        auraEnabled = not auraEnabled
        if auraEnabled then
            local ok = addAura(getCharacter())
            if not ok then auraEnabled = false end
        else
            removeAura()
        end
        updateStatus()
    end)

    makeActionButton(list, "RESET ALL VISUALS", 3, function()
        valkyrieEnabled = false
        auraEnabled = false
        removeValkyrie()
        removeAura()
        updateStatus()
    end)

    local footer = Instance.new("TextLabel")
    footer.Size = UDim2.new(1, -20, 0, 16)
    footer.Position = UDim2.new(0, 10, 1, -20)
    footer.BackgroundTransparency = 1
    footer.Font = Enum.Font.Gotham
    footer.Text = "LOCAL COSMETIC PREVIEW"
    footer.TextColor3 = COLORS.muted
    footer.TextSize = 9
    footer.Parent = panel

    -- Drag works with both mouse and touch; all connections are cleaned up.
    keepConnection(title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            panelStart = panel.Position
        end
    end), dragConnections)

    keepConnection(UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(
                panelStart.X.Scale, panelStart.X.Offset + delta.X,
                panelStart.Y.Scale, panelStart.Y.Offset + delta.Y
            )
        end
    end), dragConnections)

    keepConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end), dragConnections)

    updateStatus()
end

local function onCharacterAdded(char)
    character = char
    local humanoid = char:WaitForChild("Humanoid", 10)
    char:WaitForChild("HumanoidRootPart", 10)
    if not humanoid or character ~= char then return end

    task.wait(0.25)
    if character ~= char or not char.Parent then return end

    if valkyrieEnabled then
        if not buildValkyrie(char) then
            valkyrieEnabled = false
        end
    end

    if auraEnabled then
        if not addAura(char) then
            auraEnabled = false
        end
    end

    updateStatus()
end

createGui()

keepConnection(player.CharacterAdded:Connect(onCharacterAdded))
keepConnection(player.CharacterRemoving:Connect(function(char)
    removeValkyrie(char)
    removeAura(char)
    if character == char then
        character = nil
    end
end))

if player.Character then
    task.spawn(onCharacterAdded, player.Character)
end
