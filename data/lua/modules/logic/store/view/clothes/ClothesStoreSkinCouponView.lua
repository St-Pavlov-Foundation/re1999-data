-- chunkname: @modules/logic/store/view/clothes/ClothesStoreSkinCouponView.lua

module("modules.logic.store.view.clothes.ClothesStoreSkinCouponView", package.seeall)

local ClothesStoreSkinCouponView = class("ClothesStoreSkinCouponView", BaseView)
local kAutoGetRewardDelay = 2
local kBlockKey = "ClothesStoreSkinCouponView"
local kBlockDelay = 1

function ClothesStoreSkinCouponView:onInitView()
	self._txtdesc = gohelper.findChildTextMesh(self.viewGO, "root/info/scroll_desc/Viewport/Content/#txt_desc")
	self._gocanget = gohelper.findChild(self.viewGO, "root/#go_gift/#go_canget")
	self._gohasget = gohelper.findChild(self.viewGO, "root/#go_gift/#go_hasget")
	self._btnitemicon = gohelper.findChildButtonWithAudio(self.viewGO, "root/#go_gift/#btn_itemicon")
	self._btnclose = gohelper.findChildButtonWithAudio(self.viewGO, "root/#btn_close")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function ClothesStoreSkinCouponView:addEvents()
	self:addClickCb(self._btnclose, self._onClickBtnClose, self)
	self:addClickCb(self._btnitemicon, self._onClickBtnItemIcon, self)
end

function ClothesStoreSkinCouponView:removeEvents()
	self:removeClickCb(self._btnclose)
	self:removeClickCb(self._btnitemicon)
end

function ClothesStoreSkinCouponView:_editableInitView()
	self:_addSelfEvents()
end

function ClothesStoreSkinCouponView:_addSelfEvents()
	self:addEventCb(ActivityController.instance, ActivityEvent.RefreshNorSignActivity, self._refreshView, self)
end

function ClothesStoreSkinCouponView:_removeSelfEvents()
	self:removeEventCb(ActivityController.instance, ActivityEvent.RefreshNorSignActivity, self._refreshView, self)
end

function ClothesStoreSkinCouponView:_onClickBtnClose()
	self:closeThis()
end

function ClothesStoreSkinCouponView:_onClickBtnItemIcon()
	local couldGet = ClothesStoreModel.instance:isSkinDiscountActCouldGet(self._actId)

	if couldGet then
		TaskDispatcher.cancelTask(self._onAutoGetRewardTimeout, self)
		self:_onAutoGetRewardTimeout()

		return
	end

	local bonus = self._actCo and self._actCo.bonus

	if not bonus then
		return
	end

	local itemCos = string.splitToNumber(string.split(bonus, "|")[1], "#")

	MaterialTipController.instance:showMaterialInfo(itemCos[1], itemCos[2])
end

function ClothesStoreSkinCouponView:onUpdateParam()
	self:onOpen()
end

function ClothesStoreSkinCouponView:onOpen()
	self._actId = ClothesStoreModel.instance:getSkinDiscountActId()
	self._actCo = ActivityConfig.instance:getNorSignActivityCo(self._actId, 1)

	AudioMgr.instance:trigger(AudioEnum.Store.play_buff_hero3071_omen_weak)
	self:_refreshView()
	self:_startAutoGetRewardTimer()
end

function ClothesStoreSkinCouponView:_startAutoGetRewardTimer()
	TaskDispatcher.cancelTask(self._onAutoGetRewardTimeout, self)
	UIBlockMgrExtend.setNeedCircleMv(false)
	UIBlockMgr.instance:startBlock(kBlockKey)
	TaskDispatcher.runDelay(self._onAutoGetRewardTimeout, self, kAutoGetRewardDelay)
end

function ClothesStoreSkinCouponView:_onAutoGetRewardTimeout()
	UIBlockMgr.instance:endBlock(kBlockKey)

	local couldGet = ClothesStoreModel.instance:isSkinDiscountActCouldGet(self._actId)

	if not couldGet then
		return
	end

	Activity101Rpc.instance:sendGet101BonusRequest(self._actId, 1, self._onClaimRewardReply, self)
end

function ClothesStoreSkinCouponView:_onClaimRewardReply(_, resultCode)
	if resultCode ~= 0 then
		return
	end

	self:addEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self._onCloseCommonPropView, self)
end

function ClothesStoreSkinCouponView:_onCloseCommonPropView(viewName)
	if viewName ~= ViewName.CommonPropView then
		return
	end

	UIBlockMgrExtend.setNeedCircleMv(false)
	UIBlockMgr.instance:startBlock(kBlockKey)
	TaskDispatcher.runDelay(self._onBlockTimeout, self, kBlockDelay)
end

function ClothesStoreSkinCouponView:_onBlockTimeout()
	UIBlockMgr.instance:endBlock(kBlockKey)
end

function ClothesStoreSkinCouponView:_refreshView()
	local hasGet = ClothesStoreModel.instance:isSkinDiscountActHasGet(self._actId)
	local couldGet = ClothesStoreModel.instance:isSkinDiscountActCouldGet(self._actId)

	gohelper.setActive(self._gocanget, couldGet)
	gohelper.setActive(self._gohasget, hasGet)
end

function ClothesStoreSkinCouponView:onClose()
	TaskDispatcher.cancelTask(self._onAutoGetRewardTimeout, self)
	TaskDispatcher.cancelTask(self._onBlockTimeout, self)
	UIBlockMgr.instance:endBlock(kBlockKey)
end

function ClothesStoreSkinCouponView:onDestroyView()
	self:_removeSelfEvents()
end

return ClothesStoreSkinCouponView
