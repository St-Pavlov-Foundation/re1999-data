-- chunkname: @modules/logic/tac/tac/controller/TacController.lua

module("modules.logic.tac.tac.controller.TacController", package.seeall)

local TacController = class("TacController", BaseController)

function TacController:addConstEvents()
	TaskController.instance:registerCallback(TaskEvent.UpdateTaskList, self.onUpdateTaskList, self)
	TaskController.instance:registerCallback(TaskEvent.SetTaskList, self.onSetTaskList, self)
	ActivityController.instance:registerCallback(ActivityEvent.RefreshActivityState, self.checkActivityEnd, self)
end

function TacController:checkActivityEnd(actId)
	if actId and actId ~= 0 and actId ~= TacEnum.ActivityId then
		return
	end

	if ActivityHelper.getActivityStatus(TacEnum.ActivityId) == ActivityEnum.ActivityStatus.Normal then
		return
	end

	local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve) or QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPvp)

	if not world then
		return
	end

	QGameplayController.instance:removeWorld(world.worldType)
	self:showActivityEnd()

	return true
end

function TacController:showActivityEnd()
	ViewMgr.instance:closeView(ViewName.TacPveRouteView, true)
	ViewMgr.instance:closeView(ViewName.TacPvpLoadingView, true)
	MessageBoxController.instance:showSystemMsgBox(MessageBoxIdDefine.EndActivity, MsgBoxEnum.BoxType.Yes, self._onActivityEndConfirm, nil, nil, self)
end

function TacController:_onActivityEndConfirm()
	self.isBgmStopped = false

	AudioBgmManager.instance:stopBgm(AudioBgmEnum.Layer.Tac)
	MainController.instance:enterMainScene(true)
end

function TacController:startNormalGame()
	ViewMgr.instance:openView(ViewName.TacDifficultySelectView)
end

function TacController:startPve()
	local curDiffId = TacOuterModel.instance:getCurDiff()
	local curLeaderId = TacOuterModel.instance:getCurLeader()
	local curActorIdList = TacOuterModel.instance:getCurActorIdList()

	TeamAutoChessRpc.instance:sendTeamAutoChessStartPveRequest(curDiffId, curLeaderId, curActorIdList)
end

function TacController:onStartPve(scene, isContinue)
	local param = {
		isContinue = isContinue,
		state = scene.state,
		difficultyId = scene.difficultyId,
		leaderId = scene.commanderId,
		chessIds = scene.troopIds,
		talentSnapshot = scene.talentSnapshot,
		nodeResults = scene.nodeResults,
		enemyLineupId = scene.enemyLineupId,
		asyncPvpOpponent = scene.asyncPvpOpponent
	}

	if scene:HasField("prepareData") then
		param.innerToken = scene.prepareData.innerToken
		param.currentHp = scene.prepareData.currentHp
		param.freeRecruitCharges = scene.prepareData.freeRecruitCharges
		param.battlefieldLevel = scene.prepareData.battlefieldLevel
		param.specialtyTroopId = scene.prepareData.specialtyTroopId
		param.units = scene.prepareData.units
		param.tech = scene.prepareData:HasField("tech") and scene.prepareData.tech or nil
		param.effects = scene.prepareData.effects
		param.extInfo = scene.prepareData.extInfo
	end

	local pveHandler = TacPveHandler.New(param)

	AudioBgmManager.instance:setKeepBgmWhenEmpty(true)
	pveHandler:enterPve()
end

function TacController:enterPvp(param)
	local pvpHandler = TacPvpHandler.New(param)

	AudioBgmManager.instance:setKeepBgmWhenEmpty(true)
	pvpHandler:enterPvp()
end

function TacController:exitGame(forceStarting)
	if GameSceneMgr.instance:isClosing() or GameSceneMgr.instance:getNextSceneType() == SceneType.Main then
		return
	end

	ViewMgr.instance:closeView(ViewName.TacPveRouteView, true)
	ViewMgr.instance:closeView(ViewName.TacPvpLoadingView, true)

	local battleWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacBattle)

	if battleWorld then
		battleWorld.simulation:setTimeScale(1)
	elseif not forceStarting then
		logError("[TAC] exitGame 时缺少 TacBattleWorld")
	end

	local pveWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	if pveWorld and pveWorld.pveHandler.isGM then
		MainController.instance:enterMainScene(forceStarting)
	else
		self:jumpToTacMainView(forceStarting)
	end
