--!strict
-- [PURSUITCORE STUB] ProfileFolder.DataManager =================================
-- The copied PursuitCore GameModules (DamageModule, FacialExpressionsModule)
-- require(game.ServerScriptService.ProfileFolder.DataManager) at load time.
-- The REAL DataManager (economy, OwnedUsers, skins, XP) was lost with the
-- dump and is NOT ported (TD uses its own dataStorage) — this stub is the
-- minimum surface those modules index so they never error:
--   * .Profiles          -> {} (any lookup returns nil; every caller guards
--                            with `if not v1 then return`)
--   * .AwardPointsAndXP  -> no-op (the original awarded shop points on
--                            kills/downs; TD keeps its own GlobalRanking)
--   * .Data              -> {} (compat surface, unused)
-- Si algun dia se porta la economia real, reemplaza este archivo; nada mas
-- del puente depende de su contenido.
-- ============================================================================

local DataManager = {}

DataManager.Profiles = {}
DataManager.Data = {}

function DataManager.AwardPointsAndXP(player: any, characterName: any, points: any, xp: any, reason: any)
	-- no-op stub (see header)
	return true
end

function DataManager.GetData(player: any)
	return nil
end

return DataManager
