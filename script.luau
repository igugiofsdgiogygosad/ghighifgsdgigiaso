local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/QM80/APEX-UI-LIB/refs/heads/main/main/src/uilibrary.luau"))()

local Window = Library:Window({
    FadeTime = 0.3,
    UITitle = ".ss",
})

-- WATERMARK --

local fps = 0
local ping = 0
local frameCount = 0
local lastUpdate = tick()
local plr = game:GetService("Players").LocalPlayer
local timeds = os.date("%I:%M:%S %p %Z")

local Watermark = Library:Watermark("0 FPS | 0 ms")
local KeybindList = Library:KeybindList()

game:GetService("RunService").RenderStepped:Connect(function()
    frameCount += 1
    local now = tick()
    if now - lastUpdate >= 0.5 then
        fps = frameCount
        frameCount = 0
        lastUpdate = now
        timeds = os.date("%I:%M:%S %p %Z")
        ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
        Watermark:SetText(fps .. " FPS | " .. ping .. " ms | " .. timeds .. " | " .. plr.Name .. " ( " .. plr.UserId .. " )")
    end
end)

-- CHAMS GLOBALS --

_G.CHAMS = {
    Enabled    = false,
    TeamCheck  = false,
    FillColor  = Color3.fromRGB(255, 0, 0),
    OutlineColor = Color3.fromRGB(255, 255, 255),
    FillTransparency    = 0.5,
    OutlineTransparency = 0,
}

-- ESP GLOBALS --

_G.ESP = {
    TeamCheck        = false,
    Enabled          = false,
    ShowBoxes        = false,
    ShowNames        = false,
    ShowTracers      = false,
    ShowBoxOutline   = false,
    ShowHealth       = false,
    ShowHealthText   = false,
    ShowFill         = false,
    ShowCircle       = false,
    ShowCircleOutline = false,
    ShowLine         = false,
    ShowDistance     = false,
    MaxDistance      = 1000,

    HealthColorMode = "custom",
    HealthColorFunction = function(healthPercent)
        if healthPercent > 0.7 then
            return Color3.fromRGB(0, 255, 0)
        elseif healthPercent > 0.3 then
            return Color3.fromRGB(255, 165, 0)
        else
            return Color3.fromRGB(255, 0, 0)
        end
    end
}

_G.ESP.Color = Color3.fromRGB(255, 255, 255)

-- CHAMS FUNCTION --

local function initChams()
    local Players   = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local LocalPlayer = Players.LocalPlayer

    local ChamsObjects = {}

    local function removeChams(player)
        if ChamsObjects[player.Name] then
            ChamsObjects[player.Name]:Destroy()
            ChamsObjects[player.Name] = nil
        end
    end

    local function applyChams(player)
        local character = player.Character
        if not character then return end

        local hl = ChamsObjects[player.Name]
        if not hl then
            hl = Instance.new("Highlight")
            hl.Name = "Chams_" .. player.Name
            hl.Adornee = character
            hl.Parent  = character
            ChamsObjects[player.Name] = hl
        end

        hl.FillColor            = _G.CHAMS.FillColor
        hl.OutlineColor         = _G.CHAMS.OutlineColor
        hl.FillTransparency     = _G.CHAMS.FillTransparency
        hl.OutlineTransparency  = _G.CHAMS.OutlineTransparency
        hl.DepthMode            = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Enabled              = true
    end

    RunService.Heartbeat:Connect(function()
        for _, player in ipairs(Players:GetPlayers()) do
            if player == LocalPlayer then continue end

            local character = player.Character
            local humanoid  = character and character:FindFirstChildOfClass("Humanoid")
            local alive     = humanoid and humanoid.Health > 0

            local sameTeam = _G.CHAMS.TeamCheck
                and player.Team ~= nil
                and player.Team == LocalPlayer.Team

            if _G.CHAMS.Enabled and alive and not sameTeam then
                applyChams(player)
                local hl = ChamsObjects[player.Name]
                if hl then
                    hl.FillColor           = _G.CHAMS.FillColor
                    hl.OutlineColor        = _G.CHAMS.OutlineColor
                    hl.FillTransparency    = _G.CHAMS.FillTransparency
                    hl.OutlineTransparency = _G.CHAMS.OutlineTransparency
                    hl.Enabled             = true
                end
            else
                local hl = ChamsObjects[player.Name]
                if hl then hl.Enabled = false end
            end
        end
    end)

    Players.PlayerRemoving:Connect(removeChams)

    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function()
            if ChamsObjects[player.Name] then
                ChamsObjects[player.Name]:Destroy()
                ChamsObjects[player.Name] = nil
            end
        end)
    end)

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            player.CharacterAdded:Connect(function()
                if ChamsObjects[player.Name] then
                    ChamsObjects[player.Name]:Destroy()
                    ChamsObjects[player.Name] = nil
                end
            end)
        end
    end
