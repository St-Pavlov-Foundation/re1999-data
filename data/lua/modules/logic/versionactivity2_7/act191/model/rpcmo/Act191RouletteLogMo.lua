-- chunkname: @modules/logic/versionactivity2_7/act191/model/rpcmo/Act191RouletteLogMo.lua

module("modules.logic.versionactivity2_7.act191.model.rpcmo.Act191RouletteLogMo", package.seeall)

local Act191RouletteLogMo = pureTable("Act191RouletteLogMo")

function Act191RouletteLogMo:init(info)
	self.reward = GameUtil.rpcInfoToMo(info.reward, Act191RouletteRewardMo, self.reward)
end

return Act191RouletteLogMo
