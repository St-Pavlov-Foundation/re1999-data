-- chunkname: @modules/logic/tac/pve/view/TacPveView.lua

module("modules.logic.tac.pve.view.TacPveView", package.seeall)

local TacPveView = class("TacPveView", BaseView)

function TacPveView:onInitView()
	self._animatorPlayer = SLFramework.AnimatorPlayer.Get(self.viewGO)
	self._isPreview = false
	self._goChess = gohelper.findChild(self.viewGO, "#go_Chess")
	self._goMain = gohelper.findChild(self.viewGO, "main")
	self._goPreview = gohelper.findChild(self.viewGO, "preview")

	gohelper.setActive(self._goPreview, false)

	self._goTopLeft = gohelper.findChild(self.viewGO, "#go_topleft")
	self._roleRoot = gohelper.findChild(self._goMain, "Role").transform
	self._roleAnchorX = recthelper.getAnchorX(self._roleRoot)

	local roleContainer = gohelper.findChild(self._goMain, "Role/#go_RoleContainer")

	self._roleContainer = roleContainer.transform
	self._roleAnimatorPlayer = SLFramework.AnimatorPlayer.Get(roleContainer)
	self._goLeaderSkill = gohelper.findChild(roleContainer, "Skill")
	self._simageRole = gohelper.findChildSingleImage(roleContainer, "Leader/Mesh/role")
	self._txtHp = gohelper.findChildTextMesh(roleContainer, "Leader/hp/#txt_Hp")
	self._btnStartFight = gohelper.findChildButtonWithAudio(self._goMain, "#btn_StartFight")
	self._goStartLight = gohelper.findChild(self._btnStartFight.gameObject, "#go_StartLight")
	self._btnCheck = gohelper.findChildButtonWithAudio(self._goMain, "TacPveTopComp/interaction/#btn_Check")
	self._btnTalent = gohelper.findChildButtonWithAudio(self._goMain, "TacPveTopComp/interaction/#btn_Talent")

	gohelper.setActive(gohelper.findChild(self._goMain, "TacPveTopComp/#btn_return"), false)

	self._leaderSkillComp = GameFacade.createLuaCompByGo(self._goLeaderSkill, TacPveLeaderSkillComp, {
		viewContainer = self.viewContainer,
		mask = gohelper.findChild(self.viewGO, "#btn_SkillMask")
	}, self.viewContainer)
	self._previewComp = GameFacade.createLuaCompByGo(self._goPreview, TacPvePreviewComp, nil, self.viewContainer)
	self._topComp = GameFacade.createLuaCompByGo(gohelper.findChild(self._goMain, "TacPveTopComp"), TacPveTopComp, {
		viewContainer = self.viewContainer
	}, self.viewContainer)
	self._dragComp = GameFacade.createLuaCompByGo(gohelper.findChild(self._goMain, "TacPveDragComp"), TacPveDragComp, {
		mergeRoot = gohelper.findChild(self._goMain, "#go_MergeRoot")
	}, self.viewContainer)
	self._bottomComp = GameFacade.createLuaCompByGo(gohelper.findChild(self._goMain, "TacPveBottomComp"), TacPveBottomComp, {
		viewContainer = self.viewContainer,
		dragComp = self._dragComp,
		topComp = self._topComp
	}, self.viewContainer)
	self._goFormation = gohelper.findChild(self.viewGO, "formation")
	self._formationComp = GameFacade.createLuaCompByGo(self._goFormation, TacPveFormationComp, {
		bottomComp = self._bottomComp,
		dragComp = self._dragComp
	}, self.viewContainer)
end

function TacPveView:addEvents()
	self:addClickCb(self._btnStartFight, self._onClickStartFight, self)
	self:addClickCb(self._btnCheck, self._onClickCheck, self)
	self:addClickCb(self._btnTalent, self._onClickTalent, self)
end

