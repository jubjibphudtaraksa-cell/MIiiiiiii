--[[
    QuickX Fisch Hub
    Uses HayateUI
    Local-player settings only. No remote calls, automated farming, or server-side edits.
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local library = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/hfejjkebr-oss/bnnn/refs/heads/main/HayateUI.lua"
))()

local window = library:CreateWindow({
    Name = "QuickX Fisch Hub",
    Subtitle = "Fishing Utility  •  QuickX",
})

-- Tabs
local fishingTab = window:CreateTab({
    Name = "Fishing",
    Sub = "Fishing information",
    Icon = "fish",
})

local playerTab = window:CreateTab({
    Name = "Player",
    Sub = "Movement settings",
    Icon = "user",
})

local visualTab = window:CreateTab({
    Name = "Visual",
    Sub = "Display settings",
    Icon = "eye",
})

local settingsTab = window:CreateTab({
    Name = "Settings",
    Sub = "Hub preferences",
    Icon = "settings",
})

-- Helpers
local function getCharacter()
    return LocalPlayer.Character
end

local function getHumanoid()
    local character = getCharacter()
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function getEquippedRod()
    local character = getCharacter()
    if not character then
        return nil
    end

    for _, item in ipairs(character:GetChildren()) do
        if item:IsA("Tool") then
            local values = item:FindFirstChild("values")
            if values then
                return item, values
            end
        end
    end

    return nil
end

local function getValue(values, name, fallback)
    local object = values and values:FindFirstChild(name)
    if object and object:IsA("ValueBase") then
        return object.Value
    end
    return fallback
end

-- Find the active fishing-reel controller exposed by the game's client module.
-- The controller is only modified locally; no server remotes are called.
local function getActiveReelController()
    if type(getgc) ~= "function" then
        return nil
    end

    local ok, objects = pcall(getgc, true)
    if not ok or type(objects) ~= "table" then
        return nil
    end

    for _, object in ipairs(objects) do
        if type(object) == "table"
            and object.type == "reel"
            and object.reel
            and object.reel.Parent
            and object.reel_playerbar
            and object._active_modifiers
            and type(object.AddModifier) == "function" then
            return object
        end
    end

    return nil
end

-- FISHING TAB
local rodSection = fishingTab:CreateSection({
    Name = "Rod Information",
    Side = "left",
    Icon = "fish",
})

local rodNameLabel = rodSection:AddLabel({
    Text = "Rod: Not equipped",
})

local rodStateLabel = rodSection:AddLabel({
    Text = "Fishing state: Waiting",
})

local rodPowerLabel = rodSection:AddLabel({
    Text = "Cast power: -",
})

local rodBiteLabel = rodSection:AddLabel({
    Text = "Fish bite: No",
})

local refreshSection = fishingTab:CreateSection({
    Name = "Fishing Tools",
    Side = "right",
    Icon = "wrench",
})

refreshSection:AddButton({
    Name = "Refresh Rod Information",
    Icon = "refresh-cw",
    Callback = function()
        local rod, values = getEquippedRod()

        if not rod then
            rodNameLabel:Set("Rod: Not equipped")
            rodStateLabel:Set("Fishing state: Waiting")
            rodPowerLabel:Set("Cast power: -")
            rodBiteLabel:Set("Fish bite: No")
            library.Notify({
                Title = "QuickX Fisch Hub",
                Text = "Equip a fishing rod first.",
                Duration = 3,
            })
            return
        end

        rodNameLabel:Set("Rod: " .. rod.Name)
        rodStateLabel:Set("Fishing state: " .. tostring(getValue(values, "state", "Unknown")))
        rodPowerLabel:Set("Cast power: " .. tostring(getValue(values, "power", "-")))
        rodBiteLabel:Set("Fish bite: " .. (getValue(values, "bite", false) and "Yes" or "No"))

        library.Notify({
            Title = "Fishing Information",
            Text = "Rod information refreshed.",
            Duration = 2,
        })
    end,
})

refreshSection:AddLabel({
    Text = "Information is read from your equipped rod.",
})

local fishingControls = fishingTab:CreateSection({
    Name = "Fishing Controls",
    Side = "left",
    Icon = "sliders-horizontal",
})

local progressBoost = 0
local fishingBarWidth = 70

fishingControls:AddSlider({
    Name = "Progress Speed Boost (%)",
    Min = 0,
    Max = 300,
    Value = progressBoost,
    Flag = "ProgressSpeedBoost",
    Callback = function(value)
        progressBoost = value
    end,
})

fishingControls:AddSlider({
    Name = "Fishing Bar Width (%)",
    Min = 30,
    Max = 100,
    Value = fishingBarWidth,
    Flag = "FishingBarWidth",
    Callback = function(value)
        fishingBarWidth = value
    end,
})

fishingControls:AddLabel({
    Text = "Changes apply while the fishing minigame is active.",
})

-- PLAYER TAB
local movement = playerTab:CreateSection({
    Name = "Movement",
    Side = "left",
    Icon = "footprints",
})

local defaultWalkSpeed = 16
local defaultJumpPower = 50

movement:AddSlider({
    Name = "Walk Speed",
    Min = 8,
    Max = 32,
    Value = defaultWalkSpeed,
    Flag = "WalkSpeed",
    Callback = function(value)
        local humanoid = getHumanoid()
        if humanoid then
            humanoid.WalkSpeed = value
        end
    end,
})