end

initChams()

-- ESP FUNCTION --

local function initESP()
    local Players     = game:GetService("Players")
    local RunService  = game:GetService("RunService")
    local Camera      = workspace.CurrentCamera
    local LocalPlayer = Players.LocalPlayer
    local ESPObjects  = {}

    local function newDrawing(type, props)
        local obj = Drawing.new(type)
        for k, v in pairs(props) do obj[k] = v end
        return obj
    end

    local function createESPElements()
        return {
            BoxOutline       = newDrawing("Square", {Visible = false, Thickness = 2, Filled = false, Color = Color3.new(0,0,0)}),
            Box              = newDrawing("Square", {Visible = false, Thickness = 1, Filled = false, Color = Color3.new(1,1,1)}),
            Fill             = newDrawing("Square", {Visible = false, Thickness = 2, Filled = true,  Color = Color3.new(1,1,1)}),
            Name             = newDrawing("Text",   {Visible = false, Center = true, Outline = true, Size = 16, Font = 2, Color = Color3.new(1,1,1)}),
            Tracer           = newDrawing("Line",   {Visible = false, Thickness = 1, Color = Color3.new(1,1,1)}),
            HealthBarText    = newDrawing("Text",   {Visible = false, Center = true, Outline = true, Size = 14, Font = 2, Color = Color3.new(1,1,1)}),
            DistanceText     = newDrawing("Text",   {Visible = false, Center = true, Outline = true, Size = 14, Font = 2, Color = Color3.new(1,1,1)}),
            HealthBarOutline = newDrawing("Line",   {Visible = false, Thickness = 4, Color = Color3.new(0,0,0)}),
            HealthBar        = newDrawing("Line",   {Visible = false, Thickness = 2, Color = Color3.new(0,1,0)}),
            CircleOutline    = newDrawing("Circle", {Visible = false, Thickness = 2, Color = Color3.new(0,0,0), Radius = 4}),
            Circle           = newDrawing("Circle", {Visible = false, Thickness = 1, Color = Color3.new(1,1,1), Radius = 4}),
            Line             = newDrawing("Line",   {Visible = false, Thickness = 1, Color = Color3.new(1,1,1)}),
            Skeleton = {
                Head          = newDrawing("Line", {Visible = false, Thickness = 1, Color = Color3.new(1,1,1)}),
                Neck          = newDrawing("Line", {Visible = false, Thickness = 1, Color = Color3.new(1,1,1)}),
                UpperSpine    = newDrawing("Line", {Visible = false, Thickness = 1, Color = Color3.new(1,1,1)}),
                LeftShoulder  = newDrawing("Line", {Visible = false, Thickness = 1, Color = Color3.new(1,1,1)}),
                LeftLowerArm  = newDrawing("Line", {Visible = false, Thickness = 1, Color = Color3.new(1,1,1)}),
                RightShoulder = newDrawing("Line", {Visible = false, Thickness = 1, Color = Color3.new(1,1,1)}),
                RightLowerArm = newDrawing("Line", {Visible = false, Thickness = 1, Color = Color3.new(1,1,1)}),
                LeftHip       = newDrawing("Line", {Visible = false, Thickness = 1, Color = Color3.new(1,1,1)}),
                LeftLowerLeg  = newDrawing("Line", {Visible = false, Thickness = 1, Color = Color3.new(1,1,1)}),
                RightHip      = newDrawing("Line", {Visible = false, Thickness = 1, Color = Color3.new(1,1,1)}),
                RightLowerLeg = newDrawing("Line", {Visible = false, Thickness = 1, Color = Color3.new(1,1,1)}),
            }
        }
    end

    local function getBoxScreenPoints(cframe, size)
        local half = size / 2
        local points = {}
        local visible = true
        for x = -1,1,2 do
            for y = -1,1,2 do
                for z = -1,1,2 do
                    local corner = cframe * Vector3.new(half.X*x, half.Y*y, half.Z*z)
                    local screenPos, onScreen = Camera:WorldToViewportPoint(corner)
                    if not onScreen then visible = false end
                    table.insert(points, Vector2.new(screenPos.X, screenPos.Y))
                end
            end
        end
        return points, visible
    end

    local function hideAll(data)
        data.Fill.Visible            = false
        data.Box.Visible             = false
        data.BoxOutline.Visible      = false
        data.Name.Visible            = false
        data.Tracer.Visible          = false
        data.HealthBarText.Visible   = false
        data.DistanceText.Visible    = false
        data.HealthBar.Visible       = false
        data.HealthBarOutline.Visible = false
        data.Circle.Visible          = false
        data.CircleOutline.Visible   = false
        data.Line.Visible            = false
        for _, line in pairs(data.Skeleton) do
            line.Visible = false
        end
    end

    RunService.RenderStepped:Connect(function()
        if not _G.ESP.Enabled then
            for _, data in pairs(ESPObjects) do hideAll(data) end
            return
        end

        local baseColor    = _G.ESP.Color
        local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)

        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local character = player.Character
                local humanoid  = character and character:FindFirstChildOfClass("Humanoid")
                if character and humanoid and humanoid.Health > 0 then

                    local rootPart = character:FindFirstChild("HumanoidRootPart")
                    if not rootPart then
                        if ESPObjects[player.Name] then hideAll(ESPObjects[player.Name]) end
                        continue
                    end

                    local distance = (rootPart.Position - Camera.CFrame.Position).Magnitude
                    if distance > _G.ESP.MaxDistance then
                        if ESPObjects[player.Name] then hideAll(ESPObjects[player.Name]) end
                        continue
                    end

                    local success, cframe, size = pcall(character.GetBoundingBox, character)
                    if success and cframe and size then
                        local points, visible = getBoxScreenPoints(cframe, size)
                        if not visible then
                            if ESPObjects[player.Name] then hideAll(ESPObjects[player.Name]) end
                        else
                            local data = ESPObjects[player.Name] or createESPElements()
                            ESPObjects[player.Name] = data

                            local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
                            for _, pt in ipairs(points) do
                                minX = math.min(minX, pt.X)
                                minY = math.min(minY, pt.Y)
                                maxX = math.max(maxX, pt.X)
                                maxY = math.max(maxY, pt.Y)
                            end

                            local boxWidth  = maxX - minX
                            local boxHeight = maxY - minY
                            local slimWidth = boxWidth * 0.7
                            local slimX     = minX + (boxWidth - slimWidth) / 2
                            local healthRatio = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)

                            -- Skeleton
                            if _G.ESP.ShowLine then
                                local function getScreen(partName)
                                    local part = character:FindFirstChild(partName)
                                    if not part then return nil end
                                    local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
                                    if not onScreen then return nil end
                                    return Vector2.new(pos.X, pos.Y)
                                end
                                local function drawBone(line, fromName, toName)
                                    local a = getScreen(fromName)
                                    local b = getScreen(toName)
                                    if a and b then
                                        line.From = a; line.To = b
                                        line.Color = baseColor; line.Visible = true
                                    else
                                        line.Visible = false
                                    end
                                end
                                local s = data.Skeleton
                                local isR15 = character:FindFirstChild("UpperTorso") ~= nil
                                if isR15 then
                                    drawBone(s.Head,          "Head",          "UpperTorso")
                                    drawBone(s.UpperSpine,    "UpperTorso",    "LowerTorso")
                                    drawBone(s.LeftShoulder,  "UpperTorso",    "LeftUpperArm")
                                    drawBone(s.LeftLowerArm,  "LeftUpperArm",  "LeftLowerArm")
                                    drawBone(s.RightShoulder, "UpperTorso",    "RightUpperArm")
                                    drawBone(s.RightLowerArm, "RightUpperArm", "RightLowerArm")
                                    drawBone(s.LeftHip,       "LowerTorso",    "LeftUpperLeg")
                                    drawBone(s.LeftLowerLeg,  "LeftUpperLeg",  "LeftLowerLeg")
                                    drawBone(s.RightHip,      "LowerTorso",    "RightUpperLeg")
                                    drawBone(s.RightLowerLeg, "RightUpperLeg", "RightLowerLeg")
                                else
                                    drawBone(s.Head,          "Head",             "Torso")
                                    drawBone(s.UpperSpine,    "Torso",            "HumanoidRootPart")
                                    drawBone(s.LeftShoulder,  "Torso",            "Left Arm")
                                    drawBone(s.LeftLowerArm,  "Left Arm",         "Left Hand")
                                    drawBone(s.RightShoulder, "Torso",            "Right Arm")
                                    drawBone(s.RightLowerArm, "Right Arm",        "Right Hand")
                                    drawBone(s.LeftHip,       "HumanoidRootPart", "Left Leg")
                                    drawBone(s.LeftLowerLeg,  "Left Leg",         "Left Foot")
                                    drawBone(s.RightHip,      "HumanoidRootPart", "Right Leg")
                                    drawBone(s.RightLowerLeg, "Right Leg",        "Right Foot")
                                end
                            else
                                for _, line in pairs(data.Skeleton) do line.Visible = false end
                            end

                            if _G.ESP.TeamCheck and player.Team ~= nil and player.Team == LocalPlayer.Team then
                                hideAll(data)
                            else
                                if _G.ESP.ShowBoxes then
                                    data.Box.Visible  = true
                                    data.Box.Position = Vector2.new(slimX, minY)
                                    data.Box.Size     = Vector2.new(slimWidth, boxHeight)
                                    data.Box.Color    = baseColor
                                else data.Box.Visible = false end

                                if _G.ESP.ShowBoxOutline then
                                    data.BoxOutline.Visible  = true
                                    data.BoxOutline.Position = Vector2.new(slimX, minY)
                                    data.BoxOutline.Size     = Vector2.new(slimWidth, boxHeight)
                                    data.BoxOutline.Color    = Color3.new(0,0,0)
                                else data.BoxOutline.Visible = false end

                                if _G.ESP.ShowFill then
                                    data.Fill.Visible       = true
                                    data.Fill.Position      = Vector2.new(slimX, minY)
                                    data.Fill.Size          = Vector2.new(slimWidth, boxHeight)
                                    data.Fill.Color         = baseColor
                                    data.Fill.Transparency  = 0.5
                                else data.Fill.Visible = false end

                                if _G.ESP.ShowCircle then
                                    local head = character:FindFirstChild("Head")
                                    if head then
                                        local headPos, headOnScreen = Camera:WorldToViewportPoint(head.Position)
                                        if headOnScreen then
                                            data.Circle.Visible  = true
                                            data.Circle.Position = Vector2.new(headPos.X, headPos.Y)
                                            data.Circle.Radius   = math.clamp(1000 / headPos.Z, 5, 30)
                                            data.Circle.Color    = baseColor
                                        else data.Circle.Visible = false end
                                    end
                                else data.Circle.Visible = false end

                                if _G.ESP.ShowCircleOutline then
                                    local head = character:FindFirstChild("Head")
                                    if head then
                                        local headPos, headOnScreen = Camera:WorldToViewportPoint(head.Position)
                                        if headOnScreen then
                                            data.CircleOutline.Visible  = true
                                            data.CircleOutline.Position = Vector2.new(headPos.X, headPos.Y)
                                            data.CircleOutline.Radius   = math.clamp(1000 / headPos.Z, 5, 30)
                                            data.CircleOutline.Color    = Color3.new(0,0,0)
                                        else data.CircleOutline.Visible = false end
                                    end
                                else data.CircleOutline.Visible = false end

                                if _G.ESP.ShowNames then
                                    data.Name.Visible  = true
                                    data.Name.Text     = player.Name
                                    data.Name.Position = Vector2.new(slimX + slimWidth/2, minY - 20)
                                    data.Name.Color    = baseColor
                                else data.Name.Visible = false end

                                if _G.ESP.ShowTracers then
                                    data.Tracer.Visible = true
                                    data.Tracer.From    = screenCenter
                                    data.Tracer.To      = Vector2.new(slimX + slimWidth/2, maxY)
                                    data.Tracer.Color   = baseColor
                                else data.Tracer.Visible = false end

                                if _G.ESP.ShowHealthText then
                                    data.HealthBarText.Visible  = true
                                    data.HealthBarText.Text     = math.floor(humanoid.Health) .. " HP"
                                    data.HealthBarText.Position = Vector2.new(slimX + slimWidth/2, maxY + 5)
                                    data.HealthBarText.Color    = baseColor
                                else data.HealthBarText.Visible = false end

                                if _G.ESP.ShowDistance then
                                    local distY = _G.ESP.ShowNames and (minY - 35) or (minY - 20)
                                    data.DistanceText.Visible  = true
                                    data.DistanceText.Text     = math.floor(distance) .. " studs"
                                    data.DistanceText.Position = Vector2.new(slimX + slimWidth / 2, distY)
                                    data.DistanceText.Color    = baseColor
                                else data.DistanceText.Visible = false end

                                if _G.ESP.ShowHealth then
                                    local barHeight = boxHeight * healthRatio
                                    data.HealthBar.Visible        = true
                                    data.HealthBarOutline.Visible = true
                                    if _G.ESP.HealthColorMode == "custom" and _G.ESP.HealthColorFunction then
                                        data.HealthBar.Color = _G.ESP.HealthColorFunction(healthRatio)
                                    else
                                        data.HealthBar.Color = baseColor
                                    end
                                    data.HealthBarOutline.Color = Color3.new(0,0,0)
                                    data.HealthBar.From         = Vector2.new(slimX - 6, maxY)
                                    data.HealthBar.To           = Vector2.new(slimX - 6, maxY - barHeight)
                                    data.HealthBarOutline.From  = Vector2.new(slimX - 6, maxY)
                                    data.HealthBarOutline.To    = Vector2.new(slimX - 6, maxY - barHeight)
                                else
                                    data.HealthBar.Visible        = false
                                    data.HealthBarOutline.Visible = false
                                end
                            end
                        end
                    end
                else
                    if ESPObjects[player.Name] then hideAll(ESPObjects[player.Name]) end
                end
            end
        end
    end)

    Players.PlayerRemoving:Connect(function(player)
        if ESPObjects[player.Name] then
            for _, obj in pairs(ESPObjects[player.Name]) do
                if typeof(obj) == "table" then
                    for _, line in pairs(obj) do line:Remove() end
                else
                    obj:Remove()
                end
            end
            ESPObjects[player.Name] = nil
        end
    end)
