-- chunkname: @modules/logic/versionactivity2_7/act191/model/rpcmo/Act191RouletteSpanMo.lua

module("modules.logic.versionactivity2_7.act191.model.rpcmo.Act191RouletteSpanMo", package.seeall)

local Act191RouletteSpanMo = pureTable("Act191RouletteSpanMo")

function Act191RouletteSpanMo:init(info)
	self.position = info.position
	self.parts = GameUtil.rpcInfoToMo(info.parts, Act191RoulettePartsMo, self.parts)
end

return Act191RouletteSpanMo
