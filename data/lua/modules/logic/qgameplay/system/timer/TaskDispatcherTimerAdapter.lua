-- chunkname: @modules/logic/qgameplay/system/timer/TaskDispatcherTimerAdapter.lua

module("modules.logic.qgameplay.system.timer.TaskDispatcherTimerAdapter", package.seeall)

local TaskDispatcherTimerAdapter = class("TaskDispatcherTimerAdapter")

function TaskDispatcherTimerAdapter:scheduleDelay(callback, cbObj, delay, completeCallback, completeObj)
	local handle = {
		userCallback = callback,
		userCbObj = cbObj,
		completeCallback = completeCallback,
		completeObj = completeObj,
		timerManager = self
	}

	handle.callback = self._onDelay
	handle.cbObj = handle

	TaskDispatcher.runDelay(handle.callback, handle.cbObj, delay)

	return handle
end

function TaskDispatcherTimerAdapter._onDelay(handle)
	xpcall(handle.userCallback, __G__TRACKBACK__, handle.userCbObj, Time.deltaTime)

	if handle.completeCallback then
		handle.completeCallback(handle.completeObj, handle.timerManager, handle)
	end
end

function TaskDispatcherTimerAdapter:scheduleRepeat(callback, cbObj, interval)
	local handle = {
		userCallback = callback,
		userCbObj = cbObj
	}

	handle.callback = self._onRepeat
	handle.cbObj = handle

	TaskDispatcher.runRepeat(handle.callback, handle.cbObj, interval)

	return handle
end

function TaskDispatcherTimerAdapter._onRepeat(handle)
	handle.userCallback(handle.userCbObj, Time.deltaTime)
end

function TaskDispatcherTimerAdapter:cancel(handle)
	if handle then
		handle.completeCallback = nil

		TaskDispatcher.cancelTask(handle.callback, handle.cbObj)
	end
end

return TaskDispatcherTimerAdapter
