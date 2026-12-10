-- chunkname: @modules/logic/versionactivity2_7/act191/model/rpcmo/Act191RouletteInfoMo.lua

module("modules.logic.versionactivity2_7.act191.model.rpcmo.Act191RouletteInfoMo", package.seeall)

local Act191RouletteInfoMo = pureTable("Act191RouletteInfoMo")

function Act191RouletteInfoMo:init(info)
	self.roulette = GameUtil.rpcInfoToMo(info.roulette, Act191RouletteMo, self.roulette)
	self.parts, self.partsMap = GameUtil.rpcInfosToListAndMap(info.warehouse, Act191RoulettePartsMo, "uid", self.partsMap)
	self.logs = GameUtil.rpcInfosToList(info.log, Act191RouletteLogMo)

	for i = 1, math.floor(#self.parts / 2) do
		local j = #self.parts - i + 1

		self.parts[i], self.parts[j] = self.parts[j], self.parts[i]
	end
end

function Act191RouletteInfoMo:getWarehouseLimitCount()
	if not self.warehouseLimitCount then
		self.warehouseLimitCount = tonumber(Activity191Config.instance:getRouletteConstValue(Activity191Enum.RouletteConst.WarehouseCntMax))
	end

	return self.warehouseLimitCount
end

function Act191RouletteInfoMo:isWarehouseFull(addCount)
	addCount = addCount or 0

	return #self.parts + addCount >= self:getWarehouseLimitCount()
end

function Act191RouletteInfoMo:getBallsInWarehouse()
	local list = {}

	for _, v in ipairs(self.parts) do
		if v.config.type == Activity191Enum.WheelPartType.Ball then
			list[#list + 1] = v
		end
	end

	return list
end

return Act191RouletteInfoMo