function TacPveView:onOpen()
	self._world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)
	self._leaderAnchor = gohelper.findChild(self._world.battleWorld.mapMgr.sceneGo, "LeaderAnchor").transform
	self._pendingGoldEffect = false
	self._pendingTechArmTypes = nil

	self:_onLateUpdate()
	LateUpdateBeat:Add(self._onLateUpdate, self)

	self._boardReturnViewName = nil
	self._boardReturnViewParam = nil

	local leaderConfig = TacOuterConfig.instance:getLeaderConfig(self._world.playerMgr.leaderId)

	self._simageRole:LoadImage(leaderConfig.icon, self._onRoleImageLoaded, self)
	self:addEventCb(self._world, TacPveEvent.OnShowRoute_TacPve, self._showRoute, self)
	self:addEventCb(self._world, TacPveEvent.OnShowMain_TacPve, self._showMain, self)
	self:addEventCb(self._world, TacPveEvent.OnShowBoard_TacPve, self._showBoard, self)
	self:addEventCb(self._world, TacPveEvent.OnFormationBattleStart_TacPve, self._onBattleStart, self)
	self:addEventCb(self._world, TacPveEvent.OnFreeTrainingChange_TacPve, self._refreshStartLight, self)
	self:addEventCb(self._world, TacPveEvent.OnPlayerHpChange_TacPve, self._refreshHp, self)
	self:addEventCb(self._world, TacPveEvent.OnLeaderGoldGainEffect_TacPve, self._onLeaderGoldGainEffect, self)
	self:addEventCb(self._world, TacPveEvent.OnTechSelect_TacPve, self._onTechSelect, self)
	self:_refreshHp()
	self._leaderSkillComp:onOpen()
	self:_showRoute()
	self._previewComp:onOpen()
	self._topComp:onOpen()
	self._dragComp:onOpen(self._world, self._world.formation, self._bottomComp)
	self._bottomComp:onOpen()
	self._formationComp:onOpen(self._world, self._world.formation)
end

function TacPveView:onClose()
	self:removeEventCb(self._world, TacPveEvent.OnLeaderGoldGainEffect_TacPve, self._onLeaderGoldGainEffect, self)
	self:removeEventCb(self._world, TacPveEvent.OnTechSelect_TacPve, self._onTechSelect, self)
	self:_hideMain()
	LateUpdateBeat:Remove(self._onLateUpdate, self)

	self._leaderAnchor = nil

	self._leaderSkillComp:onClose()
	self._previewComp:onClose()
	self._formationComp:onClose()
	self._topComp:onClose()
	self._bottomComp:onClose()
	self._dragComp:onClose()

	self._world = nil
end

function TacPveView:onDestroyView()
	self._simageRole:UnLoadImage()
end

function TacPveView:_onLateUpdate()
	local x, y = recthelper.worldPosToAnchorPos2(self._leaderAnchor.position, self._roleRoot)

	x = x + recthelper.getAnchorX(self._roleRoot) - self._roleAnchorX

	recthelper.setAnchor(self._roleContainer, x, y)
	self._leaderSkillComp:updateTipPosition()

	if self._pendingGoldEffect or self._pendingTechArmTypes then
		self:_playPrepareEffects()
	end
end

function TacPveView:_playPrepareEffects()
	if self._animName or not self._roleContainer.gameObject.activeInHierarchy or not ViewHelper.instance:checkViewOnTheTop(self.viewName) then
		return
	end

	local techView = ViewMgr.instance:getContainer(ViewName.TacPveTechSelectView)

	if techView and techView:isClosing() then
		return
	end

	if self._pendingGoldEffect then
		self._pendingGoldEffect = false

		AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_youqu_front_buff)
		self._roleAnimatorPlayer:Play("skill", self._onRoleSkillFinish, self)
	end

	if self._pendingTechArmTypes then
		self._world.actorSystem:playTechUpgrade(self._pendingTechArmTypes)

		self._pendingTechArmTypes = nil
	end
end

function TacPveView:_onRoleImageLoaded()
	ZProj.UGUIHelper.SetImageSize(self._simageRole.gameObject)
end

function TacPveView:_refreshHp()
	self._txtHp.text = tostring(self._world.playerMgr.hp)
end

function TacPveView:_onLeaderGoldGainEffect()
	self._pendingGoldEffect = true
end

function TacPveView:_onTechSelect(_, armType)
	if not self._pendingTechArmTypes then
		self._pendingTechArmTypes = {}
	end

	self._pendingTechArmTypes[armType] = true
end

function TacPveView:_onRoleSkillFinish()
	local animator = self._roleAnimatorPlayer.animator

	animator.enabled = true

	animator:Play("idle", 0, 0)
end

function TacPveView:_showMain()
	local wasPreview = self._isPreview

	self:_setPreview(false, wasPreview)

	local hasEnemy = self._world.battleWorld:getCamp(TacBattleAssetEnum.CampId.Enemy).lineup ~= nil

	gohelper.setActive(self._btnCheck.gameObject, hasEnemy)
	gohelper.setActive(self._btnStartFight.gameObject, hasEnemy)
	gohelper.setActive(self._goTopLeft, true)

	local nodeConfig = TacPveConfig.instance:getRouteNodeConfig(self._world.pveHandler.difficultyId, self._world.pveProcess.currentRound)
	local levelType = nodeConfig.levelType
	local showMain = levelType == TacEnum.LevelType.Battle or levelType == TacEnum.LevelType.Boss or levelType == TacEnum.LevelType.AsyncPvp

	gohelper.setActive(self._goMain, showMain)
	gohelper.setActive(self._goChess, showMain)
	gohelper.setActive(self._goFormation, true)

	if showMain or wasPreview then
		self:_playAnimation(wasPreview and "to_main" or "open_round")
	end

	self:_refreshStartLight()
