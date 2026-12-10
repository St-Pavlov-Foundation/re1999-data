-- chunkname: @modules/logic/college/view/task/CollegeCharacterTaskItem.lua

module("modules.logic.college.view.task.CollegeCharacterTaskItem", package.seeall)

local CollegeCharacterTaskItem = class("CollegeCharacterTaskItem", ListScrollCellExtend)

function CollegeCharacterTaskItem:onInitView()
	self._gonormal = gohelper.findChild(self.viewGO, "#go_normal")
	self._simagenormalbg = gohelper.findChildSingleImage(self.viewGO, "#go_normal/#simage_normalbg")
	self._txtnum = gohelper.findChildText(self.viewGO, "#go_normal/progress/#txt_num")
	self._txttotal = gohelper.findChildText(self.viewGO, "#go_normal/progress/#txt_num/#txt_total")
	self._txttaskdes = gohelper.findChildText(self.viewGO, "#go_normal/#txt_taskdes")
	self._gorewards = gohelper.findChild(self.viewGO, "#go_normal/#scroll_rewards/Viewport/#go_rewards")
	self._btnnotfinishbg = gohelper.findChildButtonWithAudio(self.viewGO, "#go_normal/#btn_notfinishbg")
	self._gonojump = gohelper.findChild(self.viewGO, "#go_normal/#go_nojump")
	self._btnfinishbg = gohelper.findChildButtonWithAudio(self.viewGO, "#go_normal/#btn_finishbg")
	self._goallfinish = gohelper.findChild(self.viewGO, "#go_normal/#go_allfinish")
	self._gogetall = gohelper.findChild(self.viewGO, "#go_getall")
	self._simagegetallbg = gohelper.findChildSingleImage(self.viewGO, "#go_getall/#simage_getallbg")
	self._btngetall = gohelper.findChildButtonWithAudio(self.viewGO, "#go_getall/#btn_getall/#btn_getall")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function CollegeCharacterTaskItem:addEvents()
	self._btnnotfinishbg:AddClickListener(self._btnnotfinishbgOnClick, self)
	self._btnfinishbg:AddClickListener(self._btnfinishbgOnClick, self)
	self._btngetall:AddClickListener(self._btngetallOnClick, self)
end

function CollegeCharacterTaskItem:removeEvents()
	self._btnnotfinishbg:RemoveClickListener()
	self._btnfinishbg:RemoveClickListener()
	self._btngetall:RemoveClickListener()
end

function CollegeCharacterTaskItem:_btnnotfinishbgOnClick()
	if not ViewMgr.instance:isOpen(ViewName.CollegeMainView) then
		CollegeController.instance:enterCollegeCity()
		ViewMgr.instance:closeView(ViewName.CollegeCharacterTaskView)
	elseif not CollegeJumpHelper.instance:jumpTo(self._taskMO.config.jumpId) then
		ViewMgr.instance:closeView(ViewName.CollegeCharacterTaskView)
	end
end

function CollegeCharacterTaskItem:_btnfinishbgOnClick()
	self:_onOneClickClaimReward()
	UIBlockHelper.instance:startBlock("CollegeCharacterTaskItem_finishAnim", 0.5)
	TaskDispatcher.runDelay(self._delayFinish, self, 0.5)
end

function CollegeCharacterTaskItem:_btngetallOnClick()
	CollegeController.instance:dispatchEvent(CollegeEvent.OneClickClaimReward)
	UIBlockHelper.instance:startBlock("CollegeCharacterTaskItem_finishAnim", 0.5)
	TaskDispatcher.runDelay(self._delayFinishAll, self, 0.5)
end

function CollegeCharacterTaskItem:_delayFinish()
	TaskRpc.instance:sendFinishTaskRequest(self._taskMO.config.id)
end

function CollegeCharacterTaskItem:_delayFinishAll()
	TaskRpc.instance:sendFinishAllTaskRequest(TaskEnum.TaskType.CollegeCharacter)
end

function CollegeCharacterTaskItem:_editableInitView()
	self._animator = self.viewGO:GetComponent(typeof(UnityEngine.Animator))
	self.viewTrs = self.viewGO.transform
	self._scrollRewards = gohelper.findChildComponent(self.viewGO, "#go_normal/#scroll_rewards", typeof(ZProj.LimitedScrollRect))
end

