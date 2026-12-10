-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50052.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50052", package.seeall)

local TacPveTech_50052 = class("TacPveTech_50052")

function TacPveTech_50052:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10005,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.ArcherPiercingTraining
				}
			}
		}
	}
end

return TacPveTech_50052
