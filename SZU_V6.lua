-- SZU V6 | Aether & Azam
-- Client-side GUI foundation for supported Roblox experiences.
-- Avatar buttons are placeholders: public avatar changes require the game's
-- own server-authorized customization API.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "SZU_V6"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(270, 330)
main.Position = UDim2.new(0.5, -135, 0.5, -165)
main.BackgroundColor3 = Color3.fromRGB(20, 24, 38)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 16)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(80, 170, 255)
stroke.Thickness = 1.5
stroke.Parent = main

local function label(parent, text, size, pos, color)
    local obj = Instance.new("TextLabel")
    obj.Size = size
    obj.Position = pos
    obj.BackgroundTransparency = 1
    obj.Text = text
    obj.TextColor3 = color or Color3.new(1, 1, 1)
    obj.TextSize = 14
    obj.Font = Enum.Font.GothamBold
    obj.Parent = parent
    return obj
end

label(main, "❄ SZU V6 ✓", UDim2.new(1, 0, 0, 38),
    UDim2.fromOffset(0, 5), Color3.fromRGB(120, 200, 255))

label(main, "CHRISTMAS AVATAR HUB", UDim2.new(1, 0, 0, 20),
    UDim2.fromOffset(0, 38), Color3.fromRGB(210, 220, 255))

local status = label(main, "Status: Menunggu dukungan map",
    UDim2.new(1, -20, 0, 25), UDim2.fromOffset(10, 65),
    Color3.fromRGB(160, 220, 180))
status.TextSize = 11

local function button(text, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -30, 0, 38)
    b.Position = UDim2.fromOffset(15, y)
    b.BackgroundColor3 = Color3.fromRGB(35, 48, 70)
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.Parent = main

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 10)
    c.Parent = b

    b.MouseButton1Click:Connect(callback)
    return b
end

local function unavailable(name)
    status.Text = name .. ": API publik map belum tersedia"
    status.TextColor3 = Color3.fromRGB(255, 190, 120)
end

button("HEADLESS", 105, function() unavailable("Headless") end)
button("KORBLOX", 150, function() unavailable("Korblox") end)
button("DOMINUS", 195, function() unavailable("Dominus") end)

button("OVERHEAD SZU ✓", 240, function()
    status.Text = "Overhead lokal aktif"
    status.TextColor3 = Color3.fromRGB(120, 220, 160)

    local character = player.Character
    local head = character and character:FindFirstChild("Head")
    if not head then return end

    local old = head:FindFirstChild("SZU_Tag")
    if old then old:Destroy() end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "SZU_Tag"
    billboard.Size = UDim2.fromOffset(120, 35)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = head

    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.fromScale(1, 1)
    txt.BackgroundTransparency = 1
    txt.Text = "SZU ✓"
    txt.TextColor3 = Color3.fromRGB(80, 190, 255)
    txt.TextStrokeTransparency = 0
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 18
    txt.Parent = billboard
end)

label(main, "Developed by Aether & Azam",
    UDim2.new(1, 0, 0, 25), UDim2.fromOffset(0, 290),
    Color3.fromRGB(160, 175, 200))

local mini = Instance.new("TextButton")
mini.Size = UDim2.fromOffset(30, 30)
mini.Position = UDim2.new(1, -38, 0, 8)
mini.BackgroundColor3 = Color3.fromRGB(45, 60, 85)
mini.Text = "—"
mini.TextColor3 = Color3.new(1, 1, 1)
mini.Parent = main

local minimized = false
mini.MouseButton1Click:Connect(function()
    minimized = not minimized
    for _, v in ipairs(main:GetChildren()) do
        if v ~= mini and v:IsA("GuiObject") then
            v.Visible = not minimized
        end
    end
    main.Size = minimized and UDim2.fromOffset(270, 45)
        or UDim2.fromOffset(270, 330)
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
        task.wait(0.25)
    end
end)
