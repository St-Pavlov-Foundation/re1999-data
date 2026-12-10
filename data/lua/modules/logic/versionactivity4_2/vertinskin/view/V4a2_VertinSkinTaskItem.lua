-- chunkname: @modules/logic/versionactivity4_2/vertinskin/view/V4a2_VertinSkinTaskItem.lua

module("modules.logic.versionactivity4_2.vertinskin.view.V4a2_VertinSkinTaskItem", package.seeall)

local V4a2_VertinSkinTaskItem = class("V4a2_VertinSkinTaskItem")

function V4a2_VertinSkinTaskItem:init(viewGO, view)
	self.viewGO = viewGO
	self._view = view
	self._txtNum = gohelper.findChildText(viewGO, "progress/#txt_num")
	self._txtTaskDes = gohelper.findChildText(viewGO, "#txt_taskdes")
	self._goRewards = gohelper.findChild(viewGO, "#scroll_rewards/Viewport/#go_rewards")
	self._scrollRewards = gohelper.findChildComponent(viewGO, "#scroll_rewards", typeof(ZProj.LimitedScrollRect))
	self._btnNotFinish = gohelper.findChildButtonWithAudio(viewGO, "#btn_notfinishbg")
	self._txtGo = gohelper.findChildText(viewGO, "#btn_notfinishbg/text_Go")
	self._txtGoEn = gohelper.findChildText(viewGO, "#btn_notfinishbg/text_Go/text_GoEn")
	self._btnFinish = gohelper.findChildButtonWithAudio(viewGO, "#btn_finishbg")
	self._goClick = gohelper.findChild(viewGO, "click")
	self._goAllFinish = gohelper.findChild(viewGO, "#go_allfinish")
	self._goGlowLoop = gohelper.findChild(viewGO, "#btn_finishbg/glow_loop")

	self._btnNotFinish:AddClickListener(self._onNotFinishClick, self)
	self._btnFinish:AddClickListener(self._onFinishClick, self)
end

function V4a2_VertinSkinTaskItem:onUpdateMO(mo, config)
	self._mo = mo
	self._config = config

	self:refreshUI()
end

function V4a2_VertinSkinTaskItem:refreshUI()
	local mo = self._mo
	local config = mo and mo.config or self._config

	if not config then
		return
	end

	local isDone = not mo or mo:isFinished()
	local state = isDone and V4a2_VertinSkinEnum.TaskState.Received or V4a2_VertinSkinHelper.getTaskDisplayState(mo, mo.activityId)

	gohelper.setActive(self._btnNotFinish, state == V4a2_VertinSkinEnum.TaskState.Jump or state == V4a2_VertinSkinEnum.TaskState.NoJump)

	if state == V4a2_VertinSkinEnum.TaskState.NoJump then
		self._txtGo.text = luaLang("v4a2_vertinskin_task_no_jump_desc")
		self._txtGoEn.text = luaLang("v4a2_vertinskin_task_no_jump_desc_en")
	elseif state == V4a2_VertinSkinEnum.TaskState.Jump then
		self._txtGo.text = luaLang("p_versionactivity_1_2_taskview_goto")
		self._txtGoEn.text = "GO"
	end

	gohelper.setActive(self._btnFinish, state == V4a2_VertinSkinEnum.TaskState.Claimable or state == V4a2_VertinSkinEnum.TaskState.GateBlocked)
	gohelper.setActive(self._goGlowLoop, state == V4a2_VertinSkinEnum.TaskState.Claimable)
	gohelper.setActive(self._goAllFinish, state == V4a2_VertinSkinEnum.TaskState.Received)

	if self._lastState and self._lastState ~= V4a2_VertinSkinEnum.TaskState.Received and state == V4a2_VertinSkinEnum.TaskState.Received then
		gohelper.setActive(self._goClick, true)
		TaskDispatcher.runDelay(self._hideClickEffect, self, V4a2_VertinSkinEnum.DelayTime.ClaimAnimDelay)
	end

	self._lastState = state

	local maxProgress = tonumber(config.maxProgress) or 0

	self._txtNum.text = (mo and mo:getFinishProgress() or maxProgress) .. "/" .. maxProgress
	self._txtTaskDes.text = config.desc or ""

	local itemList = V4a2_VertinSkinHelper.getRewardItemList(mo or {
		config = config
	})

	IconMgr.instance:getCommonPropItemIconList(self, self._onItemShow, itemList, self._goRewards)

	if self._scrollRewards then
		self._scrollRewards.horizontalNormalizedPosition = 0
	end
end

function V4a2_VertinSkinTaskItem:_onItemShow(cell_component, data, index)
	cell_component:onUpdateMO(data)
	cell_component:setConsume(true)
	cell_component:showStackableNum2()
	cell_component:isShowEffect(true)
	cell_component:setCountFontSize(48)
end

function V4a2_VertinSkinTaskItem:_onNotFinishClick()
	if not self._mo then
		return
	end

	V4a2_VertinSkinHelper.jumpOrToast(self._mo)
end

function V4a2_VertinSkinTaskItem:_onFinishClick()
	if not self._mo then
		return
	end

	V4a2_VertinSkinController.instance:requestClaimTask(self._mo)
end

function V4a2_VertinSkinTaskItem:_hideClickEffect()
	gohelper.setActive(self._goClick, false)
end

function V4a2_VertinSkinTaskItem:onDestroyView()
	self._btnNotFinish:RemoveClickListener()
	self._btnFinish:RemoveClickListener()
	TaskDispatcher.cancelTask(self._hideClickEffect, self)
end

return V4a2_VertinSkinTaskItem
