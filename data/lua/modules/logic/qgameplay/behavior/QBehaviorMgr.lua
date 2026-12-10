-- chunkname: @modules/logic/qgameplay/behavior/QBehaviorMgr.lua

module("modules.logic.qgameplay.behavior.QBehaviorMgr", package.seeall)

local QBehaviorMgr = class("QBehaviorMgr", QComponent)

function QBehaviorMgr:onInitData()
	self.runner = self:addComponentByObject(QBPRunner.New())
end

function QBehaviorMgr:onDisable()
	self.runner:requestStopAllHandlers()
end

function QBehaviorMgr:onRelease()
	self.conditionMgr = nil
	self.actionMgr = nil
	self.runner = nil
end

function QBehaviorMgr:addTrigger(asset, context)
	local trigger = self:addComponentByObject(QTrigger.New(self))

	trigger:addTrigger(asset, nil, nil, context)

	return trigger
end

function QBehaviorMgr:removeTrigger(trigger)
	trigger:dispose()
	trigger:release()
	self:removeComponentByObject(trigger)
end

function QBehaviorMgr:checkCondition(conditionType, param)
	return self.conditionMgr:check(conditionType, param)
end

function QBehaviorMgr:executeAction(actionType, param, context)
	local action = self.actionMgr.actions[actionType]

	if action.isNode then
		local node = action.func(self.actionMgr, param)

		self.runner:execute({
			QBPNode_Start.New(node)
		}, context)
	else
		action.func(self.actionMgr, context, nil, param, actionType)
	end
end

return QBehaviorMgr
