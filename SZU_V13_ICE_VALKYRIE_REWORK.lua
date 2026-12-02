-- SZU V13 | ICE VALKYRIE REWORK
-- Roblox Studio LocalScript: StarterPlayer > StarterPlayerScripts
-- Local cosmetic preview only. This does not modify server-owned avatar data
-- and does not make the visuals visible to other players.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("SZU_V13")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SZU_V13"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Main"
panel.Size = UDim2.fromOffset(320, 430)
panel.Position = UDim2.new(0.5, -160, 0.5, -215)
panel.BackgroundColor3 = Color3.fromRGB(12, 18, 31)
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 18)

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(75, 185, 255)
panelStroke.Thickness = 1.8
panelStroke.Parent = panel

local function label(parent, text, size, pos, color, textSize)
    local obj = Instance.new("TextLabel")
    obj.BackgroundTransparency = 1
    obj.Size, obj.Position = size, pos
    obj.Font = Enum.Font.GothamBold
    obj.Text = text
    obj.TextColor3 = color
    obj.TextSize = textSize
    obj.Parent = parent
    return obj
end

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundTransparency = 1
header.Parent = panel

label(header, "❄ SZU", UDim2.fromOffset(110, 36), UDim2.fromOffset(15, 5),
    Color3.fromRGB(240, 248, 255), 23)

local badge = Instance.new("Frame")
badge.Size = UDim2.fromOffset(21, 21)
badge.Position = UDim2.fromOffset(112, 12)
badge.BackgroundColor3 = Color3.fromRGB(32, 145, 255)
badge.BorderSizePixel = 0
badge.Parent = header
Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
label(badge, "✓", UDim2.fromScale(1, 1), UDim2.fromOffset(0, -1),
    Color3.new(1, 1, 1), 14)

local mini = Instance.new("TextButton")
mini.Size = UDim2.fromOffset(32, 30)
mini.Position = UDim2.new(1, -43, 0, 8)
mini.BackgroundColor3 = Color3.fromRGB(39, 59, 88)
mini.Text = "—"
mini.TextColor3 = Color3.new(1, 1, 1)
mini.Font = Enum.Font.GothamBold
mini.TextSize = 18
mini.Parent = header
Instance.new("UICorner", mini).CornerRadius = UDim.new(0, 9)

label(panel, "ICE VALKYRIE • LOCAL VISUAL HUB • V13",
    UDim2.new(1, -20, 0, 18), UDim2.fromOffset(10, 48),
    Color3.fromRGB(160, 190, 225), 10)

local status = label(panel, "Ready • scroll for all features",
    UDim2.new(1, -24, 0, 26), UDim2.fromOffset(12, 69),
    Color3.fromRGB(130, 225, 175), 10)
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Left

local scroll = Instance.new("ScrollingFrame")
scroll.Name = "FeatureScroll"
scroll.Position = UDim2.fromOffset(10, 99)
scroll.Size = UDim2.new(1, -20, 1, -132)
scroll.BackgroundColor3 = Color3.fromRGB(17, 27, 45)
scroll.BackgroundTransparency = 0.12
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 6
scroll.ScrollBarImageColor3 = Color3.fromRGB(75, 185, 255)
scroll.CanvasSize = UDim2.fromOffset(0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.Active = true
scroll.Parent = panel
Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 12)

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 9)
padding.PaddingBottom = UDim.new(0, 9)
padding.PaddingLeft = UDim.new(0, 9)
padding.PaddingRight = UDim.new(0, 9)
padding.Parent = scroll

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

label(panel, "Developed by Aether & Azam",
    UDim2.new(1, -10, 0, 16), UDim2.new(0, 5, 1, -20),
    Color3.fromRGB(145, 168, 198), 9)

local active = {
    Headless = false,
    Korblox = false,
    Dominus = false,
    Valkyrie = false,
    Money = false,
    Lightning = false,
    Tag = true,
}

local savedParts = {}
local savedDecals = {}
local auraConnection
local auraFolder
local auraItems = {}

