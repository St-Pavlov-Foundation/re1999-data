-- chunkname: @modules/logic/versionactivity2_7/act191/model/Act191NodeDetailMO.lua

module("modules.logic.versionactivity2_7.act191.model.Act191NodeDetailMO", package.seeall)

local Act191NodeDetailMO = pureTable("Act191NodeDetailMO")

function Act191NodeDetailMO:init(str)
	local isOk, result = pcall(cjson.decode, str)

	if not isOk then
		logError("json非法: Act191NodeDetailMO")

		return
	end

	self.type = result.type
	self.shopId = result.shopId
	self.shopFreshNum = result.shopFreshNum
	self.freeRefreshNum = result.freeRefreshNum
	self.shopPosMap = result.shopPosMap
	self.boughtSet = result.boughtSet
	self.enhanceList = result.enhanceList
	self.enhanceNumList = result.enhanceNumList
	self.eventId = result.eventId
	self.fightEventId = result.fightEventId

	if result.matchInfo then
		self.matchInfo = GameUtil.rpcInfoToMo(result.matchInfo, Act191MatchMO)
	end

	self.replaceNum = result.replaceNum
	self.changeItemList = result.changeItemList

	if result.rouletteShop then
		self.rouletteShop = GameUtil.rpcInfoToMo(result.rouletteShop, Act191RouletteShopMo)
	end
end

return Act191NodeDetailMO
