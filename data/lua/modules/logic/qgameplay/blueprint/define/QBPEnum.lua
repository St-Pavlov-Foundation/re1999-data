-- chunkname: @modules/logic/qgameplay/blueprint/define/QBPEnum.lua

module("modules.logic.qgameplay.blueprint.define.QBPEnum", package.seeall)

local QBPEnum = _M
local _get = GameUtil.getUniqueTb()

QBPEnum.RunnerState = {
	Running = _get(),
	Stopping = _get(),
	Stopped = _get(),
	Released = _get()
}
QBPEnum.ExecutionFailurePolicy = {
	AbortBranch = _get(),
	StopRunner = _get()
}
QBPEnum.ExecutorState = {
	Running = _get(),
	Completing = _get(),
	Failed = _get(),
	Closed = _get()
}
QBPEnum.ActionMode = {
	Context = _get(),
	Direct = _get()
}

return QBPEnum
