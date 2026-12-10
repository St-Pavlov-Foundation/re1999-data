-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50053.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50053", package.seeall)

local TacPveTech_50053 = class("TacPveTech_50053")

function TacPveTech_50053:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceAbilities,
			param = {
				chessType = 10005,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				abilities = {
					{
						id = 50053,
						level = 1
					}
				}
			}
		}
	}
end

return TacPveTech_50053
