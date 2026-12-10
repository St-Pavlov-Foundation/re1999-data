-- chunkname: @modules/logic/tac/battle/asset/timeline/QTimelineClip_Audio.lua

module("modules.logic.tac.battle.asset.timeline.QTimelineClip_Audio", package.seeall)

local QTimelineClip_Audio = class("QTimelineClip_Audio", QTimelineClip)

function QTimelineClip_Audio:ctor(startTime, audioId)
	QTimelineClip_Audio.super.ctor(self, startTime)

	self.isInstantEvent = true
	self.evaluateOnStart = startTime == 0
	self._audioId = audioId
end

function QTimelineClip_Audio:onExecute(context)
	context.world.audioSystem:playAudio(self._audioId)
end

return QTimelineClip_Audio
