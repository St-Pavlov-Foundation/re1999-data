-- chunkname: @modules/logic/qgameplay/timeline/QTimeline.lua

module("modules.logic.qgameplay.timeline.QTimeline", package.seeall)

local QTimeline = pureTable("QTimeline")

function QTimeline:ctor()
	self.tracks = {}
end

function QTimeline:addTrack(track)
	table.insert(self.tracks, track)
end

function QTimeline:getDuration(context)
	local duration = 0
	local tracks = self.tracks

	for index = 1, #tracks do
		duration = math.max(duration, tracks[index]:getDuration(context))
	end

	return duration
end

return QTimeline
