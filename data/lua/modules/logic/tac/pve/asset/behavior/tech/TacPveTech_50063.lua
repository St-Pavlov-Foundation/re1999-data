-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50063.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50063", package.seeall)

local TacPveTech_50063 = class("TacPveTech_50063")

function TacPveTech_50063:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10002,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.AssassinLandingDamage
				}
			}
		}
	}
end

return TacPveTech_50063
