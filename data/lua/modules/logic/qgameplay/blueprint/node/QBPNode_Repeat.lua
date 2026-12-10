-- chunkname: @modules/logic/qgameplay/blueprint/node/QBPNode_Repeat.lua

module("modules.logic.qgameplay.blueprint.node.QBPNode_Repeat", package.seeall)

local QBPNode_Repeat = class("QBPNode_Repeat", QBPNode)

QBPNode_Repeat.isAsync = true

function QBPNode_Repeat:ctor(interval, countLimit, immediatelyExecute, bMaxOncePerFrame)
	QBPNode_Repeat.super.ctor(self)

	self.interval = interval
	self.countLimit = countLimit
	self.immediatelyExecute = immediatelyExecute == true
	self.bMaxOncePerFrame = bMaxOncePerFrame
	self.actions = {}
end

function QBPNode_Repeat:addRepeat(callbackObj, callback)
	table.insert(self.actions, {
		callbackObj = callbackObj,
		callback = callback
	})
end

function QBPNode_Repeat:onExecute(executor)
	local data = executor.data

	data.actionCounter = 0
	data.totalActionCount = self.countLimit

	if data.totalActionCount == 0 then
		executor:reqComplete()

		return
	end

	executor:bindAsyncRunRepeat(self.interval, self._onTimer, self.bMaxOncePerFrame)

	if self.immediatelyExecute then
		self:_performAction(executor, 0)
	end
end

function QBPNode_Repeat:_onTimer(executor, deltaTime)
	self:_performAction(executor, deltaTime)
end

function QBPNode_Repeat:_performAction(executor, deltaTime)
	local data = executor.data

	data.actionCounter = data.actionCounter + 1

	local isLastAction = data.totalActionCount and data.actionCounter >= data.totalActionCount
	local isComplete = self:performActions(executor, deltaTime)

	if isLastAction or isComplete then
		executor:reqComplete()
	end
end

function QBPNode_Repeat:performActions(executor, deltaTime)
	local actions = self.actions

	for index = 1, #actions do
		local action = actions[index]

		if action.callback(action.callbackObj, executor.handler, deltaTime) == true then
			return true
		end
	end
end

return QBPNode_Repeat
