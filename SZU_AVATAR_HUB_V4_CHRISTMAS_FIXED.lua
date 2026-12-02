--[[
    SZU AVATAR HUB V4 - CHRISTMAS FIXED
    Developer: Aether & Azam

    Install as a LocalScript in:
    StarterPlayer > StarterPlayerScripts

    This is a UI/demo hub for your OWN Roblox experience.
    Avatar preview buttons are visual-only and do not grant paid items,
    alter account inventory, or bypass Roblox avatar ownership.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("SZUAvatarHubV4")
if oldGui then
    oldGui:Destroy()
end

local COLORS = {
    background = Color3.fromRGB(20, 23, 27),
    panel = Color3.fromRGB(30, 34, 40),
    panel2 = Color3.fromRGB(43, 48, 55),
    red = Color3.fromRGB(183, 45, 53),
    redDark = Color3.fromRGB(145, 35, 43),
    green = Color3.fromRGB(34, 112, 75),
    gold = Color3.fromRGB(224, 184, 100),
    white = Color3.fromRGB(245, 245, 240),
    muted = Color3.fromRGB(166, 174, 181),
    blue = Color3.fromRGB(45, 145, 255),
}

local function addCorner(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = object
    return corner
end

local function addStroke(object, color, thickness, transparency)
    local outline = Instance.new("UIStroke")
    outline.Color = color
    outline.Thickness = thickness or 1
    outline.Transparency = transparency or 0
    outline.Parent = object
    return outline
end

local function makeLabel(parent, text, size, color, font)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextSize = size
    label.TextColor3 = color
    label.Font = font or Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = parent.ZIndex + 1
    label.Parent = parent
    return label
end

local gui = Instance.new("ScreenGui")
gui.Name = "SZUAvatarHubV4"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 20
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Size = UDim2.fromOffset(310, 405)
main.Position = UDim2.fromScale(0.5, 0.5)
main.BackgroundColor3 = COLORS.background
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.ZIndex = 1
main.Parent = gui
addCorner(main, 18)
addStroke(main, COLORS.gold, 1.5, 0.1)

-- Snow sits behind the controls so it cannot cover buttons.
local snowLayer = Instance.new("Frame")
snowLayer.Name = "SnowLayer"
snowLayer.BackgroundTransparency = 1
snowLayer.Size = UDim2.fromScale(1, 1)
snowLayer.ClipsDescendants = true
snowLayer.Active = false
snowLayer.Selectable = false
snowLayer.ZIndex = 2
snowLayer.Parent = main

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 78)
header.BackgroundColor3 = COLORS.red
header.BorderSizePixel = 0
header.ZIndex = 5
header.Parent = main
addCorner(header, 18)

local headerMask = Instance.new("Frame")
headerMask.Position = UDim2.new(0, 0, 1, -18)
headerMask.Size = UDim2.new(1, 0, 0, 18)
headerMask.BackgroundColor3 = COLORS.red
headerMask.BorderSizePixel = 0
headerMask.ZIndex = 5
headerMask.Parent = header

local title = makeLabel(header, "SZU", 25, COLORS.white, Enum.Font.GothamBlack)
title.Position = UDim2.fromOffset(16, 9)
title.Size = UDim2.fromOffset(60, 32)

local verified = Instance.new("TextLabel")
verified.Name = "VerifiedBadge"
verified.Size = UDim2.fromOffset(20, 20)
verified.Position = UDim2.fromOffset(75, 16)
verified.BackgroundColor3 = COLORS.blue
verified.Text = "✓"
verified.TextColor3 = COLORS.white
verified.TextSize = 15
verified.Font = Enum.Font.GothamBold
verified.ZIndex = 7
verified.Parent = header
addCorner(verified, 10)

local subtitle = makeLabel(header, "AVATAR HUB  •  CHRISTMAS", 10,
    Color3.fromRGB(255, 229, 210), Enum.Font.GothamBold)
subtitle.Position = UDim2.fromOffset(17, 45)
subtitle.Size = UDim2.fromOffset(220, 16)

local function makeHeaderButton(name, text, xOffset)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.fromOffset(27, 27)
    button.Position = UDim2.new(1, xOffset, 0, 13)
    button.BackgroundColor3 = COLORS.redDark
    button.Text = text
    button.TextColor3 = COLORS.white
    button.TextSize = 20
    button.Font = Enum.Font.GothamBold
    button.AutoButtonColor = true
    button.ZIndex = 8
    button.Parent = header
    addCorner(button, 8)
    return button
end

local minimizeButton = makeHeaderButton("MinimizeButton", "–", -73)
local closeButton = makeHeaderButton("CloseButton", "×", -39)

local content = Instance.new("Frame")
content.Name = "Content"
content.BackgroundTransparency = 1
content.Position = UDim2.fromOffset(14, 91)
content.Size = UDim2.new(1, -28, 1, -151)
content.ZIndex = 5
content.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 9)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = content

local function makeToggle(name, description, order, accent, callback)
    local button = Instance.new("TextButton")
    button.Name = name:gsub("%W", "") .. "Button"
    button.Size = UDim2.new(1, 0, 0, 46)
    button.BackgroundColor3 = COLORS.panel
    button.BorderSizePixel = 0
    button.Text = ""
    button.AutoButtonColor = false
    button.LayoutOrder = order
    button.ZIndex = 6
    button.Parent = content
    addCorner(button, 11)
    addStroke(button, COLORS.panel2, 1, 0.12)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 4, 1, -14)
    bar.Position = UDim2.fromOffset(8, 7)
    bar.BackgroundColor3 = accent or COLORS.green
    bar.BorderSizePixel = 0
    bar.ZIndex = 7
    bar.Parent = button
    addCorner(bar, 4)

    local titleLabel = makeLabel(button, name, 12, COLORS.white, Enum.Font.GothamBold)
    titleLabel.Position = UDim2.fromOffset(21, 5)
    titleLabel.Size = UDim2.new(1, -88, 0, 17)

    local detailLabel = makeLabel(button, description, 9, COLORS.muted)
    detailLabel.Position = UDim2.fromOffset(21, 23)
    detailLabel.Size = UDim2.new(1, -88, 0, 13)

    local state = Instance.new("TextLabel")
    state.Name = "State"
    state.Size = UDim2.fromOffset(48, 23)
    state.Position = UDim2.new(1, -58, 0.5, -11)
    state.BackgroundColor3 = COLORS.panel2
    state.Text = "OFF"
    state.TextColor3 = COLORS.muted
    state.TextSize = 9
    state.Font = Enum.Font.GothamBold
    state.ZIndex = 8
    state.Parent = button
    addCorner(state, 7)

    local enabled = false
    local function setEnabled(value)
        enabled = value
        state.Text = enabled and "ON" or "OFF"
        state.TextColor3 = enabled and COLORS.white or COLORS.muted
        state.BackgroundColor3 = enabled and COLORS.green or COLORS.panel2

        TweenService:Create(button, TweenInfo.new(0.12), {
            BackgroundColor3 = enabled
                and Color3.fromRGB(35, 48, 43)
                or COLORS.panel
        }):Play()

        if callback then
            callback(enabled)
        end
    end

    button.Activated:Connect(function()
        setEnabled(not enabled)
    end)

    return {
        Button = button,
        SetEnabled = setEnabled,
        IsEnabled = function() return enabled end,
    }
