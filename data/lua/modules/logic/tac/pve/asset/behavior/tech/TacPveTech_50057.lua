-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50057.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50057", package.seeall)

local TacPveTech_50057 = class("TacPveTech_50057")

function TacPveTech_50057:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateLeaderAbility,
			param = {
				level = 1,
				abilityId = 50057
			}
		}
	}
end

return TacPveTech_50057
