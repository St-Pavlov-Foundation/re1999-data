-- chunkname: @modules/logic/versionactivity4_2/orangewhite/controller/OrangeWhiteEvent.lua

module("modules.logic.versionactivity4_2.orangewhite.controller.OrangeWhiteEvent", package.seeall)

local OrangeWhiteEvent = _M
local _get = GameUtil.getUniqueTb()

OrangeWhiteEvent.OnClickAllTaskFinish = _get()
OrangeWhiteEvent.GuideCutSceneEnd = _get()

return OrangeWhiteEvent