end

-- These are honest visual-preview switches, not real avatar item unlocks.
makeToggle("Korblox Visual", "Visual preview toggle only", 1, COLORS.gold)
makeToggle("Headless Visual", "Visual preview toggle only", 2, COLORS.gold)
makeToggle("Dominus Visual", "Visual preview toggle only", 3, COLORS.gold)

local snowEnabled = false
local snowToken = 0
local snowToggle

local function clearSnow()
    for _, child in ipairs(snowLayer:GetChildren()) do
        child:Destroy()
    end
end

local function runSnow(token)
    while snowEnabled and token == snowToken and gui.Parent do
        local flake = Instance.new("TextLabel")
        flake.BackgroundTransparency = 1
        flake.Text = ({"❄", "✦", "·"})[math.random(1, 3)]
        flake.TextColor3 = Color3.fromRGB(235, 245, 255)
        flake.TextTransparency = math.random(0, 25) / 100
        flake.TextSize = math.random(10, 17)
        flake.Font = Enum.Font.Gotham
        flake.Size = UDim2.fromOffset(20, 20)
        flake.Position = UDim2.new(math.random(5, 95) / 100, 0, -0.08, 0)
        flake.ZIndex = 2
        flake.Parent = snowLayer

        local duration = math.random(35, 60) / 10
        local drift = math.random(-25, 25)
        local tween = TweenService:Create(flake,
            TweenInfo.new(duration, Enum.EasingStyle.Linear), {
                Position = UDim2.new(flake.Position.X.Scale, drift, 1.08, 0),
                Rotation = math.random(-180, 180),
            })
        tween:Play()

        task.delay(duration + 0.2, function()
            if flake and flake.Parent then
                flake:Destroy()
            end
        end)

        task.wait(0.18)
    end
end

snowToggle = makeToggle("Snow Effect", "Toggle falling snow", 4, COLORS.blue, function(enabled)
    snowEnabled = enabled
    snowToken += 1

    if enabled then
        task.spawn(runSnow, snowToken)
    else
        clearSnow()
    end
end)

local footer = Instance.new("Frame")
footer.Name = "Footer"
footer.Position = UDim2.new(0, 14, 1, -47)
footer.Size = UDim2.new(1, -28, 0, 33)
footer.BackgroundColor3 = COLORS.panel
footer.BorderSizePixel = 0
footer.ZIndex = 6
footer.Parent = main
addCorner(footer, 10)

local footerText = makeLabel(footer, "Developed by Aether & Azam", 10,
    COLORS.gold, Enum.Font.GothamBold)
footerText.TextXAlignment = Enum.TextXAlignment.Center
footerText.Size = UDim2.fromScale(1, 1)

-- Compact restore button remains available after minimizing.
local restoreButton = Instance.new("TextButton")
restoreButton.Name = "RestoreButton"
restoreButton.AnchorPoint = Vector2.new(0, 0.5)
restoreButton.Size = UDim2.fromOffset(112, 38)
restoreButton.Position = UDim2.new(0, 14, 0.55, 0)
restoreButton.BackgroundColor3 = COLORS.red
restoreButton.Text = "SZU  ✓"
restoreButton.TextColor3 = COLORS.white
restoreButton.TextSize = 13
restoreButton.Font = Enum.Font.GothamBlack
restoreButton.Visible = false
restoreButton.ZIndex = 30
restoreButton.Parent = gui
addCorner(restoreButton, 12)
addStroke(restoreButton, COLORS.gold, 1, 0.1)

local minimized = false
local function setMinimized(value)
    minimized = value
    main.Visible = not minimized
    restoreButton.Visible = minimized
end

minimizeButton.Activated:Connect(function()
    setMinimized(true)
end)

restoreButton.Activated:Connect(function()
    setMinimized(false)
end)

closeButton.Activated:Connect(function()
    snowEnabled = false
    snowToken += 1
    gui:Destroy()
end)

-- Drag header on mouse or touch; buttons remain clickable.
local dragging = false
local dragStart
local startPosition
local activeInput

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        activeInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input == activeInput
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

print("[SZU HUB V4] Loaded successfully.")