end

function TacController:jumpToTacMainView(forceStarting)
	local actId = VersionActivity4_2Enum.ActivityId.Tac
	local enterCtrlInst = VersionActivityFixedHelper.getVersionActivityEnterController().instance

	DungeonModel.instance:resetSendChapterEpisodeId()
	MainController.instance:enterMainScene(forceStarting)
	SceneHelper.instance:waitSceneDone(SceneType.Main, function()
		enterCtrlInst:openVersionActivityEnterViewIfNotOpened(self.openTacOuterMainView, self, actId, true)

		if self.isBgmStopped then
			self.isBgmStopped = false

			AudioBgmManager.instance:stopBgm(AudioBgmEnum.Layer.Tac)
		end

		local layer = AudioBgmEnum.Layer.VersionActivity4_2Main

		AudioBgmManager.instance:setSwitchData(layer, "wanfa_music", "state1")
		AudioBgmManager.instance:setSwitch(layer)
	end)
end

function TacController:openTacOuterBeginView()
	ViewMgr.instance:openView(ViewName.TacOuterBeginView)
end

function TacController:openTacOuterMainView()
	TaskRpc.instance:sendGetTaskInfoRequest({
		TaskEnum.TaskType.TacTask,
		TaskEnum.TaskType.TacLevel
	}, function(_, infoCode, _)
		if infoCode == 0 then
			Activity249Rpc.instance:sendGetAct249InfoRequest(TacEnum.ActivityId, self._openTacOuterMainView, self)
		end
	end)
end

function TacController:_openTacOuterMainView()
	ViewMgr.instance:openView(ViewName.TacOuterMainView)
end

function TacController:openTacOuterRecordLoadView(isSaveState)
	self.isSaveState = isSaveState or false

	Activity249Rpc.instance:sendGetAct249SnapshotsRequest(TacEnum.ActivityId, self._openTacOuterRecordLoadView, self)
end

function TacController:_openTacOuterRecordLoadView()
	local param = {
		saveState = self.isSaveState
	}

	ViewMgr.instance:openView(ViewName.TacOuterRecordLoadView, param)

	self.isSaveState = false
end

function TacController:openTacOuterRecordPreviewView(param)
	ViewMgr.instance:openView(ViewName.TacOuterRecordPreviewView, param)
end

function TacController:openFightLineUpInfo(isEnemy)
	local param = {}
	local pvpDuelMo = TacOuterModel.instance:getPvpDuelMo()
	local curLineUpMo = isEnemy and pvpDuelMo:getEnemyLineUpMo() or pvpDuelMo:getCurLineUpMo()
	local curPlayerData = {}

	if isEnemy then
		local playerData = pvpDuelMo:getPlayerData()

		curPlayerData.userId = playerData.userId
		curPlayerData.name = playerData.playerName
		curPlayerData.portrait = playerData.portrait
	else
		local playerInfo = PlayerModel.instance:getPlayinfo()

		curPlayerData.userId = playerInfo.userId
		curPlayerData.name = playerInfo.name
		curPlayerData.portrait = playerInfo.portrait
	end

	local previewMo = curLineUpMo:getPreviewMo()
	local recordData = previewMo:getRecordData()

	param.actorDataList = previewMo:getRecordActorList()
	param.leaderId = recordData.commanderId
	param.isPlayIdle = true
	param.playerData = curPlayerData
	param.isFlip = isEnemy
	param.specialtyTroopId = recordData.specialtyTroopId

	local techIdList = curLineUpMo:getTechIdList()
	local eventEffectIdList = curLineUpMo:getEventEffectIdList()

	TacOuterTechModel.instance:updateTechPropDataList(techIdList, eventEffectIdList)
	self:openTacOuterRecordPreviewView(param)
end

function TacController:openTacTechView()
	ViewMgr.instance:openView(ViewName.TacTechView)
end

function TacController:openTacOuterTalentEditView(param)
	ViewMgr.instance:openView(ViewName.TacOuterTalentEditView, param)
end

function TacController:openTacOuterTalentView(param)
	ViewMgr.instance:openView(ViewName.TacOuterTalentView, param)
end

function TacController:openTacOuterRankView()
	ViewMgr.instance:openView(ViewName.TacOuterRankView)
end

