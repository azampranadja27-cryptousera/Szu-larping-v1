-- SZU V14 | VALKYRIE DIVINE EDITION
-- Roblox Studio LocalScript: StarterPlayer > StarterPlayerScripts
-- Local cosmetic preview only. Other players will not see these visuals.
-- Built from the supplied SZU V13 script.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("SZU_V14")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SZU_V14"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local C = {
    panel = Color3.fromRGB(13, 10, 27),
    inner = Color3.fromRGB(25, 17, 48),
    button = Color3.fromRGB(48, 31, 82),
    purple = Color3.fromRGB(155, 85, 255),
    bright = Color3.fromRGB(210, 175, 255),
    white = Color3.fromRGB(240, 235, 255),
    silver = Color3.fromRGB(205, 215, 240),
    darkSilver = Color3.fromRGB(74, 75, 112),
    green = Color3.fromRGB(80, 255, 145),
    blue = Color3.fromRGB(100, 190, 255),
}

local panel = Instance.new("Frame")
panel.Name = "Main"
panel.Size = UDim2.fromOffset(326, 454)
panel.Position = UDim2.new(0.5, -163, 0.5, -227)
panel.BackgroundColor3 = C.panel
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 18)

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = C.purple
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
header.Size = UDim2.new(1, 0, 0, 49)
header.BackgroundTransparency = 1
header.Parent = panel

label(header, "SZU", UDim2.fromOffset(82, 37), UDim2.fromOffset(15, 5), C.white, 25)

local badge = Instance.new("Frame")
badge.Size = UDim2.fromOffset(22, 22)
badge.Position = UDim2.fromOffset(91, 12)
badge.BackgroundColor3 = Color3.fromRGB(40, 125, 255)
badge.BorderSizePixel = 0
badge.Parent = header
Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
label(badge, "✓", UDim2.fromScale(1, 1), UDim2.fromOffset(0, -1), Color3.new(1, 1, 1), 15)

local mini = Instance.new("TextButton")
mini.Size = UDim2.fromOffset(32, 30)
mini.Position = UDim2.new(1, -43, 0, 8)
mini.BackgroundColor3 = C.button
mini.Text = "—"
mini.TextColor3 = C.white
mini.Font = Enum.Font.GothamBold
mini.TextSize = 18
mini.Parent = header
Instance.new("UICorner", mini).CornerRadius = UDim.new(0, 9)

label(panel, "VALKYRIE DIVINE • AVATAR VISUAL HUB • V14",
    UDim2.new(1, -20, 0, 18), UDim2.fromOffset(10, 49), C.bright, 10)

local status = label(panel, "Ready • scroll to explore features",
    UDim2.new(1, -24, 0, 25), UDim2.fromOffset(12, 70), Color3.fromRGB(160, 235, 190), 10)
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Left

local scroll = Instance.new("ScrollingFrame")
scroll.Name = "FeatureScroll"
scroll.Position = UDim2.fromOffset(10, 101)
scroll.Size = UDim2.new(1, -20, 1, -134)
scroll.BackgroundColor3 = C.inner
scroll.BackgroundTransparency = 0.08
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 5
scroll.ScrollBarImageColor3 = C.purple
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
    UDim2.new(1, -10, 0, 16), UDim2.new(0, 5, 1, -20), Color3.fromRGB(175, 155, 210), 9)

local active = {
    Headless = false, Korblox = false, Dominus = false,
    Valkyrie = false, Money = false, Lightning = false, Tag = true,
}

local savedParts, savedDecals = {}, {}
local auraConnection, auraFolder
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
            if savedDecals[obj] == nil then savedDecals[obj] = obj.Transparency end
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
    bb.StudsOffset = Vector3.new(0, 2.7, 0)
    bb.MaxDistance = 120
    bb.Parent = char

    local txt = label(bb, "SZU", UDim2.fromOffset(112, 40), UDim2.fromOffset(0, 0), C.bright, 29)
    txt.TextXAlignment = Enum.TextXAlignment.Right
    txt.TextStrokeTransparency = 0.2

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(23, 23)
    dot.Position = UDim2.fromOffset(119, 8)
    dot.BackgroundColor3 = Color3.fromRGB(40, 125, 255)
    dot.BorderSizePixel = 0
    dot.Parent = bb
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    label(dot, "✓", UDim2.fromScale(1, 1), UDim2.fromOffset(0, -1), Color3.new(1, 1, 1), 16)
end

local function attach(folder, head, name, size, color, material, offset, shape, rotation, transparency)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Color = color
    part.Material = material or Enum.Material.Metal
    part.Transparency = transparency or 0
    part.CFrame = head.CFrame * offset * (rotation or CFrame.new())
    part.Anchored = false
    part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
    part.Massless = true
    part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    if shape then part.Shape = shape end
    part.Parent = folder

    local weld = Instance.new("WeldConstraint")
    weld.Part0, weld.Part1 = head, part
    weld.Parent = part
    return part
end

