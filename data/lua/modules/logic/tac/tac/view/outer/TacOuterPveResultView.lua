-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterPveResultView.lua

module("modules.logic.tac.tac.view.outer.TacOuterPveResultView", package.seeall)

local TacOuterPveResultView = class("TacOuterPveResultView", BaseView)

function TacOuterPveResultView:onInitView()
	self._simagebadgeIcon = gohelper.findChildSingleImage(self.viewGO, "root/Left/Badge/#simage_badge")
	self._btnclose = gohelper.findChildButtonWithAudio(self.viewGO, "root/#btn_close")
	self._goWin = gohelper.findChild(self.viewGO, "root/#go_Win")
	self._goLose = gohelper.findChild(self.viewGO, "root/#go_Lose")
	self._imageexp = gohelper.findChildImage(self.viewGO, "root/Left/Badge/go_progress/#image_exp")
	self._txtexp = gohelper.findChildText(self.viewGO, "root/Left/Badge/go_progress/#txt_exp")
	self._txtname = gohelper.findChildText(self.viewGO, "root/Left/Badge/go_name/#txt_name")
	self._imagelevel = gohelper.findChildImage(self.viewGO, "root/Left/Badge/#image_level")
	self._txtcoinNum = gohelper.findChildText(self.viewGO, "root/Left/Currency/#txt_coinNum")
	self._simageCoinIcon = gohelper.findChildSingleImage(self.viewGO, "root/Left/Currency/icon")
	self._scrolltechlList = gohelper.findChildScrollRect(self.viewGO, "root/Right/Top/#scroll_techlList")
	self._gocontent = gohelper.findChild(self.viewGO, "root/Right/Top/#scroll_techlList/Viewport/#go_content")
	self._gotechItem = gohelper.findChild(self.viewGO, "root/Right/Top/#scroll_techlList/Viewport/#go_content/#go_techItem")
	self._goempty = gohelper.findChild(self.viewGO, "root/Right/Top/#go_empty")
	self._goplane = gohelper.findChild(self.viewGO, "root/Right/Screen/mask/sceneRoot/#go_plane")
	self._gogrid = gohelper.findChild(self.viewGO, "root/Right/Screen/mask/sceneRoot/#go_plane/#go_grid")
	self._goactorList = gohelper.findChild(self.viewGO, "root/Right/Screen/mask/sceneRoot/#go_plane/#go_actorList")
	self._simagecommander = gohelper.findChildSingleImage(self.viewGO, "root/Right/Screen/mask/sceneRoot/commander/#simage_commander")
	self._imageskillIcon = gohelper.findChildImage(self.viewGO, "root/Right/Screen/mask/sceneRoot/commander/skill/#image_skillIcon")
	self._btnrecord = gohelper.findChildButtonWithAudio(self.viewGO, "root/Right/Screen/#btn_record")
	self._gosaveRecord = gohelper.findChild(self.viewGO, "root/#go_saveRecord")
	self._btnsaveRecord = gohelper.findChildButtonWithAudio(self.viewGO, "root/#go_saveRecord/#btn_saveRecord")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterPveResultView:addEvents()
	self._btnclose:AddClickListener(self._btncloseOnClick, self)
	self._btnrecord:AddClickListener(self._btnrecordOnClick, self)
	self._btnsaveRecord:AddClickListener(self._btnsaveRecordOnClick, self)
	self:addEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self._onCloseViewFinish, self, LuaEventSystem.Low)
end

function TacOuterPveResultView:removeEvents()
	self._btnclose:RemoveClickListener()
	self._btnrecord:RemoveClickListener()
	self._btnsaveRecord:RemoveClickListener()
	self:removeEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self._onCloseViewFinish, self)
end

function TacOuterPveResultView:_btncloseOnClick()
	self:closeThis()
end

function TacOuterPveResultView:_btnrecordOnClick()
	local param = {}

	param.actorDataList = self.actorDataList
	param.leaderId = self.leaderId
	param.viewAbLoader = self.viewContainer._abLoader
	param.isPlayIdle = true

	local effectData = self.prepareDataMo:getEffectData()

	TacOuterTechModel.instance:updateTechPropDataList(self.techIdList, effectData.eventEffectIdList)
	TacController.instance:openTacOuterRecordPreviewView(param)
end

function TacOuterPveResultView:_btnsaveRecordOnClick()
	TacController.instance:openTacOuterRecordLoadView(true)
end

function TacOuterPveResultView:_onItemClick()
	local effectData = self.prepareDataMo:getEffectData()

	TacOuterTechModel.instance:updateTechPropDataList(self.techIdList, effectData.eventEffectIdList)
	TacController.instance:openTacTechView()
end

