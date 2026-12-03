--[[
    SZU V19 | BLUE DIVINE REFORGED
    Roblox Studio LocalScript
    Place in: StarterPlayer > StarterPlayerScripts

    Local cosmetic preview only.
    Required for the accurate Valkyrie/Dominus-style silhouette:
    ReplicatedStorage > SZU_Valkyrie_Asset (Accessory with Handle
    and a valid Head attachment for the avatar rig).

    This script does not grant Limited items or change inventory.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local GUI_NAME = "SZU_V19_BLUE_DIVINE"
local ASSET_NAME = "SZU_Valkyrie_Asset"
local WORN_NAME = "SZU_V19_Valkyrie"
local AURA_NAME = "SZU_V19_BlueAura"

local C = {
    navy = Color3.fromRGB(5, 13, 31),
    panel = Color3.fromRGB(10, 25, 51),
    row = Color3.fromRGB(17, 43, 78),
    blue = Color3.fromRGB(35, 130, 255),
    ice = Color3.fromRGB(155, 220, 255),
    white = Color3.fromRGB(240, 248, 255),
    muted = Color3.fromRGB(145, 174, 207),
    red = Color3.fromRGB(255, 115, 125),
}

local character
local valkyrieOn = false
local auraOn = false
local statusText
local valkBox
local auraBox
local connections = {}
local dragging = false
local dragInput, dragStart, panelStart

local function track(connection)
    table.insert(connections, connection)
    return connection
end

local function cleanupNamed(parent, name)
    if not parent then return end
    local found = parent:FindFirstChild(name)
    if found then found:Destroy() end
end

local function setStatus(message, isError)
    if statusText then
        statusText.Text = message
        statusText.TextColor3 = isError and C.red or C.ice
    end
end

local function refreshChecks()
    if valkBox then
        valkBox.Text = valkyrieOn and "✓" or ""
        valkBox.BackgroundColor3 = valkyrieOn and C.blue or C.navy
    end
    if auraBox then
        auraBox.Text = auraOn and "✓" or ""
        auraBox.BackgroundColor3 = auraOn and C.blue or C.navy
    end
end

local function removeValkyrie(char)
    char = char or character
    cleanupNamed(char, WORN_NAME)
end

local function getAccessoryTemplate()
    local source = ReplicatedStorage:FindFirstChild(ASSET_NAME)
    if not source then
        return nil, "Missing ReplicatedStorage/" .. ASSET_NAME
    end

    if source:IsA("Accessory") then
        return source
    end

    local nested = source:FindFirstChildWhichIsA("Accessory", true)
    if nested then return nested end
    return nil, ASSET_NAME .. " must contain an Accessory"
end

local function applyValkyrie(char)
    if not char or not char.Parent then
        return false, "Character not ready"
    end

    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        return false, "Humanoid not found"
    end

    local template, reason = getAccessoryTemplate()
    if not template then return false, reason end

    local accessory = template:Clone()
    local handle = accessory:FindFirstChild("Handle")
    if not handle or not handle:IsA("BasePart") then
        accessory:Destroy()
        return false, "Valkyrie asset needs a BasePart named Handle"
    end

    accessory.Name = WORN_NAME
    local ok, err = pcall(function()
        humanoid:AddAccessory(accessory)
    end)

    if not ok then
        accessory:Destroy()
        return false, "Attach failed: " .. tostring(err)
    end

    return true
end

local function removeAura(char)
    cleanupNamed(char or character, AURA_NAME)
end

local function addAura(char)
    if not char or not char.Parent then return false end
    removeAura(char)

    local folder = Instance.new("Folder")
    folder.Name = AURA_NAME
    folder.Parent = char

    local parts = {
        "Head", "UpperTorso", "LowerTorso", "Torso",
        "LeftUpperArm", "RightUpperArm",
        "LeftUpperLeg", "RightUpperLeg",
    }

    local used = {}
    for _, partName in ipairs(parts) do
        local part = char:FindFirstChild(partName)
        if part and part:IsA("BasePart") and not used[part] then
            used[part] = true

            local attachment = Instance.new("Attachment")
            attachment.Name = "SZU_AuraPoint"
            attachment.Parent = part

            local emitter = Instance.new("ParticleEmitter")
            emitter.Name = "SZU_BlueParticles"
            emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
            emitter.Color = ColorSequence.new(C.ice, C.blue)
            emitter.LightEmission = 0.8
            emitter.Rate = 6
            emitter.Lifetime = NumberRange.new(0.5, 0.9)
            emitter.Speed = NumberRange.new(0.1, 0.4)
            emitter.SpreadAngle = Vector2.new(180, 180)
            emitter.Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.12),
                NumberSequenceKeypoint.new(1, 0),
            })
            emitter.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.2),
                NumberSequenceKeypoint.new(1, 1),
            })
            emitter.Parent = attachment
        end
    end

    local root = char:FindFirstChild("HumanoidRootPart")
    if root then
        local attachment = Instance.new("Attachment")
        attachment.Name = "SZU_AuraLightPoint"
        attachment.Parent = root

        local light = Instance.new("PointLight")
        light.Name = "SZU_BlueDivineLight"
        light.Color = C.ice
        light.Brightness = 0.55
        light.Range = 8
        light.Shadows = false
        light.Parent = attachment
    end

    return true
