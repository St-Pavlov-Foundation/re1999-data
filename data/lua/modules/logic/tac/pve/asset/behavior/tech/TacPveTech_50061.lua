-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50061.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50061", package.seeall)

local TacPveTech_50061 = class("TacPveTech_50061")

function TacPveTech_50061:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10000,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.FormationBlockTraining
				}
			}
		}
	}
end

return TacPveTech_50061