local function feather(folder, head, name, x, y, z, length, angle, color, width)
    local part = Instance.new("WedgePart")
    part.Name = name
    part.Size = Vector3.new(width or 0.22, length, 0.16)
    part.Color = color
    part.Material = Enum.Material.Metal
    part.Transparency = 0.03
    part.Anchored = false
    part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
    part.Massless = true
    part.CFrame = head.CFrame * CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.rad(angle))
    part.Parent = folder

    local weld = Instance.new("WeldConstraint")
    weld.Part0, weld.Part1 = head, part
    weld.Parent = part
    return part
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
        attach(folder, head, "CrownShell", Vector3.new(1.45, .34, 1.12),
            Color3.fromRGB(22, 25, 43), Enum.Material.Metal, CFrame.new(0, .43, 0))
        attach(folder, head, "FrontRim", Vector3.new(1.30, .12, .16),
            C.silver, Enum.Material.Metal, CFrame.new(0, .24, -.52))
        attach(folder, head, "VisorGlow", Vector3.new(1.05, .07, .08),
            C.purple, Enum.Material.Neon, CFrame.new(0, .13, -.58))
        attach(folder, head, "CenterGem", Vector3.new(.28, .30, .18),
            C.bright, Enum.Material.Neon, CFrame.new(0, .48, -.58), Enum.PartType.Ball)
        for _, side in ipairs({-1, 1}) do
            attach(folder, head, "SideGuard", Vector3.new(.18, .55, .28),
                C.silver, Enum.Material.Metal, CFrame.new(side * .66, .03, -.12),
                nil, CFrame.Angles(0, 0, math.rad(side * 18)))
            attach(folder, head, "DominusHorn", Vector3.new(.20, .88, .20),
                Color3.fromRGB(28, 24, 48), Enum.Material.Metal, CFrame.new(side * .70, .55, .05),
                Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(side * -32)))
        end

    elseif style == "ValkyriePreview" then
        -- Layered winged helm: metallic brow, central jewel, swept feather fans,
        -- side ornaments, and a segmented halo behind the crown.
        local silver = Color3.fromRGB(220, 225, 245)
        local pale = Color3.fromRGB(248, 245, 255)
        local shadow = Color3.fromRGB(55, 45, 88)
        local violet = Color3.fromRGB(145, 75, 255)
        local ice = Color3.fromRGB(185, 205, 255)

        -- Main helmet and brow silhouette
        attach(folder, head, "ValkyrieCrownBase", Vector3.new(1.48, .27, 1.10),
            shadow, Enum.Material.Metal, CFrame.new(0, .39, 0))
        attach(folder, head, "SilverBrow", Vector3.new(1.42, .13, .18),
            silver, Enum.Material.Metal, CFrame.new(0, .28, -.53))
        attach(folder, head, "CenterDiadem", Vector3.new(.42, .25, .16),
            ice, Enum.Material.Metal, CFrame.new(0, .49, -.55))
        attach(folder, head, "ValkyrieGem", Vector3.new(.23, .30, .16),
            violet, Enum.Material.Neon, CFrame.new(0, .57, -.64), Enum.PartType.Ball)
        attach(folder, head, "CrestTip", Vector3.new(.13, .42, .13),
            pale, Enum.Material.Metal, CFrame.new(0, .78, -.43),
            Enum.PartType.Cylinder, CFrame.Angles(0, 0, 0))

        -- Layered feathers flare upward and outward on both sides.
        for _, side in ipairs({-1, 1}) do
            local s = side
            feather(folder, head, "InnerFeather_" .. s, s * .48, .67, .02, .78, s * -28, pale, .25)
            feather(folder, head, "MidFeather_" .. s, s * .68, .77, .04, 1.00, s * -48, silver, .25)
            feather(folder, head, "OuterFeather_" .. s, s * .87, .70, .06, .92, s * -66, ice, .23)
            feather(folder, head, "TopFeather_" .. s, s * .61, .99, .08, .72, s * -38, pale, .19)
            feather(folder, head, "LowerFeather_" .. s, s * .79, .43, -.02, .58, s * -78, silver, .20)

            attach(folder, head, "TempleGuard_" .. s, Vector3.new(.18, .48, .20),
                shadow, Enum.Material.Metal, CFrame.new(s * .66, .02, -.30),
                nil, CFrame.Angles(0, 0, math.rad(s * 12)))
            attach(folder, head, "SideGem_" .. s, Vector3.new(.17, .22, .13),
                violet, Enum.Material.Neon, CFrame.new(s * .66, .48, -.47), Enum.PartType.Ball)
            attach(folder, head, "WingRivet_" .. s, Vector3.new(.12, .12, .12),
                pale, Enum.Material.Neon, CFrame.new(s * .48, .60, -.49), Enum.PartType.Ball)
        end

        -- Small rear halo made from individual welded segments.
        for i = 1, 12 do
            local a = (i / 12) * math.pi * 2
            local x, y = math.cos(a) * .57, .60 + math.sin(a) * .57
            attach(folder, head, "HaloSegment_" .. i, Vector3.new(.12, .12, .12),
                violet, Enum.Material.Neon, CFrame.new(x, y, .42), Enum.PartType.Ball)
        end

        local crownGlow = Instance.new("Highlight")
        crownGlow.Name = "ValkyrieGlow"
        crownGlow.Adornee = folder
        crownGlow.FillColor = violet
        crownGlow.OutlineColor = C.bright
        crownGlow.FillTransparency = 0.88
        crownGlow.OutlineTransparency = 0.22
        crownGlow.Parent = folder
    end