end

local function refreshStatus(message, isError)
    refreshChecks()
    if message then
        setStatus(message, isError)
    else
        setStatus(
            "VALKYRIE " .. (valkyrieOn and "ON" or "OFF")
            .. "   |   AURA " .. (auraOn and "ON" or "OFF"),
            false
        )
    end
end

local function makeCheckbox(parent, order, labelText, callback)
    local row = Instance.new("TextButton")
    row.Name = "Toggle" .. order
    row.LayoutOrder = order
    row.Size = UDim2.new(1, -4, 0, 44)
    row.BackgroundColor3 = C.row
    row.BorderSizePixel = 0
    row.Text = ""
    row.AutoButtonColor = true
    row.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = row

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(12, 0)
    label.Size = UDim2.new(1, -55, 1, 0)
    label.Font = Enum.Font.GothamBold
    label.Text = labelText
    label.TextColor3 = C.white
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local box = Instance.new("TextLabel")
    box.Name = "Checkbox"
    box.Size = UDim2.fromOffset(22, 22)
    box.Position = UDim2.new(1, -34, 0.5, -11)
    box.BackgroundColor3 = C.navy
    box.BorderSizePixel = 0
    box.Font = Enum.Font.GothamBlack
    box.TextColor3 = C.white
    box.TextSize = 16
    box.Parent = row

    local boxCorner = Instance.new("UICorner")
    boxCorner.CornerRadius = UDim.new(0, 3)
    boxCorner.Parent = box

    local stroke = Instance.new("UIStroke")
    stroke.Color = C.ice
    stroke.Thickness = 1
    stroke.Parent = box

    track(row.Activated:Connect(callback))
    return box
end

local function makeAction(parent, order, labelText, callback)
    local button = Instance.new("TextButton")
    button.Name = "Action" .. order
    button.LayoutOrder = order
    button.Size = UDim2.new(1, -4, 0, 42)
    button.BackgroundColor3 = Color3.fromRGB(22, 66, 119)
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBold
    button.Text = labelText
    button.TextColor3 = C.white
    button.TextSize = 11
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = button

    local stroke = Instance.new("UIStroke")
    stroke.Color = C.blue
    stroke.Transparency = 0.2
    stroke.Parent = button

    track(button.Activated:Connect(callback))
end

