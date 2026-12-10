-- chunkname: @modules/logic/qgameplay/timeline/clip/QTimelineClip_Notify.lua

module("modules.logic.qgameplay.timeline.clip.QTimelineClip_Notify", package.seeall)

local QTimelineClip_Notify = class("QTimelineClip_Notify", QTimelineClip)

function QTimelineClip_Notify:ctor(startTime, notifyKey, param)
	QTimelineClip_Notify.super.ctor(self, startTime)

	self.isInstantEvent = true
	self.notifyKey = notifyKey
	self.param = param
end

function QTimelineClip_Notify:onExecute(context, playSpeed, elapsedS, player)
	player:dispatchNotify(self.notifyKey, self.param)
end

return QTimelineClip_Notify
