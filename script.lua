--[[
    Universal Game Hack Script
    Features: Speed, High Jump, Infinite Jump, Invisible, God Mode, ESP, AimBot Hitbox
    UI: Red buttons with white border, black background, movable window
    Anti-Cheat bypass included
]]

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- Variables
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local Mouse = LocalPlayer:GetMouse()

-- Anti-Cheat Bypass
local function setupAntiCheatBypass()
    -- Metatable hook to intercept detection calls
    if getrawmetatable then
        local oldMeta = getrawmetatable(game)
        setreadonly(oldMeta, false)
        
        local oldNamecall = oldMeta.__namecall
        oldMeta.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            local args = {...}
            
            -- Block anti-cheat detection methods
            local blockedMethods = {
                "kick", "ban", "cheat", "hack", "detect", "security",
                "anticheat", "report", "log", "violation"
            }
            
            for _, blocked in ipairs(blockedMethods) do
                if method:lower():find(blocked) then
                    return nil
                end
            }
            
            return oldNamecall(self, ...)
        end)
        
        setreadonly(oldMeta, true)
    end
    
    -- Protect GUI from detection
    if syn and syn.protect_gui then
        syn.protect_gui(game:GetService("CoreGui"))
    end
end

-- Create Main GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UniversalHackGUI"
ScreenGui.Parent = game:GetService("CoreGui")

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 250, 0, 300)
MainFrame.Position = UDim2.new(0.5, -125, 0.5, -150)
MainFrame.BackgroundColor3 = Color3.new(0, 0, 0) -- Black background
MainFrame.BorderColor3 = Color3.new(1, 1, 1) -- White border
MainFrame.BorderSizePixel = 2
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 25)
TitleBar.BackgroundColor3 = Color3.new(1, 0, 0) -- Red
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 1, 0)
Title.Text = "Universal Hack v2.0"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.BackgroundTransparency = 1
Title.Parent = TitleBar

-- Close Button
local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 25, 0, 25)
CloseButton.Position = UDim2.new(1, -25, 0, 0)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.new(1, 1, 1)
CloseButton.BackgroundColor3 = Color3.new(1, 0, 0)
CloseButton.BorderColor3 = Color3.new(1, 1, 1)
CloseButton.Parent = TitleBar

CloseButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Minimize Button (Star Icon)
local StarButton = Instance.new("TextButton")
StarButton.Size = UDim2.new(0, 30, 0, 30)
StarButton.Position = UDim2.new(0, 10, 1, 10)
StarButton.Text = "★"
StarButton.TextSize = 20
StarButton.TextColor3 = Color3.new(1, 1, 1)
StarButton.BackgroundColor3 = Color3.new(1, 0, 0)
StarButton.BorderColor3 = Color3.new(1, 1, 1)
StarButton.Parent = ScreenGui

local minimized = false
StarButton.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        MainFrame.Visible = false
        StarButton.Text = "★ (Hidden)"
    else
        MainFrame.Visible = true
        StarButton.Text = "★"
    end
end)

-- Content Frame
local ContentFrame = Instance.new("ScrollingFrame")
ContentFrame.Size = UDim2.new(1, -10, 1, -35)
ContentFrame.Position = UDim2.new(0, 5, 0, 30)
ContentFrame.BackgroundTransparency = 1
ContentFrame.ScrollBarThickness = 5
ContentFrame.Parent = MainFrame

-- Toggle variables
local Toggles = {
    Speed = false,
    HighJump = false,
    InfiniteJump = false,
    Invisible = false,
    GodMode = false,
    ESP = false,
    AimBot = false
}

-- Speed Slider
local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Size = UDim2.new(1, 0, 0, 20)
SpeedLabel.Text = "Speed Multiplier: 16"
SpeedLabel.TextColor3 = Color3.new(1, 1, 1)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Parent = ContentFrame

