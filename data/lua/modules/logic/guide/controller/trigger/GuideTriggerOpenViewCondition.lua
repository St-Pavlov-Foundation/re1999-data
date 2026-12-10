-- chunkname: @modules/logic/guide/controller/trigger/GuideTriggerOpenViewCondition.lua

module("modules.logic.guide.controller.trigger.GuideTriggerOpenViewCondition", package.seeall)

local GuideTriggerOpenViewCondition = class("GuideTriggerOpenViewCondition", BaseGuideTrigger)

function GuideTriggerOpenViewCondition:ctor(triggerKey)
	GuideTriggerOpenViewCondition.super.ctor(self, triggerKey)
	ViewMgr.instance:registerCallback(ViewEvent.OnOpenView, self._onOpenView, self)
end

function GuideTriggerOpenViewCondition:assertGuideSatisfy(param, configParam)
	local paramList = string.split(configParam, "_")
	local viewName = paramList[1]
	local conditionFunc = paramList[2]
	local conditionParam = paramList[3]

	if param ~= viewName then
		return false
	end

	return GuideTriggerOpenViewCondition[conditionFunc](conditionParam)
end

function GuideTriggerOpenViewCondition:_onOpenView(viewName)
	self:checkStartGuide(viewName)
end

function GuideTriggerOpenViewCondition.isInView(viewName)
	local openViewNames = ViewMgr.instance:getOpenViewNameList()

	return not string.nilorempty(viewName) and ViewMgr.instance:isOpen(viewName) and openViewNames ~= nil and openViewNames[#openViewNames] == viewName
end

function GuideTriggerOpenViewCondition.checkInEliminateEpisode(id)
	return EliminateTeamSelectionModel.instance:getSelectedEpisodeId() == tonumber(id)
end

function GuideTriggerOpenViewCondition.checkInWindows(id)
	return BootNativeUtil.isWindows() or BootNativeUtil.isMuMu()
end

function GuideTriggerOpenViewCondition.checkTowerMopUpOpen()
	local permanentPassLayerNum = TowerPermanentModel.instance:getCurPermanentPassLayer()
	local openLayerNum = TowerConfig.instance:getTowerConstConfig(TowerEnum.ConstId.MopUpOpenLayerNum)

	return permanentPassLayerNum >= tonumber(openLayerNum)
end

function GuideTriggerOpenViewCondition.checkTowerBossOpen()
	local permanentPassLayerNum = TowerPermanentModel.instance:getCurPermanentPassLayer()
	local openLayerNum = TowerConfig.instance:getTowerConstConfig(TowerEnum.ConstId.BossTowerOpen)

	return permanentPassLayerNum >= tonumber(openLayerNum)
end

function GuideTriggerOpenViewCondition.checkTowerLimitOpen()
	local permanentPassLayerNum = TowerPermanentModel.instance:getCurPermanentPassLayer()
	local openLayerNum = TowerConfig.instance:getTowerConstConfig(TowerEnum.ConstId.TimeLimitOpenLayerNum)
	local result = permanentPassLayerNum >= tonumber(openLayerNum)

	if result then
		local mo = TowerTimeLimitLevelModel.instance:getCurOpenTimeLimitTower()

		result = mo ~= nil
	end

	local curTimeLimitTowerOpenMo = TowerTimeLimitLevelModel.instance:getCurOpenTimeLimitTower()
	local isBossGuideFinish = GuideModel.instance:isGuideFinish(TowerEnum.BossGuideId)

	return result and isBossGuideFinish and curTimeLimitTowerOpenMo
end

function GuideTriggerOpenViewCondition.checkTowerPermanentElite()
	return TowerPermanentModel.instance:checkNewLayerIsElite()
end

function GuideTriggerOpenViewCondition.checkMercenaryUnlock()
	local mercenaryUnlockCo = OdysseyConfig.instance:getConstConfig(OdysseyEnum.ConstId.MercenaryUnlock)
	local isMercenaryUnlock = OdysseyDungeonModel.instance:checkConditionCanUnlock(mercenaryUnlockCo.value)

	return isMercenaryUnlock
end

function GuideTriggerOpenViewCondition.checkTowerComposeMaxPlane()
	local curThemeId, curLayerId = TowerComposeModel.instance:getCurThemeIdAndLayer()
	local towerEpisodeConfig = TowerComposeConfig.instance:getEpisodeConfig(curThemeId, curLayerId)

	return towerEpisodeConfig and towerEpisodeConfig.plane == 2
end

function GuideTriggerOpenViewCondition.checkTowerComposePlaneUnlockResearch()
	local recordFightParam = TowerComposeModel.instance:getRecordFightParam()
	local themeId = recordFightParam.themeId
	local layerId = recordFightParam.layerId
	local towerEpisodeConfig = TowerComposeConfig.instance:getEpisodeConfig(themeId, layerId)
	local isPlaneLayerUnlock = TowerComposeModel.instance:checkHasPlaneLayerUnlock(themeId)

	return towerEpisodeConfig.plane > 0 and isPlaneLayerUnlock
end

function GuideTriggerOpenViewCondition.checkTowerMaxPlaneUnlock()
	local curThemeId, curLayerId = TowerComposeModel.instance:getCurThemeIdAndLayer()
	local passLayerId = TowerComposeModel.instance:getThemePassLayer(curThemeId)
	local isMaxPlaneLayerUnlock = TowerComposeModel.instance:isMaxPlaneLayerUnlock(curThemeId, passLayerId)

	return isMaxPlaneLayerUnlock
end

function GuideTriggerOpenViewCondition.checkTowerFirstPlaneUnlock()
	local curThemeId, curLayerId = TowerComposeModel.instance:getCurThemeIdAndLayer()
	local passLayerId = TowerComposeModel.instance:getThemePassLayer(curThemeId)
	local curUnlockPlaneLayerId, planeLayerIdList = TowerComposeModel.instance:getCurUnlockPlaneLayerId(curThemeId, passLayerId)
	local isFirstPlaneUnlock = curUnlockPlaneLayerId > 0 and curUnlockPlaneLayerId == planeLayerIdList[1]

	return isFirstPlaneUnlock
end

function GuideTriggerOpenViewCondition.checkTacPvpUnlock()
	local pvpInfo = TacOuterModel.instance:getCurPvpInfo()

	return pvpInfo ~= nil and pvpInfo.isUnlock == true and GuideTriggerOpenViewCondition.isInView("TacOuterMainView")
end

function GuideTriggerOpenViewCondition.checkTacPveFirstBattle(guideId)
	local preGuideId = tonumber(guideId) or 42201

	return GuideModel.instance:isGuideFinish(preGuideId) and GuideTriggerOpenViewCondition.isInView("TacBattleView")
end

function GuideTriggerOpenViewCondition.checkTacTalentUnlock(diffId)
	return GuideTriggerOpenViewCondition.checkTacDifficultyPassed(diffId) and GuideTriggerOpenViewCondition.isInView("TacOuterMainView")
end

function GuideTriggerOpenViewCondition.checkTacDifficultyPassed(diffId)
	local difficultyId = tonumber(diffId)
	local difficultyCoList = TacOuterConfig.instance:getDifficultyCoList()

	if not difficultyId or not difficultyCoList then
		return false
	end

	local unlockDiffList = TacOuterModel.instance:getUnlockDiffList()

	for _, difficultyCo in ipairs(difficultyCoList) do
		if difficultyCo.preDifficulty == difficultyId and tabletool.indexOf(unlockDiffList, difficultyCo.id) then
			return true
		end
	end

	return false
end

return GuideTriggerOpenViewCondition
