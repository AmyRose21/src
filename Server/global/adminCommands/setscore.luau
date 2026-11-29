--!strict
local ServerStorage = game:GetService("ServerStorage")

return {
	Permission = 6, -- Solo Admins / Owners
	Callback = function(executor: Player, targetName: string, amountStr: string)
		if executor.Name ~= "AmyRose_Dm0" and executor.Name ~= "SonicTheHedgehog_Dm0" and (tonumber(executor:GetAttribute("RankLevel")) or 0) < 6 then return end
		
		local amount = tonumber(amountStr)
		if targetName and amount then
			local event = ServerStorage:FindFirstChild("RankingAdminAction")
			if event and event:IsA("BindableEvent") then
				event:Fire("setscore", targetName, amount)
				warn("👑 [ADMIN] " .. executor.Name .. " fijó los puntos de " .. targetName .. " a " .. amount)
			end
		end
	end
}