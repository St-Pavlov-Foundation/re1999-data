-- chunkname: @modules/logic/versionactivity4_2/nationalgift/view/V4a2_NationalGiftBuyTipView.lua

module("modules.logic.versionactivity4_2.nationalgift.view.V4a2_NationalGiftBuyTipView", package.seeall)

local V4a2_NationalGiftBuyTipView = class("V4a2_NationalGiftBuyTipView", NationalGiftBuyTipView)

function V4a2_NationalGiftBuyTipView:_editableInitView()
	V4a2_NationalGiftBuyTipView.super._editableInitView(self)

	self._gobonusitem = gohelper.findChild(self.viewGO, "#scroll_desc/Viewport/Content/#go_bonusitem")

	gohelper.setActive(self._gobonusitem, false)
end

function V4a2_NationalGiftBuyTipView:_btnclickOnClick()
	local desc = CommonConfig.instance:getConstStr(ConstEnum.V4a2_NationalGiftDesc)

	HelpController.instance:openStoreTipView(desc)
end

function V4a2_NationalGiftBuyTipView:_refreshBonusItems()
	local bonusCos = NationalGiftConfig.instance:getBonusCos()

	for _, bonusCo in ipairs(bonusCos) do
		if not self._bonusItems[bonusCo.id] then
			self._bonusItems[bonusCo.id] = V4a2_NationalGiftBuyTipBonusItem.New()

			local go = gohelper.cloneInPlace(self._gobonusitem)

			self._bonusItems[bonusCo.id]:init(go, bonusCo)
		end

		self._bonusItems[bonusCo.id]:refresh()
	end
end

return V4a2_NationalGiftBuyTipView
