-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50065.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50065", package.seeall)

local TacPveTech_50065 = class("TacPveTech_50065")

function TacPveTech_50065:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10004,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.EngineerCoinProtection
				}
			}
		}
	}
end

return TacPveTech_50065
