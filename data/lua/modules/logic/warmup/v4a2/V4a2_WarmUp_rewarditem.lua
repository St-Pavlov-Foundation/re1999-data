-- chunkname: @modules/logic/warmup/v4a2/V4a2_WarmUp_rewarditem.lua

module("modules.logic.warmup.v4a2.V4a2_WarmUp_rewarditem", package.seeall)

local V4a2_WarmUp_rewarditem = class("V4a2_WarmUp_rewarditem", RougeSimpleItemBase)

function V4a2_WarmUp_rewarditem:onInitView()
	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4a2_WarmUp_rewarditem:addEvents()
	return
end

function V4a2_WarmUp_rewarditem:removeEvents()
	return
end

function V4a2_WarmUp_rewarditem:_editableInitView()
	V4a2_WarmUp_rewarditem.super._editableInitView(self)

	self._go_hasget = gohelper.findChild(self.viewGO, "go_receive/go_hasget")
	self._goreceive = gohelper.findChild(self.viewGO, "go_receive")
	self._gocanget = gohelper.findChild(self.viewGO, "go_canget")
	self._icon = IconMgr.instance:getCommonPropItemIcon(gohelper.findChild(self.viewGO, "go_icon"))
	self._hasgetAnim = self._go_hasget:GetComponent(gohelper.Type_Animator)

	gohelper.setActive(self._goreceive, true)
end

function V4a2_WarmUp_rewarditem:_getRLOC(episodeId)
	return self:_assetGetViewContainer():getRLOC(episodeId)
end

function V4a2_WarmUp_rewarditem:_getCurSelectedEpisode()
	return WarmUpModel.instance:getCurSelectedEpisode()
end

function V4a2_WarmUp_rewarditem:_isWaitingPlayHasGetAnim()
	return self:_assetGetViewContainer():isWaitingPlayHasGetAnim()
end

function V4a2_WarmUp_rewarditem:setData(mo)
	self._mo = mo

	local episodeId = self:_getCurSelectedEpisode()
	local isRecevied, _, _, canGetReward = self:_getRLOC(episodeId)
	local isShowReceived = isRecevied and not self:_isWaitingPlayHasGetAnim()

	self._icon:setMOValue(mo[1], mo[2], mo[3])
	self._icon:setCountFontSize(42)
	self._icon:setScale(0.5)
	self:_setActive_canget(canGetReward)
	self:_setActive_hasget(isShowReceived)

	if isShowReceived then
		self:_set_Received()
	end
end

local kHasGetAnim = "go_hasget_in"

function V4a2_WarmUp_rewarditem:playAnim_hasget()
	self:_setActive_canget(false)
	self:_setActive_hasget(true)
	self._hasgetAnim:Play(kHasGetAnim, 0, 0)
end

function V4a2_WarmUp_rewarditem:_set_Received()
	self._hasgetAnim:Play(kHasGetAnim, 0, 1)
end

function V4a2_WarmUp_rewarditem:_setActive_canget(isActive)
	gohelper.setActive(self._gocanget, isActive)
end

function V4a2_WarmUp_rewarditem:_setActive_hasget(isActive)
	gohelper.setActive(self._go_hasget, isActive)
end

return V4a2_WarmUp_rewarditem
