-- chunkname: @modules/logic/qgameplay/blueprint/base/QBPExecutor.lua

module("modules.logic.qgameplay.blueprint.base.QBPExecutor", package.seeall)

local QBPExecutor = class("QBPExecutor", QObject)

QBPExecutor.EmptyEventParams = {}

function QBPExecutor:onInitData()
	self._asyncBindings = {}
	self.data = {}
end

function QBPExecutor:onSetData(runner, node, parentScope, handler, eventParams, allowStopping)
	self.runner = runner
	self.node = node
	self.parentScope = parentScope
	self.handler = handler
	self.eventParams = eventParams or parentScope and parentScope.eventParams or QBPExecutor.EmptyEventParams
	self.allowStopping = allowStopping == true
	self.state = QBPEnum.ExecutorState.Running
	self._handlerIndex = nil
	self._parentIndex = nil

	handler:addExecutor(self)

	if parentScope then
		parentScope:addChildExecutor(self)
	end
end

function QBPExecutor:onDisable()
	local node = self.node

	self.state = QBPEnum.ExecutorState.Closed

	self:_recycleAsyncBindings()

	if node then
		node:onCleanup(self)
	end

	tabletool.clear(self.data)

	if self.parentScope then
		self.parentScope:removeChildExecutor(self)

		self.parentScope = nil
	end

	if self.handler then
		self.handler:removeExecutor(self)

		self.handler = nil
	end

	self.runner = nil
	self.node = nil
	self.eventParams = nil
	self.allowStopping = nil
	self._handlerIndex = nil
	self._parentIndex = nil
end

function QBPExecutor:onRelease()
	self._asyncBindings = nil
	self.data = nil
end

function QBPExecutor:getContext()
	return self.handler.context
end

function QBPExecutor:reqComplete(nextNodes)
	if self.state ~= QBPEnum.ExecutorState.Running then
		return
	end

	self:stopWaiting(QBPEnum.ExecutorState.Completing)
	self.runner:scheduleCompleteExecutor(self, nextNodes or self.node.nextNodes)
end

function QBPExecutor:stopWaiting(state)
	self.state = state

	self:_recycleAsyncBindings()
	self:cleanEventsByPos(1)
	self:cleanTimersByPos(1)
end

function QBPExecutor:bindAsync(callback)
	local asyncBinding = self.runner._pool.asyncBindingPool:get(nil, self, callback)
	local bindings = self._asyncBindings

	bindings[#bindings + 1] = asyncBinding

	return asyncBinding
end

function QBPExecutor:bindAsyncEvent(eventSource, eventName, callback, priority)
	local asyncBinding = self:bindAsync(callback)

	self:addEventCb(eventSource, eventName, asyncBinding.onAsyncCallback, asyncBinding, priority)
end

function QBPExecutor:bindAsyncRunDelay(delay, callback)
	local asyncBinding = self:bindAsync(callback)

	self:runDelay(asyncBinding.onAsyncCallback, asyncBinding, delay)
end

function QBPExecutor:bindAsyncRunRepeat(interval, callback, bMaxOncePerFrame)
	local asyncBinding = self:bindAsync(callback)

	self:runRepeat(asyncBinding.onAsyncCallback, asyncBinding, interval, bMaxOncePerFrame)
end

function QBPExecutor:_recycleAsyncBindings()
	local asyncBindings = self._asyncBindings
	local count = #asyncBindings

	if count == 0 then
		return
	end

	local asyncBindingPool = self.runner._pool.asyncBindingPool

	for index = count, 1, -1 do
		asyncBindingPool:recycle(asyncBindings[index])

		asyncBindings[index] = nil
	end
end

return QBPExecutor