end

initESP()

-- PAGES --

do
    -- COMBAT PAGE --
    local CombatPage = Window:Page({ Name = "Combat", SubPages = true })

    -- VISUALS PAGE --
    local VisualsPage = Window:Page({ Name = "Visuals", SubPages = true })
    local ESPSubPage  = VisualsPage:SubPage({ Name = "ESP", Columns = 2 })
    local FovSubPage  = VisualsPage:SubPage({ Name = "FOV", Columns = 2 })

    -- ── ESP SECTION (left column) ──────────────────────────────────────────
    local ESPSection = ESPSubPage:Section({ Name = "ESP Settings", Side = 1 })

    local ESPToggle = ESPSection:Toggle({
        Name = "Enable ESP",
        Flag = "ESPEnabled",
        Default = false,
        Callback = function(value) _G.ESP.Enabled = value end,
    })

    ESPToggle:Colorpicker({
        Name = "ESP Color",
        Flag = "ESPColor",
        Default = Color3.fromRGB(255, 255, 255),
        Alpha = 0,
        Callback = function(value) _G.ESP.Color = value end,
    })

    ESPSection:Slider({
        Name = "Distance",
        Flag = "Distance",
        Min = 0,
        Max = 10000,
        Default = 1000,
        Decimals = 1,
        Suffix = "studs",
        Callback = function(Value) _G.ESP.MaxDistance = Value end,
    })

    ESPSection:Toggle({
        Name = "Team Check",
        Flag = "ESPTeamCheck",
        Default = false,
        Callback = function(value) _G.ESP.TeamCheck = value end,
    })

    ESPSection:Toggle({
        Name = "Boxes",
        Flag = "ESPBoxes",
        Default = false,
        Callback = function(value) _G.ESP.ShowBoxes = value end,
    })

    ESPSection:Toggle({
        Name = "Box Outline",
        Flag = "ESPBoxOutline",
        Default = false,
        Callback = function(value) _G.ESP.ShowBoxOutline = value end,
    })

    ESPSection:Toggle({
        Name = "Fill",
        Flag = "ESPFill",
        Default = false,
        Callback = function(value) _G.ESP.ShowFill = value end,
    })

    ESPSection:Toggle({
        Name = "Names",
        Flag = "ESPNames",
        Default = false,
        Callback = function(value) _G.ESP.ShowNames = value end,
    })

    ESPSection:Toggle({
        Name = "Tracers",
        Flag = "ESPTracers",
        Default = false,
        Callback = function(value) _G.ESP.ShowTracers = value end,
    })

    ESPSection:Toggle({
        Name = "Health Bar",
        Flag = "ESPHealthBar",
        Default = false,
        Callback = function(value) _G.ESP.ShowHealth = value end,
    })

    ESPSection:Toggle({
        Name = "Health Bar Text",
        Flag = "ESPHealthText",
        Default = false,
        Callback = function(value) _G.ESP.ShowHealthText = value end,
    })

    ESPSection:Toggle({
        Name = "Distance Text",
        Flag = "ESPDistanceText",
        Default = false,
        Callback = function(value) _G.ESP.ShowDistance = value end,
    })

    ESPSection:Toggle({
        Name = "Skeleton",
        Flag = "ESPSkeleton",
        Default = false,
        Callback = function(value) _G.ESP.ShowLine = value end,
    })

    ESPSection:Toggle({
        Name = "Head Circle",
        Flag = "ESPHeadCircle",
        Default = false,
        Callback = function(value) _G.ESP.ShowCircle = value end,
    })

    ESPSection:Toggle({
        Name = "Circle Outline",
        Flag = "ESPCircleOutline",
        Default = false,
        Callback = function(value) _G.ESP.ShowCircleOutline = value end,
    })

    -- ── CHAMS SECTION (right column) ──────────────────────────────────────
    local ChamsSection = ESPSubPage:Section({ Name = "Chams Settings", Side = 2 })

    local ChamsToggle = ChamsSection:Toggle({
        Name = "Enable Chams",
        Flag = "ChamsEnabled",
        Default = false,
        Callback = function(value) _G.CHAMS.Enabled = value end,
    })

    -- Fill color picker attached to the enable toggle
    ChamsToggle:Colorpicker({
        Name = "Fill Color",
        Flag = "ChamsFillColor",
        Default = Color3.fromRGB(255, 0, 0),
        Alpha = 0,
        Callback = function(value) _G.CHAMS.FillColor = value end,
    })

    local ChamsOutlineToggle = ChamsSection:Toggle({
        Name = "Show Outline",
        Flag = "ChamsOutlineEnabled",
        Default = true,
        Callback = function(value)
            _G.CHAMS.OutlineTransparency = value and 0 or 1
        end,
    })

    ChamsOutlineToggle:Colorpicker({
        Name = "Outline Color",
        Flag = "ChamsOutlineColor",
        Default = Color3.fromRGB(255, 255, 255),
        Alpha = 0,
        Callback = function(value) _G.CHAMS.OutlineColor = value end,
    })

    ChamsSection:Toggle({
        Name = "Team Check",
        Flag = "ChamsTeamCheck",
        Default = false,
        Callback = function(value) _G.CHAMS.TeamCheck = value end,
    })

    ChamsSection:Slider({
        Name = "Fill Transparency",
        Flag = "ChamsFillTransparency",
        Min = 0,
        Max = 1,
        Default = 0.5,
        Decimals = 0.01,
        Suffix = "",
        Callback = function(value) _G.CHAMS.FillTransparency = value end,
    })

    -- WORLD PAGE --
    local WorldPage = Window:Page({ Name = "World", SubPages = true })

    -- Lighting SubPage --
    local LightingSubPage = WorldPage:SubPage({ Name = "Lighting", Columns = 2 })
    local Lighting = game:GetService("Lighting")

    local LightingSection = LightingSubPage:Section({ Name = "Lighting", Side = 1 })

    local fullbrightEnabled   = false
    local originalAmbient     = Lighting.Ambient
    local originalBottom      = Lighting.ColorShift_Bottom
    local originalTop         = Lighting.ColorShift_Top
    local fullbrightConnection = nil

    LightingSection:Toggle({
        Name = "Fullbright",
        Flag = "Fullbright",
        Default = false,
        Callback = function(value)
            fullbrightEnabled = value
            if value then
                originalAmbient = Lighting.Ambient
                originalBottom  = Lighting.ColorShift_Bottom
                originalTop     = Lighting.ColorShift_Top
                Lighting.Ambient           = Color3.new(1,1,1)
                Lighting.ColorShift_Bottom = Color3.new(1,1,1)
                Lighting.ColorShift_Top    = Color3.new(1,1,1)
                fullbrightConnection = Lighting.LightingChanged:Connect(function()
                    if fullbrightEnabled then
                        Lighting.Ambient           = Color3.new(1,1,1)
                        Lighting.ColorShift_Bottom = Color3.new(1,1,1)
                        Lighting.ColorShift_Top    = Color3.new(1,1,1)
                    end
                end)
            else
                if fullbrightConnection then
                    fullbrightConnection:Disconnect()
                    fullbrightConnection = nil
                end
                Lighting.Ambient           = originalAmbient
                Lighting.ColorShift_Bottom = originalBottom
                Lighting.ColorShift_Top    = originalTop
            end
        end,
    })

    -- Ambience Section (right column) --
    local AmbienceSection = LightingSubPage:Section({ Name = "Ambience", Side = 2 })

    local ambient_color       = Color3.fromRGB(255, 255, 255)
    local originalAmbientColor = Lighting.Ambient
    local ambienceEnabled     = false

    local AmbientToggle = AmbienceSection:Toggle({
        Name = "Enable Ambient Color",
        Flag = "AmbientEnabled",
        Default = false,
        Callback = function(value)
            ambienceEnabled = value
            if value then
                Lighting.Ambient = ambient_color
            else
                Lighting.Ambient = originalAmbientColor
            end
        end,
    })

    AmbientToggle:Colorpicker({
        Name = "Ambient Color",
        Flag = "AmbientColor",
        Default = Color3.fromRGB(255, 255, 255),
        Alpha = 0,
        Callback = function(value)
            ambient_color = value
            if ambienceEnabled then Lighting.Ambient = ambient_color end
        end,
    })

    -- Fog SubPage --
    local FogSubPage = WorldPage:SubPage({ Name = "Fog", Columns = 2 })
    local FogSection = FogSubPage:Section({ Name = "Fog", Side = 1 })

    local fog = Lighting:FindFirstChildOfClass("Atmosphere")

    if not fog then
        local NoFogBtn = FogSection:Button()
        NoFogBtn:Add("No Atmosphere found", function() end)
    else
        local fog_density    = 0.3
        local originalDensity = fog.Density
        local fogConnection  = nil
        local fogEnabled     = false

        FogSection:Slider({
            Name = "Fog Density",
            Flag = "FogDensity",
            Min = 0,
            Max = 1,
            Default = 0.3,
            Decimals = 0.001,
            Suffix = "",
            Callback = function(value)
                fog_density = value
                if fogEnabled then fog.Density = fog_density end
            end,
        })

        FogSection:Toggle({
            Name = "Enable Fog",
            Flag = "FogEnabled",
            Default = false,
            Callback = function(value)
                fogEnabled = value
                if value then
                    fog.Density = fog_density
                    if fogConnection then fogConnection:Disconnect() end
                    fogConnection = fog:GetPropertyChangedSignal("Density"):Connect(function()
                        if fogEnabled and fog.Density ~= fog_density then
                            fog.Density = fog_density
                        end
                    end)
                else
                    if fogConnection then
                        fogConnection:Disconnect()
                        fogConnection = nil
                    end
                    fog.Density = originalDensity
                end
            end,
        })
    end

    local SettingsPage = Library:CreateSettingsPage(Window, Watermark, KeybindList)

    -- LOAD NOTIFICATION --
    local LoadTick = os.clock()
    Library:Notification("Loaded!", "Menu took " .. string.format("%.4f", os.clock() - LoadTick) .. " seconds to load", 5)
end
