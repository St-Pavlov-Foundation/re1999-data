-- chunkname: @modules/logic/warmup/define/WarmUpEnum.lua

module("modules.logic.warmup.define.WarmUpEnum", package.seeall)

local WarmUpEnum = _M

WarmUpEnum.EpisodeState = {
	Done = 1999,
	SwipeDone = 1,
	None = 0
}
WarmUpEnum.DragState = {
	FirstUnlocked = 0,
	Relocked = -2,
	FirstLocked = -1
}

return WarmUpEnum
