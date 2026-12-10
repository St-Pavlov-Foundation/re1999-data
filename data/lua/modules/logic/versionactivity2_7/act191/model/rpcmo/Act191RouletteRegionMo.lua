-- chunkname: @modules/logic/versionactivity2_7/act191/model/rpcmo/Act191RouletteRegionMo.lua

module("modules.logic.versionactivity2_7.act191.model.rpcmo.Act191RouletteRegionMo", package.seeall)

local Act191RouletteRegionMo = pureTable("Act191RouletteRegionMo")

function Act191RouletteRegionMo:init(info)
	self.beginPos = info.beginPos
	self.endPos = info.endPos
end

return Act191RouletteRegionMo
