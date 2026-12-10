-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterRecordLoadView.lua

module("modules.logic.tac.tac.view.outer.TacOuterRecordLoadView", package.seeall)

local TacOuterRecordLoadView = class("TacOuterRecordLoadView", BaseView)

function TacOuterRecordLoadView:onInitView()
	self._gocontent = gohelper.findChild(self.viewGO, "root/#scroll_record/viewport/#go_content")
	self._gorecordItem = gohelper.findChild(self.viewGO, "root/#scroll_record/viewport/#go_content/#go_recordItem")
	self._btnconfirm = gohelper.findChildButtonWithAudio(self.viewGO, "root/#btn_confirm")
	self._goconfirmNormal = gohelper.findChild(self.viewGO, "root/#btn_confirm/#go_Normal")
	self._goconfirmLock = gohelper.findChild(self.viewGO, "root/#btn_confirm/#go_Lock")
	self._btnstart = gohelper.findChildButtonWithAudio(self.viewGO, "root/#btn_start")
	self._gostartNormal = gohelper.findChild(self.viewGO, "root/#btn_start/#go_Start")
	self._gostartLock = gohelper.findChild(self.viewGO, "root/#btn_start/#go_StartLock")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterRecordLoadView:addEvents()
	self._btnconfirm:AddClickListener(self._btnconfirmOnClick, self)
	self._btnstart:AddClickListener(self._btnstartOnClick, self)
	self:addEventCb(TacController.instance, TacOuterEvent.CoverRecordSuccess, self.coverRecordSuccess, self)
end

function TacOuterRecordLoadView:removeEvents()
	self._btnconfirm:RemoveClickListener()
	self._btnstart:RemoveClickListener()
	self:removeEventCb(TacController.instance, TacOuterEvent.CoverRecordSuccess, self.coverRecordSuccess, self)
end

function TacOuterRecordLoadView:_btnconfirmOnClick()
	if self.curSelectSlotIndex > 0 then
		GameFacade.showMessageBox(MessageBoxIdDefine.TacCoverRecordConfirm, MsgBoxEnum.BoxType.Yes_No, self._sendSaveSnapshotSlotRequest, nil, nil, self)
	end
end

function TacOuterRecordLoadView:_sendSaveSnapshotSlotRequest()
	Activity249Rpc.instance:sendAct249SaveSnapshotSlotRequest(self.activityId, self.curSelectSlotIndex)
end

function TacOuterRecordLoadView:_btnstartOnClick()
	TacStatHelper.instance:sendButtonClick("PVP存档选择", TacEnum.ButtonName.RecordStart)

	local recordSlotMo = TacOuterModel.instance:getRecordSlotMo(self.curSelectSlotIndex)

	if not recordSlotMo or recordSlotMo:isRecordEmpty() then
		GameFacade.showToast(ToastEnum.TacRecordEmpty)

		return
	end

	local isContinue = TacOuterModel.instance:getPvpState() == TacEnum.PvpState.Match

	TacController.instance:enterPvp({
		slotId = self.curSelectSlotIndex,
		isContinue = isContinue
	})
end

function TacOuterRecordLoadView:_btnSlotItemOnClick(slotItem)
	if self.curSelectSlotIndex == slotItem.slotIndex then
		self.curSelectSlotIndex = 0
	else
		self.curSelectSlotIndex = slotItem.slotIndex
	end

	self:refreshSlotSelectState()
end

function TacOuterRecordLoadView:_btnSlotItemPreviewOnClick(slotItem)
	local param = {}

	param.slotIndex = slotItem.slotIndex
	param.actorDataList = slotItem.actorDataList
	param.leaderId = slotItem.recordData.commanderId
	param.viewAbLoader = self.viewContainer._abLoader
	param.isPlayIdle = true
	param.specialtyTroopId = slotItem.recordData.specialtyTroopId

	local recordSlotMo = TacOuterModel.instance:getRecordSlotMo(slotItem.slotIndex)

	param.userLineUpMo = recordSlotMo:getLineUpMo()

	TacController.instance:openTacOuterRecordPreviewView(param)
end

function TacOuterRecordLoadView:_btnSlotItemTechnologyOnClick(slotItem)
	local recordSlotMo = TacOuterModel.instance:getRecordSlotMo(slotItem.slotIndex)
	local techIdList = recordSlotMo:getTechIdList()
	local eventEffectIdList = recordSlotMo:getEventEffectIdList()

	TacOuterTechModel.instance:updateTechPropDataList(techIdList, eventEffectIdList)
	TacController.instance:openTacTechView()
