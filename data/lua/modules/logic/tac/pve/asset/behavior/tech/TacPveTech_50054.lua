-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50054.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50054", package.seeall)

local TacPveTech_50054 = class("TacPveTech_50054")

function TacPveTech_50054:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10005,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.ArcherSplitTraining
				}
			}
		}
	}
end

return TacPveTech_50054
