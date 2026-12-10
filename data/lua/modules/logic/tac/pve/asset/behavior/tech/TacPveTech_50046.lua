-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50046.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50046", package.seeall)

local TacPveTech_50046 = class("TacPveTech_50046")

function TacPveTech_50046:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10003,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.PriestMedicalAidTraining
				}
			}
		}
	}
end

return TacPveTech_50046
