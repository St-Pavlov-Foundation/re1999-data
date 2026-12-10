-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50040.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50040", package.seeall)

local TacPveTech_50040 = class("TacPveTech_50040")

function TacPveTech_50040:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10001,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.CavalryChargeTraining
				}
			}
		}
	}
end

return TacPveTech_50040
