-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50059.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50059", package.seeall)

local TacPveTech_50059 = class("TacPveTech_50059")

function TacPveTech_50059:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateLeaderAbility,
			param = {
				level = 1,
				abilityId = 50059
			}
		}
	}
end

return TacPveTech_50059
