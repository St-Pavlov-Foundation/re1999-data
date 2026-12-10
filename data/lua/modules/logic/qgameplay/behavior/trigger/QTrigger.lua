-- chunkname: @modules/logic/qgameplay/behavior/trigger/QTrigger.lua

module("modules.logic.qgameplay.behavior.trigger.QTrigger", package.seeall)

local QTrigger = class("QTrigger", QComponent)

function QTrigger:onInitData(behaviorMgr)
	self.behaviorMgr = behaviorMgr
	self.runner = self:addComponentByObject(QBPRunner.New())
end

function QTrigger:onDisable()
	self.runner:requestStopAllHandlers()
end

function QTrigger:onRelease()
	self.behaviorMgr = nil
	self.runner = nil
end

function QTrigger:addTrigger(asset, completeCallback, completeCallbackObj, context)
	local triggers = {}

	for _, trigger in ipairs(asset.triggers) do
		table.insert(triggers, QBPNode_Trigger.New(trigger, self.behaviorMgr, self))
	end

	local handler = self.runner:createHandler(triggers, context, completeCallback, completeCallbackObj)

	self.runner:executeByHandler(handler)

	return handler.id
end

function QTrigger:removeTrigger(id)
	self.runner:requestStopHandler(id)
end

return QTrigger
