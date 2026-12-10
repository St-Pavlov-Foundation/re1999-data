-- chunkname: @modules/logic/store/view/clothes/ClothesStoreSkinCouponViewContainer.lua

module("modules.logic.store.view.clothes.ClothesStoreSkinCouponViewContainer", package.seeall)

local ClothesStoreSkinCouponViewContainer = class("ClothesStoreSkinCouponViewContainer", BaseViewContainer)

function ClothesStoreSkinCouponViewContainer:buildViews()
	local views = {}

	table.insert(views, ClothesStoreSkinCouponView.New())

	return views
end

return ClothesStoreSkinCouponViewContainer