function CollegeCharacterTaskItem:_editableAddEvents()
	CollegeController.instance:registerCallback(CollegeEvent.OneClickClaimReward, self._onOneClickClaimReward, self)
end

function CollegeCharacterTaskItem:_editableRemoveEvents()
	CollegeController.instance:unregisterCallback(CollegeEvent.OneClickClaimReward, self._onOneClickClaimReward, self)
end

function CollegeCharacterTaskItem:_onOneClickClaimReward()
	if self._taskMO and self._taskMO:alreadyGotReward() then
		self._playFinishAnin = true

		self._animator:Play("finish", 0, 0)
	end
end

function CollegeCharacterTaskItem:getAnimator()
	return self._animator
end

function CollegeCharacterTaskItem:onUpdateMO(mo)
	self._taskMO = mo

	local rankDiff = CollegeCharacterTaskListModel.instance:getRankDiff(mo)

	self._scrollRewards.parentGameObject = self._view._csListScroll.gameObject

	self:_refreshUI()
	self:_moveByRankDiff(rankDiff)
end

function CollegeCharacterTaskItem:_moveByRankDiff(rankDiff)
	if rankDiff and rankDiff ~= 0 then
		if self._rankDiffMoveId then
			ZProj.TweenHelper.KillById(self._rankDiffMoveId)

			self._rankDiffMoveId = nil
		end

		local posx, posy, posz = transformhelper.getLocalPos(self.viewTrs)

		transformhelper.setLocalPosXY(self.viewTrs, posx, 165 * rankDiff)

		self._rankDiffMoveId = ZProj.TweenHelper.DOAnchorPosY(self.viewTrs, 0, 0.15)
	end
end

function CollegeCharacterTaskItem:onSelect(isSelect)
	return
end

function CollegeCharacterTaskItem:_refreshUI()
	local atMO = self._taskMO

	if not atMO then
		return
	end

	local isNormal = atMO.id ~= -99999

	gohelper.setActive(self._gogetall, not isNormal)
	gohelper.setActive(self._gonormal, isNormal)

	if isNormal then
		if self._playFinishAnin then
			self._playFinishAnin = false

			self._animator:Play("idle", 0, 1)
		end

		gohelper.setActive(self._goallfinish, false)
		gohelper.setActive(self._btnnotfinishbg, false)
		gohelper.setActive(self._btnfinishbg, false)
		gohelper.setActive(self._gonojump, false)

		if atMO:isFinished() then
			gohelper.setActive(self._goallfinish, true)
		elseif atMO:alreadyGotReward() then
			gohelper.setActive(self._btnfinishbg, true)
		elseif not string.nilorempty(atMO.config.jumpId) then
			gohelper.setActive(self._btnnotfinishbg, true)
		else
			gohelper.setActive(self._gonojump, true)
		end

		local offestPro = atMO.config and atMO.config.offestProgress or 0

		self._txtnum.text = math.max(atMO:getFinishProgress() + offestPro, 0)
		self._txttotal.text = math.max(atMO:getMaxProgress() + offestPro, 0)
		self._txttaskdes.text = atMO.config and atMO.config.desc or ""

		local list = DungeonConfig.instance:getRewardItems(tonumber(atMO.config.bonus))
		local item_list = {}

		for k, v in ipairs(list) do
			item_list[k] = {
				isIcon = true,
				materilType = v[1],
				materilId = v[2],
				quantity = v[3]
			}
		end

		self.item_list = item_list

		IconMgr.instance:getCommonPropItemIconList(self, self._onItemShow, item_list, self._gorewards)

		self._scrollRewards.horizontalNormalizedPosition = 0
	end
end

function CollegeCharacterTaskItem:_onItemShow(cell_component, data, index)
	cell_component:onUpdateMO(data)
	cell_component:setConsume(true)
	cell_component:showStackableNum2()
	cell_component:isShowEffect(true)
	cell_component:setAutoPlay(true)
	cell_component:setCountFontSize(48)
end

function CollegeCharacterTaskItem:onDestroyView()
	if self._rankDiffMoveId then
		ZProj.TweenHelper.KillById(self._rankDiffMoveId)

		self._rankDiffMoveId = nil
	end
end

CollegeCharacterTaskItem.prefabPath = "modules/college/ui/viewres/college_taskitem_4_2.prefab"

return CollegeCharacterTaskItem
