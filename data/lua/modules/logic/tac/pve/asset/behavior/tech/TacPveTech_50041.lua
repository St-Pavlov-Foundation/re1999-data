-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50041.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50041", package.seeall)

local TacPveTech_50041 = class("TacPveTech_50041")

function TacPveTech_50041:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceAbilities,
			param = {
				chessType = 10001,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				abilities = {
					{
						id = 50041,
						level = 1
					}
				}
			}
		}
	}
end

return TacPveTech_50041