function TacController:openTacOuterPveResultView(param)
	ViewMgr.instance:openView(ViewName.TacOuterPveResultView, param)
end

function TacController:openTacOuterPvpResultView(param)
	ViewMgr.instance:openView(ViewName.TacOuterPvpResultView, param)
end

function TacController:openTacOuterLevelUpgradeView(param)
	ViewMgr.instance:openView(ViewName.TacOuterLevelUpgradeView, param)
end

function TacController:openTacSkillTipView(param)
	ViewMgr.instance:openView(ViewName.TacSkillTipView, param)
end

function TacController:openTacOuterTaskView()
	TaskRpc.instance:sendGetTaskInfoRequest({
		TaskEnum.TaskType.TacTask
	}, function()
		TacOuterTaskModel.instance:setTaskInfoList()
		ViewMgr.instance:openView(ViewName.TacOuterTaskView)
	end)
end

function TacController:openTacOuterLevelView()
	TaskRpc.instance:sendGetTaskInfoRequest({
		TaskEnum.TaskType.TacLevel
	}, function()
		ViewMgr.instance:openView(ViewName.TacOuterLevelView)
	end)
end

function TacController:onUpdateTaskList(msg)
	local isChange = TacOuterTaskModel.instance:updateTaskInfo(msg.taskInfo)

	if isChange then
		TacOuterTaskModel.instance:refreshList()
	end

	TacOuterTaskModel.instance:updateLevelTaskInfo(msg.taskInfo)
end

function TacController:onSetTaskList()
	local atomicTasks = TaskModel.instance:getAllUnlockTasks(TaskEnum.TaskType.TacTask) or {}

	TacOuterTaskModel.instance:setTaskInfoList(atomicTasks)
	TacOuterTaskModel.instance:refreshList()
	TacOuterTaskModel.instance:updateLevelTaskMap()
end

function TacController:sendCanGetLevelTaskList()
	local taskIdlist = TacOuterTaskModel.instance:getCanGetLevelTaskIdList()

	if taskIdlist and #taskIdlist > 0 then
		TaskRpc.instance:sendFinishAllTaskRequest(TaskEnum.TaskType.TacLevel, 0, taskIdlist, nil, nil, 0)
	end
end

function TacController:exeGM(gm)
	TacGMController.instance:execute(gm)
end

function TacController:stopTacBattleTest()
	TacGMController.instance:stopBattle()
end

function TacController:setPlayerPrefs(key, value)
	if string.nilorempty(key) or not value then
		return
	end

	local isNumber = type(value) == "number"

	if isNumber then
		GameUtil.playerPrefsSetNumberByUserId(key, value)
	else
		GameUtil.playerPrefsSetStringByUserId(key, value)
	end
end

function TacController:getPlayerPrefs(key, defaultValue)
	local value = defaultValue or ""

	if string.nilorempty(key) then
		return value
	end

	local isNumber = type(value) == "number"

	if isNumber then
		value = GameUtil.playerPrefsGetNumberByUserId(key, value)
	else
		value = GameUtil.playerPrefsGetStringByUserId(key, value)
	end

	return value
end

function TacController:playBgm(state)
	local layer = AudioBgmEnum.Layer.Tac

	AudioBgmManager.instance:modifyAndPlay(layer, AudioEnum4_2.bgm.play_ui_qunxing_music, AudioEnum4_2.bgm.stop_ui_qunxing_music, nil, nil, "wanfa_music", "state" .. state)
	AudioBgmManager.instance:setSwitch(layer)

	self.isBgmStopped = false
end

function TacController:stopBgm()
	AudioMgr.instance:trigger(AudioEnum4_2.bgm.stop_ui_qunxing_music)

	self.isBgmStopped = true
end

function TacController:changeDescColor(desc, sourceColorList, targetColorList)
	if string.nilorempty(desc) or not sourceColorList or not targetColorList then
		return desc
	end

	local colorIndexMap = {}

	for index, color in ipairs(sourceColorList) do
		colorIndexMap[string.upper(color)] = index
	end

	return (string.gsub(desc, "<(#%x+)>", function(color)
		local index = colorIndexMap[string.upper(color)]

		if index and targetColorList[index] then
			return "<" .. targetColorList[index] .. ">"
		end

		return "<" .. color .. ">"
	end))
end

TacController.instance = TacController.New()

return TacController
