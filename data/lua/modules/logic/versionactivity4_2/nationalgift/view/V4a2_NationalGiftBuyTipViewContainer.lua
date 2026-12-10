-- chunkname: @modules/logic/versionactivity4_2/nationalgift/view/V4a2_NationalGiftBuyTipViewContainer.lua

module("modules.logic.versionactivity4_2.nationalgift.view.V4a2_NationalGiftBuyTipViewContainer", package.seeall)

local V4a2_NationalGiftBuyTipViewContainer = class("V4a2_NationalGiftBuyTipViewContainer", NationalGiftBuyTipViewContainer)

function V4a2_NationalGiftBuyTipViewContainer:buildViews()
	local views = {}

	table.insert(views, V4a2_NationalGiftBuyTipView.New())

	return views
end

return V4a2_NationalGiftBuyTipViewContainer
