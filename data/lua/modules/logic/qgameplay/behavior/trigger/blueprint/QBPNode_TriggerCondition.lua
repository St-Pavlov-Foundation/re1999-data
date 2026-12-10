-- chunkname: @modules/logic/qgameplay/behavior/trigger/blueprint/QBPNode_TriggerCondition.lua

module("modules.logic.qgameplay.behavior.trigger.blueprint.QBPNode_TriggerCondition", package.seeall)

local QBPNode_TriggerCondition = class("QBPNode_TriggerCondition", QBPNode_Bool)

function QBPNode_TriggerCondition:ctor(conditions, conditionMgr, trueNodes)
	QBPNode_TriggerCondition.super.ctor(self, trueNodes)

	self._conditions = conditions
	self._conditionMgr = conditionMgr
end

function QBPNode_TriggerCondition:isTrue(handler, eventParams)
	if not self._conditions then
		return true
	end

	for _, condition in ipairs(self._conditions) do
		if not self._conditionMgr:check(condition[1], condition.param, eventParams) then
			return false
		end
	end

	return true
end

return QBPNode_TriggerCondition
