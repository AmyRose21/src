--!strict
--[SPELL THIEF: SOUL SIGHT SYSTEM V6]
-- FIX: Evaluación en tiempo real de atributos y añadido de Highlight (Brillo).

local v0 = {}
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

v0.setSoulSight = function(initialCharacter, stats)
    local LocalPlayer = Players.LocalPlayer

    local function createTrueLabel(targetChar)
        local myChar = LocalPlayer.Character
        if not myChar then return end
        if targetChar == myChar then return end
        
        -- Si es el EXE no se le pone nombre amigable de superviviente
        if CollectionService:HasTag(targetChar, "exe") then return end

        local targetPlayer = Players:GetPlayerFromCharacter(targetChar)
        if not targetPlayer then return end

        -- Verificamos en TIEMPO REAL si el jugador local tiene la visión activada
        local isSpecialAmy = myChar:GetAttribute("IsAmyPrime") or myChar:GetAttribute("DivaDoll") or myChar:GetAttribute("IsSallyTrue")
        local isSonic = myChar:GetAttribute("IsSonicPrime")
        local isShady = myChar:GetAttribute("IsShady")
        
        if not (isSpecialAmy or isSonic or isShady) then return end

        -- Limpieza de UI previa
        if targetChar:FindFirstChild("SoulSight") then targetChar.SoulSight:Destroy() end
        if targetChar:FindFirstChild("SoulSightHighlight") then targetChar.SoulSightHighlight:Destroy() end

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "SoulSight"
        billboard.Size = UDim2.new(0, 200, 0, 40)
        billboard.StudsOffset = Vector3.new(0, 4.5, 0)
        billboard.AlwaysOnTop = true
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.FredokaOne
        label.TextSize = 16
        label.TextStrokeTransparency = 0.4
        
        local highlight = Instance.new("Highlight")
        highlight.Name = "SoulSightHighlight"
        highlight.FillTransparency = 0.85
        highlight.OutlineTransparency = 0.1
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop

        -- ==========================================
        --[PERSPECTIVA DE SONIC PRIME]
        -- ==========================================
        if isSonic then
            if targetChar:GetAttribute("IsAmyPrime") then
                label.Text = "❤ AMY ❤"
                label.TextColor3 = Color3.fromRGB(255, 105, 180)
                label.TextStrokeColor3 = Color3.fromRGB(150, 0, 80)
                highlight.FillColor = Color3.fromRGB(255, 105, 180)
                highlight.OutlineColor = Color3.fromRGB(255, 105, 180)
            elseif targetChar:GetAttribute("IsShady") then
                label.Text = "❤ SHADY (DAUGHTER) ❤"
                label.TextColor3 = Color3.fromRGB(255, 80, 80)
                label.TextStrokeColor3 = Color3.fromRGB(100, 0, 0)
                highlight.FillColor = Color3.fromRGB(255, 80, 80)
                highlight.OutlineColor = Color3.fromRGB(255, 80, 80)
            else
                return -- [FIX] IGNORAR A LOS DEMÁS
            end

        -- ==========================================
        -- [PERSPECTIVA DE SHADY]
        -- ==========================================
        elseif isShady then
            if targetChar:GetAttribute("IsAmyPrime") then
                label.Text = "❤ MOM (AMY) ❤"
                label.TextColor3 = Color3.fromRGB(255, 105, 180)
                label.TextStrokeColor3 = Color3.fromRGB(150, 0, 80)
                highlight.FillColor = Color3.fromRGB(255, 105, 180)
                highlight.OutlineColor = Color3.fromRGB(255, 105, 180)
            elseif targetChar:GetAttribute("IsSonicPrime") then
                label.Text = "✦ DAD? (SONIC) ✦"
                label.TextColor3 = Color3.fromRGB(50, 150, 255)
                label.TextStrokeColor3 = Color3.fromRGB(0, 50, 150)
                highlight.FillColor = Color3.fromRGB(50, 150, 255)
                highlight.OutlineColor = Color3.fromRGB(50, 150, 255)
            else
                return -- [FIX] IGNORAR A LOS DEMÁS
            end

        -- ==========================================
        --[PERSPECTIVA DE AMY / DIVA / SALLY]
        -- ==========================================
        else
            if targetChar:GetAttribute("IsShady") then
                label.Text = "❤ SHADY (DAUGHTER) ❤"
                label.TextColor3 = Color3.fromRGB(255, 80, 80)
                label.TextStrokeColor3 = Color3.fromRGB(100, 0, 0)
                highlight.FillColor = Color3.fromRGB(255, 80, 80)
                highlight.OutlineColor = Color3.fromRGB(255, 80, 80)
            elseif targetChar:GetAttribute("DivaDoll") or targetChar:GetAttribute("IsRougePrime") or targetPlayer.Name == "wxaa_flire" then
                label.Text = "★ DIVA DOLL (ROUGE) ★"
                label.TextColor3 = Color3.fromRGB(220, 120, 255)
                label.TextStrokeColor3 = Color3.fromRGB(60, 0, 100)
                highlight.FillColor = Color3.fromRGB(220, 120, 255)
                highlight.OutlineColor = Color3.fromRGB(220, 120, 255)
            elseif targetChar:GetAttribute("IsSallyTrue") then
                label.Text = "✿ TRUE SALLY ✿"
                label.TextColor3 = Color3.fromRGB(100, 255, 255)
                label.TextStrokeColor3 = Color3.fromRGB(0, 80, 100)
                highlight.FillColor = Color3.fromRGB(100, 255, 255)
                highlight.OutlineColor = Color3.fromRGB(100, 255, 255)
            elseif targetPlayer.Name == "SonicTheHedgehog_Dm0" or targetChar:GetAttribute("IsSonicPrime") then
                label.Text = "✦ SONIC ✦"
                label.TextColor3 = Color3.fromRGB(50, 150, 255)
                label.TextStrokeColor3 = Color3.fromRGB(0, 50, 150)
                highlight.FillColor = Color3.fromRGB(50, 150, 255)
                highlight.OutlineColor = Color3.fromRGB(50, 150, 255)
            else
                return -- [FIX] IGNORAR A LOS DEMÁS (Ya no dice FAKER a todos)
            end
        end
        
        label.Parent = billboard
        local root = targetChar:FindFirstChild("HumanoidRootPart")
        if root then
            billboard.Parent = root
            highlight.Parent = targetChar
        end
    end

    local function scanAll()
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then createTrueLabel(p.Character) end
        end
    end

    -- Actualizar cuando cualquier persona (incluido nosotros) reciba su personaje (morphed)
    CollectionService:GetInstanceAddedSignal("morphed"):Connect(function(c)
        task.wait(1.5) -- Dar tiempo a que el servidor asigne los atributos de personaje
        scanAll()
    end)

    -- Si alguien deja de ser EXE se le marca como Superviviente en la visión
    CollectionService:GetInstanceRemovedSignal("exe"):Connect(function(c)
        task.wait(0.5)
        scanAll()
    end)
    
    -- Si alguien se vuelve EXE se le quita la etiqueta amigable
    CollectionService:GetInstanceAddedSignal("exe"):Connect(function(c)
        local s = c:FindFirstChild("SoulSight", true)
        if s then s:Destroy() end 
        local h = c:FindFirstChild("SoulSightHighlight")
        if h then h:Destroy() end
    end)

    scanAll()
end

return v0