-- chunkname: @modules/logic/store/model/ClothesStoreModel.lua

module("modules.logic.store.model.ClothesStoreModel", package.seeall)

local ClothesStoreModel = class("ClothesStoreModel", BaseModel)

function ClothesStoreModel:onInit()
	return
end

function ClothesStoreModel:reInit()
	self:onInit()
end

function ClothesStoreModel:getSkinDiscountActId()
	local entranceCo = StoreConfig.instance:getTabConfig(StoreEnum.StoreTabId.Skin)
	local constId = entranceCo and entranceCo.skindiscount

	if not constId or constId == 0 then
		return 0
	end

	return StoreConfig.instance:getConstAsNum(constId, 0)
end

function ClothesStoreModel:isSkinDiscountActHasGet(actId)
	return ActivityType101Model.instance:isType101RewardGet(actId, 1)
end

function ClothesStoreModel:isSkinDiscountActCouldGet(actId)
	return ActivityType101Model.instance:isType101RewardCouldGet(actId, 1)
end

ClothesStoreModel.instance = ClothesStoreModel.New()

return ClothesStoreModel
