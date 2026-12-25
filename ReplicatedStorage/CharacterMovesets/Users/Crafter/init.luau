-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

local t1 = {}

for _, child in pairs(script:GetChildren()) do
    t1[child.Name] = require(child)
end

return t1
