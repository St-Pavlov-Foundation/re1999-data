-- chunkname: @modules/logic/qgameplay/timeline/base/QTimelineClip.lua

module("modules.logic.qgameplay.timeline.base.QTimelineClip", package.seeall)

local QTimelineClip = class("QTimelineClip")

function QTimelineClip:ctor(startTime, duration)
	self.startTime = startTime
	self.duration = duration or 0
	self.evaluateOnStart = false
	self.isInstantEvent = false
end

function QTimelineClip:onExecute(context, playSpeed, elapsedS, player)
	return
end

function QTimelineClip:onStop(runtimeData, context)
	return
end

function QTimelineClip:getEndTime(context)
	return self.startTime + self.duration
end

return QTimelineClip
