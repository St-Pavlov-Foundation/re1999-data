-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50037.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50037", package.seeall)

local TacPveTech_50037 = class("TacPveTech_50037")

function TacPveTech_50037:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10000,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.BlockHeal
				}
			}
		}
	}
end

return TacPveTech_50037
