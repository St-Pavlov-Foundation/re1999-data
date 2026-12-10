-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50055.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50055", package.seeall)

local TacPveTech_50055 = class("TacPveTech_50055")

function TacPveTech_50055:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10006,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.MageFireballTraining
				}
			}
		}
	}
end

return TacPveTech_50055
