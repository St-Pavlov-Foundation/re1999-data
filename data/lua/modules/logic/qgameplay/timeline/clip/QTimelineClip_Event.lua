-- chunkname: @modules/logic/qgameplay/timeline/clip/QTimelineClip_Event.lua

module("modules.logic.qgameplay.timeline.clip.QTimelineClip_Event", package.seeall)

local QTimelineClip_Event = class("QTimelineClip_Event", QTimelineClip)

function QTimelineClip_Event:ctor(startTime, controller, event, ...)
	QTimelineClip_Event.super.ctor(self, startTime)

	self.isInstantEvent = true
	self._controller = controller
	self._event = event
	self._params = {
		...
	}
end

function QTimelineClip_Event:onExecute()
	self._controller:dispatchEvent(self._event, unpack(self._params))
end

return QTimelineClip_Event