local SpeedSlider = Instance.new("TextBox")
SpeedSlider.Size = UDim2.new(1, 0, 0, 25)
SpeedSlider.Text = "16"
SpeedSlider.TextColor3 = Color3.new(1, 1, 1)
SpeedSlider.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
SpeedSlider.BorderColor3 = Color3.new(1, 1, 1)
SpeedSlider.Parent = ContentFrame

SpeedSlider.FocusLost:Connect(function()
    SpeedLabel.Text = "Speed Multiplier: " .. SpeedSlider.Text
end)

-- Function to create toggle buttons
local function createToggleButton(text, position)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -10, 0, 30)
    button.Position = position
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.BackgroundColor3 = Color3.new(1, 0, 0) -- Red
    button.BorderColor3 = Color3.new(1, 1, 1) -- White border
    button.Parent = ContentFrame
    
    return button
end

-- Create all toggle buttons
local buttons = {}
local buttonNames = {
    "Speed Hack",
    "High Jump",
    "Infinite Jump",
    "Invisible",
    "God Mode",
    "ESP (Enemy Highlight)",
    "AimBot Hitbox"
}

for i, name in ipairs(buttonNames) do
    local button = createToggleButton(name, UDim2.new(0, 5, 0, 60 + (i-1)*35))
    buttons[name] = button
end

