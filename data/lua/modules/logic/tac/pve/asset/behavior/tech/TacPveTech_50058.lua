-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50058.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50058", package.seeall)

local TacPveTech_50058 = class("TacPveTech_50058")

function TacPveTech_50058:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10007,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.WarlockIntimidationTraining
				}
			}
		}
	}
end

return TacPveTech_50058
