local success, WindUI = pcall(function()  
    return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()  
end)  

if not success then  
    return  
end  

local Players = game:GetService("Players")  
local TweenService = game:GetService("TweenService")  
local UserInputService = game:GetService("UserInputService")  
local VirtualUser = game:GetService("VirtualUser")  
local RunService = game:GetService("RunService")  

local Player = Players.LocalPlayer  

local State = {  
    AntiAFK = {  
        Running = true,  
        WhiteScreen = false,  
        UpdateInterval = 30  
    },  
}  

local Window = WindUI:CreateWindow({  
    Title = "Pet Simulator Anti-AFK Hub",  
    Icon = "zap",  
    Author = "Personal Script",  
    Folder = "PSAntiAFKHub",  
    Size = UDim2.fromOffset(400, 300),  
    Theme = "Dark",  
    Resizable = true,  
    SideBarWidth = 180  
})  

Window:Tag({  
    Title = "v1.0",  
    Icon = "sparkles",  
    Color = Color3.fromHex("#10b981")  
})  

local ManagementSection = Window:Section({  
    Title = "Management",  
    Icon = "settings"  
})  

local ConfigSection = Window:Section({  
    Title = "Configuration",  
    Icon = "sliders"  
})  

local AFKTab = ManagementSection:Tab({  
    Title = "Anti-AFK",  
    Icon = "solar:shield-check-bold",  
    IconColor = Color3.fromHex("#10b981"),  
    IconShape = "Square",  
    Border = true,  
})  

AFKTab:Section({  
    Title = "Prevents AFK kick using multiple methods. Always active by default.",  
    TextSize = 14,  
    TextTransparency = 0.35,  
})  

AFKTab:Space()  

AFKTab:Toggle({  
    Title = "White Screen Mode",  
    Desc = "Enable white screen to save GPU/CPU",  
    Value = State.AntiAFK.WhiteScreen,  
    Callback = function(enabled)  
        State.AntiAFK.WhiteScreen = enabled  
        ToggleWhiteScreen(enabled)  
    end  
})  

AFKTab:Space()  

AFKTab:Slider({  
    Title = "Update Interval (seconds)",  
    Desc = "Seconds between anti-AFK actions",  
    Value = {  
        Min = 5,  
        Max = 60,  
        Default = State.AntiAFK.UpdateInterval  
    },  
    Step = 5,  
    Callback = function(value)  
        State.AntiAFK.UpdateInterval = value  
    end  
})  

AFKTab:Space()  

AFKTab:Section({  
    Title = "Anti-AFK: ACTIVE",  
    TextSize = 16,  
    FontWeight = Enum.FontWeight.Bold,  
})  

local SettingsTab = ConfigSection:Tab({  
    Title = "Settings",  
    Icon = "solar:settings-bold",  
    IconColor = Color3.fromHex("#8b5cf6"),  
    IconShape = "Square",  
    Border = true,  
})  

SettingsTab:Button({  
    Title = "Reset All Settings",  
    Desc = "Reset all configurations to default",  
    Icon = "rotate-ccw",  
    Callback = function()  
        ResetAllSettings()  
        WindUI:Notify({  
            Title = "Settings Reset",  
            Content = "All settings restored to default!",  
            Duration = 3  
        })  
    end  
})  

SettingsTab:Space()  

SettingsTab:Button({  
    Title = "Stop All Scripts",  
    Desc = "Emergency stop for all running features",  
    Icon = "square",  
    Color = Color3.fromHex("#ef4444"),  
    Callback = function()  
        StopAllScripts()  
        WindUI:Notify({  
            Title = "All Stopped",  
            Content = "All automated features have been stopped",  
            Duration = 3  
        })  
    end  
})  

local WhiteScreenUI = nil  

task.spawn(function()  
    Player.Idled:Connect(function()  
        VirtualUser:CaptureController()  
        VirtualUser:ClickButton2(Vector2.new())  
    end)  
    
    local LastMovementTime = tick()  
    RunService.Heartbeat:Connect(function()  
        if tick() - LastMovementTime >= State.AntiAFK.UpdateInterval then  
            LastMovementTime = tick()  
            
            pcall(function()  
                if not State.AntiAFK.WhiteScreen then  
                    if workspace.CurrentCamera then  
                        workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * CFrame.Angles(0, math.rad(0.001), 0)  
                    end  
                    
                    if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then  
                        local hrp = Player.Character.HumanoidRootPart  
                        hrp.CFrame = hrp.CFrame * CFrame.new(0, 0.001, 0)  
                    end  
                end  
            end)  
        end  
    end)  
    
end)  

function ToggleWhiteScreen(enabled)  
    pcall(function()  
        if enabled then  
            if WhiteScreenUI then return end  
            
            WhiteScreenUI = Instance.new("ScreenGui")  
            WhiteScreenUI.Name = "WhiteScreenOverlay"  
            WhiteScreenUI.DisplayOrder = 999999  
            WhiteScreenUI.ResetOnSpawn = false  
            
            local WhiteFrame = Instance.new("Frame")  
            WhiteFrame.Size = UDim2.new(1, 0, 1, 0)  
            WhiteFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)  
            WhiteFrame.BorderSizePixel = 0  
            WhiteFrame.Parent = WhiteScreenUI  
            
            local TextLabel = Instance.new("TextLabel")  
            TextLabel.Size = UDim2.new(0, 400, 0, 100)  
            TextLabel.Position = UDim2.new(0.5, -200, 0.5, -50)  
            TextLabel.BackgroundTransparency = 1  
            TextLabel.Text = "WHITE SCREEN MODE\n(GPU/CPU Saver)\n\nToggle off in Anti-AFK tab"  
            TextLabel.TextColor3 = Color3.fromRGB(100, 100, 100)  
            TextLabel.TextSize = 24  
            TextLabel.Font = Enum.Font.GothamBold  
            TextLabel.TextWrapped = true  
            TextLabel.Parent = WhiteFrame  
            
            WhiteScreenUI.Parent = Player.PlayerGui  
            
            game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, false)  
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01  
        else  
            if WhiteScreenUI then  
                WhiteScreenUI:Destroy()  
                WhiteScreenUI = nil  
                
                game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, true)  
                settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic  
            end  
        end  
    end)  
end  

function StopAllScripts()  
    if State.AntiAFK.WhiteScreen then  
        ToggleWhiteScreen(false)  
    end  
end  

function ResetAllSettings()  
    State.AntiAFK.WhiteScreen = false  
    State.AntiAFK.UpdateInterval = 30  
    
    AFKTab:Get("White Screen Mode"):Set(State.AntiAFK.WhiteScreen)  
    AFKTab:Get("Update Interval (seconds)"):Set(State.AntiAFK.UpdateInterval)  
    
    ToggleWhiteScreen(false)  
end  

Window:SetToggleKey(Enum.KeyCode.RightShift)  

WindUI:Notify({  
    Title = "Anti-AFK Hub Loaded!",  
    Content = "Press Right Shift to toggle. Anti-AFK and Settings tabs ready!",  
    Duration = 5,  
    Icon = "check-circle"  
})  

if State.AntiAFK.WhiteScreen then  
    ToggleWhiteScreen(true)  
end