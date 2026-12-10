-- chunkname: @modules/logic/qgameplay/timeline/clip/QTimelineClip_Action.lua

module("modules.logic.qgameplay.timeline.clip.QTimelineClip_Action", package.seeall)

local QTimelineClip_Action = class("QTimelineClip_Action", QTimelineClip)

function QTimelineClip_Action:ctor(startTime, actionObj, action, ...)
	QTimelineClip_Action.super.ctor(self, startTime)

	self.isInstantEvent = true
	self._actionObj = actionObj
	self._action = action
	self._params = {
		...
	}
end

function QTimelineClip_Action:onExecute(context)
	if context ~= nil then
		self._action(self._actionObj, context, unpack(self._params))
	else
		self._action(self._actionObj, unpack(self._params))
	end
end

return QTimelineClip_Action
