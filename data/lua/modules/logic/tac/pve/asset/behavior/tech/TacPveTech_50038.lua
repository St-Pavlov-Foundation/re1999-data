-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50038.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50038", package.seeall)

local TacPveTech_50038 = class("TacPveTech_50038")

function TacPveTech_50038:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceAbilities,
			param = {
				chessType = 10000,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				abilities = {
					{
						id = 50038,
						level = 1
					}
				}
			}
		}
	}
end

return TacPveTech_50038
