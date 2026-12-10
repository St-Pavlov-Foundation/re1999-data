-- chunkname: @modules/logic/store/controller/ClothesStoreController.lua

module("modules.logic.store.controller.ClothesStoreController", package.seeall)

local ClothesStoreController = class("ClothesStoreController", BaseController)

function ClothesStoreController:checkSkinDiscount()
	local actId = ClothesStoreModel.instance:getSkinDiscountActId()

	if actId == 0 or not ActivityType101Model.instance:isOpen(actId) then
		return false
	end

	if ClothesStoreModel.instance:isSkinDiscountActHasGet(actId) then
		return false
	end

	if not ActivityType101Model.instance:isInit(actId) then
		Activity101Rpc.instance:sendGet101InfosRequest(actId, self._onReceiveSkinDiscountInfos, self)

		return true
	end

	if not ViewMgr.instance:isOpen(ViewName.ClothesStoreSkinCouponView) then
		ViewMgr.instance:openView(ViewName.ClothesStoreSkinCouponView)
	end

	return true
end

function ClothesStoreController:checkSkinDiscountInfo()
	local actId = ClothesStoreModel.instance:getSkinDiscountActId()

	if actId == 0 or not ActivityType101Model.instance:isOpen(actId) then
		return
	end

	if ActivityType101Model.instance:isInit(actId) then
		return
	end

	Activity101Rpc.instance:sendGet101InfosRequest(actId)
end

function ClothesStoreController:_onReceiveSkinDiscountInfos(_, resultCode)
	if resultCode ~= 0 then
		return
	end

	local actId = ClothesStoreModel.instance:getSkinDiscountActId()

	if actId == 0 or ClothesStoreModel.instance:isSkinDiscountActHasGet(actId) then
		return
	end

	if not ViewMgr.instance:isOpen(ViewName.ClothesStoreSkinCouponView) then
		ViewMgr.instance:openView(ViewName.ClothesStoreSkinCouponView)
	end
end

ClothesStoreController.instance = ClothesStoreController.New()

return ClothesStoreController
