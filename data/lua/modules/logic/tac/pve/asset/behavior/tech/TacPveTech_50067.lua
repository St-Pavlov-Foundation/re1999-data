-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50067.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50067", package.seeall)

local TacPveTech_50067 = class("TacPveTech_50067")

function TacPveTech_50067:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10006,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.MageIceAreaTraining
				}
			}
		}
	}
end

return TacPveTech_50067
