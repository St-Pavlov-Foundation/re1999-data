-- chunkname: @modules/logic/qgameplay/timeline/base/QTimelineTrack.lua

module("modules.logic.qgameplay.timeline.base.QTimelineTrack", package.seeall)

local QTimelineTrack = pureTable("QTimelineTrack")

function QTimelineTrack:ctor()
	self.clips = {}
end

function QTimelineTrack:addClip(clip)
	table.insert(self.clips, clip)
	table.sort(self.clips, self._compareClipStart)
end

function QTimelineTrack:getDuration(context)
	local duration = 0
	local clips = self.clips

	for index = 1, #clips do
		duration = math.max(duration, clips[index]:getEndTime(context))
	end

	return duration
end

function QTimelineTrack._compareClipStart(a, b)
	if a.startTime ~= b.startTime then
		return a.startTime < b.startTime
	end

	return a.evaluateOnStart and not b.evaluateOnStart
end

return QTimelineTrack
