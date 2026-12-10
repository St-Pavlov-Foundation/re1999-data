-- chunkname: @modules/logic/qgameplay/behavior/trigger/QTriggerEnum.lua

module("modules.logic.qgameplay.behavior.trigger.QTriggerEnum", package.seeall)

local QTriggerEnum = _M

QTriggerEnum.get = GameUtil.getUniqueTb()

local _get = QTriggerEnum.get

QTriggerEnum.Event = {
	OnTriggerCreate = _get(),
	OnTriggerAdd = _get()
}

return QTriggerEnum
