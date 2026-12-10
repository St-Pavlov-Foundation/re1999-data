-- chunkname: @modules/logic/qgameplay/behaviortree/define/QBTDefine.lua

module("modules.logic.qgameplay.behaviortree.define.QBTDefine", package.seeall)

local QBTDefine = _M
local _get = GameUtil.getUniqueTb()

QBTDefine.ExecutionMode = {
	SingleRun = _get(),
	Looped = _get()
}
QBTDefine.TickGroup = {
	PrePhysics = _get(),
	PostPhysics = _get()
}
QBTDefine.RunnerState = {
	Inactive = _get(),
	Running = _get(),
	Stopping = _get(),
	Stopped = _get(),
	Completed = _get(),
	Error = _get()
}
QBTDefine.StopMode = {
	Safe = _get(),
	Forced = _get()
}
QBTDefine.NodeState = {
	Inactive = _get(),
	Executing = _get(),
	Exiting = _get(),
	Aborting = _get()
}
QBTDefine.NodeResult = {
	Succeeded = _get(),
	Failed = _get(),
	Aborted = _get(),
	InProgress = _get()
}
QBTDefine.FlowAbortMode = {
	None = _get(),
	LowerPriority = _get(),
	Self = _get(),
	Both = _get()
}
QBTDefine.SimpleParallelMode = {
	Immediate = _get(),
	Delayed = _get()
}

return QBTDefine
