-- chunkname: @modules/logic/college/view/order/CollegeOrderTabItem.lua

module("modules.logic.college.view.order.CollegeOrderTabItem", package.seeall)

local CollegeOrderTabItem = class("CollegeOrderTabItem", LuaCompBase)

function CollegeOrderTabItem:init(go)
	self._imagebg = gohelper.findChildImage(go, "#go_info/#image_bg")
	self._goEffectR = gohelper.findChild(go, "#go_info/#image_bg/#R")
	self._goEffectSR = gohelper.findChild(go, "#go_info/#image_bg/#SR")
	self._goEffectSSR = gohelper.findChild(go, "#go_info/#image_bg/#SSR")
	self._goselect = gohelper.findChild(go, "#go_select")
	self._goinfo = gohelper.findChild(go, "#go_info")
	self._startAnimator = gohelper.findComponentAnim(self._goinfo)
	self._txttitle = gohelper.findChildTextMesh(go, "#go_info/layout/#txt_title")
	self._gofinishround = gohelper.findChild(go, "#go_info/layout/#go_finishround")
	self._txtfinishround = gohelper.findChildTextMesh(go, "#go_info/layout/#go_finishround/#txt_leftround")
	self._goleftround = gohelper.findChild(go, "#go_info/layout/#go_leftround")
	self._txtleftround = gohelper.findChildTextMesh(go, "#go_info/layout/#go_leftround/#txt_finishround")
	self._golock = gohelper.findChild(go, "#go_lock")
	self._btnclick = gohelper.findChildButtonWithAudio(go, "#btn_click")
end

function CollegeOrderTabItem:addEventListeners()
	self._btnclick:AddClickListener(self._onClick, self)
	CollegeController.instance:registerCallback(CollegeEvent.ClickOrderTab, self._onTabClick, self)
end

function CollegeOrderTabItem:removeEventListeners()
	self._btnclick:RemoveClickListener()
	CollegeController.instance:unregisterCallback(CollegeEvent.ClickOrderTab, self._onTabClick, self)
end

function CollegeOrderTabItem:setTabData(orderPropMo, buildingLv, index)
	self._orderPropMo = orderPropMo
	self._buildingLv = buildingLv
	self._index = index
	self._lastOrderState = nil

	local orderMo = self._orderPropMo.orders[self._index]

	gohelper.setActive(self._goinfo, orderMo)
	gohelper.setActive(self._golock, not orderMo)
	gohelper.setActive(self._goselect, index == 1)

	if orderMo then
		self:_refreshOrder(orderMo)
	end
end

function CollegeOrderTabItem:_refreshOrder(orderMo)
	local started = self._lastOrderState == CollegeEnum.OrderState.None and orderMo.state == CollegeEnum.OrderState.Doing

	self._lastOrderState = orderMo.state

	gohelper.setActive(self._goEffectR, orderMo.co.rarity == 2)
	gohelper.setActive(self._goEffectSR, orderMo.co.rarity == 3)
	gohelper.setActive(self._goEffectSSR, orderMo.co.rarity == 4)
	UISpriteSetMgr.instance:setCollegeSprite(self._imagebg, "college_order_list_bg" .. orderMo.co.rarity)

	self._txttitle.text = orderMo.co.name

	gohelper.setActive(self._gofinishround, orderMo.state == CollegeEnum.OrderState.Doing)
	gohelper.setActive(self._goleftround, orderMo.state == CollegeEnum.OrderState.None)

	local curRound = CollegeModel.instance:getSceneMo().prop.round

	if orderMo.state == CollegeEnum.OrderState.Doing then
		self._txtfinishround.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("college_order_finishround"), orderMo.finishRound - curRound)
	elseif orderMo.state == CollegeEnum.OrderState.None then
		self._txtleftround.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("college_order_expiredround"), orderMo.expiredRound - curRound)
	end

	if started then
		self._startAnimator:Play("leveup", 0, 0)
	end

	return started
end

function CollegeOrderTabItem:_onClick()
	if not self._orderPropMo.orders[self._index] then
		GameFacade.showToast(ToastEnum.CollegeCharacterOrder_Lock, self._buildingLv)

		return
	end

	CollegeController.instance:dispatchEvent(CollegeEvent.ClickOrderTab, self._index)
end

function CollegeOrderTabItem:_onTabClick(index)
	gohelper.setActive(self._goselect, index == self._index)
end

return CollegeOrderTabItem
