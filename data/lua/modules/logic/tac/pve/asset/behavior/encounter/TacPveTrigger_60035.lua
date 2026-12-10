-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60035.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60035", package.seeall)

local TacPveTrigger_60035 = class("TacPveTrigger_60035", QTriggerAsset)

function TacPveTrigger_60035:ctor()
	self.triggers = {}

	for _, level in ipairs({
		3,
		5,
		7,
		9
	}) do
		table.insert(self.triggers, {
			events = {
				TacPveTriggerEnum.Event.OnTechLevelUp
			},
			conditions = {
				{
					TacPveTriggerEnum.Condition.TechLevelEqual,
					param = level
				}
			},
			actions = {
				{
					TacActionEnum.Action.GainCapacityLevel
				}
			}
		})
	end
end

return TacPveTrigger_60035
