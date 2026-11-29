local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local localPlayer = Players.LocalPlayer

if RunService:IsStudio() then
    script:Destroy()
    return
end

task.spawn(function()
    while task.wait(0.033) do
        script.Name = tostring(Random.new():NextNumber(1, 9999999999999))
    end
end)

local function kick(msg)
    localPlayer:Kick(msg)
end

local function detectPlayerGui()
    while task.wait() do
        if localPlayer.PlayerGui:FindFirstChild("Dex") then
            kick("Dex detected")
        end
    end
end

local function detectDexStorage()
    game.DescendantAdded:Connect(function(d)
        if d:IsA("Folder") and d.Name == "DexStorage" then
            kick("Dex detected")
        end
    end)
end

local function detectChatBool()
    local Chat = game:GetService("Chat")
    local name = tostring(math.random())
    Instance.new("BoolValue", Chat).Name = name
    local t = setmetatable({}, {__mode="v"})
    while task.wait() do
        t[1] = {}
        t[2] = Chat:FindFirstChild(name)
        while t[1] do
            t[3] = string.rep("ab",4096)
            t[3] = nil
            task.wait()
        end
        if t[2] then
            kick("Dex detected")
        end
    end
end

local function monitorScript(s)
    s.Destroying:Connect(function() kick("protected script removed") end)
    if s:GetAttribute("Disabled") ~= nil then
        s:GetPropertyChangedSignal("Enabled"):Connect(function()
            if not s.Enabled then
                kick("protected script disabled")
            end
        end)
    end
end

local function detectHiddenGui(names)
    local getui
    pcall(function()
        getui = syn and syn.get_hidden_gui or get_hidden_gui or gethui
    end)
    
    if not getui then 
        return 
    end
    
    local hidden = getui()
    for _, gui in ipairs(hidden:GetChildren()) do
        for _, name in ipairs(names) do
            if gui.Name:match(name) then
                kick(name.." detected")
            end
        end
    end
    
    hidden.DescendantAdded:Connect(function(d)
        for _, name in ipairs(names) do
            if d:IsA("ScreenGui") and d.Name:match(name) then
                kick(name.." detected")
            end
        end
    end)
end

coroutine.wrap(detectPlayerGui)()
coroutine.wrap(detectDexStorage)()
coroutine.wrap(detectChatBool)()
coroutine.wrap(function() 
    monitorScript(script.Parent.antiDecompileIntegration) 
end)()

coroutine.wrap(function() detectHiddenGui({"UniversalDex","^Dex V3","^DexV3"}) end)()