end

function TacOuterRecordLoadView:_btnSlotItemTalentOnClick(slotItem)
	local actorIdList = {}

	for _, actorData in ipairs(slotItem.actorDataList) do
		table.insert(actorIdList, actorData.id)
	end

	local recordSlotMo = TacOuterModel.instance:getRecordSlotMo(slotItem.slotIndex)
	local userLineUpMo = recordSlotMo:getLineUpMo()
	local param = {
		actorIdList = actorIdList,
		userLineUpMo = userLineUpMo
	}

	TacController.instance:openTacOuterTalentView(param)
end

function TacOuterRecordLoadView:_editableInitView()
	self.curSelectSlotIndex = 0
	self.slotItemList = self:getUserDataTb_()

	local actorGroupItemUrl = self.viewContainer:getSetting().otherRes[1]

	self._goactorGroupItem = self.viewContainer:getResInst(actorGroupItemUrl, self._gocontent, "actorGroupItemUrl")

	gohelper.setActive(self._goactorGroupItem, false)
	gohelper.setActive(self._gorecordItem, false)

	self.activityId = TacOuterModel.instance:getActivityId()
end

function TacOuterRecordLoadView:onUpdateParam()
	return
end

function TacOuterRecordLoadView:onOpen()
	self.saveState = self.viewParam and self.viewParam.saveState or false

	self:refreshUI()
end

function TacOuterRecordLoadView:refreshUI()
	gohelper.setActive(self._btnstart.gameObject, not self.saveState)
	gohelper.setActive(self._btnconfirm.gameObject, self.saveState)
	self:createAndRefreshSlotItem()
end

function TacOuterRecordLoadView:createAndRefreshSlotItem()
	for slotIndex = 1, 3 do
		local slotItem = self.slotItemList[slotIndex]

		if not slotItem then
			slotItem = {
				slotIndex = slotIndex,
				go = gohelper.clone(self._gorecordItem, self._gocontent, "slotItem" .. slotIndex)
			}
			slotItem.goRecord = gohelper.findChild(slotItem.go, "go_record")
			slotItem.txtSaveName = gohelper.findChildText(slotItem.go, "go_record/txt_saveName")
			slotItem.goScore = gohelper.findChild(slotItem.go, "go_record/txt_saveName/score")
			slotItem.txtScore = gohelper.findChildText(slotItem.go, "go_record/txt_saveName/score/txt_score")
			slotItem.txtDate = gohelper.findChildText(slotItem.go, "go_record/txt_date")
			slotItem.txtTime = gohelper.findChildText(slotItem.go, "go_record/txt_time")
			slotItem.goBoardPreview = gohelper.findChild(slotItem.go, "go_record/go_boardPreview")
			slotItem.goGrid = gohelper.findChild(slotItem.go, "go_record/go_boardPreview/go_grid")
			slotItem.goActorList = gohelper.findChild(slotItem.go, "go_record/go_boardPreview/go_actorList")
			slotItem.simageHero = gohelper.findChildSingleImage(slotItem.go, "go_record/heroInfo/simage_hero")
			slotItem.imageSkillIcon = gohelper.findChildImage(slotItem.go, "go_record/heroInfo/image_skillIcon")
			slotItem.txtSkillName = gohelper.findChildText(slotItem.go, "go_record/heroInfo/txt_skillName")
			slotItem.btnRecordClick = gohelper.findChildButtonWithAudio(slotItem.go, "go_record/btn_recordClick")

			slotItem.btnRecordClick:AddClickListener(self._btnSlotItemOnClick, self, slotItem)

			slotItem.btnPreview = gohelper.findChildButtonWithAudio(slotItem.go, "go_record/btn_preview")

			slotItem.btnPreview:AddClickListener(self._btnSlotItemPreviewOnClick, self, slotItem)

			slotItem.btnTechnology = gohelper.findChildButtonWithAudio(slotItem.go, "go_record/btn_technology")

			slotItem.btnTechnology:AddClickListener(self._btnSlotItemTechnologyOnClick, self, slotItem)

			slotItem.btnTalent = gohelper.findChildButtonWithAudio(slotItem.go, "go_record/btn_talent")

			slotItem.btnTalent:AddClickListener(self._btnSlotItemTalentOnClick, self, slotItem)

			slotItem.goEmpty = gohelper.findChild(slotItem.go, "go_empty")
			slotItem.btnEmptyClick = gohelper.findChildButtonWithAudio(slotItem.go, "go_empty/btn_emptyClick")

			slotItem.btnEmptyClick:AddClickListener(self._btnSlotItemOnClick, self, slotItem)

			slotItem.goSelect = gohelper.findChild(slotItem.go, "go_select")
			self.slotItemList[slotIndex] = slotItem
		end

		gohelper.setActive(slotItem.go, true)
		self:refreshSlotItem(slotItem)
	end

	self:refreshSlotSelectState()
