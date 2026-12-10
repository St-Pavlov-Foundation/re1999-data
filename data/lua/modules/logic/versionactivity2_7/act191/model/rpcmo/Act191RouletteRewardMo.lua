-- chunkname: @modules/logic/versionactivity2_7/act191/model/rpcmo/Act191RouletteRewardMo.lua

module("modules.logic.versionactivity2_7.act191.model.rpcmo.Act191RouletteRewardMo", package.seeall)

local Act191RouletteRewardMo = pureTable("Act191RouletteRewardMo")

function Act191RouletteRewardMo:init(info)
	self.type = info.type

	local result = GameUtil.jsonDecode(info.paramJson)

	if result then
		self.heroId = result.heroId
		self.enhanceId = result.enhenceId
		self.coin = result.coin
	end
end

return Act191RouletteRewardMo
