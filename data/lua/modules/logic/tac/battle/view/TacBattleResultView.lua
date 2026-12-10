-- chunkname: @modules/logic/tac/battle/view/TacBattleResultView.lua

module("modules.logic.tac.battle.view.TacBattleResultView", package.seeall)

local TacBattleResultView = class("TacBattleResultView", BaseView)

function TacBattleResultView:onInitView()
	self._simagePerson = gohelper.findChildSingleImage(self.viewGO, "go_top/person/image_person")
	self._goEarnCoin = gohelper.findChild(self.viewGO, "go_top/person/icon")
	self._txtNum = gohelper.findChildTextMesh(self._goEarnCoin, "#txt_num")
	self.earnCoinIcon = gohelper.findChildSingleImage(self.viewGO, "go_top/person/icon")

	local currencyConfig = CurrencyConfig.instance:getCurrencyCo(CurrencyEnum.CurrencyType.TacPveGold)

	self.earnCoinIcon:LoadImage(ResUrl.getCurrencyItemIcon(currencyConfig.icon))

	self._goHp = gohelper.findChild(self.viewGO, "go_top/person/hp")
	self._txtHp = gohelper.findChildTextMesh(self._goHp, "#txt_Hp")
	self._goWin = gohelper.findChild(self.viewGO, "#go_win")
	self._goLose = gohelper.findChild(self.viewGO, "#go_lose")
	self._goTopWin = gohelper.findChild(self.viewGO, "go_top/#image_win")
	self._goTopLose = gohelper.findChild(self.viewGO, "go_top/#image_lose")
	self._goMaskWin = gohelper.findChild(self.viewGO, "simage_maskwin")
	self._goMaskLose = gohelper.findChild(self.viewGO, "simage_masklose")

	local scrollGO = gohelper.findChild(self.viewGO, "#scroll_record")
	local itemGO = gohelper.findChild(scrollGO, "viewport/content/#go_recorditem")

	self._recordList = GameFacade.createSimpleListComp(scrollGO, GameFacade.createSimpleListParam(TacBattleResultItem, false), itemGO, self.viewContainer)

	TacController.instance:stopBgm()
end

function TacBattleResultView:onOpen()
	self._canClose = false

	TaskDispatcher.runDelay(self._enableClose, self, 2)

	local leader = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacBattle):getCamp(TacBattleAssetEnum.CampId.Player).leader
	local leaderConfig = leader and leader.config

	gohelper.setActive(self._simagePerson.gameObject, leaderConfig ~= nil)

	if leaderConfig then
		self._simagePerson:LoadImage(leaderConfig.icon, self._onPersonImageLoaded, self)
	end

	local isWin = self.viewParam.winnerCampId == TacBattleAssetEnum.CampId.Player
	local pveWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)
	local pvpWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPvp)

	if isWin then
		AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_win_play)
	else
		AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_fail_play)
	end

	local earnCoin = self.viewParam.earnCoin
	local showEarnCoin = earnCoin ~= nil and not pvpWorld

	gohelper.setActive(self._goEarnCoin, showEarnCoin)

	if showEarnCoin then
		self._txtNum.text = "+" .. tostring(earnCoin)
	end

	local hp

	if pveWorld then
		hp = pveWorld.playerMgr.hp
	elseif pvpWorld then
		hp = pvpWorld.pvpHandler.hp
	end

	gohelper.setActive(self._goHp, hp ~= nil)

	if hp ~= nil then
		self._txtHp.text = tostring(hp)
	end

	gohelper.setActive(self._goWin, isWin)
	gohelper.setActive(self._goLose, not isWin)
	gohelper.setActive(self._goTopWin, isWin)
	gohelper.setActive(self._goTopLose, not isWin)
	gohelper.setActive(self._goMaskWin, isWin)
	gohelper.setActive(self._goMaskLose, not isWin)

	local records = {}

	for _, statistics in pairs(self.viewParam.statistics) do
		table.insert(records, statistics)
	end

	table.sort(records, self._compareRecords)
	self._recordList:setData(records)

	local playMode = TacOuterModel.instance:getPlayMode()

	if playMode == TacEnum.PlayMode.Pve then
		TacStatHelper.instance:sendPveFightFinish(isWin, leaderConfig, self.viewParam.unitStatistics, earnCoin)
	elseif playMode == TacEnum.PlayMode.Pvp then
		TacStatHelper.instance:sendPvpFightFinish(isWin, leaderConfig, self.viewParam.unitStatistics, earnCoin)
	end
end

function TacBattleResultView:onClickModalMask()
	if self._canClose then
		self:closeThis()
	end
end

function TacBattleResultView:_enableClose()
	self._canClose = true

	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_gudu_kaishi)
end

function TacBattleResultView:onClose()
	TaskDispatcher.cancelTask(self._enableClose, self)
end

function TacBattleResultView:onDestroyView()
	self._simagePerson:UnLoadImage()
	self.earnCoinIcon:UnLoadImage()
end

function TacBattleResultView:_onPersonImageLoaded()
	ZProj.UGUIHelper.SetImageSize(self._simagePerson.gameObject)
end

function TacBattleResultView._compareRecords(left, right)
	if left.averageDamage ~= right.averageDamage then
		return left.averageDamage > right.averageDamage
	end

	return left.chessType < right.chessType
end

return TacBattleResultView