local function buildGui()
    cleanupNamed(playerGui, GUI_NAME)

    local gui = Instance.new("ScreenGui")
    gui.Name = GUI_NAME
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = playerGui

    local panel = Instance.new("Frame")
    panel.Name = "BlueDivinePanel"
    panel.Size = UDim2.fromOffset(292, 286)
    panel.Position = UDim2.new(0, 18, 0.36, 0)
    panel.BackgroundColor3 = C.navy
    panel.BorderSizePixel = 0
    panel.Parent = gui

    local pc = Instance.new("UICorner")
    pc.CornerRadius = UDim.new(0, 12)
    pc.Parent = panel

    local outline = Instance.new("UIStroke")
    outline.Color = C.blue
    outline.Thickness = 1.5
    outline.Parent = panel

    local header = Instance.new("TextButton")
    header.Name = "DragHeader"
    header.Size = UDim2.new(1, -20, 0, 34)
    header.Position = UDim2.fromOffset(10, 8)
    header.BackgroundTransparency = 1
    header.AutoButtonColor = false
    header.Font = Enum.Font.GothamBlack
    header.Text = "SZU  ▣"
    header.TextColor3 = C.white
    header.TextSize = 21
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.Parent = panel

    local subtitle = Instance.new("TextLabel")
    subtitle.Size = UDim2.new(1, -20, 0, 17)
    subtitle.Position = UDim2.fromOffset(10, 41)
    subtitle.BackgroundTransparency = 1
    subtitle.Font = Enum.Font.GothamMedium
    subtitle.Text = "BLUE DIVINE  •  V19 REFORGED"
    subtitle.TextColor3 = C.ice
    subtitle.TextSize = 10
    subtitle.TextXAlignment = Enum.TextXAlignment.Left
    subtitle.Parent = panel

    statusText = Instance.new("TextLabel")
    statusText.Name = "Status"
    statusText.Size = UDim2.new(1, -20, 0, 20)
    statusText.Position = UDim2.fromOffset(10, 64)
    statusText.BackgroundTransparency = 1
    statusText.Font = Enum.Font.GothamSemibold
    statusText.TextSize = 10
    statusText.TextXAlignment = Enum.TextXAlignment.Left
    statusText.Parent = panel

    local menu = Instance.new("ScrollingFrame")
    menu.Name = "Menu"
    menu.Size = UDim2.new(1, -20, 0, 158)
    menu.Position = UDim2.fromOffset(10, 91)
    menu.BackgroundTransparency = 1
    menu.BorderSizePixel = 0
    menu.ScrollBarThickness = 3
    menu.ScrollBarImageColor3 = C.blue
    menu.ScrollingDirection = Enum.ScrollingDirection.Y
    menu.AutomaticCanvasSize = Enum.AutomaticSize.Y
    menu.CanvasSize = UDim2.fromOffset(0, 0)
    menu.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 7)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = menu

    valkBox = makeCheckbox(menu, 1, "VALKYRIE / DOMINUS", function()
        if valkyrieOn then
            valkyrieOn = false
            removeValkyrie()
            refreshStatus()
        else
            local ok, reason = applyValkyrie(character or player.Character)
            valkyrieOn = ok
            refreshStatus(ok and "VALKYRIE EQUIPPED" or reason, not ok)
        end
    end)

    auraBox = makeCheckbox(menu, 2, "BLUE DIVINE AURA", function()
        if auraOn then
            auraOn = false
            removeAura()
            refreshStatus()
        else
            auraOn = addAura(character or player.Character)
            refreshStatus(auraOn and "BLUE AURA ENABLED" or "CHARACTER NOT READY", not auraOn)
        end
    end)

    makeAction(menu, 3, "RESET ALL VISUALS", function()
        valkyrieOn = false
        auraOn = false
        removeValkyrie()
        removeAura()
        refreshStatus("ALL SZU VISUALS RESET", false)
    end)

    local footer = Instance.new("TextLabel")
    footer.Size = UDim2.new(1, -20, 0, 16)
    footer.Position = UDim2.new(0, 10, 1, -20)
    footer.BackgroundTransparency = 1
    footer.Font = Enum.Font.Gotham
    footer.Text = "LOCAL COSMETIC PREVIEW"
    footer.TextColor3 = C.muted
    footer.TextSize = 9
    footer.Parent = panel

    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            panelStart = panel.Position
            dragInput = input
        end
    end)

    track(UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(
                panelStart.X.Scale, panelStart.X.Offset + delta.X,
                panelStart.Y.Scale, panelStart.Y.Offset + delta.Y
            )
        end
    end))

    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            dragInput = nil
        end
    end))

    refreshStatus()
end

local function onCharacterAdded(char)
    character = char
    char:WaitForChild("Humanoid", 10)
    char:WaitForChild("HumanoidRootPart", 10)
    task.wait(0.3)
    if character ~= char or not char.Parent then return end

    if valkyrieOn then
        local ok, reason = applyValkyrie(char)
        if not ok then
            valkyrieOn = false
            refreshStatus(reason, true)
            return
        end
    end

    if auraOn and not addAura(char) then
        auraOn = false
    end

    refreshStatus()
end

buildGui()
track(player.CharacterAdded:Connect(onCharacterAdded))
track(player.CharacterRemoving:Connect(function(char)
    removeValkyrie(char)
    removeAura(char)
    if character == char then character = nil end
end))

if player.Character then
    task.spawn(onCharacterAdded, player.Character)
end
