-- chunkname: @modules/logic/qgameplay/behaviortree/runtime/QBTContext.lua

module("modules.logic.qgameplay.behaviortree.runtime.QBTContext", package.seeall)

local QBTContext = class("QBTContext")

function QBTContext:ctor()
	self._bindings = {}
end

function QBTContext:setData(runner, node, runId)
	self._runner = runner
	self.owner = runner.owner
	self._node = node
	self._runId = runId
end

function QBTContext:clear()
	self:_cancelBindings()

	self._runner = nil
	self.owner = nil
	self._node = nil
	self._runId = nil
end

function QBTContext:release()
	self:clear()

	self._bindings = nil
end

function QBTContext:_cancelBindings()
	local bindings = self._bindings
	local count = #bindings

	if count == 0 then
		return
	end

	for index = count, 1, -1 do
		local binding = bindings[index]

		bindings[index] = nil

		binding:cancel(true)
	end
end

function QBTContext:get(key, defaultValue)
	return self._runner.blackboard:get(key, defaultValue)
end

function QBTContext:set(key, value)
	self._runner.blackboard:set(key, value)
end

function QBTContext:finish(status)
	assert(status == QBTDefine.NodeResult.Succeeded or status == QBTDefine.NodeResult.Failed, "节点只能以成功或失败结束")

	local runner = self._runner

	if not runner then
		return
	end

	local instance = runner.instance

	if instance.activeTask ~= self._node or instance.taskRunId ~= self._runId or instance.taskState ~= QBTDefine.NodeState.Executing then
		return
	end

	runner:_completeActiveTask(status)
end

function QBTContext:finishAbort()
	local runner = self._runner

	if not runner then
		return
	end

	local instance = runner.instance

	if instance.activeTask ~= self._node or instance.taskRunId ~= self._runId or instance.taskState ~= QBTDefine.NodeState.Aborting then
		return
	end

	runner:_completeAbortingTask()
end

function QBTContext:isAborting()
	local runner = self._runner

	if not runner then
		return false
	end

	local instance = runner.instance

	return instance.activeTask == self._node and instance.taskRunId == self._runId and instance.taskState == QBTDefine.NodeState.Aborting
end

function QBTContext:bindEvent(eventSource, eventName, callback, callbackObj, priority)
	local binding = self:_createBinding(callback, callbackObj)

	binding:bindEvent(eventSource or self._runner, eventName, priority)

	return binding
end

function QBTContext:startDelay(delay, callback, callbackObj)
	local binding = self:_createBinding(callback, callbackObj)

	binding:startDelay(delay)

	return binding
end

function QBTContext:runRepeat(interval, callback, callbackObj)
	local binding = self:_createBinding(callback, callbackObj)

	binding:runRepeat(interval)

	return binding
end

function QBTContext:_createBinding(callback, callbackObj)
	local binding = self._runner.world.poolMgr.btCallbackPool:get(nil, self, callback, callbackObj)
	local bindings = self._bindings

	bindings[#bindings + 1] = binding

	return binding
end

return QBTContext
