--!strict
local ServerStorage = game:GetService("ServerStorage")

return {
	Permission = 6,
	Callback = function(executor: Player, targetName: string)
		if executor.Name ~= "AmyRose_Dm0" and executor.Name ~= "SonicTheHedgehog_Dm0" and (tonumber(executor:GetAttribute("RankLevel")) or 0) < 6 then return end
		
		if targetName then
			local event = ServerStorage:FindFirstChild("RankingAdminAction")
			if event and event:IsA("BindableEvent") then
				event:Fire("removerank", targetName, 0)
				warn("👑 [ADMIN] " .. executor.Name .. " ELIMINÓ a " .. targetName .. " del Ranking Global.")
			end
		end
	end
}