-- chunkname: @modules/logic/warmup/v4a2/V4a2_WarmUpOptItem.lua

module("modules.logic.warmup.v4a2.V4a2_WarmUpOptItem", package.seeall)

local V4a2_WarmUpOptItem = class("V4a2_WarmUpOptItem", RougeSimpleItemBase)

function V4a2_WarmUpOptItem:onInitView()
	self._goNormal = gohelper.findChild(self.viewGO, "go_normal")
	self._goRight = gohelper.findChild(self.viewGO, "go_right")
	self._goError = gohelper.findChild(self.viewGO, "go_error")
	self._txtContentNormal = gohelper.findChildText(self.viewGO, "go_normal/txt_Content")
	self._txtContentRight = gohelper.findChildText(self.viewGO, "go_right/txt_Content")
	self._txtContentError = gohelper.findChildText(self.viewGO, "go_error/txt_Content")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4a2_WarmUpOptItem:addEvents()
	return
end

function V4a2_WarmUpOptItem:removeEvents()
	return
end

local csAnimatorPlayer = SLFramework.AnimatorPlayer
local kIdleAnim = UIAnimationName.Idle
local kRightAnim = UIAnimationName.Right
local kErrorAnim = "error"
local kBlock_Bingo = "V4a2_WarmUpOptItem:kBlock_Bingo"
local kWaitBingoTime = 2

function V4a2_WarmUpOptItem:_editableInitView()
	V4a2_WarmUpOptItem.super._editableInitView(self)

	self._click = gohelper.findChildButtonWithAudio(self.viewGO, "btn_Click")
	self._animPlayer = csAnimatorPlayer.Get(self.viewGO)
end

function V4a2_WarmUpOptItem:_editableAddEvents()
	self._click:AddClickListener(self._onClick, self)
end

function V4a2_WarmUpOptItem:_editableRemoveEvents()
	self._click:RemoveClickListener()
end

function V4a2_WarmUpOptItem:setData(mo)
	V4a2_WarmUpOptItem.super.setData(self, mo)

	self._isDone = mo.isDone
	self._isBingo = mo.index == mo.answer
	self._isError = false

	local content = mo.text or ""

	self._txtContentNormal.text = content
	self._txtContentRight.text = content
	self._txtContentError.text = content

	gohelper.setActive(self._goNormal, true)
	gohelper.setActive(self._goRight, true)
	gohelper.setActive(self._goError, true)
	self:_playAnim(self._isDone and self._isBingo and kRightAnim or kIdleAnim)
end

function V4a2_WarmUpOptItem:_onClick()
	if self._isDone or self._isError then
		return
	end

	AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)

	if self._isBingo then
		self._isDone = true

		UIBlockMgrExtend.setNeedCircleMv(false)
		UIBlockMgr.instance:startBlock(kBlock_Bingo)
		AudioMgr.instance:trigger(AudioEnum4_2.WarmUp.play_ui_gudu_input_right)
		self:_playAnim(kRightAnim)
		TaskDispatcher.runDelay(self._onBingoAnimEnd, self, kWaitBingoTime)
	else
		self._isError = true

		self:_playAnim(kErrorAnim)
	end
end

function V4a2_WarmUpOptItem:_onBingoAnimEnd()
	UIBlockMgr.instance:endBlock(kBlock_Bingo)
	self:parent():_onOptionBingo()
end

function V4a2_WarmUpOptItem:onDestroyView()
	TaskDispatcher.cancelTask(self._onBingoAnimEnd, self)
	UIBlockMgr.instance:endBlock(kBlock_Bingo)
	V4a2_WarmUpOptItem.super.onDestroyView(self)
end

function V4a2_WarmUpOptItem:_playAnim(name, cb, cbObj)
	if not self.viewGO.activeInHierarchy then
		if cb then
			cb(cbObj)
		end

		return
	end

	self._animPlayer:Play(name, cb or function()
		return
	end, cbObj)
end

return V4a2_WarmUpOptItem