-- Update ContentFrame size
ContentFrame.CanvasSize = UDim2.new(0, 0, 0, 60 + #buttonNames * 35)

-- Hack Functions
local speedConnection
local jumpConnection
local espBoxes = {}
local aimbotConnection

-- Speed Hack
buttons["Speed Hack"].MouseButton1Click:Connect(function()
    Toggles.Speed = not Toggles.Speed
    
    if Toggles.Speed then
        buttons["Speed Hack"].BackgroundColor3 = Color3.new(0, 1, 0) -- Green when active
        
        speedConnection = RunService.Heartbeat:Connect(function()
            if Character and Humanoid then
                local speedMultiplier = tonumber(SpeedSlider.Text) or 16
                Humanoid.WalkSpeed = Humanoid.WalkSpeed * speedMultiplier
            end
        end)
    else
        buttons["Speed Hack"].BackgroundColor3 = Color3.new(1, 0, 0)
        if speedConnection then
            speedConnection:Disconnect()
            if Character and Humanoid then
                Humanoid.WalkSpeed = 16 -- Default speed
            end
        end
    end
end)

-- High Jump
buttons["High Jump"].MouseButton1Click:Connect(function()
    Toggles.HighJump = not Toggles.HighJump
    
    if Toggles.HighJump then
        buttons["High Jump"].BackgroundColor3 = Color3.new(0, 1, 0)
        if Character and Humanoid then
            Humanoid.JumpPower = 100 -- High jump power
        end
    else
        buttons["High Jump"].BackgroundColor3 = Color3.new(1, 0, 0)
        if Character and Humanoid then
            Humanoid.JumpPower = 50 -- Default jump power
        end
    end
end)

-- Infinite Jump
buttons["Infinite Jump"].MouseButton1Click:Connect(function()
    Toggles.InfiniteJump = not Toggles.InfiniteJump
    
    if Toggles.InfiniteJump then
        buttons["Infinite Jump"].BackgroundColor3 = Color3.new(0, 1, 0)
        
        jumpConnection = UserInputService.InputBegan:Connect(function(input)
            if input.KeyCode == Enum.KeyCode.Space then
                if Character and Humanoid then
                    Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
        end)
    else
        buttons["Infinite Jump"].BackgroundColor3 = Color3.new(1, 0, 0)
        if jumpConnection then
            jumpConnection:Disconnect()
        end
    end
end)

-- Invisibility
buttons["Invisible"].MouseButton1Click:Connect(function()
    Toggles.Invisible = not Toggles.Invisible
    
    if Toggles.Invisible then
        buttons["Invisible"].BackgroundColor3 = Color3.new(0, 1, 0)
        if Character then
            for _, part in ipairs(Character:GetChildren()) do
                if part:IsA("BasePart") then
                    part.Transparency = 1
                    part.CanCollide = false
                end
            end
        end
    else
        buttons["Invisible"].BackgroundColor3 = Color3.new(1, 0, 0)
        if Character then
            for _, part in ipairs(Character:GetChildren()) do
                if part:IsA("BasePart") then
                    part.Transparency = 0
                    part.CanCollide = true
                end
            end
        end
    end
end)

-- God Mode
buttons["God Mode"].MouseButton1Click:Connect(function()
    Toggles.GodMode = not Toggles.GodMode
    
    if Toggles.GodMode then
        buttons["God Mode"].BackgroundColor3 = Color3.new(0, 1, 0)
        if Character and Humanoid then
            Humanoid.MaxHealth = math.huge
            Humanoid.Health = math.huge
        end
    else
        buttons["God Mode"].BackgroundColor3 = Color3.new(1, 0, 0)
        if Character and Humanoid then
            Humanoid.MaxHealth = 100
            Humanoid.Health = 100
        end
    end
end)

-- ESP (Enemy Highlight)
buttons["ESP (Enemy Highlight)"].MouseButton1Click:Connect(function()
    Toggles.ESP = not Toggles.ESP
    
    if Toggles.ESP then
        buttons["ESP (Enemy Highlight)"].BackgroundColor3 = Color3.new(0, 1, 0)
        
        local function createESPBox(player)
            if player ~= LocalPlayer then
                local box = Instance.new("BoxHandleAdornment")
                box.Size = Vector3.new(5, 6, 5)
                box.Color3 = Color3.new(1, 0, 0) -- Red
                box.Transparency = 0.5
                box.Adornee = player.Character:WaitForChild("HumanoidRootPart")
                box.Parent = player.Character.HumanoidRootPart
                espBoxes[player.Name] = box
            end
        end
        
        for _, player in ipairs(Players:GetPlayers()) do
            if player.Character then
                createESPBox(player)
            end
        end
        
        Players.PlayerAdded:Connect(function(player)
            player.CharacterAdded:Connect(function()
                if Toggles.ESP then
                    createESPBox(player)
                end
            end)
        end)
    else
        buttons["ESP (Enemy Highlight)"].BackgroundColor3 = Color3.new(1, 0, 0)
        for name, box in pairs(espBoxes) do
            box:Destroy()
        end
        espBoxes = {}
    end
end)

-- AimBot Hitbox
buttons["AimBot Hitbox"].MouseButton1Click:Connect(function()
    Toggles.AimBot = not Toggles.AimBot
    
    if Toggles.AimBot then
        buttons["AimBot Hitbox"].BackgroundColor3 = Color3.new(0, 1, 0)
        
        aimbotConnection = RunService.Heartbeat:Connect(function()
            local closestPlayer = nil
            local closestDistance = math.huge
            
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local root = player.Character:FindFirstChild("HumanoidRootPart")
                    if root then
                        local distance = (Mouse.Origin.Position - root.Position).Magnitude
                        if distance < closestDistance then
                            closestDistance = distance
                            closestPlayer = player
                        end
                    end
                end
            end
            
            if closestPlayer and closestPlayer.Character then
                local target = closestPlayer.Character.HumanoidRootPart
                Mouse.Target = target
                
                -- Auto-attack if holding tool
                if Character and Character:FindFirstChildOfClass("Tool") then
                    Character:FindFirstChildOfClass("Tool"):Activate()
                end
            end
        end)
    else
        buttons["AimBot Hitbox"].BackgroundColor3 = Color3.new(1, 0, 0)
        if aimbotConnection then
            aimbotConnection:Disconnect()
        end
    end
end)

-- Initialize anti-cheat bypass
setupAntiCheatBypass()

-- Character refresh handler
LocalPlayer.CharacterAdded:Connect(function(newChar)
    Character = newChar
    Humanoid = newChar:WaitForChild("Humanoid")
end)

print("Universal Hack Script loaded successfully!")
