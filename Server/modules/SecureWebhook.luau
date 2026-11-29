--!strict 
-- SecureWebhook.luau [VERSIÓN 3 - A PRUEBA DE FALLOS]
-- Intenta con un proxy principal y tiene uno de respaldo.

local module = {}
module.__index = module

local HttpService = game:GetService("HttpService")

-- LISTA DE PROXIES (El script intentará usarlos en este orden)
local PROXY_URLS = {
	"hooks.hyra.io",
	"webhook.lewisakura.moe" -- Proxy de respaldo popular
}

-- Función para extraer ID y Token de forma segura
local function fetchDetails(url: string): (string?, string?)
	local cleanUrl = url:gsub("https://discord.com/api/webhooks/", ""):gsub("https://discordapp.com/api/webhooks/", "")
	local parts = cleanUrl:split("/")
	return parts[1], parts[2]
end

-- Función de envío que prueba múltiples proxies
local function post(url: string, body: any): (boolean, string, string?)
	local WEBHOOK_ID, WEBHOOK_TOKEN = fetchDetails(url)
	if not WEBHOOK_ID or not WEBHOOK_TOKEN then
		warn("[SecureWebhook] ERROR: URL de Webhook inválida o malformada.")
		return false, "Invalid URL"
	end
	
	local encodedBody = HttpService:JSONEncode(body)
	local lastError = "No proxies available"

	-- Intenta enviar el mensaje usando cada proxy de la lista
	for i, proxyDomain in ipairs(PROXY_URLS) do
		local targetUrl = "https://" .. proxyDomain .. "/api/webhooks/" .. WEBHOOK_ID .. "/" .. WEBHOOK_TOKEN
		
		-- print("[SecureWebhook] Intento #" .. i .. " con proxy: " .. proxyDomain) -- Descomenta para Debug
		
		local success, response = pcall(function()
			return HttpService:RequestAsync({
				Url = targetUrl, 
				Method = "POST", 
				Headers = { ["Content-Type"] = "application/json" }, 
				Body = encodedBody
			})
		end)
		
		if success then
			if response.Success then
				return true, response.StatusCode, response.Body -- ¡Éxito!
			else
				lastError = "Proxy " .. proxyDomain .. " respondió con error " .. tostring(response.StatusCode) .. ": " .. response.StatusMessage
				-- Continuar al siguiente proxy
			end
		else
			lastError = "Fallo de red en el intento #" .. i .. " (" .. proxyDomain .. "): " .. tostring(response)
			-- Continuar al siguiente proxy
		end
	end

	-- Si todos los proxies fallaron
	warn("[SecureWebhook] ❌ TODOS LOS PROXIES FALLARON. Último error: " .. lastError)
	return false, lastError
end 

-- Funciones públicas (no cambian)
function module.generic(url: string, body: any)
	return post(url, body)
end 

function module.default(url: string, content: any)
	return post(url, {content = content})
end  

return module