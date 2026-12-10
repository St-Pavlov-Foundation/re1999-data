-- chunkname: @modules/logic/qgameplay/behaviortree/runtime/QBTCallback.lua

module("modules.logic.qgameplay.behaviortree.runtime.QBTCallback", package.seeall)

local QBTCallback = class("QBTCallback")

function QBTCallback:setData(context, callback, callbackObj)
	self._context = context
	self._callback = callback
	self._callbackObj = callbackObj
end

function QBTCallback:clear()
	self._context = nil
	self._callback = nil
	self._callbackObj = nil
	self._eventSource = nil
	self._eventName = nil
	self._unbind = nil
	self._once = nil
end

function QBTCallback:release()
	self:clear()
end

function QBTCallback:cancel(skipListRemove)
	local context = self._context

	if not context then
		return
	end

	self._context = nil

	local runner = context._runner

	if self._unbind then
		self:_unbind(runner)
	end

	if not skipListRemove then
		local bindings = context._bindings

		for index = #bindings, 1, -1 do
			if bindings[index] == self then
				table.remove(bindings, index)

				break
			end
		end
	end

	runner.world.poolMgr.btCallbackPool:recycle(self)
end

function QBTCallback:bindEvent(eventSource, eventName, priority)
	self._eventSource = eventSource
	self._eventName = eventName
	self._unbind = self._unbindEvent

	self._context._runner:addEventCb(eventSource, eventName, self._onTriggered, self, priority)
end

function QBTCallback:startDelay(delay)
	self._once = true
	self._unbind = self._unbindTimer

	self._context._runner:runDelay(self._onTriggered, self, delay)
end

function QBTCallback:runRepeat(interval)
	self._unbind = self._unbindTimer

	self._context._runner:runRepeat(self._onTriggered, self, interval, true)
end

function QBTCallback:_unbindEvent(runner)
	runner:removeEventCb(self._eventSource, self._eventName, self._onTriggered, self)
end

function QBTCallback:_unbindTimer(runner)
	runner:cancelTask(self._onTriggered, self)
end

function QBTCallback:_onTriggered(...)
	local context = self._context

	if not context then
		return
	end

	local runner = context._runner
	local callback, callbackObj = self._callback, self._callbackObj

	if self._once then
		self:cancel()
	end

	runner:executeCallback(callback, callbackObj, context, ...)
end

return QBTCallback
