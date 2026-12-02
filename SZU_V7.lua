-- SZU V7 | Aether & Azam
-- Client-side visual GUI. Changes made here are local to this client.
-- Cosmetic avatar buttons remain informational until a supported, authorized
-- customization method is available in the experience.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

local oldGui = game:GetService("CoreGui"):FindFirstChild("SZU_V7")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SZU_V7"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(280, 340)
main.Position = UDim2.new(0.5, -140, 0.5, -170)
main.BackgroundColor3 = Color3.fromRGB(20, 24, 38)
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 16)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(65, 155, 255)
stroke.Thickness = 1.6
stroke.Parent = main

local function label(parent, text, size, pos, color, textSize)
    local obj = Instance.new("TextLabel")
    obj.Size = size
    obj.Position = pos
    obj.BackgroundTransparency = 1
    obj.Text = text
    obj.TextColor3 = color or Color3.new(1, 1, 1)
    obj.TextSize = textSize or 14
    obj.Font = Enum.Font.GothamBold
    obj.Parent = parent
    return obj
end

-- Brand title with a separate blue verification-style check.
label(main, "❄ SZU", UDim2.fromOffset(112, 38),
    UDim2.fromOffset(72, 5), Color3.fromRGB(120, 200, 255), 23)

local verified = label(main, "✓", UDim2.fromOffset(24, 24),
    UDim2.fromOffset(181, 11), Color3.fromRGB(35, 155, 255), 22)
verified.TextStrokeTransparency = 0.35
verified.TextStrokeColor3 = Color3.fromRGB(10, 75, 170)

label(main, "CHRISTMAS AVATAR HUB", UDim2.new(1, 0, 0, 20),
    UDim2.fromOffset(0, 42), Color3.fromRGB(210, 220, 255), 12)

local status = label(main, "Status: Local visual hub ready",
    UDim2.new(1, -20, 0, 25), UDim2.fromOffset(10, 68),
    Color3.fromRGB(160, 220, 180), 11)

local function button(text, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -30, 0, 38)
    b.Position = UDim2.fromOffset(15, y)
    b.BackgroundColor3 = Color3.fromRGB(35, 48, 70)
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = true
    b.Parent = main

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 10)
    c.Parent = b

    b.MouseButton1Click:Connect(callback)
    return b
end

local function unavailable(name)
    status.Text = name .. ": belum ada visual lokal yang dipasang"
    status.TextColor3 = Color3.fromRGB(255, 190, 120)
end

button("HEADLESS", 108, function() unavailable("Headless") end)
button("KORBLOX", 153, function() unavailable("Korblox") end)
button("DOMINUS", 198, function() unavailable("Dominus") end)

button("TOGGLE OVERHEAD SZU ✓", 243, function()
    local character = player.Character
    local head = character and character:FindFirstChild("Head")
    if not head then
        status.Text = "Karakter belum siap"
        return
    end

    local old = head:FindFirstChild("SZU_Tag")
    if old then
        old:Destroy()
        status.Text = "Overhead SZU dimatikan"
        status.TextColor3 = Color3.fromRGB(255, 190, 120)
        return
    end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "SZU_Tag"
    billboard.Size = UDim2.fromOffset(145, 38)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = head

    local nameText = Instance.new("TextLabel")
    nameText.Size = UDim2.fromOffset(105, 38)
    nameText.Position = UDim2.fromOffset(0, 0)
    nameText.BackgroundTransparency = 1
    nameText.Text = "SZU"
    nameText.TextColor3 = Color3.fromRGB(245, 248, 255)
    nameText.TextStrokeTransparency = 0.2
    nameText.Font = Enum.Font.GothamBold
    nameText.TextSize = 20
    nameText.Parent = billboard

    local check = Instance.new("TextLabel")
    check.Size = UDim2.fromOffset(30, 38)
    check.Position = UDim2.fromOffset(105, 0)
    check.BackgroundTransparency = 1
    check.Text = "✓"
    check.TextColor3 = Color3.fromRGB(35, 155, 255)
    check.TextStrokeTransparency = 0.2
    check.TextStrokeColor3 = Color3.fromRGB(10, 75, 170)
    check.Font = Enum.Font.GothamBlack
    check.TextSize = 23
    check.Parent = billboard

    status.Text = "Overhead SZU aktif (lokal)"
    status.TextColor3 = Color3.fromRGB(120, 220, 160)
end)

label(main, "Developed by Aether & Azam",
    UDim2.new(1, 0, 0, 25), UDim2.fromOffset(0, 300),
    Color3.fromRGB(160, 175, 200), 11)

local mini = Instance.new("TextButton")
mini.Size = UDim2.fromOffset(30, 30)
mini.Position = UDim2.new(1, -38, 0, 8)
mini.BackgroundColor3 = Color3.fromRGB(45, 60, 85)
mini.Text = "—"
mini.TextColor3 = Color3.new(1, 1, 1)
mini.Font = Enum.Font.GothamBold
mini.TextSize = 18
mini.Parent = main

local miniCorner = Instance.new("UICorner")
miniCorner.CornerRadius = UDim.new(0, 8)
miniCorner.Parent = mini

local minimized = false
mini.MouseButton1Click:Connect(function()
    minimized = not minimized
    for _, v in ipairs(main:GetChildren()) do
        if v ~= mini and v:IsA("GuiObject") then
            v.Visible = not minimized
        end
    end
    main.Size = minimized and UDim2.fromOffset(280, 46)
        or UDim2.fromOffset(280, 340)
    mini.Text = minimized and "+" or "—"
end)

local dragging, dragStart, startPos
main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

task.spawn(function()
    while gui.Parent do
        if not minimized then
            local snow = Instance.new("TextLabel")
            snow.BackgroundTransparency = 1
            snow.Text = "❄"
            snow.TextColor3 = Color3.fromRGB(220, 240, 255)
            snow.TextSize = math.random(10, 18)
            snow.Size = UDim2.fromOffset(20, 20)
            snow.Position = UDim2.new(math.random(), 0, 0, -20)
            snow.Parent = main

            TweenService:Create(snow, TweenInfo.new(math.random(3, 6)), {
                Position = UDim2.new(snow.Position.X.Scale, 0, 1, 20),
                Rotation = 180
            }):Play()

            task.delay(6, function()
                if snow then snow:Destroy() end
            end)
        end
        task.wait(0.35)
    end
end)
