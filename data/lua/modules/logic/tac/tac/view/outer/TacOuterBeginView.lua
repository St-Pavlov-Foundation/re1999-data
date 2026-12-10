-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterBeginView.lua

module("modules.logic.tac.tac.view.outer.TacOuterBeginView", package.seeall)

local TacOuterBeginView = class("TacOuterBeginView", BaseView)

function TacOuterBeginView:onInitView()
	self._txtTitle = gohelper.findChildText(self.viewGO, "root/title/#txt_Title")
	self._scrollDifficulty = gohelper.findChildScrollRect(self.viewGO, "root/#scroll_Difficulty")
	self._goDifficulty = gohelper.findChild(self.viewGO, "root/#scroll_Difficulty/Viewport/#go_Difficulty")
	self._godifficultitem = gohelper.findChild(self.viewGO, "root/#scroll_Difficulty/Viewport/#go_Difficulty/#go_difficultitem")
	self._goLeader = gohelper.findChild(self.viewGO, "root/#go_Leader")
	self._txtName = gohelper.findChildText(self.viewGO, "root/#go_Leader/top/Name/#txt_Name")
	self._txtdesc = gohelper.findChildText(self.viewGO, "root/#go_Leader/top/#txt_desc")
	self._imageicon = gohelper.findChildImage(self.viewGO, "root/#go_Leader/top/Skill/#image_icon")
	self._txtskill = gohelper.findChildText(self.viewGO, "root/#go_Leader/top/Skill/#txt_skill")
	self._scrollskillDesc = gohelper.findChildScrollRect(self.viewGO, "root/#go_Leader/top/Skill/#scroll_skillDesc")
	self._txtskilldesc = gohelper.findChildText(self.viewGO, "root/#go_Leader/top/Skill/#scroll_skillDesc/Viewport/Content/#txt_skilldesc")
	self._simagerole = gohelper.findChildSingleImage(self.viewGO, "root/#go_Leader/right/#simage_role")
	self._scrollhero = gohelper.findChildScrollRect(self.viewGO, "root/#go_Leader/bottom/#scroll_hero")
	self._gocontent = gohelper.findChild(self.viewGO, "root/#go_Leader/bottom/#scroll_hero/Viewport/#go_content")
	self._goheroitem = gohelper.findChild(self.viewGO, "root/#go_Leader/bottom/#scroll_hero/Viewport/#go_content/#go_heroitem")
	self._goActor = gohelper.findChild(self.viewGO, "root/#go_Actor")
	self._scrollActor = gohelper.findChildScrollRect(self.viewGO, "root/#go_Actor/#scroll_actor")
	self._goactorContent = gohelper.findChild(self.viewGO, "root/#go_Actor/#scroll_actor/viewport/#go_actorContent")
	self._imageheadIcon = gohelper.findChildImage(self.viewGO, "root/#go_Actor/#go_selected/leader/#image_headicon")
	self._btndetails = gohelper.findChildButtonWithAudio(self.viewGO, "root/#go_Actor/#btn_details")
	self._godetailSelect = gohelper.findChild(self.viewGO, "root/#go_Actor/#btn_details/circle/#go_detailSelect")
	self._gonum = gohelper.findChild(self.viewGO, "root/Btn/#go_num")
	self._txtnum = gohelper.findChildText(self.viewGO, "root/Btn/#go_num/#txt_num")
	self._btncheck = gohelper.findChildButtonWithAudio(self.viewGO, "root/Btn/#btn_check")
	self._btncheckgrey = gohelper.findChildButtonWithAudio(self.viewGO, "root/Btn/#btn_checkgrey")
	self._btnenter = gohelper.findChildButtonWithAudio(self.viewGO, "root/Btn/#btn_enter")
	self._btnentergrey = gohelper.findChildButtonWithAudio(self.viewGO, "root/Btn/#btn_entergrey")
	self._gotopleft = gohelper.findChild(self.viewGO, "#go_topleft")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterBeginView:addEvents()
	self._btndetails:AddClickListener(self._btndetailsOnClick, self)
	self._btncheck:AddClickListener(self._btncheckOnClick, self)
	self._btncheckgrey:AddClickListener(self._btncheckgreyOnClick, self)
	self._btnenter:AddClickListener(self._btnenterOnClick, self)
	self._btnentergrey:AddClickListener(self._btnentergreyOnClick, self)
	self:addEventCb(TacController.instance, TacOuterEvent.OnSelectActorCardItem, self.refreshActorSelectUI, self)
