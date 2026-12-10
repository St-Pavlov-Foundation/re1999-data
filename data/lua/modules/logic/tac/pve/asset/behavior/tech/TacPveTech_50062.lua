-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50062.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50062", package.seeall)

local TacPveTech_50062 = class("TacPveTech_50062")

function TacPveTech_50062:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10001,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.CavalryChargeGrowth
				}
			}
		}
	}
end

return TacPveTech_50062
