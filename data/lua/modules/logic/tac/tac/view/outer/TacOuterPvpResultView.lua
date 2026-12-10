-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterPvpResultView.lua

module("modules.logic.tac.tac.view.outer.TacOuterPvpResultView", package.seeall)

local TacOuterPvpResultView = class("TacOuterPvpResultView", BaseView)

function TacOuterPvpResultView:onInitView()
	self._goWin = gohelper.findChild(self.viewGO, "root/#go_Win")
	self._goLose = gohelper.findChild(self.viewGO, "root/#go_Lose")
	self._simagebadge = gohelper.findChildSingleImage(self.viewGO, "root/Left/Badge/#simage_badge")
	self._imageexp = gohelper.findChildImage(self.viewGO, "root/Left/Badge/go_exp/#image_exp")
	self._txtexp = gohelper.findChildText(self.viewGO, "root/Left/Badge/go_exp/#txt_exp")
	self._txtlevelName = gohelper.findChildText(self.viewGO, "root/Left/Badge/go_name/#txt_levelName")
	self._imagelevel = gohelper.findChildImage(self.viewGO, "root/Left/Badge/#image_level")
	self._imagecoinIcon = gohelper.findChildSingleImage(self.viewGO, "root/Left/Currency/#image_coinIcon")
	self._txtcoinNum = gohelper.findChildText(self.viewGO, "root/Left/Currency/#txt_coinNum")
	self._imagecup = gohelper.findChildImage(self.viewGO, "root/Right/Top/#image_cup")
	self._txtwinCount = gohelper.findChildText(self.viewGO, "root/Right/Top/#txt_winCount")
	self._gorecordWin = gohelper.findChild(self.viewGO, "root/Right/#go_recordWin")
	self._txtrecordWin = gohelper.findChildText(self.viewGO, "root/Right/#go_recordWin/#txt_recordWin")
	self._gorecordLose = gohelper.findChild(self.viewGO, "root/Right/#go_recordLose")
	self._txtrecordLose = gohelper.findChildText(self.viewGO, "root/Right/#go_recordLose/#txt_recordLose")
	self._gonewRecord = gohelper.findChild(self.viewGO, "root/Right/#go_newRecord")
	self._gomaxRecord = gohelper.findChild(self.viewGO, "root/Right/#go_maxRecord")
	self._txtmaxRecord = gohelper.findChildText(self.viewGO, "root/Right/#go_maxRecord/#txt_maxRecord")
	self._btnleaveWin = gohelper.findChildButtonWithAudio(self.viewGO, "root/#go_Win/Btn/#btn_leaveWin")
	self._btncontinueWin = gohelper.findChildButtonWithAudio(self.viewGO, "root/#go_Win/Btn/#btn_continueWin")
	self._btnleaveLose = gohelper.findChildButtonWithAudio(self.viewGO, "root/#go_Lose/Btn/#btn_leaveLose")
	self._btncontinueLose = gohelper.findChildButtonWithAudio(self.viewGO, "root/#go_Lose/Btn/#btn_continueLose")
	self._btnfinish = gohelper.findChildButtonWithAudio(self.viewGO, "root/#go_Lose/Btn/#btn_finish")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterPvpResultView:addEvents()
	self._btnleaveWin:AddClickListener(self._btnLeaveGameOnClick, self)
	self._btncontinueWin:AddClickListener(self._btncloseOnClick, self)
	self._btnleaveLose:AddClickListener(self._btnLeaveGameOnClick, self)
	self._btncontinueLose:AddClickListener(self._btncloseOnClick, self)
	self._btnfinish:AddClickListener(self._btnFinishOnClick, self)
end

function TacOuterPvpResultView:removeEvents()
	self._btnleaveWin:RemoveClickListener()
	self._btncontinueWin:RemoveClickListener()
	self._btnleaveLose:RemoveClickListener()
	self._btncontinueLose:RemoveClickListener()
	self._btnfinish:RemoveClickListener()
end

function TacOuterPvpResultView:_btncloseOnClick()
	self.anim:Play("close", 0, 0)
	self.anim:Update(0)
	TaskDispatcher.runDelay(self.closeThis, self, 0.16)
	TacOuterModel.instance:setResultLevelUpLeaveGame(false)
end

function TacOuterPvpResultView:_btnLeaveGameOnClick()
	TacStatHelper.instance:sendPvpSettlement(TacEnum.FightSettleState.Quit)
	self.anim:Play("close", 0, 0)
	self.anim:Update(0)

	local levelInfo = TacOuterModel.instance:getLevelInfo()
	local fightResultParam = TacOuterModel.instance:getFightResultParam()

	if levelInfo.level > fightResultParam.lastLevel then
		TaskDispatcher.cancelTask(self.closeThis, self)
		TaskDispatcher.runDelay(self.closeThis, self, 0.16)
		TacOuterModel.instance:setResultLevelUpLeaveGame(true)
	else
		TaskDispatcher.cancelTask(self.exitGame, self)
		TaskDispatcher.runDelay(self.exitGame, self, 0.16)
		TacOuterModel.instance:setResultLevelUpLeaveGame(false)
	end
