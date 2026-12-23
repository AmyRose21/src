--[[
    [AMY LEGACY TD 1.0] PUENTE DEL AMY SPEED (BOOST)
    El dispatcher nativo de abilities busca abilityBasics[clase][habilidad]
    y llama tabla[habilidad](inputState); el cancel-path de
    setAbilityCooldowns hace require(script["amyBoost"]).cancelAmyBoost().
    Para amylegacy este puente re-exporta el módulo COMPARTIDO de Amy:
    require cachea una sola instancia, así que aquí, en el dispatcher y en
    init.luau se obtiene la MISMA tabla — la que init.luau acaba de
    configurar con las tablas exclusivas de Legacy (botón C real).
]]

return require(script.Parent.Parent.amy.amyBoost)
