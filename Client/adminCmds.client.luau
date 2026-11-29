--!strict
--[[ 
   Removes autocomplete from admin commands based on player rank.
   Prevents showing admin commands to not available players.
--]]

local TextChatService = game:GetService("TextChatService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local textCommandStorage = TextChatService:WaitForChild("adminTextChatCommands", 10)
local rankLevel
local startTick = tick()
repeat
    rankLevel = player:GetAttribute("RankLevel")
    task.wait(0.1)
until rankLevel ~= nil or (tick() - startTick > 10)

rankLevel = tonumber(rankLevel) or 0

local function setAutoComplete(textChatCommand: TextChatCommand)
    local execLevel = tonumber(textChatCommand:GetAttribute("EXECUTION_LEVEL")) or 0
    if rankLevel < execLevel then
        textChatCommand.AutocompleteVisible = false
    else
        textChatCommand.AutocompleteVisible = true
    end
end

for _, textChatCommand in ipairs(textCommandStorage:GetChildren()) do
    if textChatCommand:IsA("TextChatCommand") then
        setAutoComplete(textChatCommand)
    end
end

textCommandStorage.ChildAdded:Connect(function(child)
    if child:IsA("TextChatCommand") then
        setAutoComplete(child)
    end
end)
