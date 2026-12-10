-- chunkname: @modules/logic/backpack/helper/ItemConvertHelper.lua

module("modules.logic.backpack.helper.ItemConvertHelper", package.seeall)

local ItemConvertHelper = _M

function ItemConvertHelper.isItemConvert(itemId)
	local funcName = string.format("checkConvert_%s", itemId)
	local func = ItemConvertHelper[funcName]

	if not func then
		return false
	end

	return func(itemId)
end

function ItemConvertHelper.checkConvert_143801()
	return not SummonMainModel.instance:getNewbiePoolExist()
end

function ItemConvertHelper.checkConvert_140149()
	local poolId = SummonEnum.PoolId.HuDeLiYu
	local isDrained = SummonLuckyBagModel.instance:isPoolDrained(poolId)

	if isDrained == nil then
		logWarn(string.format("ItemConvertHelper.checkConvert_140149 卡池 %s 无有效数据, 无法判断是否抽干, 按不转化处理", tostring(poolId)))

		return false
	end

	return isDrained
end

return ItemConvertHelper