end

function TacOuterPvpResultView:exitGame()
	TacController.instance:exitGame()
end

function TacOuterPvpResultView:_btnFinishOnClick()
	self:_btncloseOnClick()
end

function TacOuterPvpResultView:_editableInitView()
	self.pvpWinAddExp = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PvpWinAddExp, true)
	self.pvpWinAddCoin = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PvpWinAddCoin, true)
	self.anim = self.viewGO:GetComponent(typeof(UnityEngine.Animator))

	local currencyConfig = CurrencyConfig.instance:getCurrencyCo(CurrencyEnum.CurrencyType.TacOuterToken)

	self._imagecoinIcon:LoadImage(ResUrl.getCurrencyItemIcon(currencyConfig.icon))
end

function TacOuterPvpResultView:onUpdateParam()
	return
end

function TacOuterPvpResultView:onOpen()
	self:refreshUI()
	self.anim:Play(self.isWin and "win" or "loser", 0, 0)
	self.anim:Update(0)
	TacController.instance:sendCanGetLevelTaskList()
end

function TacOuterPvpResultView:refreshUI()
	self.fightResultParam = TacOuterModel.instance:getFightResultParam()
	self.isWin = self.fightResultParam.result == TacEnum.FightResult.Win

	if self.isWin then
		AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_win_settle)
	else
		AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_fail_settle)
	end

	gohelper.setActive(self._goWin, self.isWin)
	gohelper.setActive(self._goLose, not self.isWin)

	local levelInfo = TacOuterModel.instance:getLevelInfo()
	local curLevel = levelInfo.level or 1
	local levelConfig = TacOuterConfig.instance:getPlayLevelConfig(curLevel)
	local curExp = TacOuterModel.instance:getCurExp()
	local fullExp = TacOuterModel.instance:getCurFullExp(curLevel)

	self._imageexp.fillAmount = curExp / fullExp
	self._txtexp.text = string.format("%d/%d", curExp, fullExp)
	self._txtlevelName.text = levelConfig.name

	UISpriteSetMgr.instance:setTacIconSprite(self._imagelevel, "tac_result_level_" .. curLevel)

	self._txtcoinNum.text = string.format("+%d", self.isWin and self.fightResultParam.rewardToken or 0)
	self._txtwinCount.text = self.fightResultParam.wins

	gohelper.setActive(self._gorecordWin, self.isWin)
	gohelper.setActive(self._gorecordLose, not self.isWin)

	self._txtrecordWin.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("tac_pveresult_win"), self.fightResultParam.wins)
	self._txtrecordLose.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("tac_pveresult_lose"), self.fightResultParam.wins + 1)

	local pvpInfo = TacOuterModel.instance:getCurPvpInfo()
	local curMaxWins = pvpInfo.maxWins
	local userRecordSlotId = TacOuterModel.instance:getUseRecordSlotId()
	local recordSlotMo = TacOuterModel.instance:getRecordSlotMo(userRecordSlotId)
	local recordData = recordSlotMo and recordSlotMo:getRecordData()
	local historyMaxWins = recordData and recordData.wins or 0
	local maxWins = Mathf.Max(curMaxWins, historyMaxWins)
	local tempMaxWins = TacOuterModel.instance:getTempMaxWins()

	if tempMaxWins == 0 then
		tempMaxWins = maxWins
	end

	maxWins = Mathf.Max(curMaxWins, tempMaxWins)

	gohelper.setActive(self._gonewRecord, tempMaxWins < curMaxWins)
	gohelper.setActive(self._gomaxRecord, curMaxWins <= tempMaxWins)

	self._txtmaxRecord.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("tac_pveresult_maxWinRecord"), maxWins)

	if tempMaxWins <= maxWins then
		TacOuterModel.instance:setTempMaxWins(maxWins)
	end

	if not self.isWin then
		local canContinue = self.viewParam and self.viewParam.canContinue or false

		gohelper.setActive(self._btnleaveLose.gameObject, canContinue)
		gohelper.setActive(self._btncontinueLose.gameObject, canContinue)
		gohelper.setActive(self._btnfinish.gameObject, not canContinue)

		if not canContinue then
			TacStatHelper.instance:sendPvpSettlement(TacEnum.FightSettleState.Lose)
		end
	end
end

function TacOuterPvpResultView:onClose()
	TaskDispatcher.cancelTask(self.closeThis, self)
	TaskDispatcher.cancelTask(self.exitGame, self)
end

function TacOuterPvpResultView:onDestroyView()
	TacOuterModel.instance:cleanFightResultParam()
	TacOuterModel.instance:cleanTempPvpDuelMo()
	TaskDispatcher.cancelTask(self.closeThis, self)
	TaskDispatcher.cancelTask(self.exitGame, self)
	self._imagecoinIcon:UnLoadImage()
end

return TacOuterPvpResultView