end

function TacPveView:_refreshStartLight()
	local isPreparing = self._goMain.activeSelf and not self._isPreview and self._animName ~= "close"

	gohelper.setActive(self._goStartLight, isPreparing and self._world.pveProcess:canStartBattle())
end

function TacPveView:_hideMain()
	self._roleAnimatorPlayer:Stop()

	self._roleAnimatorPlayer.animator.enabled = true

	self._animatorPlayer:Stop()
	self._topComp:hideRoundAnimation()
	self._leaderSkillComp:closeTips()

	self._boardReturnViewName = nil
	self._boardReturnViewParam = nil

	if self._isPreview then
		self:_setPreview(false)
	end

	gohelper.setActive(self._goMain, false)
	gohelper.setActive(self._goStartLight, false)
	gohelper.setActive(self._goChess, false)
	gohelper.setActive(self._goPreview, false)
	gohelper.setActive(self._goFormation, false)
end

function TacPveView:_showRoute()
	self:_hideMain()
	gohelper.setActive(self._goTopLeft, false)
end

function TacPveView:onClickClose()
	if self._isPreview then
		self:_showMain()
	else
		TacStatHelper.instance:sendPveSettlement(TacEnum.FightSettleState.Quit)
		TacController.instance:exitGame()
	end
end

function TacPveView:_onClickCheck()
	self:_showBoard()
end

function TacPveView:_onClickTalent()
	local techIdList = {}

	for _, techData in ipairs(self._world.techMgr.techDataList) do
		table.insert(techIdList, techData.config.id)
	end

	local eventEffectIdList = {}

	for _, info in ipairs(self._world.encounter.encounterInfos) do
		table.insert(eventEffectIdList, info.config.id)
	end

	TacOuterTechModel.instance:updateTechPropDataList(techIdList, eventEffectIdList)
	TacController.instance:openTacTechView()
end

function TacPveView:_setPreview(isPreview, playAnimation, hidePreviousGrid)
	local wasPreview = self._isPreview

	self._isPreview = isPreview

	if isPreview then
		self._previewComp:refreshEnemyHeadIcon()
	end

	self._formationComp:setDragEnabled(not isPreview)
	self._bottomComp:setDragEnabled(not isPreview)
	gohelper.setActive(self._goPreview, isPreview or playAnimation == true)

	local battleWorld = self._world.battleWorld

	battleWorld.mapMgr:setPreview(isPreview, true, playAnimation, hidePreviousGrid)

	if isPreview then
		battleWorld.camera:playBattleCamera()
	elseif wasPreview then
		battleWorld.camera:restoreCamera(playAnimation)
	end

	self._world.actorSystem:setPreview(isPreview)
end

function TacPveView:_showBoard(viewName, viewParam)
	self._boardReturnViewName = viewName
	self._boardReturnViewParam = viewParam

	self._leaderSkillComp:closeTips()

	if viewName then
		gohelper.setActive(self._goMain, false)
	end

	gohelper.setActive(self._goChess, true)
	gohelper.setActive(self._goFormation, true)
	gohelper.setActive(self._goTopLeft, true)
	self:_setPreview(true, true, viewName ~= nil)
	self._world.actorSystem:setFormationActorsVisible(true)
	self:_refreshStartLight()
	self:_playAnimation("to_preview")
end

function TacPveView:_onBattleStart()
	gohelper.setActive(self._goTopLeft, true)
	gohelper.setActive(self._goStartLight, false)
	self._leaderSkillComp:closeTips()
	self._formationComp:setDragEnabled(false)
	self._bottomComp:setDragEnabled(false)

	if self._goMain.activeSelf then
		self:_playAnimation("close")
	else
		self:_hideMain()
	end
end

function TacPveView:_playAnimation(animName)
	self._animName = animName

	self._topComp:hideRoundAnimation()

	if animName == "open_round" then
		self._topComp:beginRoundAnimation()
	else
		self._topComp:showFormation()
	end

	self._animatorPlayer:Play(animName, self._onAnimationFinish, self)
end

function TacPveView:_onAnimationFinish()
	local animName = self._animName

	self._animName = nil

	if animName == "to_preview" then
		gohelper.setActive(self._goMain, false)
	elseif animName == "to_main" then
		gohelper.setActive(self._goPreview, false)

		local viewName, viewParam = self._boardReturnViewName, self._boardReturnViewParam

		self._boardReturnViewName = nil
		self._boardReturnViewParam = nil

		if viewName then
			ViewMgr.instance:openView(viewName, viewParam)
		end
	elseif animName == "close" then
		self:_hideMain()
	end
end

function TacPveView:_onClickStartFight()
	local process = self._world.pveProcess

	if process:canStartBattle() then
		process:startBattle()
		TacController.instance:playBgm(3)
	end
end

return TacPveView
