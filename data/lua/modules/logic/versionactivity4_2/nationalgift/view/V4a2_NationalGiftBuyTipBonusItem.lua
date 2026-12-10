-- chunkname: @modules/logic/versionactivity4_2/nationalgift/view/V4a2_NationalGiftBuyTipBonusItem.lua

module("modules.logic.versionactivity4_2.nationalgift.view.V4a2_NationalGiftBuyTipBonusItem", package.seeall)

local V4a2_NationalGiftBuyTipBonusItem = class("V4a2_NationalGiftBuyTipBonusItem", NationalGiftBuyTipBonusItem)

function V4a2_NationalGiftBuyTipBonusItem:_initItem()
	V4a2_NationalGiftBuyTipBonusItem.super._initItem(self)

	self._godays = gohelper.findChild(self.go, "go_days")
	self._txtdays = gohelper.findChildText(self.go, "go_days/#txt_days")
end

function V4a2_NationalGiftBuyTipBonusItem:refresh()
	V4a2_NationalGiftBuyTipBonusItem.super.refresh(self)

	local showDays = self._config.id > 1

	gohelper.setActive(self._godays, showDays)

	if showDays and self._txtdays then
		self._txtdays.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("v4a2_nationgal_gift_day_tip"), self._config.id)
	end
end

return V4a2_NationalGiftBuyTipBonusItem