movement:AddButton({
    Name = "Reset Walk Speed",
    Icon = "rotate-ccw",
    Callback = function()
        local humanoid = getHumanoid()
        if humanoid then
            humanoid.WalkSpeed = defaultWalkSpeed
        end
    end,
})

movement:AddSlider({
    Name = "Jump Power",
    Min = 25,
    Max = 75,
    Value = defaultJumpPower,
    Flag = "JumpPower",
    Callback = function(value)
        local humanoid = getHumanoid()
        if humanoid then
            humanoid.UseJumpPower = true
            humanoid.JumpPower = value
        end
    end,
})

movement:AddButton({
    Name = "Reset Jump Power",
    Icon = "rotate-ccw",
    Callback = function()
        local humanoid = getHumanoid()
        if humanoid then
            humanoid.UseJumpPower = true
            humanoid.JumpPower = defaultJumpPower
        end
    end,
})

local movementInfo = playerTab:CreateSection({
    Name = "Information",
    Side = "right",
    Icon = "info",
})

movementInfo:AddLabel({
    Text = "Movement settings affect your local character.",
})

movementInfo:AddLabel({
    Text = "Some games may apply their own movement limits.",
})

-- VISUAL TAB
local cameraSection = visualTab:CreateSection({
    Name = "Camera",
    Side = "left",
    Icon = "camera",
})

cameraSection:AddSlider({
    Name = "Field of View",
    Min = 60,
    Max = 100,
    Value = 70,
    Flag = "CameraFOV",
    Callback = function(value)
        local camera = workspace.CurrentCamera
        if camera then
            camera.FieldOfView = value
        end
    end,
})

cameraSection:AddButton({
    Name = "Reset Field of View",
    Icon = "rotate-ccw",
    Callback = function()
        local camera = workspace.CurrentCamera
        if camera then
            camera.FieldOfView = 70
        end
    end,
})

local visualInfo = visualTab:CreateSection({
    Name = "Display Information",
    Side = "right",
    Icon = "info",
})

visualInfo:AddLabel({
    Text = "Camera changes are local and do not change other players' view.",
})

visualInfo:AddLabel({
    Text = "Fishing bar width is controlled from the Fishing tab.",
})

-- SETTINGS TAB
local interface = settingsTab:CreateSection({
    Name = "Interface",
    Side = "left",
    Icon = "palette",
})

interface:AddColorpicker({
    Name = "Accent Color",
    Value = Color3.fromRGB(70, 170, 255),
    Flag = "AccentColor",
    Callback = function(color)
        library.SetAccent(color)
    end,
})

interface:AddDropdown({
    Name = "Theme",
    List = { "default", "christmas", "newyear", "sakura", "halloween" },
    Value = "default",
    Flag = "Theme",
    Callback = function(theme)
        library.SetTheme(theme)
    end,
})

interface:AddDropdown({
    Name = "UI Size",
    List = { "0.8", "1", "1.2", "1.4" },
    Value = "1",
    Flag = "UISize",
    Callback = function(size)
        library.SetUISize(tonumber(size))
    end,
})

local config = settingsTab:CreateSection({
    Name = "Configuration",
    Side = "right",
    Icon = "folder",
})

config:AddButton({
    Name = "Save Settings",
    Icon = "save",
    Callback = function()
        library.SaveConfig("QuickXFisch")
        library.Notify({
            Title = "QuickX Fisch Hub",
            Text = "Settings saved.",
            Duration = 3,
        })
    end,
})

config:AddButton({
    Name = "Load Settings",
    Icon = "folder-open",
    Callback = function()
        library.LoadConfig("QuickXFisch")
        library.Notify({
            Title = "QuickX Fisch Hub",
            Text = "Settings loaded.",
            Duration = 3,
        })
    end,
})

config:AddButton({
    Name = "Unload Hub",
    Icon = "x",
    Callback = function()
        library.Unload()
    end,
})

-- Keep rod information current and apply local fishing-minigame settings.
local activeReelController = nil
local appliedProgressBoost = nil
local appliedBarWidth = nil

task.spawn(function()
    while task.wait(0.35) do
        if not LocalPlayer.Parent then
            break
        end

        local rod, values = getEquippedRod()

        if rod then
            rodNameLabel:Set("Rod: " .. rod.Name)
            rodStateLabel:Set("Fishing state: " .. tostring(getValue(values, "state", "Unknown")))
            rodPowerLabel:Set("Cast power: " .. tostring(getValue(values, "power", "-")))
            rodBiteLabel:Set("Fish bite: " .. (getValue(values, "bite", false) and "Yes" or "No"))
        else
            rodNameLabel:Set("Rod: Not equipped")
            rodStateLabel:Set("Fishing state: Waiting")
            rodPowerLabel:Set("Cast power: -")
            rodBiteLabel:Set("Fish bite: No")
        end

        local controller = getActiveReelController()
        if controller ~= activeReelController then
            activeReelController = controller
            appliedProgressBoost = nil
            appliedBarWidth = nil
        end

        if controller then
            if appliedProgressBoost ~= progressBoost then
                local previous = appliedProgressBoost or 0
                local difference = (progressBoost - previous) / 100
                controller:AddModifier("progressefficiency", "force_add", difference)
                appliedProgressBoost = progressBoost
            end

            if appliedBarWidth ~= fishingBarWidth then
                controller:AddModifier("barSize", "force", fishingBarWidth / 100)
                appliedBarWidth = fishingBarWidth
            end
        end
    end
end)

library.Notify({
    Title = "QuickX Fisch Hub",
    Text = "Hub loaded successfully.",
    Duration = 4,
})