end

function TacOuterBeginView:removeEvents()
	self._btndetails:RemoveClickListener()
	self._btncheck:RemoveClickListener()
	self._btncheckgrey:RemoveClickListener()
	self._btnenter:RemoveClickListener()
	self._btnentergrey:RemoveClickListener()
	self:removeEventCb(TacController.instance, TacOuterEvent.OnSelectActorCardItem, self.refreshActorSelectUI, self)
end

function TacOuterBeginView:_btndetailsOnClick()
	self.isShowActorSkill = not self.isShowActorSkill

	self:refreshActorUI()
end

function TacOuterBeginView:_btncheckOnClick()
	if not self.canClick then
		return
	end

	self.canClick = false
	self.curPageIndex = self.curPageIndex + 1

	if self.curPageIndex == TacEnum.BeginPageIndex.Leader then
		self:playDifficultyCloseAnim()
		TaskDispatcher.cancelTask(self.refreshUI, self)
		TaskDispatcher.runDelay(self.refreshUI, self, 0.167)
	elseif self.curPageIndex == TacEnum.BeginPageIndex.Actor then
		self:playLeaderCloseAnim()
		TaskDispatcher.cancelTask(self.refreshUI, self)
		TaskDispatcher.runDelay(self.refreshUI, self, 0.167)
	end
end

function TacOuterBeginView:_btncheckgreyOnClick()
	if self.curPageIndex == TacEnum.BeginPageIndex.Difficulty then
		GameFacade.showToast(ToastEnum.TacDifficultyLock)

		return
	end

	if self.curPageIndex == TacEnum.BeginPageIndex.Leader then
		GameFacade.showToast(ToastEnum.TacLeaderLock)

		return
	end
end

function TacOuterBeginView:_btnenterOnClick()
	local fightingData = TacOuterModel.instance:getFightingData()

	if fightingData and fightingData.sceneId and fightingData.sceneId > 0 then
		TeamAutoChessRpc.instance:sendGetTeamAutoChessSceneRequest()
	else
		TacController.instance:startPve()
		self:playActorCloseAnim()
	end
end

function TacOuterBeginView:_btnentergreyOnClick()
	local curActorIdList = TacOuterModel.instance:getCurActorIdList()

	if #curActorIdList == 0 or #curActorIdList < self.selectActorMaxNum then
		GameFacade.showToast(ToastEnum.TacActorNumError)

		return
	end
end

function TacOuterBeginView:_btnDifficultyItemOnClick(difficultyItem)
	if self.curDiffId == difficultyItem.id then
		return
	end

	if not difficultyItem.unLockState then
		GameFacade.showToast(ToastEnum.TacDifficultyLock)

		return
	end

	self.curDiffId = difficultyItem.id

	self:refreshDiffSelectState()
end

function TacOuterBeginView:_btnLeaderItemOnClick(leaderItem)
	if self.curLeaderId == leaderItem.id then
		return
	end

	self.curLeaderId = leaderItem.id

	self._leaderAnim:Play("switch", 0, 0)
	self._leaderAnim:Update(0)
	TaskDispatcher.cancelTask(self.refreshLeaderUI, self)
	TaskDispatcher.runDelay(self.refreshLeaderUI, self, 0.16)
end