local function currentCharacter()
    return player.Character
end

local function clearChild(parent, name)
    local obj = parent and parent:FindFirstChild(name)
    if obj then obj:Destroy() end
end

local function rememberPart(part)
    if part and part:IsA("BasePart") and savedParts[part] == nil then
        savedParts[part] = part.LocalTransparencyModifier
    end
end

local function setHidden(part, enabled)
    if not (part and part:IsA("BasePart")) then return end
    rememberPart(part)
    part.LocalTransparencyModifier = enabled and 1 or savedParts[part]
end

local function setFaceHidden(head, enabled)
    if not head then return end
    for _, obj in ipairs(head:GetChildren()) do
        if obj:IsA("Decal") or obj:IsA("Texture") then
            if savedDecals[obj] == nil then
                savedDecals[obj] = obj.Transparency
            end
            obj.Transparency = enabled and 1 or savedDecals[obj]
        end
    end
end

local function makeNameTag(char, enabled)
    clearChild(char, "SZU_NameTag")
    if not enabled then return end
    local head = char and char:FindFirstChild("Head")
    if not head then return end

    local bb = Instance.new("BillboardGui")
    bb.Name = "SZU_NameTag"
    bb.Adornee = head
    bb.AlwaysOnTop = true
    bb.Size = UDim2.fromOffset(164, 42)
    bb.StudsOffset = Vector3.new(0, 2.65, 0)
    bb.MaxDistance = 120
    bb.Parent = char

    local txt = label(bb, "SZU", UDim2.fromOffset(112, 40),
        UDim2.fromOffset(0, 0), Color3.fromRGB(65, 170, 255), 29)
    txt.TextXAlignment = Enum.TextXAlignment.Right
    txt.TextStrokeTransparency = 0.25

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(23, 23)
    dot.Position = UDim2.fromOffset(119, 8)
    dot.BackgroundColor3 = Color3.fromRGB(32, 145, 255)
    dot.BorderSizePixel = 0
    dot.Parent = bb
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    label(dot, "✓", UDim2.fromScale(1, 1), UDim2.fromOffset(0, -1),
        Color3.new(1, 1, 1), 16)
end

local function attach(folder, head, name, size, color, material, offset, shape, rotation)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Color = color
    part.Material = material or Enum.Material.Metal
    part.CFrame = head.CFrame * offset * (rotation or CFrame.new())
    part.Anchored = false
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.Massless = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    if shape then part.Shape = shape end
    part.Parent = folder

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = head
    weld.Part1 = part
    weld.Parent = part
    return part
end

local function attachWingFeather(folder, head, name, x, y, length, angle, color)
    local feather = Instance.new("WedgePart")
    feather.Name = name
    feather.Size = Vector3.new(0.20, length, 0.16)
    feather.Color = color
    feather.Material = Enum.Material.Glass
    feather.Transparency = 0.08
    feather.Anchored = false
    feather.CanCollide = false
    feather.CanTouch = false
    feather.CanQuery = false
    feather.Massless = true
    feather.CFrame = head.CFrame
        * CFrame.new(x, y, 0.12)
        * CFrame.Angles(0, 0, math.rad(angle))
    feather.Parent = folder

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = head
    weld.Part1 = feather
    weld.Parent = feather
end

