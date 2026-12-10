-- chunkname: @modules/logic/qgameplay/define/QGameplayEnum.lua

module("modules.logic.qgameplay.define.QGameplayEnum", package.seeall)

local QGameplayEnum = _M
local _get = GameUtil.getUniqueTb()

QGameplayEnum.WorldType = {
	TacBattle = _get(),
	TacPve = _get(),
	TacPvp = _get()
}

return QGameplayEnum