function TacOuterBeginView:_editableInitView()
	self.difficultyItemMap = self:getUserDataTb_()
	self.leaderItemMap = self:getUserDataTb_()
	self.actorItemMap = self:getUserDataTb_()

	gohelper.setActive(self._godifficultitem, false)
	gohelper.setActive(self._goheroitem, false)

	self.isShowActorSkill = false
	self.selectActorMaxNum = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.SelectActorMaxNum, true)

	local actorGroupItemUrl = self.viewContainer:getSetting().otherRes[2]

	self._goactorGroupItem = self.viewContainer:getResInst(actorGroupItemUrl, self._goactorContent, "actorGroupItemUrl")

	gohelper.setActive(self._goactorGroupItem, false)

	self._imagerole = gohelper.findChildImage(self.viewGO, "root/#go_Leader/right/#simage_role")
	self._leaderAnim = self._goLeader:GetComponent(typeof(UnityEngine.Animator))
	self._actorAnim = self._goActor:GetComponent(typeof(UnityEngine.Animator))
	self._selectActorItemList = {}

	for index = 1, 4 do
		local selectActorItem = {}

		selectActorItem.go = gohelper.findChild(self.viewGO, "root/#go_Actor/#go_selected/soldier/soldier_" .. index)
		selectActorItem.imageActorIcon = gohelper.findChildImage(selectActorItem.go, "image_actorIcon")
		selectActorItem.goEmpty = gohelper.findChild(selectActorItem.go, "go_empty")

		table.insert(self._selectActorItemList, selectActorItem)
	end

	self.canClick = true
	self.needJumpToNewDiff = true
	self._fixSkillDescBreakLine = MonoHelper.addNoUpdateLuaComOnceToGo(self._txtskilldesc.gameObject, FixTmpBreakLine)
end

function TacOuterBeginView:onUpdateParam()
	return
end

function TacOuterBeginView:onOpen()
	self.curPageIndex = 1

	self:setCloseOverrideFunc()
	self:refreshUI()
end

function TacOuterBeginView:refreshUI()
	if self.curPageIndex == TacEnum.BeginPageIndex.Difficulty then
		self:refreshDifficultyUI()
	elseif self.curPageIndex == TacEnum.BeginPageIndex.Leader then
		AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_mln_unlock)
		self:refreshLeaderUI()
	elseif self.curPageIndex == TacEnum.BeginPageIndex.Actor then
		self:refreshActorUI()
	end

	self._txtTitle.text = luaLang("tac_begin_page" .. self.curPageIndex)

	gohelper.setActive(self._scrollDifficulty.gameObject, self.curPageIndex == TacEnum.BeginPageIndex.Difficulty)
	gohelper.setActive(self._goLeader, self.curPageIndex == TacEnum.BeginPageIndex.Leader)
	gohelper.setActive(self._goActor, self.curPageIndex == TacEnum.BeginPageIndex.Actor)

	self.canClick = true
end