local function makeHeadwear(char, style, enabled)
    clearChild(char, "SZU_" .. style)
    if not enabled then return end

    local head = char and char:FindFirstChild("Head")
    if not head then return end

    local folder = Instance.new("Folder")
    folder.Name = "SZU_" .. style
    folder.Parent = char

    if style == "DominusPreview" then
        local dark = Color3.fromRGB(22, 29, 48)
        local metal = Color3.fromRGB(125, 150, 185)
        local cyan = Color3.fromRGB(65, 190, 255)

        attach(folder, head, "CrownShell", Vector3.new(1.45, .34, 1.12),
            dark, Enum.Material.Metal, CFrame.new(0, .43, 0))
        attach(folder, head, "FrontRim", Vector3.new(1.30, .12, .16),
            metal, Enum.Material.Metal, CFrame.new(0, .24, -.52))
        attach(folder, head, "VisorGlow", Vector3.new(1.05, .07, .08),
            cyan, Enum.Material.Neon, CFrame.new(0, .13, -.58))
        attach(folder, head, "CenterGem", Vector3.new(.28, .30, .18),
            cyan, Enum.Material.Neon, CFrame.new(0, .48, -.58), Enum.PartType.Ball)
        for _, side in ipairs({-1, 1}) do
            attach(folder, head, "SideGuard", Vector3.new(.18, .55, .28),
                metal, Enum.Material.Metal, CFrame.new(side * .66, .03, -.12),
                nil, CFrame.Angles(0, 0, math.rad(side * 18)))
            attach(folder, head, "DominusHorn", Vector3.new(.20, .88, .20),
                dark, Enum.Material.Metal, CFrame.new(side * .70, .55, .05),
                Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(side * -32)))
        end

    elseif style == "ValkyriePreview" then
        -- Winged ice diadem silhouette: low forehead band, central crest,
        -- and swept feather wings on both sides (not a row of random spikes).
        local silver = Color3.fromRGB(205, 235, 250)
        local ice = Color3.fromRGB(125, 220, 255)
        local deepBlue = Color3.fromRGB(45, 115, 190)
        local violet = Color3.fromRGB(150, 100, 230)

        attach(folder, head, "ValkyrieSilverBand", Vector3.new(1.48, .16, .96),
            silver, Enum.Material.Metal, CFrame.new(0, .39, 0))
        attach(folder, head, "FrontDiadem", Vector3.new(.72, .22, .14),
            deepBlue, Enum.Material.Metal, CFrame.new(0, .48, -.49))
        attach(folder, head, "CenterSapphire", Vector3.new(.22, .28, .15),
            ice, Enum.Material.Neon, CFrame.new(0, .57, -.57), Enum.PartType.Ball)
        attach(folder, head, "VioletAccent", Vector3.new(.13, .17, .12),
            violet, Enum.Material.Neon, CFrame.new(.25, .49, -.56), Enum.PartType.Ball)

        for _, side in ipairs({-1, 1}) do
            local sign = side
            attachWingFeather(folder, head, "InnerWing_" .. sign,
                sign * .48, .75, .88, sign * -30, silver)
            attachWingFeather(folder, head, "MiddleWing_" .. sign,
                sign * .72, .82, 1.02, sign * -53, ice)
            attachWingFeather(folder, head, "OuterWing_" .. sign,
                sign * .91, .69, .80, sign * -72, silver)
            attach(folder, head, "WingGem_" .. sign, Vector3.new(.13, .19, .12),
                violet, Enum.Material.Neon,
                CFrame.new(sign * .59, .48, -.42), Enum.PartType.Ball)
        end
    end
end

local function stopAura()
    if auraConnection then
        auraConnection:Disconnect()
        auraConnection = nil
    end
    for _, item in ipairs(auraItems) do
        if item.light and item.light.Parent then item.light:Destroy() end
    end
    if auraFolder then
        auraFolder:Destroy()
        auraFolder = nil
    end
    table.clear(auraItems)
end

