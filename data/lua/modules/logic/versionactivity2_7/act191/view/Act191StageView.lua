-- chunkname: @modules/logic/versionactivity2_7/act191/view/Act191StageView.lua

module("modules.logic.versionactivity2_7.act191.view.Act191StageView", package.seeall)

local Act191StageView = class("Act191StageView", BaseView)

function Act191StageView:onInitView()
	self._goNodeList = gohelper.findChild(self.viewGO, "#go_NodeList")
	self._goNormalStage = gohelper.findChild(self.viewGO, "#go_NormalStage")
	self._goFightStage = gohelper.findChild(self.viewGO, "#go_FightStage")
	self._goTeam = gohelper.findChild(self.viewGO, "#go_Team")
	self._btnEnter = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_Enter")
	self._gotopleft = gohelper.findChild(self.viewGO, "#go_topleft")
	self._txtCoin = gohelper.findChildText(self.viewGO, "go_topright/Coin/#txt_Coin")
	self._txtScore = gohelper.findChildText(self.viewGO, "go_topright/Score/#txt_Score")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function Act191StageView:addEvents()
	self._btnEnter:AddClickListener(self._btnEnterOnClick, self)
	self:addEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self.onCloseView, self)
end

function Act191StageView:removeEvents()
	self._btnEnter:RemoveClickListener()
end

function Act191StageView:_btnEnterOnClick()
	if not self.selectIndex then
		return
	end

	GameUtil.setActiveUIBlock("Act191StageViewBlock", true, false)
	Activity191Rpc.instance:sendSelect191NodeRequest(self.actId, self.selectIndex - 1, self.onSelectNode, self)
end

function Act191StageView:_editableInitView()
	self.actId = Activity191Model.instance:getActId()

	gohelper.setActive(self._btnEnter, false)

	local teamPrefab = self:getResInst(Activity191Enum.PrefabPath.TeamComp, self._goTeam)

	MonoHelper.addNoUpdateLuaComOnceToGo(teamPrefab, Act191TeamComp, self)

	local nodeListGo = self:getResInst(Activity191Enum.PrefabPath.NodeListItem, self._goNodeList)

	self.nodeListComp = MonoHelper.addNoUpdateLuaComOnceToGo(nodeListGo, Act191NodeListItem, self)
end

function Act191StageView:onOpen()
	AudioMgr.instance:trigger(AudioEnum2_7.Act191.play_ui_yuzhou_dqq_pmgressbar_unfold)

	local gameInfo = Activity191Model.instance:getActInfo():getGameInfo()

	self._txtScore.text = gameInfo.score
	self._txtCoin.text = gameInfo.coin

	local nodeInfo = Activity191Helper.matchKeyInArray(gameInfo.nodeInfo, gameInfo.curNode, "nodeId")

	if not nodeInfo then
		logError("nodeInfos中不存在节点ID: " .. gameInfo.curNode)

		return
	end

	local stageNum = #nodeInfo.selectNodeStr

	self.stageItemList = {}
	self.nodeDetailMoList = self:getUserDataTb_()

	for i = 1, 3 do
		local parentIndex = stageNum == 1 and 2 or i
		local rootGo = gohelper.findChild(self.viewGO, "stageList/StageItem" .. parentIndex)

		if i <= stageNum then
			if stageNum == 2 then
				local x = i == 1 and -350 or 350

				recthelper.setAnchor(rootGo.transform, x, 170)
			end

			local mo = Act191NodeDetailMO.New()
			local selectStr = nodeInfo.selectNodeStr[i]

			if selectStr ~= "null" then
				mo:init(selectStr)

				self.nodeDetailMoList[i] = mo

				local isPve = Activity191Helper.isPveBattle(mo.type)
				local isPvp = Activity191Helper.isPvpBattle(mo.type)
				local stageItem

				if isPve or isPvp then
					local go = gohelper.clone(self._goFightStage, rootGo)

					stageItem = MonoHelper.addNoUpdateLuaComOnceToGo(go, Act191StageFightItem, self)

					stageItem:setData(mo, i, isPve, isPvp)
				else
					if not GuideModel.instance:isGuideFinish(42601) and mo.type == Activity191Enum.NodeType.Roulette then
						Activity191Controller.instance:dispatchEvent(Activity191Event.ZTrigger42601)
					end

					local go = gohelper.clone(self._goNormalStage, rootGo)

					stageItem = MonoHelper.addNoUpdateLuaComOnceToGo(go, Act191StageNormalItem, self)

					stageItem:setData(mo, i)
				end

				gohelper.setActive(rootGo, true)

				self.stageItemList[i] = stageItem
			end
		end
	end

	gohelper.setActive(self._goFightStage, false)
	gohelper.setActive(self._goNormalStage, false)

	for _, mo in ipairs(self.nodeDetailMoList) do
		if self.eventTypeStr then
			self.eventTypeStr = string.format("%s#%s", self.eventTypeStr, tostring(mo.type))
		else
			self.eventTypeStr = tostring(mo.type)
		end
	end

	self.statViewName = string.format("%s_%s", self.viewName, self.eventTypeStr)

	Act191StatController.instance:onViewOpen(self.statViewName)
end

function Act191StageView:onClose()
	local isManual = self.viewContainer:isManualClose()

	Act191StatController.instance:statViewClose(self.statViewName, isManual)
end

function Act191StageView:onDestroyView()
	TaskDispatcher.cancelTask(self.playSalaryAnim, self)
	TaskDispatcher.cancelTask(self.delayClose, self)
	GameUtil.setActiveUIBlock("Act191StageViewBlock", false, true)
end

function Act191StageView:clickStage(index)
	if not self.selectIndex then
		gohelper.setActive(self._btnEnter, true)
	end

	if self.selectIndex == index then
		return
	end

	AudioMgr.instance:trigger(AudioEnum2_7.Act191.play_ui_yuzhou_dqq_fire_interface)

	self.selectIndex = index

	for k, stageItem in ipairs(self.stageItemList) do
		stageItem:setSelect(k == index)
	end
end

function Act191StageView:clickCheck(index)
	local mo = self.nodeDetailMoList[index]

	if mo then
		local episodeId = lua_activity191_fight_event.configDict[mo.fightEventId].episodeId
		local episodeCo = DungeonConfig.instance:getEpisodeCO(episodeId)

		EnemyInfoController.instance:openAct191EnemyInfoView(episodeCo.battleId)
		Act191StatController.instance:statButtonClick(self.viewName, string.format("clickCheck_%s_%s", index, mo.fightEventId))
	end
end

function Act191StageView:onSelectNode(_, resultCode)
	if resultCode == 0 then
		Activity191Controller.instance:nextStep()
		TaskDispatcher.runDelay(self.delayClose, self, 0.35)
	else
		GameUtil.setActiveUIBlock("Act191StageViewBlock", false, true)
	end
end

function Act191StageView:delayClose()
	ViewMgr.instance:closeView(self.viewName)
end

function Act191StageView:onCloseView(viewName)
	if viewName == ViewName.Act191SwitchView and self.nodeListComp.firstNode then
		self.nodeListComp:showSalary()
		TaskDispatcher.runDelay(self.playSalaryAnim, self, 0.5)
	end
end

function Act191StageView:playSalaryAnim()
	self.nodeListComp:playSalaryAnim(self._txtCoin.gameObject, self._txtScore.gameObject)
end

return Act191StageView