function TacOuterBeginView:refreshDifficultyUI()
	local unlockDiffList = TacOuterModel.instance:getUnlockDiffList()
	local diffCoList = TacOuterConfig.instance:getDifficultyCoList()
	local newUnlockDiffId = 0

	for index, difficultyCo in ipairs(diffCoList) do
		local difficultyItem = self.difficultyItemMap[difficultyCo.id]

		if not difficultyItem then
			difficultyItem = {
				index = index,
				config = difficultyCo,
				id = difficultyCo.id,
				go = gohelper.clone(self._godifficultitem, self._goDifficulty, "difficultyItem" .. difficultyCo.id)
			}
			difficultyItem.goRoot = gohelper.findChild(difficultyItem.go, "go_root")
			difficultyItem.goUnlock = gohelper.findChild(difficultyItem.goRoot, "go_UnLock")
			difficultyItem.simagePicUnlock = gohelper.findChildSingleImage(difficultyItem.goRoot, "go_UnLock/simage_pic")
			difficultyItem.goSelect = gohelper.findChild(difficultyItem.goRoot, "go_Select")
			difficultyItem.goSelectEffect = gohelper.findChild(difficultyItem.goRoot, "go_SelectEffect")
			difficultyItem.simagePicSelect = gohelper.findChildSingleImage(difficultyItem.goRoot, "go_Select/simage_pic")
			difficultyItem.txtDifficult = gohelper.findChildText(difficultyItem.goRoot, "difficultbg/txt_difficult")
			difficultyItem.goLock = gohelper.findChild(difficultyItem.goRoot, "go_Lock")
			difficultyItem.simagePicLock = gohelper.findChildSingleImage(difficultyItem.goRoot, "go_Lock/simage_pic")
			difficultyItem.txtLockTips = gohelper.findChildText(difficultyItem.goRoot, "go_Lock/txt_lockTips")
			difficultyItem.btnClick = gohelper.findChildButtonWithAudio(difficultyItem.goRoot, "btn_Click")

			difficultyItem.btnClick:AddClickListener(self._btnDifficultyItemOnClick, self, difficultyItem)

			difficultyItem.anim = difficultyItem.go:GetComponent(typeof(UnityEngine.Animator))
			self.difficultyItemMap[difficultyCo.id] = difficultyItem

			difficultyItem.simagePicSelect:LoadImage(ResUrl.getTacSingleBg(string.format("tac_difficult_pic%d_2", difficultyItem.config.icon)), self.setDifficultyImageSize, difficultyItem)
			difficultyItem.simagePicUnlock:LoadImage(ResUrl.getTacSingleBg(string.format("tac_difficult_pic%d_1", difficultyItem.config.icon)), self.setDifficultyImageSize, difficultyItem)
			difficultyItem.simagePicLock:LoadImage(ResUrl.getTacSingleBg(string.format("tac_difficult_pic%d_1", difficultyItem.config.icon)), self.setDifficultyImageSize, difficultyItem)

			difficultyItem.txtDifficult.text = difficultyItem.config.name

			recthelper.setAnchorY(difficultyItem.goRoot.transform, tonumber(difficultyItem.config.posOffsetY) or 0)
		end

		gohelper.setActive(difficultyItem.go, true)

		difficultyItem.unLockState = tabletool.indexOf(unlockDiffList, difficultyItem.id)

		if difficultyItem.unLockState then
			newUnlockDiffId = difficultyItem.id
		end

		gohelper.setActive(difficultyItem.goUnlock, difficultyItem.unLockState)
		gohelper.setActive(difficultyItem.goLock, not difficultyItem.unLockState)

		if not difficultyItem.unLockState then
			local preDiffCo = TacOuterConfig.instance:getDifficultyConfig(difficultyItem.config.preDifficulty)

			if preDiffCo then
				difficultyItem.txtLockTips.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("tac_difficult_unlockTip"), preDiffCo.name)
			end
		end
	end

	self.curDiffId = self.curDiffId or newUnlockDiffId

	self:refreshDiffSelectState()
	gohelper.setActive(self._gonum, false)
	gohelper.setActive(self._btncheck.gameObject, true)
	gohelper.setActive(self._btncheckgrey.gameObject, false)
	gohelper.setActive(self._btnenter.gameObject, false)
	gohelper.setActive(self._btnentergrey.gameObject, false)

	if self.needJumpToNewDiff then
		local jumpIndex = 1

		for index, difficultyCo in ipairs(diffCoList) do
			if difficultyCo.id == self.curDiffId then
				jumpIndex = index
			end
		end

		recthelper.setAnchorX(self._goDifficulty.transform, -634 * (jumpIndex - 1))

		self.needJumpToNewDiff = false
	end
end

function TacOuterBeginView:refreshDiffSelectState()
	for diffId, diffItem in pairs(self.difficultyItemMap) do
		gohelper.setActive(diffItem.goSelect, self.curDiffId == diffItem.id)
		gohelper.setActive(diffItem.goSelectEffect, self.curDiffId == diffItem.id)
	end

	TacOuterModel.instance:setCurDiff(self.curDiffId)
end

function TacOuterBeginView.setDifficultyImageSize(difficultyItem)
	ZProj.UGUIHelper.SetImageSize(difficultyItem.simagePicSelect.gameObject)
	ZProj.UGUIHelper.SetImageSize(difficultyItem.simagePicUnlock.gameObject)
	ZProj.UGUIHelper.SetImageSize(difficultyItem.simagePicLock.gameObject)
end

