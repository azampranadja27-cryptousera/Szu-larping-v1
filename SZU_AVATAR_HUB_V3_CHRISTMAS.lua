--[[
    SZU AVATAR HUB V3 - CHRISTMAS EDITION
    Developer: Aether & Azam

    Install as a LocalScript in:
    StarterPlayer > StarterPlayerScripts

    This is a UI/demo hub for your own Roblox experience.
    Avatar buttons below are visual demo toggles only; they do not grant
    paid avatar items or change Roblox account inventory.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("SZUAvatarHubV3")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SZUAvatarHubV3"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local C = {
    bg = Color3.fromRGB(20, 23, 27),
    panel = Color3.fromRGB(29, 33, 38),
    panel2 = Color3.fromRGB(38, 43, 49),
    red = Color3.fromRGB(183, 45, 53),
    green = Color3.fromRGB(34, 112, 75),
    gold = Color3.fromRGB(224, 184, 100),
    white = Color3.fromRGB(245, 245, 240),
    muted = Color3.fromRGB(166, 174, 181),
    blue = Color3.fromRGB(45, 145, 255),
}

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.Parent = parent
    return s
end

local function label(parent, text, size, color, font)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextSize = size
    l.TextColor3 = color
    l.Font = font or Enum.Font.Gotham
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(300, 390)
main.Position = UDim2.new(0.5, -150, 0.5, -195)
main.BackgroundColor3 = C.bg
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
corner(main, 17)
stroke(main, C.gold, 1.5, 0.12)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 76)
top.BackgroundColor3 = C.red
top.BorderSizePixel = 0
top.Parent = main
corner(top, 17)

local topMask = Instance.new("Frame")
topMask.Position = UDim2.new(0, 0, 1, -17)
topMask.Size = UDim2.new(1, 0, 0, 18)
topMask.BackgroundColor3 = C.red
topMask.BorderSizePixel = 0
topMask.Parent = top

local title = label(top, "SZU", 25, C.white, Enum.Font.GothamBlack)
title.Position = UDim2.fromOffset(17, 10)
title.Size = UDim2.fromOffset(62, 32)

local verified = label(top, "✓", 16, C.white, Enum.Font.GothamBold)
verified.TextXAlignment = Enum.TextXAlignment.Center
verified.BackgroundColor3 = C.blue
verified.Size = UDim2.fromOffset(19, 19)
verified.Position = UDim2.fromOffset(76, 17)
corner(verified, 10)

local subtitle = label(top, "AVATAR HUB  •  CHRISTMAS", 10, Color3.fromRGB(255, 229, 210), Enum.Font.GothamBold)
subtitle.Position = UDim2.fromOffset(18, 44)
subtitle.Size = UDim2.fromOffset(230, 17)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(28, 28)
close.Position = UDim2.new(1, -40, 0, 13)
close.BackgroundColor3 = Color3.fromRGB(151, 35, 44)
close.Text = "×"
close.TextColor3 = C.white
close.TextSize = 22
close.Font = Enum.Font.GothamBold
close.AutoButtonColor = true
close.Parent = top
corner(close, 9)

local content = Instance.new("Frame")
content.BackgroundTransparency = 1
content.Position = UDim2.fromOffset(14, 87)
content.Size = UDim2.new(1, -28, 1, -143)
content.Parent = main

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 8)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = content

local function makeButton(text, detail, order, accent)
    local button = Instance.new("TextButton")
    button.Name = text:gsub("%W", "") .. "Button"
    button.Size = UDim2.new(1, 0, 0, 43)
    button.BackgroundColor3 = C.panel
    button.BorderSizePixel = 0
    button.Text = ""
    button.LayoutOrder = order
    button.AutoButtonColor = false
    button.Parent = content
    corner(button, 11)
    stroke(button, C.panel2, 1, 0.15)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 4, 1, -14)
    bar.Position = UDim2.fromOffset(8, 7)
    bar.BackgroundColor3 = accent or C.green
    bar.BorderSizePixel = 0
    bar.Parent = button
    corner(bar, 4)

    local name = label(button, text, 12, C.white, Enum.Font.GothamBold)
    name.Position = UDim2.fromOffset(21, 5)
    name.Size = UDim2.new(1, -88, 0, 17)

    local desc = label(button, detail, 9, C.muted, Enum.Font.Gotham)
    desc.Position = UDim2.fromOffset(21, 22)
    desc.Size = UDim2.new(1, -88, 0, 13)

    local state = Instance.new("TextLabel")
    state.BackgroundColor3 = C.panel2
    state.Size = UDim2.fromOffset(48, 22)
    state.Position = UDim2.new(1, -58, 0.5, -11)
    state.Text = "OFF"
    state.TextColor3 = C.muted
    state.TextSize = 9
    state.Font = Enum.Font.GothamBold
    state.Parent = button
    corner(state, 7)

    local enabled = false
    button.Activated:Connect(function()
        enabled = not enabled
        state.Text = enabled and "ON" or "OFF"
        state.TextColor3 = enabled and C.white or C.muted
        state.BackgroundColor3 = enabled and C.green or C.panel2
        TweenService:Create(button, TweenInfo.new(0.12), {
            BackgroundColor3 = enabled and Color3.fromRGB(35, 48, 43) or C.panel
        }):Play()
    end)
    return button, function() return enabled end