end

function TacOuterRecordLoadView:refreshSlotItem(slotItem)
	local recordSlotMo = TacOuterModel.instance:getRecordSlotMo(slotItem.slotIndex)
	local isEmpty = recordSlotMo:isRecordEmpty()

	gohelper.setActive(slotItem.goRecord, not isEmpty)
	gohelper.setActive(slotItem.goEmpty, isEmpty)

	if not isEmpty then
		slotItem.txtSaveName.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("tac_record_name"), slotItem.slotIndex)
		slotItem.txtDate.text = recordSlotMo:getRecordTime(true)
		slotItem.txtTime.text = recordSlotMo:getRecordTime(false)

		local gridData = {
			isPlayIdle = false,
			gridRoot = slotItem.goGrid,
			actorRoot = slotItem.goActorList,
			actorGroupItem = self._goactorGroupItem,
			viewAbLoader = self.viewContainer._abLoader
		}

		slotItem.actorGridComp = MonoHelper.addNoUpdateLuaComOnceToGo(slotItem.goBoardPreview, TacOuterActorGridComp, gridData)
		slotItem.actorDataList = recordSlotMo:getRecordActorList()

		slotItem.actorGridComp:refreshUI(slotItem.actorDataList)

		slotItem.recordData = recordSlotMo:getRecordData()

		function slotItem.loadSimageHeroCB()
			ZProj.UGUIHelper.SetImageSize(slotItem.simageHero.gameObject)
		end

		local leaderCo = TacOuterConfig.instance:getLeaderConfig(slotItem.recordData.commanderId)

		slotItem.simageHero:LoadImage(leaderCo.icon, slotItem.loadSimageHeroCB, self)

		local skillId = tonumber(leaderCo.abilityId)
		local skillConfig = TacBattleConfig.instance:getAbilityConfig(skillId)

		UISpriteSetMgr.instance:setTacIconSprite(slotItem.imageSkillIcon, skillConfig.skillIcon)

		slotItem.txtSkillName.text = skillConfig.name

		gohelper.setActive(slotItem.goScore, slotItem.recordData.wins > 0)

		slotItem.txtScore.text = slotItem.recordData.wins
	end
end

function TacOuterRecordLoadView:refreshSlotSelectState()
	for _, slotItem in pairs(self.slotItemList) do
		gohelper.setActive(slotItem.goSelect, slotItem.slotIndex == self.curSelectSlotIndex)
	end

	gohelper.setActive(self._goconfirmNormal, self.curSelectSlotIndex > 0)
	gohelper.setActive(self._goconfirmLock, self.curSelectSlotIndex == 0)

	local recordSlotMo = TacOuterModel.instance:getRecordSlotMo(self.curSelectSlotIndex)
	local isEmpty = recordSlotMo and recordSlotMo:isRecordEmpty()

	gohelper.setActive(self._gostartNormal, self.curSelectSlotIndex > 0 and not isEmpty)
	gohelper.setActive(self._gostartLock, self.curSelectSlotIndex == 0 or isEmpty)
end

function TacOuterRecordLoadView:coverRecordSuccess()
	GameFacade.showToast(ToastEnum.TacRecordSaveSuccess)
	self:closeThis()
end

function TacOuterRecordLoadView:onClose()
	return
end

function TacOuterRecordLoadView:onDestroyView()
	for _, slotItem in pairs(self.slotItemList) do
		slotItem.simageHero:UnLoadImage()
		slotItem.btnRecordClick:RemoveClickListener()
		slotItem.btnPreview:RemoveClickListener()
		slotItem.btnTechnology:RemoveClickListener()
		slotItem.btnTalent:RemoveClickListener()
		slotItem.btnEmptyClick:RemoveClickListener()
	end
end

return TacOuterRecordLoadView