function TacOuterBeginView:refreshLeaderUI()
	local leaderCoList = TacOuterConfig.instance:getLeaderCoList()
	local unlockLeaderList = TacOuterModel.instance:getUnlockLeaderList()

	for _, leaderCo in ipairs(leaderCoList) do
		local leaderItem = self.leaderItemMap[leaderCo.id]

		if not leaderItem then
			leaderItem = {
				config = leaderCo,
				id = leaderCo.id,
				go = gohelper.clone(self._goheroitem, self._gocontent, "leaderItem" .. leaderCo.id)
			}
			leaderItem.goUnlock = gohelper.findChild(leaderItem.go, "go_unlock")
			leaderItem.imageHero = gohelper.findChildImage(leaderItem.go, "go_unlock/image_hero")
			leaderItem.goLocked = gohelper.findChild(leaderItem.go, "go_locked")
			leaderItem.goSelect = gohelper.findChild(leaderItem.go, "go_select")
			leaderItem.goLockedTips = gohelper.findChild(leaderItem.go, "go_lockedTips")
			leaderItem.txtLockedTips = gohelper.findChildText(leaderItem.go, "go_lockedTips/txt_lockedTips")
			leaderItem.btnClick = gohelper.findChildButtonWithAudio(leaderItem.go, "btn_click")

			leaderItem.btnClick:AddClickListener(self._btnLeaderItemOnClick, self, leaderItem)

			self.leaderItemMap[leaderCo.id] = leaderItem
		end

		self.curLeaderId = self.curLeaderId or leaderItem.id

		UISpriteSetMgr.instance:setTacIconSprite(leaderItem.imageHero, leaderCo.headIcon)

		leaderItem.unlockState = tabletool.indexOf(unlockLeaderList, leaderItem.id)

		gohelper.setActive(leaderItem.go, true)
		gohelper.setActive(leaderItem.goUnlock, true)
		gohelper.setActive(leaderItem.goLocked, not leaderItem.unlockState)
		gohelper.setActive(leaderItem.goLockedTips, not leaderItem.unlockState)
		gohelper.setActive(leaderItem.goSelect, self.curLeaderId == leaderItem.id)

		local unlockCo = TacOuterConfig.instance:getUnlockCo(leaderItem.id)

		if unlockCo.unlockLevel > 0 then
			leaderItem.txtLockedTips.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("tac_unlock_level"), unlockCo.unlockLevel)
		elseif unlockCo.unlockDifficulty > 0 then
			local diffCo = TacOuterConfig.instance:getDifficultyConfig(unlockCo.unlockDifficulty)

			leaderItem.txtLockedTips.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("tac_unlock_difficulty"), diffCo.name)
		end
	end

	TacOuterModel.instance:setCurLeader(self.curLeaderId)

	local curLeaderItem = self.leaderItemMap[self.curLeaderId]

	self._txtName.text = curLeaderItem.config.name
	self._txtdesc.text = curLeaderItem.config.desc

	self._simagerole:LoadImage(curLeaderItem.config.icon, self.setRoleImageSize, self)
	SLFramework.UGUI.GuiHelper.SetColor(self._imagerole, curLeaderItem.unlockState and "#FFFFFF" or "#000000")

	local skillId = tonumber(curLeaderItem.config.abilityId)
	local skillConfig = TacBattleConfig.instance:getAbilityConfig(skillId)

	self._txtskill.text = skillConfig.name
	self._txtskilldesc.text = skillConfig.skill_desc

	UISpriteSetMgr.instance:setTacIconSprite(self._imageicon, skillConfig.skillIcon)
	gohelper.setActive(self._gonum, false)
	gohelper.setActive(self._btncheck.gameObject, curLeaderItem.unlockState)
	gohelper.setActive(self._btncheckgrey.gameObject, not curLeaderItem.unlockState)
	gohelper.setActive(self._btnenter.gameObject, false)
	gohelper.setActive(self._btnentergrey.gameObject, false)

	self._scrollskillDesc.verticalNormalizedPosition = 1

	self._fixSkillDescBreakLine:refreshTmpContent(self._txtskilldesc)
end

function TacOuterBeginView:setRoleImageSize()
	ZProj.UGUIHelper.SetImageSize(self._simagerole.gameObject)
end