end

local function stopAura()
    if auraConnection then
        auraConnection:Disconnect()
        auraConnection = nil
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
        glow.Name = "MoneyBodyGlow"
        glow.Adornee = char
        glow.FillColor = C.green
        glow.OutlineColor = Color3.fromRGB(190, 255, 205)
        glow.FillTransparency = .58
        glow.OutlineTransparency = .12
        glow.Parent = auraFolder

        local light = Instance.new("PointLight")
        light.Color = C.green
        light.Brightness = 1.4
        light.Range = 12
        light.Parent = root
        table.insert(auraItems, {light = light, glow = glow})
    else
        for arc = 1, 4 do
            local segments = {}
            for seg = 1, 5 do
                local part = Instance.new("Part")
                part.Name = "SZU_LightningSegment"
                part.Anchored = true
                part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
                part.Material = Enum.Material.Neon
                part.Color = (arc % 2 == 0) and C.bright or C.purple
                part.Transparency = .12
                part.Size = Vector3.new(.05, .5, .05)
                part.Parent = auraFolder
                table.insert(segments, part)
            end
            table.insert(auraItems, {segments = segments, arc = arc})
        end

        local glow = Instance.new("Highlight")
        glow.Name = "LightningBodyGlow"
        glow.Adornee = char
        glow.FillColor = C.purple
        glow.OutlineColor = C.bright
        glow.FillTransparency = .92
        glow.OutlineTransparency = .24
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
                item.light.Brightness = 1.0 + (math.sin(t * 3) + 1) * .55
                item.glow.FillTransparency = .50 + (math.sin(t * 3) + 1) * .07
            elseif item.segments then
                local baseAngle = t * 1.8 + item.arc * math.pi / 2
                local points = {}
                for n = 1, 6 do
                    local a = baseAngle + (n - 1) * .20
                    local radius = .95 + ((n % 2) * .16)
                    points[n] = root.Position + Vector3.new(
                        math.cos(a) * radius,
                        -.65 + (n - 1) * .31 + math.sin(t * 5 + item.arc + n) * .12,
                        math.sin(a) * radius
                    )
                end
                for n, part in ipairs(item.segments) do
                    local a, b = points[n], points[n + 1]
                    local delta = b - a
                    part.Size = Vector3.new(.045, delta.Magnitude, .045)
                    part.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(math.pi / 2, 0, 0)
                    part.Transparency = .08 + math.abs(math.sin(t * 12 + item.arc + n)) * .38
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
            if obj and obj.Parent then obj.LocalTransparencyModifier = value end
        end
        for obj, value in pairs(savedDecals) do
            if obj and obj.Parent then obj.Transparency = value end
        end
        for _, name in ipairs({"SZU_DominusPreview", "SZU_ValkyriePreview", "SZU_NameTag"}) do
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
        setHidden(char:FindFirstChild("LeftLowerLeg") or char:FindFirstChild("Left Leg"), active.Korblox)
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
    button.Size = UDim2.new(1, -2, 0, 39)
    button.BackgroundColor3 = C.button
    button.TextColor3 = C.white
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

addButton("HEADLESS STYLE  •  TOGGLE", function() toggleBody("Headless") end)
addButton("KORBLOX STYLE  •  TOGGLE", function() toggleBody("Korblox") end)
addButton("DOMINUS PREMIUM PREVIEW", function() toggleWear("Dominus") end)
addButton("👑 VALKYRIE DIVINE EDITION", function() toggleWear("Valkyrie") end)
addButton("💸 MONEY BODY GLOW  •  TOGGLE", function() makeAura("Money", not active.Money) end)
addButton("⚡ DIVINE LIGHTNING AURA  •  TOGGLE", function() makeAura("Lightning", not active.Lightning) end)
addButton("SZU VERIFIED NAME TAG  •  TOGGLE", toggleTag)
addButton("RESET ALL VISUALS", resetVisuals)

local minimized = false
mini.Activated:Connect(function()
    minimized = not minimized
    scroll.Visible = not minimized
    for _, obj in ipairs(panel:GetChildren()) do
        if obj:IsA("TextLabel") and obj.Text == "VALKYRIE DIVINE • AVATAR VISUAL HUB • V14" then
            obj.Visible = not minimized
        elseif obj == status then
            obj.Visible = not minimized
        end
    end
    panel.Size = minimized and UDim2.fromOffset(326, 49) or UDim2.fromOffset(326, 454)
    mini.Text = minimized and "+" or "—"
end)

local dragging, dragStart, startPos = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

player.CharacterAdded:Connect(function(char)
    stopAura()
    task.defer(function() applyAllToCharacter(char) end)
end)

if player.Character then
    task.defer(function() applyAllToCharacter(player.Character) end)
end

gui.Destroying:Connect(stopAura)
