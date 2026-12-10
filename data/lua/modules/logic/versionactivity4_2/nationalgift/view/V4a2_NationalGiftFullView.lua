-- chunkname: @modules/logic/versionactivity4_2/nationalgift/view/V4a2_NationalGiftFullView.lua

module("modules.logic.versionactivity4_2.nationalgift.view.V4a2_NationalGiftFullView", package.seeall)

local V4a2_NationalGiftFullView = class("V4a2_NationalGiftFullView", NationalGiftFullView)

function V4a2_NationalGiftFullView:_editableInitView()
	V4a2_NationalGiftFullView.super._editableInitView(self)

	self._gonode6 = gohelper.findChild(self.viewGO, "content/#go_node6")

	if not self._txtPrice then
		self._txtPrice = gohelper.findChildText(self.viewGO, "#btn_Buy/txt_Buy")
	end

	self._btntips = gohelper.findChildButtonWithAudio(self.viewGO, "icon/#btn_click")
end

function V4a2_NationalGiftFullView:addEvents()
	self._btnBuy:AddClickListener(self._btnBuyOnClick, self)
	self._btntips:AddClickListener(self._btntipsOnClick, self)
end

function V4a2_NationalGiftFullView:removeEvents()
	self._btnBuy:RemoveClickListener()
	self._btntips:RemoveClickListener()
end

function V4a2_NationalGiftFullView:_btntipsOnClick()
	local desc = CommonConfig.instance:getConstStr(ConstEnum.V4a2_NationalGiftDesc)

	HelpController.instance:openStoreTipView(desc)
end

function V4a2_NationalGiftFullView:_refreshBonusItems()
	local bonusCos = NationalGiftConfig.instance:getBonusCos()

	for _, bonusCo in ipairs(bonusCos) do
		local nodeGo = self["_gonode" .. tostring(bonusCo.id)]

		if nodeGo then
			if not self._bonusItems[bonusCo.id] then
				self._bonusItems[bonusCo.id] = V4a2_NationalGiftFullBonusItem.New()

				self._bonusItems[bonusCo.id]:init(nodeGo, bonusCo)
			end

			self._bonusItems[bonusCo.id]:refresh()
		end
	end
end

return V4a2_NationalGiftFullView
