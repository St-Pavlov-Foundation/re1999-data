-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50073.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50073", package.seeall)

local TacPveTech_50073 = class("TacPveTech_50073")

function TacPveTech_50073:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10008,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.HeroSlamFinale
				}
			}
		}
	}
end

return TacPveTech_50073
