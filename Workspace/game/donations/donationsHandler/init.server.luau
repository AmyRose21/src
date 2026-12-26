--!strict
-- outlaik best system remade (made by AI btw 😹😹😹) time elapsed 5m 😈😈 to decompile

local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local shortcuts = require(script.shortcuts)

local key = script:WaitForChild("key")
local donateRemote = script:WaitForChild("donateRemote")

local gui = script.Parent.gui
local donors = gui.donors
local template = donors.template

local datastore = DataStoreService:GetOrderedDataStore(key.Value)

donateRemote.OnServerEvent:Connect(function(player: Player, productName: string)
	local products = shortcuts.requestProducts()
	assert(products)
	
	local productId = products[productName]
	assert(productId)
	
	MarketplaceService:PromptProductPurchase(player, productId)
end)


task.spawn(function()
	shortcuts.setProducts(
		DataStoreService, 
		MarketplaceService,
		key,
		Players
	)
	
	while true do
		shortcuts.updateLeaderboard(
			nil,
			donors,
			nil,
			datastore,
			nil,
			Players,
			template
		)
		task.wait(30)
	end
end)

