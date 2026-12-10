-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50071.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50071", package.seeall)

local TacPveTech_50071 = class("TacPveTech_50071")

function TacPveTech_50071:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceAbilities,
			param = {
				chessType = 10008,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				abilities = {
					{
						id = 50071,
						level = 1
					}
				}
			}
		}
	}
end

return TacPveTech_50071