function TacOuterBeginView:refreshActorUI()
	local actorCoDataList = TacOuterModel.instance:getActorCoDataList()
	local newUnlockActorIdSet = self:getNewUnlockActorIdSet()

	table.sort(actorCoDataList, function(a, b)
		local aIsNew = newUnlockActorIdSet[a.config.id] ~= nil
		local bIsNew = newUnlockActorIdSet[b.config.id] ~= nil

		if aIsNew ~= bIsNew then
			return aIsNew
		end

		if a.isUnlock ~= b.isUnlock then
			return a.isUnlock
		end

		return a.unlockConfig.sort < b.unlockConfig.sort
	end)

	for index, actorData in ipairs(actorCoDataList) do
		local actorItem = self.actorItemMap[actorData.config.id]

		if not actorItem then
			actorItem = {
				config = actorData.config
			}
			actorItem.id = actorItem.config.id

			local actorItemPrefabUrl = self.viewContainer:getSetting().otherRes[1]

			actorItem.go = self.viewContainer:getResInst(actorItemPrefabUrl, self._goactorContent, "actor" .. actorItem.config.id)

			local paramData = {
				config = actorItem.config,
				parentScrollGO = self._scrollActor.gameObject,
				actorGroupItem = self._goactorGroupItem,
				viewAbLoader = self.viewContainer._abLoader
			}

			actorItem.comp = MonoHelper.addLuaComOnceToGo(actorItem.go, TacActorCardItem, paramData)
			self.actorItemMap[actorItem.config.id] = actorItem
		end

		actorItem.comp:refreshUI(self.isShowActorSkill)
		actorItem.comp:setNewShowState(newUnlockActorIdSet[actorData.config.id] ~= nil)
		actorItem.go.transform:SetSiblingIndex(index - 1)
	end

	gohelper.setActive(self._godetailSelect, self.isShowActorSkill)
	gohelper.setActive(self._gonum, true)
	self:refreshActorSelectUI()

	local leaderCo = TacOuterConfig.instance:getLeaderConfig(self.curLeaderId)

	UISpriteSetMgr.instance:setTacIconSprite(self._imageheadIcon, leaderCo.headIcon)
end

function TacOuterBeginView:getNewUnlockActorIdSet()
	local cachedStr = TacController.instance:getPlayerPrefs(TacEnum.LocalPrefsKey.UnlockActorIdList, "")
	local cachedIdSet = {}

	if not string.nilorempty(cachedStr) then
		for _, actorId in ipairs(string.splitToNumber(cachedStr, "#")) do
			cachedIdSet[actorId] = true
		end
	end

	local newUnlockActorIdSet = {}

	for _, actorId in ipairs(TacOuterModel.instance:getUnlockActorList()) do
		if self:isDefaultUnlockActor(actorId) then
			cachedIdSet[actorId] = true
		end

		if not cachedIdSet[actorId] then
			newUnlockActorIdSet[actorId] = true
		end
	end

	return newUnlockActorIdSet
end

function TacOuterBeginView:isDefaultUnlockActor(actorId)
	local unlockCo = TacOuterConfig.instance:getUnlockCo(actorId)

	return unlockCo ~= nil and unlockCo.unlockLevel <= 0 and unlockCo.unlockDifficulty <= 0
end