end

makeButton("Korblox Visual", "UI preview toggle only", 1, C.gold)
makeButton("Headless Visual", "UI preview toggle only", 2, C.gold)
makeButton("Dominus Visual", "UI preview toggle only", 3, C.gold)

local snowButton, isSnowOn = makeButton("Snow Effect", "Toggle falling snow", 4, C.blue)

local footer = Instance.new("Frame")
footer.BackgroundColor3 = C.panel
footer.BorderSizePixel = 0
footer.Position = UDim2.new(0, 14, 1, -48)
footer.Size = UDim2.new(1, -28, 0, 34)
footer.Parent = main
corner(footer, 10)

local footerText = label(footer, "Developed by Aether & Azam", 10, C.gold, Enum.Font.GothamBold)
footerText.TextXAlignment = Enum.TextXAlignment.Center
footerText.Size = UDim2.new(1, 0, 1, 0)

-- Snow particles are kept in a separate overlay so they never block controls.
local snowLayer = Instance.new("Frame")
snowLayer.Name = "SnowLayer"
snowLayer.BackgroundTransparency = 1
snowLayer.Size = UDim2.fromScale(1, 1)
snowLayer.ClipsDescendants = true
snowLayer.ZIndex = 20
snowLayer.Parent = main

local snowEnabled = false
local snowLoopToken = 0

local function spawnSnow(token)
    while snowEnabled and token == snowLoopToken and main.Parent do
        local flake = Instance.new("TextLabel")
        flake.BackgroundTransparency = 1
        flake.Text = ({"❄", "✦", "·"})[math.random(1, 3)]
        flake.TextColor3 = Color3.fromRGB(235, 245, 255)
        flake.TextTransparency = math.random(0, 25) / 100
        flake.TextSize = math.random(9, 17)
        flake.Font = Enum.Font.Gotham
        flake.Size = UDim2.fromOffset(20, 20)
        flake.Position = UDim2.new(math.random(4, 96) / 100, 0, -0.08, 0)
        flake.ZIndex = 21
        flake.Parent = snowLayer

        local duration = math.random(35, 65) / 10
        local drift = math.random(-35, 35)
        local tween = TweenService:Create(flake, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
            Position = UDim2.new(flake.Position.X.Scale, drift, 1.08, 0),
            Rotation = math.random(-180, 180),
        })
        tween:Play()
        task.delay(duration + 0.1, function()
            if flake then flake:Destroy() end
        end)
        task.wait(0.16)
    end
end

snowButton.Activated:Connect(function()
    snowEnabled = not snowEnabled
    snowLoopToken += 1
    if snowEnabled then
        task.spawn(spawnSnow, snowLoopToken)
    else
        for _, item in ipairs(snowLayer:GetChildren()) do
            item:Destroy()
        end
    end
end)

-- Keep snow decorative and non-interactive.
snowLayer.Active = false
snowLayer.Selectable = false

local minimized = false
local mini = Instance.new("TextButton")
mini.Name = "RestoreButton"
mini.Size = UDim2.fromOffset(112, 38)
mini.Position = UDim2.new(0, 18, 0.55, 0)
mini.BackgroundColor3 = C.red
mini.Text = "SZU  ✓"
mini.TextColor3 = C.white
mini.TextSize = 13
mini.Font = Enum.Font.GothamBlack
mini.Visible = false
mini.Parent = gui
corner(mini, 12)
stroke(mini, C.gold, 1, 0.1)

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(28, 28)
minimize.Position = UDim2.new(1, -75, 0, 13)
minimize.BackgroundColor3 = Color3.fromRGB(151, 35, 44)
minimize.Text = "–"
minimize.TextColor3 = C.white
minimize.TextSize = 20
minimize.Font = Enum.Font.GothamBold
minimize.Parent = top
corner(minimize, 9)

local function setMinimized(value)
    minimized = value
    main.Visible = not value
    mini.Visible = value
end
minimize.Activated:Connect(function() setMinimized(true) end)
mini.Activated:Connect(function() setMinimized(false) end)
close.Activated:Connect(function() gui:Destroy() end)

-- Drag the panel using mouse or touch, starting from the header.
local dragging = false
local dragInput, dragStart, startPos

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

top.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)
