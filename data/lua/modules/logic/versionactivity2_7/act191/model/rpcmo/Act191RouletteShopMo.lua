-- chunkname: @modules/logic/versionactivity2_7/act191/model/rpcmo/Act191RouletteShopMo.lua

module("modules.logic.versionactivity2_7.act191.model.rpcmo.Act191RouletteShopMo", package.seeall)

local Act191RouletteShopMo = pureTable("Act191RouletteShopMo")

function Act191RouletteShopMo:init(info)
	self.freeRefreshNum = info.freeRefreshNum
	self.shopRefreshNum = info.shopRefreshNum
	self.freeRotateNum = info.freeRotateNum
	self.freeBuyNum = info.freeBuyNum
	self.rotateNum = info.rotateNum
	self.goods = GameUtil.rpcInfosToList(info.goodsList, Act191RouletteGoodsMo)
end

return Act191RouletteShopMo
