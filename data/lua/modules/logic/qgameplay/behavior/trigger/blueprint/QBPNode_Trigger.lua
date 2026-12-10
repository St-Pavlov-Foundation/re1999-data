-- chunkname: @modules/logic/qgameplay/behavior/trigger/blueprint/QBPNode_Trigger.lua

module("modules.logic.qgameplay.behavior.trigger.blueprint.QBPNode_Trigger", package.seeall)

local QBPNode_Trigger = class("QBPNode_Trigger", QBPNode_EventEntry)

function QBPNode_Trigger:ctor(trigger, behaviorMgr, eventSource)
	QBPNode_Trigger.super.ctor(self, eventSource, nil, false)

	self._behaviorMgr = behaviorMgr
	self._bindEvents = {}
	self.isStartEntry = false

	if trigger.events then
		for _, event in ipairs(trigger.events) do
			if event == QTriggerEnum.Event.OnTriggerAdd then
				self.isStartEntry = true
			else
				table.insert(self._bindEvents, event)
			end
		end
	end

	self.isEventEntry = #self._bindEvents > 0

	local actionMgr = behaviorMgr.actionMgr
	local parallel = QBPNode_Parallel.New()

	if trigger.actions then
		for _, action in ipairs(trigger.actions) do
			local actionConfig = actionMgr.actions[action[1]]
			local node

			if actionConfig.isNode then
				node = actionConfig.func(actionMgr, action.param)
			else
				node = QBPNode_Action.New(actionMgr, actionConfig.func, QBPEnum.ActionMode.Context, action.param, action[1])
			end

			parallel:addNode(node)
		end
	end

	local condition = QBPNode_TriggerCondition.New(trigger.conditions, behaviorMgr.conditionMgr, {
		parallel
	})

	self:next(condition)
end

function QBPNode_Trigger:onExecute(executor)
	for _, event in ipairs(self._bindEvents) do
		if event == QTriggerEnum.Event.OnTriggerCreate then
			executor:bindAsyncEvent(self.obj, event, self._onEvent)
		else
			executor:bindAsyncEvent(self._behaviorMgr, event, self._onEvent)
		end
	end
end

return QBPNode_Trigger