local function makeAura(kind, enabled)
    active.Money = kind == "Money" and enabled
    active.Lightning = kind == "Lightning" and enabled
    stopAura()

    if not enabled then
        status.Text = kind .. " aura OFF."
        return
    end

    local char = currentCharacter()
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then
        status.Text = "Character is loading."
        return
    end

    auraFolder = Instance.new("Folder")
    auraFolder.Name = "SZU_Aura"
    auraFolder.Parent = char

    if kind == "Money" then
        local glow = Instance.new("Highlight")
        glow.Name = "MoneyGlow"
        glow.Adornee = char
        glow.FillColor = Color3.fromRGB(65, 255, 125)
        glow.OutlineColor = Color3.fromRGB(160, 255, 190)
        glow.FillTransparency = .55
        glow.OutlineTransparency = .15
        glow.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        glow.Parent = auraFolder

        local light = Instance.new("PointLight")
        light.Name = "MoneyLight"
        light.Color = Color3.fromRGB(80, 255, 135)
        light.Brightness = 1.5
        light.Range = 11
        light.Parent = root
        table.insert(auraItems, {light = light, glow = glow})
    else
        for arc = 1, 4 do
            local segments = {}
            for seg = 1, 4 do
                local part = Instance.new("Part")
                part.Name = "SZU_LightningSegment"
                part.Anchored = true
                part.CanCollide = false
                part.CanTouch = false
                part.CanQuery = false
                part.Material = Enum.Material.Neon
                part.Color = (arc % 2 == 0)
                    and Color3.fromRGB(170, 245, 255)
                    or Color3.fromRGB(65, 175, 255)
                part.Transparency = .12
                part.Size = Vector3.new(.055, .5, .055)
                part.Parent = auraFolder
                table.insert(segments, part)
            end
            table.insert(auraItems, {segments = segments, arc = arc})
        end

        local glow = Instance.new("Highlight")
        glow.Name = "LightningGlow"
        glow.Adornee = char
        glow.FillColor = Color3.fromRGB(35, 135, 255)
        glow.OutlineColor = Color3.fromRGB(150, 230, 255)
        glow.FillTransparency = .91
        glow.OutlineTransparency = .28
        glow.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        glow.Parent = auraFolder
    end

    local started = os.clock()
    auraConnection = RunService.RenderStepped:Connect(function()
        if not root.Parent or not auraFolder or not auraFolder.Parent then
            stopAura()
            return
        end

        local t = os.clock() - started
        for _, item in ipairs(auraItems) do
            if item.light and item.light.Parent then
                item.light.Brightness = 1.1 + (math.sin(t * 3) + 1) * .5
                item.glow.FillTransparency = .48 + (math.sin(t * 3) + 1) * .08
            elseif item.segments then
                local baseAngle = t * 1.7 + item.arc * math.pi / 2
                local points = {}
                for n = 1, 5 do
                    local a = baseAngle + (n - 1) * .22
                    local radius = .95 + ((n % 2) * .18)
                    points[n] = root.Position + Vector3.new(
                        math.cos(a) * radius,
                        -.65 + (n - 1) * .38 + math.sin(t * 5 + item.arc + n) * .12,
                        math.sin(a) * radius
                    )
                end
                for n, part in ipairs(item.segments) do
                    local a, b = points[n], points[n + 1]
                    local delta = b - a
                    part.Size = Vector3.new(.045, delta.Magnitude, .045)
                    part.CFrame = CFrame.lookAt((a + b) / 2, b)
                        * CFrame.Angles(math.pi / 2, 0, 0)
                    part.Transparency = .08 + math.abs(math.sin(t * 12 + item.arc + n)) * .42
                end
            end
        end
    end)

    status.Text = kind .. " aura ON • local preview."
end

local function applyBodyStyles(char)
    local head = char:FindFirstChild("Head")
    if active.Headless then
        setHidden(head, true)
        setFaceHidden(head, true)
    end

    if active.Korblox then
        setHidden(char:FindFirstChild("LeftLowerLeg") or char:FindFirstChild("Left Leg"), true)
        setHidden(char:FindFirstChild("LeftFoot"), true)
    end
end

local function applyAllToCharacter(char)
    if not char or char ~= currentCharacter() then return end
    char:WaitForChild("Humanoid", 10)
    char:WaitForChild("Head", 10)
    char:WaitForChild("HumanoidRootPart", 10)
    if char ~= currentCharacter() then return end

    applyBodyStyles(char)
    if active.Dominus then makeHeadwear(char, "DominusPreview", true) end
    if active.Valkyrie then makeHeadwear(char, "ValkyriePreview", true) end
    makeNameTag(char, active.Tag)

    if active.Money then
        makeAura("Money", true)
    elseif active.Lightning then
        makeAura("Lightning", true)
    end

    status.Text = "Visuals restored on new character."
end

