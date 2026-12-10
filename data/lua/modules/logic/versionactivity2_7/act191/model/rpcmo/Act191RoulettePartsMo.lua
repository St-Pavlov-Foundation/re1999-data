-- chunkname: @modules/logic/versionactivity2_7/act191/model/rpcmo/Act191RoulettePartsMo.lua

module("modules.logic.versionactivity2_7.act191.model.rpcmo.Act191RoulettePartsMo", package.seeall)

local Act191RoulettePartsMo = pureTable("Act191RoulettePartsMo")

function Act191RoulettePartsMo:init(info)
	self.uid = tonumber(info.uid)
	self.partsId = info.partsId
	self.config = Activity191Config.instance:getRoulettePartsCfg(self.partsId)
end

return Act191RoulettePartsMo
