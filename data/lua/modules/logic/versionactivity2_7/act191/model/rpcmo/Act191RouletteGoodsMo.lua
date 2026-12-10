-- chunkname: @modules/logic/versionactivity2_7/act191/model/rpcmo/Act191RouletteGoodsMo.lua

module("modules.logic.versionactivity2_7.act191.model.rpcmo.Act191RouletteGoodsMo", package.seeall)

local Act191RouletteGoodsMo = pureTable("Act191RouletteGoodsMo")

function Act191RouletteGoodsMo:init(info)
	self.parts = GameUtil.rpcInfoToMo(info.parts, Act191RoulettePartsMo, self.parts)
	self.status = info.status
end

return Act191RouletteGoodsMo