function TacOuterBeginView:refreshActorSelectUI()
	local curActorIdList = TacOuterModel.instance:getCurActorIdList()

	self._txtnum.text = #curActorIdList < self.selectActorMaxNum and string.format("<color=#FF0000>%d</color>/%d", #curActorIdList, self.selectActorMaxNum) or string.format("%d/%d", #curActorIdList, self.selectActorMaxNum)

	gohelper.setActive(self._btncheck.gameObject, false)
	gohelper.setActive(self._btncheckgrey.gameObject, false)
	gohelper.setActive(self._btnenter.gameObject, #curActorIdList >= self.selectActorMaxNum)
	gohelper.setActive(self._btnentergrey.gameObject, #curActorIdList == 0 or #curActorIdList < self.selectActorMaxNum)

	for index, selectActorItem in ipairs(self._selectActorItemList) do
		local actorId = curActorIdList[index]

		gohelper.setActive(selectActorItem.imageActorIcon.gameObject, actorId and actorId > 0)
		gohelper.setActive(selectActorItem.goEmpty, not actorId or actorId == 0)

		if actorId and actorId > 0 then
			local config = TacBattleConfig.instance:getUnitConfig(actorId)

			UISpriteSetMgr.instance:setTacIconSprite(selectActorItem.imageActorIcon, config.icon, true)
		end
	end
end

function TacOuterBeginView:setCloseOverrideFunc()
	self.viewContainer:setOverrideCloseClick(self.refreshCurPageIndex, self)
end

function TacOuterBeginView:refreshCurPageIndex()
	if not self.canClick then
		return
	end

	self.canClick = false

	if self.curPageIndex == TacEnum.BeginPageIndex.Actor then
		self:saveUnlockActorIdList()
		self:resetActorItemOrder()
	end

	self.curPageIndex = self.curPageIndex - 1

	if self.curPageIndex == 0 then
		self:playDifficultyCloseAnim()
		self:closeThis()

		self.canClick = true

		return
	end

	if self.curPageIndex == TacEnum.BeginPageIndex.Leader then
		self:playActorCloseAnim()
		TaskDispatcher.cancelTask(self.refreshUI, self)
		TaskDispatcher.runDelay(self.refreshUI, self, 0.167)
	elseif self.curPageIndex == TacEnum.BeginPageIndex.Difficulty then
		self:playLeaderCloseAnim()
		TaskDispatcher.cancelTask(self.refreshUI, self)
		TaskDispatcher.runDelay(self.refreshUI, self, 0.167)
	end
end

function TacOuterBeginView:playDifficultyCloseAnim()
	for _, difficultyItem in pairs(self.difficultyItemMap) do
		difficultyItem.anim:Play("close", 0, 0)
		difficultyItem.anim:Update(0)
	end
end

function TacOuterBeginView:playLeaderCloseAnim()
	self._leaderAnim:Play("close", 0, 0)
	self._leaderAnim:Update(0)
end

function TacOuterBeginView:playActorCloseAnim()
	self._actorAnim:Play("close", 0, 0)
	self._actorAnim:Update(0)
end

function TacOuterBeginView:onClose()
	self:saveUnlockActorIdList()
	self:resetActorItemOrder()
	TacOuterModel.instance:cleanSelectData()
end

function TacOuterBeginView:saveUnlockActorIdList()
	local saveIdSet = {}

	for _, actorId in ipairs(TacOuterModel.instance:getUnlockActorList()) do
		saveIdSet[actorId] = true
	end

	local saveIdList = {}

	for _, actorData in ipairs(TacOuterModel.instance:getActorCoDataList()) do
		local actorId = actorData.config.id

		if saveIdSet[actorId] or self:isDefaultUnlockActor(actorId) then
			table.insert(saveIdList, actorId)
		end
	end

	if #saveIdList > 0 then
		TacController.instance:setPlayerPrefs(TacEnum.LocalPrefsKey.UnlockActorIdList, table.concat(saveIdList, "#"))
	end
end

function TacOuterBeginView:resetActorItemOrder()
	local actorCoDataList = TacOuterModel.instance:getActorCoDataList()

	for index, actorData in ipairs(actorCoDataList) do
		local actorItem = self.actorItemMap[actorData.config.id]

		if actorItem then
			actorItem.go.transform:SetSiblingIndex(index - 1)
		end
	end
end

function TacOuterBeginView:onDestroyView()
	for _, difficultyItem in pairs(self.difficultyItemMap) do
		difficultyItem.simagePicUnlock:UnLoadImage()
		difficultyItem.simagePicSelect:UnLoadImage()
		difficultyItem.simagePicLock:UnLoadImage()
		difficultyItem.btnClick:RemoveClickListener()
	end

	for _, leaderItem in pairs(self.leaderItemMap) do
		leaderItem.btnClick:RemoveClickListener()
	end

	self._simagerole:UnLoadImage()
	TaskDispatcher.cancelTask(self.refreshUI, self)
	TaskDispatcher.cancelTask(self.refreshLeaderUI, self)
end

return TacOuterBeginView
