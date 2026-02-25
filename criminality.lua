local RunService = game:GetService("RunService")
local players = game:GetService("Players")

local uis = game:GetService("UserInputService")
local player = players.LocalPlayer
local char = player.Character
local mouse = player:GetMouse()

local root = char.HumanoidRootPart

local camera = workspace.CurrentCamera

local floor

local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = {char, floor}

local rad = 300
local cameraspeed = 0.1

-- Variabel Kontrol
local isAiming = false
local Xraying = false
local ghosting = false


local targetName = "None"

-- Raycast Params agar tidak terhalang karakter sendiri
local rayparams = RaycastParams.new()
rayparams.FilterDescendantsInstances = {player.Character}
rayparams.FilterType = Enum.RaycastFilterType.Exclude


-- Load Rayfield
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
   Name = "Kitsu script",
   LoadingTitle = "loading script...",
   LoadingSubtitle = "By: Taniki The Kitsune",
   ConfigurationSaving = {
      Enabled = false,
      FolderName = nil,
      FileName = "KitsuConfig"
   },
   KeySystem = false,
})

-- Fungsi Notifikasi
local function notif(judul:string, isi:string, dur:number)
    Rayfield:Notify({
        Title = judul,
        Content = isi,
        Duration = dur or 2,
        Image = 4483362458,
    })
end

-- UI Setup
local main = Window:CreateTab("menu utama")

local menu = main:CreateSection("aiming")
local mainLabel = main:CreateLabel("User: " .. player.Name)

local aimInfo = main:CreateLabel("sedang auto aim: false")
local XrayInfo = main:CreateLabel("x-ray: false")

local subLabel = main:CreateLabel("aimed enemy: None")

local sub = Window:CreateTab("Map Hacks")
local mhSec = sub:CreateSection("map menu Settings")

local function getClosestPlayerToCursor(nearestPlayer, target)
    local screenPos, onScreen = camera:WorldToViewportPoint(target.Position)
    local shortestDistance = math.huge      
    if onScreen then
        local mousePos = Vector2.new(mouse.X, mouse.Y)
        local headPos = Vector2.new(screenPos.X, screenPos.Y)
        local distance = (mousePos - headPos).Magnitude

        if distance < shortestDistance then
            shortestDistance = distance
            nearestPlayer = target
        end
    end
    return nearestPlayer
end



local function XRay(char, option:string)
    if not char:isA("Model") then return end
    local HL = char:FindFirstChild("KitsuHighlight")
    if option == "off" and HL then
        HL:Destroy()
        return
    end
    if not HL then
        HL = Instance.new("Highlight")
        HL.Name = "KitsuHighlight"
        HL.FillColor = Color3.fromRGB(255, 0, 0)
        HL.OutlineColor = Color3.fromRGB(255, 255, 255)
        HL.FillTransparency = 0.5
        HL.OutlineTransparency = 0
        HL.Parent = char
    end
end

local function ghost(char, parts, option:string)
    if not char:isA("Model") then return end
    local ori = char:GetPrimaryPartCFrame()
    local dir = Vector3.new(0, -5, 0)
    local result = workspace:Raycast(ori.Position, dir, rayparams)
    for _, part in pairs(parts) do
        if part:IsA("BasePart") then
            if option == "on" and result and not result.Instance:IsDescendantOf(char) and part.Name ~= result.Instance.Name then
                part.CanCollide = false
            else
                part.CanCollide = true
            end
        end
    end
end
--variable menyimpan referenci toggle
local aimToggle = main:CreateToggle({
    Name = "Auto Aim (L to toggle)",
    CurrentValue = isAiming,
    Flag = "autoaimtoggle",
    Callback = function(value)
        isAiming = value
        aimInfo:Set("sedang auto aim: " .. tostring(isAiming))
        if isAiming then
            notif("Aim mu dipertanyakan, Aiming Status: ", "AutoAim Active")
        else
            targetName = "None"
            subLabel:Set("aimed enemy: None")
            notif("Aiming Status:", "AutoAim Non-Active")
        end
    end,
})

local xrayToggle = main:CreateToggle({
    Name = "X-Ray (O to toggle)",
    CurrentValue = Xraying,
    Flag = "xraytoggle",
    Callback = function(value)
        Xraying = value
        XrayInfo:Set("X-Ray: " .. tostring(Xraying))
        if Xraying then
            notif("you can see enemy through wall!, X-Ray Status: ", "X-Ray Enabled")
        else
            targetName = "None"
            subLabel:Set("aimed enemy: None")
            notif("X-Ray Status: ", "X-Ray Disabled")
        end
    end,
})

local ghostToggle = sub:CreateToggle({
    Name = "ghost (p to toggle)",
    CurrentValue = ghosting,
    Flag = "ghosttoggle",
    Callback = function(value)
        ghosting = value
        if ghosting then
            notif("You can walk through wall, Ghost Status: ", "Ghost Enabled")
        else
            notif("Ghost Status", "Ghost Disabled")
        end
    end
})

RunService.Heartbeat:Connect(function()
    local parts = workspace:GetPartBoundsInRadius(root.Position, rad, params)
    local chr = player.Character
    local root = chr and chr:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    local closestEnemyHead = nil
    local minDist = 200 -- Jarak maksimal aim
    local shortestDistance = math.huge
    
    for _, p in pairs(players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            local enemyChar = p.Character

            XRay(enemyChar, Xraying and "on" or "off")

            ghost(enemyChar, parts, ghosting and "on" or "off")

            if isAiming then
                local head = p.Character:FindFirstChild("Head")
                local enemyroot = p.Character:FindFirstChild("HumanoidRootPart")
                local screenPos, onScreen = camera:WorldToViewportPoint(head.Position)
                if head and enemyroot then
                    local mousePos = uis:GetMouseLocation()
                    local distToMouse = (mousePos - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
                    if distToMouse > 200 and distToMouse < shortestDistance then             
                        -- Raycast check (Line of Sight)
                        local ori = camera.CFrame.Position
                        local dir = (head.Position - ori)
                        local result = workspace:Raycast(ori, dir, rayparams)
                        
                        -- Jika tidak terhalang tembok/objek
                        if not result or result.Instance:IsDescendantOf(p.Character) then
                            local nearestToCursor = getClosestPlayerToCursor(nil, head)
                            if nearestToCursor and nearestToCursor == p then
                                closestEnemyHead = head
                                shortestDistance = distToMouse
                                targetName = p.Name
                            end
                        end
                    end
                end
            end
        end
    end

    if closestEnemyHead then
        subLabel:Set("aimed enemy: " .. targetName)
        camera.CFrame = CFrame.new(camera.CFrame.Position, closestEnemyHead.Position)
    else
        subLabel:Set("aimed enemy: None")
    end
end)

-- Bind Tombol L di Keyboard
uis.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.L then
        aimToggle:Set(not isAiming)
    end

    if input.KeyCode == Enum.KeyCode.O then
        xrayToggle:Set(not Xraying)
    end

    if input.KeyCode == Enum.KeyCode.P then
       ghostToggle:Set(not ghosting)
    end
end)