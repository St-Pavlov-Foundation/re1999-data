-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50074.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50074", package.seeall)

local TacPveTech_50074 = class("TacPveTech_50074")

function TacPveTech_50074:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10008,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.HeroSlamHeal
				}
			}
		}
	}
end

return TacPveTech_50074
