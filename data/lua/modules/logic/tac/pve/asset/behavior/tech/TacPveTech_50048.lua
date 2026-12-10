-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50048.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50048", package.seeall)

local TacPveTech_50048 = class("TacPveTech_50048")

function TacPveTech_50048:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceAbilities,
			param = {
				chessType = 10003,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				abilities = {
					{
						id = 50048,
						level = 1
					}
				}
			}
		}
	}
end

return TacPveTech_50048
