-- Ladda Rayfield Library
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- Skapa fönster
local Window = Rayfield:CreateWindow({
    Name = "Flygscript",
    LoadingTitle = "Flygkontroll",
    LoadingSubtitle = "by Script",
    ConfigurationSaving = {
        Enabled = false,
        FolderName = nil,
        FileName = "FlyConfig"
    }
})

-- Variabler
local flying = false
local flySpeed = 50
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local moveDirection = Vector3.new(0, 0, 0)
local connection

-- Skapa tab
local MainTab = Window:CreateTab("Flygkontroller", 4483362458)

-- Flygknapp
local FlyToggle = MainTab:CreateToggle({
    Name = "Aktivera Flygning",
    CurrentValue = false,
    Flag = "FlyToggle",
    Callback = function(Value)
        if Value then
            startFly()
        else
            stopFly()
        end
    end,
})

-- Hastighetskontroll
local SpeedSlider = MainTab:CreateSlider({
    Name = "Flyghastighet",
    Range = {10, 2000},
    Increment = 10,
    Suffix = " studs/s",
    CurrentValue = 100,
    Flag = "SpeedSlider",
    Callback = function(Value)
        flySpeed = Value
    end,
})

-- Flygfunktioner
function startFly()
    local char = player.Character
    if not char or flying then return end
    
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    local rootPart = char:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not rootPart then return end
    
    flying = true
    
    -- Skapa BodyVelocity
    local bv = Instance.new("BodyVelocity")
    bv.Name = "FlyVelocity"
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.Velocity = Vector3.new(0, 0, 0)
    bv.Parent = rootPart
    
    -- Skapa BodyGyro
    local bg = Instance.new("BodyGyro")
    bg.Name = "FlyGyro"
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.P = 9e4
    bg.CFrame = rootPart.CFrame
    bg.Parent = rootPart
    
    -- Huvudflygloop
    connection = RunService.Heartbeat:Connect(function()
        if not flying then return end
        
        local char = player.Character
        if not char then 
            stopFly()
            return 
        end
        
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        local rootPart = char:FindFirstChild("HumanoidRootPart")
        local bv = rootPart and rootPart:FindFirstChild("FlyVelocity")
        local bg = rootPart and rootPart:FindFirstChild("FlyGyro")
        
        if not humanoid or not rootPart or not bv or not bg then
            stopFly()
            return
        end
        
        -- Sätt humanoid state
        humanoid.PlatformStand = true
        
        -- Uppdatera gyro
        bg.CFrame = workspace.CurrentCamera.CFrame
        
        -- Beräkna rörelseriktning
        local cam = workspace.CurrentCamera
        local direction = Vector3.new(0, 0, 0)
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            direction = direction + (cam.CFrame.LookVector)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            direction = direction - (cam.CFrame.LookVector)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            direction = direction - (cam.CFrame.RightVector)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            direction = direction + (cam.CFrame.RightVector)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            direction = direction + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            direction = direction - Vector3.new(0, 1, 0)
        end
        
        -- Normalisera och applicera hastighet
        if direction.Magnitude > 0 then
            direction = direction.Unit
            bv.Velocity = direction * flySpeed
        else
            bv.Velocity = Vector3.new(0, 0, 0)
        end
    end)
end

function stopFly()
    flying = false
    
    if connection then
        connection:Disconnect()
        connection = nil
    end
    
    local char = player.Character
    if char then
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        local rootPart = char:FindFirstChild("HumanoidRootPart")
        
        if humanoid then
            humanoid.PlatformStand = false
        end
        
        if rootPart then
            local bv = rootPart:FindFirstChild("FlyVelocity")
            local bg = rootPart:FindFirstChild("FlyGyro")
            
            if bv then bv:Destroy() end
            if bg then bg:Destroy() end
        end
    end
end

-- Rensa vid död
player.CharacterAdded:Connect(function(char)
    if flying then
        stopFly()
        wait(0.5)
        char:WaitForChild("HumanoidRootPart")
        FlyToggle:Set(true)
    end
end)

-- Notifikation
Rayfield:Notify({
    Title = "Flygscript Laddat",
    Content = "Använd WASD + Space/Shift för att flyga!",
    Duration = 5,
    Image = 4483362458,
})