local function resetVisuals()
    stopAura()
    local char = currentCharacter()
    if char then
        for obj, value in pairs(savedParts) do
            if obj and obj.Parent then
                obj.LocalTransparencyModifier = value
            end
        end
        for obj, value in pairs(savedDecals) do
            if obj and obj.Parent then
                obj.Transparency = value
            end
        end
        for _, name in ipairs({
            "SZU_DominusPreview",
            "SZU_ValkyriePreview",
            "SZU_NameTag"
        }) do
            clearChild(char, name)
        end
    end

    table.clear(savedParts)
    table.clear(savedDecals)
    for key in pairs(active) do active[key] = false end
    status.Text = "All local visuals reset."
end

local function toggleBody(style)
    local char = currentCharacter()
    if not char then return end

    active[style] = not active[style]
    if style == "Headless" then
        local head = char:FindFirstChild("Head")
        setHidden(head, active.Headless)
        setFaceHidden(head, active.Headless)
    else
        setHidden(char:FindFirstChild("LeftLowerLeg") or char:FindFirstChild("Left Leg"),
            active.Korblox)
        setHidden(char:FindFirstChild("LeftFoot"), active.Korblox)
    end
    status.Text = style .. (active[style] and " preview ON." or " preview OFF.")
end

local function toggleWear(style)
    local char = currentCharacter()
    if not char then return end
    active[style] = not active[style]
    makeHeadwear(char, style .. "Preview", active[style])
    status.Text = style .. (active[style] and " preview ON." or " preview OFF.")
end

local function toggleTag()
    active.Tag = not active.Tag
    makeNameTag(currentCharacter(), active.Tag)
    status.Text = active.Tag and "SZU verified tag ON." or "SZU tag OFF."
end

local function addButton(text, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -2, 0, 38)
    button.BackgroundColor3 = Color3.fromRGB(36, 53, 78)
    button.TextColor3 = Color3.fromRGB(245, 248, 255)
    button.Text = text
    button.TextSize = 11
    button.Font = Enum.Font.GothamBold
    button.TextWrapped = true
    button.AutoButtonColor = true
    button.Parent = scroll
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 9)
    button.Activated:Connect(callback)
    return button
end

addButton("HEADLESS STYLE  •  TOGGLE", function()
    toggleBody("Headless")
end)
addButton("KORBLOX STYLE  •  TOGGLE", function()
    toggleBody("Korblox")
end)
addButton("DOMINUS PREMIUM PREVIEW", function()
    toggleWear("Dominus")
end)
addButton("ICE VALKYRIE REWORK", function()
    toggleWear("Valkyrie")
end)
addButton("💸 MONEY BODY GLOW  •  TOGGLE", function()
    makeAura("Money", not active.Money)
end)
addButton("⚡ LIGHTNING AURA  •  TOGGLE", function()
    makeAura("Lightning", not active.Lightning)
end)
addButton("SZU VERIFIED NAME TAG  •  TOGGLE", toggleTag)
addButton("RESET ALL VISUALS", resetVisuals)

local minimized = false
mini.Activated:Connect(function()
    minimized = not minimized
    scroll.Visible = not minimized
    for _, obj in ipairs(panel:GetChildren()) do
        if obj:IsA("TextLabel") and obj.Text == "ICE VALKYRIE • LOCAL VISUAL HUB • V13" then
            obj.Visible = not minimized
        elseif obj == status then
            obj.Visible = not minimized
        end
    end
    panel.Size = minimized and UDim2.fromOffset(320, 48) or UDim2.fromOffset(320, 430)
    mini.Text = minimized and "+" or "—"
end)

local dragging = false
local dragStart
local startPos

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

player.CharacterAdded:Connect(function(char)
    -- Keep toggles and re-apply local cosmetics after the new character loads.
    stopAura()
    task.defer(function()
        applyAllToCharacter(char)
    end)
end)

if player.Character then
    task.defer(function()
        applyAllToCharacter(player.Character)
    end)
end

gui.Destroying:Connect(function()
    stopAura()
end)