function TacOuterPveResultView:_editableInitView()
	PopupController.instance:setPause(TacEnum.ResultPopUpSkinGet, true)
	gohelper.setActive(self._gotechItem, false)

	self.techItemList = self:getUserDataTb_()
	self.eventItemList = self:getUserDataTb_()

	local actorGroupItemUrl = self.viewContainer:getSetting().otherRes[1]

	self._goactorGroupItem = self.viewContainer:getResInst(actorGroupItemUrl, self._goactorList, "actorGroupItemUrl")

	gohelper.setActive(self._goactorGroupItem, false)

	local currencyConfig = CurrencyConfig.instance:getCurrencyCo(CurrencyEnum.CurrencyType.TacOuterToken)

	self._simageCoinIcon:LoadImage(ResUrl.getCurrencyItemIcon(currencyConfig.icon))
end

function TacOuterPveResultView:onUpdateParam()
	return
end

function TacOuterPveResultView:onOpen()
	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_action_cardsopen)
	self:refreshUI()
	TacController.instance:sendCanGetLevelTaskList()

	if self.settlementMo.saveSnapshotResult == TacEnum.SaveResult.Auto then
		GameFacade.showToast(ToastEnum.TacRecordSaveSuccess)
	end
end

function TacOuterPveResultView:refreshUI()
	self.settlementMo = TacOuterModel.instance:getSettlementMo()
	self.isWin = self.settlementMo.finishReason == 1

	gohelper.setActive(self._goWin, self.isWin)
	gohelper.setActive(self._goLose, not self.isWin)

	local curLevel = TacOuterModel.instance:getLevelUpTotalExp(self.settlementMo.expAfter)
	local levelConfig = TacOuterConfig.instance:getPlayLevelConfig(curLevel)
	local curExp = TacOuterModel.instance:getCurExp(self.settlementMo.expAfter)
	local fullExp = TacOuterModel.instance:getCurFullExp(curLevel)

	self._imageexp.fillAmount = curExp / fullExp
	self._txtexp.text = string.format("%d/%d", curExp, fullExp)
	self._txtname.text = levelConfig.name

	UISpriteSetMgr.instance:setTacIconSprite(self._imagelevel, "tac_result_level_" .. curLevel)

	self._txtcoinNum.text = string.format("+%d", self.settlementMo.pendingOutTokenDelta)

	self:createAndRefreshTech()
	self:createAndRefreshEvent()
	gohelper.setActive(self._scrolltechlList.gameObject, #self.techIdList > 0 or #self.eventEffectIdList > 0)
	gohelper.setActive(self._goempty, #self.techIdList == 0 and #self.eventEffectIdList == 0)
	self:refreshActorGrid()
	gohelper.setActive(self._gosaveRecord, self.settlementMo.saveSnapshotResult == TacEnum.SaveResult.ManualSave)
	TacStatHelper.instance:sendPveSettlement(self.isWin and TacEnum.FightSettleState.Win or TacEnum.FightSettleState.Lose)
	self._simagebadgeIcon:LoadImage(ResUrl.getTacSingleBg("tac_player_level" .. curLevel))
end

function TacOuterPveResultView:createAndRefreshTech()
	self.sceneMo = self.settlementMo:getSceneMo()
	self.prepareDataMo = self.sceneMo:getPrepareDataMo()
	self.techData = self.prepareDataMo:getTechData()
	self.techIdList = self.techData.techIdList or {}

	for index, techId in ipairs(self.techIdList) do
		local techItem = self.techItemList[index]

		if not techItem then
			techItem = {
				id = techId,
				go = gohelper.clone(self._gotechItem, self._gocontent, "techItem" .. index)
			}
			techItem.imageQuality = gohelper.findChildImage(techItem.go, "image_quality")
			techItem.goIcon = gohelper.findChild(techItem.go, "go_icon")
			techItem.goActorGroupItem = gohelper.clone(self._goactorGroupItem, techItem.goIcon, "actorItem")
			techItem.goEmptyIcon = gohelper.findChild(techItem.go, "go_emptyIcon")
			techItem.actorGroupComp = MonoHelper.addNoUpdateLuaComOnceToGo(techItem.goActorGroupItem, TacOuterActorGroupItemComp)
			techItem.imageTag = gohelper.findChildImage(techItem.go, "go_tag")
			techItem.imageEventIcon = gohelper.findChildImage(techItem.go, "image_eventIcon")
			techItem.btnClick = gohelper.findChildButtonWithAudio(techItem.go, "btn_click")

			techItem.btnClick:AddClickListener(self._onItemClick, self)

			self.techItemList[index] = techItem
		end

		gohelper.setActive(techItem.go, true)
		gohelper.setActive(techItem.imageEventIcon, false)

		local techConfig = TacOuterConfig.instance:getTechConfig(techId)

		if not string.nilorempty(techConfig.armType) then
			techItem.actorGroupComp:initItem({
				level = 1,
				id = tonumber(techConfig.armType)
			}, false, self.viewContainer._abLoader)
			gohelper.setActive(techItem.goIcon, true)
			gohelper.setActive(techItem.goEmptyIcon, false)
		else
			gohelper.setActive(techItem.goIcon, false)
			gohelper.setActive(techItem.goEmptyIcon, true)
		end

		UISpriteSetMgr.instance:setTacIconSprite(techItem.imageQuality, "tac_result_chessbg_" .. techConfig.quality)
		UISpriteSetMgr.instance:setTacIconSprite(techItem.imageTag, "tac_difficult_skillicon_" .. (techConfig.type == 1 and techConfig.type or 3))
	end
end

function TacOuterPveResultView:createAndRefreshEvent()
	self.sceneMo = self.settlementMo:getSceneMo()
	self.prepareDataMo = self.sceneMo:getPrepareDataMo()
	self.effectData = self.prepareDataMo:getEffectData()
	self.eventEffectIdList = self.effectData.eventEffectIdList or {}

	for index, eventEffectId in ipairs(self.eventEffectIdList) do
		local eventItem = self.eventItemList[index]

		if not eventItem then
			eventItem = {
				id = eventEffectId,
				go = gohelper.clone(self._gotechItem, self._gocontent, "eventItem" .. index)
			}
			eventItem.imageQuality = gohelper.findChildImage(eventItem.go, "image_quality")
			eventItem.goIcon = gohelper.findChild(eventItem.go, "go_icon")
			eventItem.goEmptyIcon = gohelper.findChild(eventItem.go, "go_emptyIcon")
			eventItem.imageTag = gohelper.findChildImage(eventItem.go, "go_tag")
			eventItem.imageEventIcon = gohelper.findChildImage(eventItem.go, "image_eventIcon")
			eventItem.btnClick = gohelper.findChildButtonWithAudio(eventItem.go, "btn_click")

			eventItem.btnClick:AddClickListener(self._onItemClick, self)

			self.eventItemList[index] = eventItem
		end

		gohelper.setActive(eventItem.go, true)
		gohelper.setActive(eventItem.imageEventIcon, true)
		gohelper.setActive(eventItem.goIcon, false)
		gohelper.setActive(eventItem.goEmptyIcon, false)
		gohelper.setActive(eventItem.imageTag.gameObject, false)

		local eventConfig = TacOuterConfig.instance:getEventEffectConfig(eventEffectId)

		UISpriteSetMgr.instance:setTacIconSprite(eventItem.imageQuality, "tac_result_chessbg_" .. eventConfig.quality)
		UISpriteSetMgr.instance:setTacIconSprite(eventItem.imageEventIcon, eventConfig.icon)
	end
end

function TacOuterPveResultView:refreshActorGrid()
	local sceneMo = self.settlementMo:getSceneMo()
	local prepareDataMo = sceneMo:getPrepareDataMo()

	self.actorDataList = prepareDataMo:getBoardActorList()

	local gridData = {
		isPlayIdle = true,
		gridRoot = self._gogrid,
		actorRoot = self._goactorList,
		actorGroupItem = self._goactorGroupItem,
		viewAbLoader = self.viewContainer._abLoader
	}

	self.actorGridComp = MonoHelper.addNoUpdateLuaComOnceToGo(self._goplane, TacOuterActorGridComp, gridData)

	self.actorGridComp:refreshUI(self.actorDataList)

	local sceneMo = self.settlementMo:getSceneMo()

	self.leaderId = sceneMo.commanderId

	local leaderCo = TacOuterConfig.instance:getLeaderConfig(self.leaderId)

	self._simagecommander:LoadImage(leaderCo.icon, self.setSimageCommanderSize, self)

	local skillId = tonumber(leaderCo.abilityId)
	local skillConfig = TacBattleConfig.instance:getAbilityConfig(skillId)

	UISpriteSetMgr.instance:setTacIconSprite(self._imageskillIcon, skillConfig.skillIcon)
end

function TacOuterPveResultView:setSimageCommanderSize()
	ZProj.UGUIHelper.SetImageSize(self._simagecommander.gameObject)
end

function TacOuterPveResultView:_onCloseViewFinish(viewName)
	if viewName == ViewName.TacOuterRecordLoadView then
		gohelper.setActive(self._gosaveRecord, false)
	end
end

function TacOuterPveResultView:onDestroyView()
	self._simagecommander:UnLoadImage()
	self._simageCoinIcon:UnLoadImage()
	self._simagebadgeIcon:UnLoadImage()

	for _, techItem in ipairs(self.techItemList) do
		techItem.btnClick:RemoveClickListener()
	end

	for _, eventItem in ipairs(self.eventItemList) do
		eventItem.btnClick:RemoveClickListener()
	end

	PopupController.instance:setPause(TacEnum.ResultPopUpSkinGet, false)
end

return TacOuterPveResultView
