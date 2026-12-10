-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50044.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50044", package.seeall)

local TacPveTech_50044 = class("TacPveTech_50044")

function TacPveTech_50044:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceAbilities,
			param = {
				chessType = 10002,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				abilities = {
					{
						id = 50044,
						level = 1
					}
				}
			}
		}
	}
end

return TacPveTech_50044
