-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50064.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50064", package.seeall)

local TacPveTech_50064 = class("TacPveTech_50064")

function TacPveTech_50064:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10003,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.PriestTwinHeal
				}
			}
		}
	}
end

return TacPveTech_50064
