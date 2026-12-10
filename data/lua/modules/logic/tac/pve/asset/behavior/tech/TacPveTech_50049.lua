-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50049.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50049", package.seeall)

local TacPveTech_50049 = class("TacPveTech_50049")

function TacPveTech_50049:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10004,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.EngineerCoinTraining
				}
			}
		}
	}
end

return TacPveTech_50049
