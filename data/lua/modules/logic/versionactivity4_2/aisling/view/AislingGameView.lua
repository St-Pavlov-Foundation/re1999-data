-- chunkname: @modules/logic/versionactivity4_2/aisling/view/AislingGameView.lua

module("modules.logic.versionactivity4_2.aisling.view.AislingGameView", package.seeall)

local AislingGameView = class("AislingGameView", BaseView)

function AislingGameView:onInitView()
	self._simageFullBG = gohelper.findChildSingleImage(self.viewGO, "#simage_FullBG")
	self._gomap = gohelper.findChild(self.viewGO, "#go_map")
	self._gotopleft = gohelper.findChild(self.viewGO, "#go_topleft")
	self._gotopright = gohelper.findChild(self.viewGO, "#go_topright")
	self._btnreset = gohelper.findChildButtonWithAudio(self.viewGO, "#go_topright/#btn_reset")
	self._godesc = gohelper.findChild(self.viewGO, "#go_desc")
	self._txtTarget = gohelper.findChildText(self.viewGO, "#go_desc/Image_TargetBG/#txt_Target")
	self._imgTargetStar1 = gohelper.findChild(self.viewGO, "#go_desc/Image_TargetBG/#txt_Target/Image_targetstar1")
	self._imgTargetStar2 = gohelper.findChild(self.viewGO, "#go_desc/Image_TargetBG/#txt_Target/Image_targetstar1/Image_targetstar2")
	self._goItem = gohelper.findChild(self.viewGO, "Life/#go_Item")
	self._gojoyPoint = gohelper.findChild(self.viewGO, "#go_joyPoint")
	self._gojoystick = gohelper.findChild(self.viewGO, "#go_joyPoint/#go_joystick")
	self._gobackground = gohelper.findChild(self.viewGO, "#go_joyPoint/#go_joystick/#go_background")
	self._goCellRoot = gohelper.findChild(self.viewGO, "#go_CellRoot")
	self._goCellTemplate = gohelper.findChild(self.viewGO, "#go_CellRoot/#go_CellTemplate")
	self._goUnitRoot = gohelper.findChild(self.viewGO, "#go_UnitRoot")
	self._goUnitTemlateList = gohelper.findChild(self.viewGO, "#go_UnitRoot/#go_UnitTemlateList")
	self._goStart = gohelper.findChild(self.viewGO, "#go_Start")
	self._goReady = gohelper.findChild(self.viewGO, "#go_Start/#go_Ready")
	self._goGo = gohelper.findChild(self.viewGO, "#go_Start/#go_Go")
	self._goTips = gohelper.findChild(self.viewGO, "#go_Tips")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function AislingGameView:addEvents()
	self._btnreset:AddClickListener(self._btnresetOnClick, self)

	for direction, btnArrow in pairs(self._btnArrowDict) do
		btnArrow:AddClickDownListener(self._onArrowClick, self, direction)
	end

	UpdateBeat:Add(self._onUpdate, self)
	NavigateMgr.instance:addEscape(self.viewName, self._onEscapeClick, self)
	self:addEventCb(AislingController.instance, AislingEvent.OnGameReset, self._onGameReset, self)
	self:addEventCb(AislingController.instance, AislingEvent.OnAislingPowerGuideReady, self._onPowerGuideReady, self)
	self:addEventCb(AislingController.instance, AislingEvent.OnAislingExitGuideReady, self._onExitGuideReady, self)
end

function AislingGameView:removeEvents()
	self._btnreset:RemoveClickListener()

	for _, btnArrow in pairs(self._btnArrowDict) do
		btnArrow:RemoveClickDownListener()
	end

	UpdateBeat:Remove(self._onUpdate, self)
	NavigateMgr.instance:removeEscape(self.viewName)
	self:removeEventCb(AislingController.instance, AislingEvent.OnGameReset, self._onGameReset, self)
	self:removeEventCb(AislingController.instance, AislingEvent.OnAislingPowerGuideReady, self._onPowerGuideReady, self)
	self:removeEventCb(AislingController.instance, AislingEvent.OnAislingExitGuideReady, self._onExitGuideReady, self)
end

function AislingGameView:_btnresetOnClick()
	AislingController.instance:tryResetGame()
end

function AislingGameView:_editableInitView()
	self.actId = AislingModel.instance:getActId()
	self._curScore = 0
	self._cellItemList = {}
	self._unitItemList = {}
	self._unitItemDict = {}
	self._unitTemplateDict = {}
	self._playerItem = nil
	self._ghostItemList = {}
	self._playerState = nil
	self._isRoleEating = false
	self._isRoleHit = false
	self._powerAlarmTimer = 0
	self._powerAlarmOn = true
	self._ghostRebornBlinkTimer = 0
	self._ghostRebornBlinkOn = true
	self._exitOpened = nil
	self._winHandled = false
	self._caughtHandled = false
	self._lifeItemList = {}
	self._curLives = nil
	self._maxLives = 0
	self._mapCols = 0
	self._mapRows = 0
	self._cellSize = 0
	self._originX = 0
	self._originY = 0
	self._mapReady = false
	self._btnArrowDict = {}
	self._pendingDirection = nil
	self._readyStage = nil
	self._readyAnimatorPlayer = nil
	self._inputLocked = false
	self._hitGhostIndex = nil
	self._isChargingAudio = false
	self._guidePausing = nil
	self._guidePauseQueue = {}

	self:_cacheMapTemplate()
	self:_initArrowButtons()

	self._keyboardDirectionList = self:_buildKeyboardDirectionList()
end

function AislingGameView:_cacheMapTemplate()
	self:_attachMapContainer()
	gohelper.setActive(self._goCellTemplate, false)

	if self._goItem then
		gohelper.setActive(self._goItem, false)
	else
		logError("[AislingGameView] 生命item模板缺失, 请检查 Life/#go_Item")
	end

	for key, nodeName in pairs(AislingEnum.UnitTemplateName) do
		local go = self._goUnitTemlateList and gohelper.findChild(self._goUnitTemlateList, nodeName)

		if go then
			self._unitTemplateDict[key] = go

			gohelper.setActive(go, false)
		else
			logError(string.format("[AislingGameView] 单位模板节点缺失:%s", nodeName))
		end
	end
end

function AislingGameView:_initArrowButtons()
	self._btnArrowDict = {}
	self._btnArrowCompDict = {}

	for _, direction in ipairs(AislingEnum.DirectionOrder) do
		local path = AislingEnum.ArrowButtonPath[direction]
		local btnArrow = path and gohelper.findChildClick(self.viewGO, path)

		if btnArrow then
			btnArrow.canMultTouch = true
			self._btnArrowDict[direction] = btnArrow
			self._btnArrowCompDict[direction] = btnArrow.gameObject:GetComponent(typeof(UnityEngine.UI.Button))

			gohelper.removeUIClickAudio(btnArrow.gameObject)
		else
			logError(string.format("[AislingGameView] 方向箭头按钮缺失:%s", tostring(path)))
		end
	end
end

function AislingGameView:_attachMapContainer()
	if not self._gomap then
		logError("[AislingGameView] 地图节点缺失, 请检查 #go_map")

		return
	end

	if self._goCellRoot then
		gohelper.addChild(self._gomap, self._goCellRoot)
	end

	if self._goUnitRoot then
		gohelper.addChild(self._gomap, self._goUnitRoot)
	end
end

function AislingGameView:onUpdateParam()
	self:_refreshLevelInfo()
	self:_requestWallMask()
	self:_openStartView()
end

function AislingGameView:onOpen()
	self:_refreshLevelInfo()
	self:_requestWallMask()
	self:_openStartView()
end

function AislingGameView:_openStartView()
	if not self.episodeId or ViewMgr.instance:isOpen(ViewName.AislingStartView) then
		return
	end

	ViewMgr.instance:openView(ViewName.AislingStartView, {
		episodeId = self.episodeId
	})
end

function AislingGameView:_requestWallMask()
	AislingWallMaskHelper.instance:load(self._onWallMaskLoaded, self)
end

function AislingGameView:_onWallMaskLoaded()
	if gohelper.isNil(self.viewGO) then
		return
	end

	self:_refreshMapLayout()
	self:_initGame()
	AislingController.instance:onGameViewPrepared()
end

function AislingGameView:getLevelCo()
	return self._levelCo
end

function AislingGameView:refreshScore(curScore)
	curScore = curScore or 0

	if self._curScore == curScore then
		return
	end

	self._curScore = curScore

	self:_refreshTargetText()
end

function AislingGameView:_refreshTargetText()
	local exitScore = self._levelCo and self._levelCo.exitScore or 0
	local isFinished = exitScore <= self._curScore

	if self._txtTarget then
		local color = isFinished and AislingEnum.TextColor.Finish or AislingEnum.TextColor.NoFinish

		self._txtTarget.text = GameUtil.getSubPlaceholderLuaLangMultParam(luaLang("v4a2_aisling_game_target_desc"), exitScore, color, self._curScore, exitScore)
	end

	self:_refreshTargetStar(exitScore)
end

function AislingGameView:_refreshTargetStar(exitScore)
	if not self._imgTargetStar2 then
		return
	end

	gohelper.setActive(self._imgTargetStar2, exitScore <= self._curScore)
end

function AislingGameView:_refreshLevelInfo()
	local param = self.viewParam or {}

	self.episodeId = param.episodeId or self:_getCurEpisodeId()
	self._levelCo = self.episodeId and AislingConfig.instance:getLevelCoByEpisodeId(self.episodeId) or nil

	if not self._levelCo then
		logError(string.format("[AislingGameView] 关卡配置缺失, actId:%s episodeId:%s", tostring(self.actId), tostring(self.episodeId)))

		return
	end

	self:_refreshTargetText()
end

function AislingGameView:_getCurEpisodeId()
	local mo = Activity220Model.instance:getById(self.actId)

	return mo and mo:getCurEpisode() or nil
end

function AislingGameView:getMapCo()
	if not self._levelCo then
		return nil
	end

	return AislingConfig.instance:getMapCo(self._levelCo.mapId)
end

function AislingGameView:_parseMapSize(mapSize)
	local cols, rows = string.match(mapSize or "", "(%d+)" .. AislingEnum.MapSizeSplit .. "(%d+)")

	return tonumber(cols) or 0, tonumber(rows) or 0
end

function AislingGameView:_refreshMapLayout()
	local mapCo = self:getMapCo()

	if not mapCo then
		logError(string.format("[AislingGameView] 地图配置缺失, actId:%s mapId:%s", tostring(self.actId), tostring(self._levelCo and self._levelCo.mapId)))

		return
	end

	local cols, rows = self:_parseMapSize(mapCo.mapSize)

	if cols <= 0 or rows <= 0 then
		logError(string.format("[AislingGameView] 地图尺寸配置错误:%s", tostring(mapCo.mapSize)))

		return
	end

	if self._mapCols == cols and self._mapRows == rows and #self._cellItemList > 0 then
		return
	end

	self:_createMapGrid(cols, rows)
end

function AislingGameView:_createMapGrid(cols, rows)
	if not self._gomap or not self._goCellRoot or not self._goCellTemplate then
		logError("[AislingGameView] 地图节点缺失, 请检查 #go_map/#go_CellRoot/#go_CellTemplate")

		return
	end

	self:clearMap()

	self._mapCols = cols
	self._mapRows = rows
	self._cellSize = math.min(recthelper.getWidth(self._gomap.transform) / cols, recthelper.getHeight(self._gomap.transform) / rows)
	self._originX = -cols * self._cellSize / 2 + self._cellSize / 2
	self._originY = rows * self._cellSize / 2 - self._cellSize / 2

	for y = 0, rows - 1 do
		for x = 0, cols - 1 do
			local go = gohelper.clone(self._goCellTemplate, self._goCellRoot, string.format("cell_%d_%d", x, y))
			local cellItem = AislingCellItem.New(go, x, y)

			cellItem:setSize(self._cellSize, self._cellSize)
			cellItem:setPosition(self:getCellPos(x, y))
			cellItem:randomWallDirection()
			gohelper.setActive(go, true)
			table.insert(self._cellItemList, cellItem)
		end
	end

	self:_applyWallMaskSprite()
end

function AislingGameView:getCellPos(x, y)
	return self._originX + x * self._cellSize, self._originY - y * self._cellSize
end

function AislingGameView:getCellSize()
	return self._cellSize
end

function AislingGameView:getMapGridSize()
	return self._mapCols, self._mapRows
end

function AislingGameView:getCellItem(x, y)
	if x < 0 or y < 0 or x >= self._mapCols or y >= self._mapRows then
		return nil
	end

	return self._cellItemList[y * self._mapCols + x + 1]
end

function AislingGameView:getCellItems()
	return self._cellItemList
end

function AislingGameView:_hideTips()
	gohelper.setActive(self._goTips, false)
end

function AislingGameView:_resetStartPanel()
	self:_cancelReadyFlow()

	self._pendingDirection = nil

	gohelper.setActive(self._goStart, true)
	gohelper.setActive(self._goGo, false)
	gohelper.setActive(self._goReady, true)

	self._readyStage = AislingEnum.ReadyStage.Waiting

	self:_playReadyAnim(AislingEnum.ReadyAnim.Open)
	AudioMgr.instance:trigger(AudioEnum4_2.Aisling.play_ui_xianjing_ready_appear)
	TaskDispatcher.runDelay(self._onReadyMinStayFinish, self, self:_getReadyFlowSeconds(AislingEnum.ConstId.ReadyTime))
end

function AislingGameView:_onReadyMinStayFinish()
	if self._readyStage ~= AislingEnum.ReadyStage.Waiting then
		return
	end

	self._readyStage = AislingEnum.ReadyStage.Ready

	if self._pendingDirection then
		self:_startReadyClose()
	end
end

function AislingGameView:_onArrowClick(direction)
	if not self._mapReady then
		return
	end

	if self._inputLocked then
		return
	end

	if self:_isDirectionInputBlocked() then
		return
	end

	self._pendingDirection = direction

	AislingController.instance:onDirectionInput(direction)

	if self._readyStage ~= AislingEnum.ReadyStage.Ready then
		return
	end

	self:_startReadyClose()
end

function AislingGameView:_startReadyClose()
	if self._readyStage ~= AislingEnum.ReadyStage.Ready then
		return
	end

	self._readyStage = AislingEnum.ReadyStage.Close

	self:_playReadyAnim(AislingEnum.ReadyAnim.Close, self._onReadyCloseFinish)
end

function AislingGameView:_onReadyCloseFinish()
	if self._readyStage ~= AislingEnum.ReadyStage.Close then
		return
	end

	self._readyStage = AislingEnum.ReadyStage.Go

	gohelper.setActive(self._goReady, false)
	gohelper.setActive(self._goGo, true)
	AudioMgr.instance:trigger(AudioEnum4_2.Aisling.play_ui_xianjing_go_appear)

	local seconds = math.max(self:_getReadyFlowSeconds(AislingEnum.ConstId.StarTime), AislingEnum.GoAnimDuration)

	TaskDispatcher.runDelay(self._onGoStageFinish, self, seconds)
end

function AislingGameView:_onGoStageFinish()
	self._readyStage = AislingEnum.ReadyStage.Finish

	gohelper.setActive(self._goStart, false)
	AislingController.instance:startPlay()

	if self._pendingDirection then
		AislingController.instance:onDirectionInput(self._pendingDirection)
	end
end

function AislingGameView:_playReadyAnim(animName, callback)
	if not self._goReady then
		logError("[AislingGameView] Ready提示节点缺失, 请检查 #go_Start/#go_Ready")

		return
	end

	if not self._readyAnimatorPlayer then
		self._readyAnimatorPlayer = SLFramework.AnimatorPlayer.Get(self._goReady)
	end

	self._readyAnimatorPlayer:Play(animName, callback, self)
end

function AislingGameView:_cancelReadyFlow()
	TaskDispatcher.cancelTask(self._onReadyMinStayFinish, self)
	TaskDispatcher.cancelTask(self._onGoStageFinish, self)

	if self._readyAnimatorPlayer then
		self._readyAnimatorPlayer:Stop()
	end

	self._readyStage = nil
end

function AislingGameView:_getReadyFlowSeconds(constId)
	local seconds = AislingConfig.instance:getConstValue(constId, true)

	if not seconds or seconds <= 0 then
		logError(string.format("[AislingGameView] Ready流程时长配置异常, constId:%s", tostring(constId)))

		return AislingEnum.DefaultReadyFlowSeconds
	end

	return seconds
end

function AislingGameView:_initGame()
	self:_hideTips()

	self._winHandled = false
	self._caughtHandled = false

	self:_cancelScreenBlock()

	self._mapReady = false

	if not self.episodeId then
		return
	end

	if not AislingModel.instance:initGame(self.episodeId) then
		return
	end

	local gameMo = AislingModel.instance:getGameMo()

	self:refreshMap(gameMo:getMapMo())
	self:refreshScore(AislingModel.instance:getScore())
	self:refreshLives(AislingModel.instance:getLives(), AislingModel.instance:getMaxLives())
	self:_initEntityVisuals()
	self:_resetStartPanel()

	self._mapReady = true
end

function AislingGameView:_onGameReset()
	self:_hideTips()

	self._winHandled = false
	self._caughtHandled = false

	self:_cancelScreenBlock()
	self:_resetStartPanel()

	local gameMo = AislingModel.instance:getGameMo()

	if not gameMo then
		return
	end

	self:refreshMap(gameMo:getMapMo())
	self:_initEntityVisuals()
	self:refreshScore(AislingModel.instance:getScore())
	self:refreshLives(AislingModel.instance:getLives(), AislingModel.instance:getMaxLives())
end

function AislingGameView:_onUpdate()
	self:_pollKeyboardInput()

	local dt = UnityEngine.Time.deltaTime
	local playerMoved, movedGhostIndexList, caughtGhostIndex, eatenCellList, ghostEaten, eatenGhostIndexList = AislingModel.instance:update(dt)

	if playerMoved then
		self:_refreshPlayerPos()
		AudioMgr.instance:trigger(AudioEnum4_2.Aisling.play_ui_tangren_chess_move)

		local gameMo = AislingModel.instance:getGameMo()
		local playerMo = gameMo and gameMo:getPlayerMo()

		if playerMo then
			local x, y = playerMo:getCell()

			AislingController.instance:dispatchEvent(AislingEvent.OnPlayerMoved, x, y)
		end
	end

	local eatenIndexDict

	if ghostEaten then
		eatenIndexDict = {}

		for _, ghostIndex in ipairs(eatenGhostIndexList or {}) do
			eatenIndexDict[ghostIndex] = true
		end
	end

	for _, ghostIndex in ipairs(movedGhostIndexList or {}) do
		if not eatenIndexDict or not eatenIndexDict[ghostIndex] then
			self:_refreshGhostPos(ghostIndex)
		end
	end

	self:_onBeanEaten(eatenCellList)
	self:refreshExitState()
	self:refreshLives(AislingModel.instance:getLives(), AislingModel.instance:getMaxLives())
	self:_refreshPlayerState()
	self:_refreshChargingAudio()

	if self._playerItem then
		self._playerItem:updateRoleEffect(dt)
	end

	if caughtGhostIndex then
		if ghostEaten then
			self:_onGhostEaten(eatenGhostIndexList)
		else
			local gameMo = AislingModel.instance:getGameMo()

			if gameMo and gameMo:getState() == AislingEnum.GameState.Caught then
				self:_onPlayerCaught(caughtGhostIndex)
			else
				self:_onPlayerHit(caughtGhostIndex)
			end
		end
	end

	for _, ghostItem in ipairs(self._ghostItemList or {}) do
		ghostItem:updateGhostAnim(dt)
	end

	self:_refreshGhostStates(dt)
	self:_checkGameWin()
	self:_refreshArrowHighlight()
end

function AislingGameView:_onGhostEaten(eatenGhostIndexList)
	self:refreshScore(AislingModel.instance:getScore())
	AudioMgr.instance:trigger(AudioEnum4_2.Aisling.play_ui_xianjing_chiren)

	for _, ghostIndex in ipairs(eatenGhostIndexList or {}) do
		self:playGhostEaten(ghostIndex)
	end

	self:_playRoleEat()
end

function AislingGameView:_onBeanEaten(eatenCellList)
	if not eatenCellList or #eatenCellList == 0 then
		return
	end

	AudioMgr.instance:trigger(AudioEnum4_2.Aisling.play_ui_xianjing_bean_eat)

	local powerBeanEaten = false

	for _, cell in ipairs(eatenCellList) do
		self:removeUnitItem(cell.x, cell.y)

		if self._playerItem then
			self._playerItem:playRoleEffect(cell.nodeType)
		end

		if cell.nodeType == AislingEnum.MapNodeType.PowerBean then
			powerBeanEaten = true
		end
	end

	self:refreshScore(AislingModel.instance:getScore())

	if powerBeanEaten then
		AislingController.instance:dispatchEvent(AislingEvent.OnAislingPowerBeanEaten)
	end
end

function AislingGameView:_onPlayerCaught(ghostIndex)
	if self._caughtHandled then
		return
	end

	self._caughtHandled = true
	self._isRoleHit = true

	AislingController.instance:dispatchEvent(AislingEvent.OnPlayerCaught, ghostIndex)
	self:playPlayerCaught(ghostIndex)
	TaskDispatcher.cancelTask(self._onHitAnimFinish, self)

	self._hitGhostIndex = nil

	self:_cancelRoleEat()
	self:_cancelRoleBorn()
	self:_beginScreenBlock()
	TaskDispatcher.runDelay(self._onCaughtAnimFinish, self, AislingEnum.LifeDieDuration)
end

function AislingGameView:_onCaughtAnimFinish()
	AudioMgr.instance:trigger(AudioEnum4_2.Aisling.play_ui_pkls_challenge_fail)
	AislingController.instance:onGameFailed()
	self:_endScreenBlock()
end

function AislingGameView:_onPlayerHit(ghostIndex)
	self._isRoleHit = true

	AislingController.instance:dispatchEvent(AislingEvent.OnPlayerHit, ghostIndex)
	self:playPlayerHit(ghostIndex)
	TaskDispatcher.cancelTask(self._onHitAnimFinish, self)
	self:_cancelRoleEat()
	self:_cancelRoleBorn()

	self._hitGhostIndex = ghostIndex

	self:_beginScreenBlock()
	TaskDispatcher.runDelay(self._onHitAnimFinish, self, AislingEnum.LifeDieDuration)
end

function AislingGameView:_onHitAnimFinish()
	self._hitGhostIndex = nil
	self._isRoleHit = false

	self:_refreshAllEntityPos()
	self:_resetStartPanel()
	self:_refreshGhostStates(0)
	self:_playAllGhostReset()
	self:_playRoleBorn()

	if not self._playerItem then
		self:_endScreenBlock()
	end
end

function AislingGameView:_beginScreenBlock()
	self._inputLocked = true

	UIBlockMgr.instance:startBlock(AislingEnum.ScreenBlockKey)
end

function AislingGameView:_endScreenBlock()
	self._inputLocked = false

	UIBlockMgr.instance:endBlock(AislingEnum.ScreenBlockKey)
end

function AislingGameView:_cancelScreenBlock()
	TaskDispatcher.cancelTask(self._onHitAnimFinish, self)
	TaskDispatcher.cancelTask(self._onCaughtAnimFinish, self)
	TaskDispatcher.cancelTask(self._onWinAnimFinish, self)
	self:_cancelRoleEat()
	self:_cancelRoleBorn()
	self:_stopChargingAudio()

	self._hitGhostIndex = nil
	self._isRoleHit = false

	self:_clearGuidePause()
	self:_endScreenBlock()
end

function AislingGameView:_refreshAllGhostPos()
	local gameMo = AislingModel.instance:getGameMo()
	local ghostMoList = gameMo and gameMo:getGhostMoList() or {}

	for ghostIndex = 1, #ghostMoList do
		self:_refreshGhostPos(ghostIndex)
	end
end

function AislingGameView:_refreshAllEntityPos()
	self:_refreshPlayerPos()
	self:_refreshAllGhostPos()
end

function AislingGameView:refreshLives(lives, maxLives)
	lives = lives or 0
	maxLives = math.max(maxLives or 0, lives)

	if self._curLives == lives and self._maxLives == maxLives then
		return
	end

	local lastLives = self._curLives or lives

	self._curLives = lives
	self._maxLives = maxLives

	self:_ensureLifeItems(maxLives)

	for index, lifeItem in ipairs(self._lifeItemList) do
		self:_refreshLifeItem(lifeItem, index <= lives, index <= lastLives)
	end
end

function AislingGameView:_refreshLifeItem(lifeItem, isAlive, wasAlive)
	if isAlive == wasAlive then
		return
	end

	gohelper.setActive(lifeItem.bgGo, isAlive)
	self:_playLifeAnim(lifeItem, isAlive and AislingEnum.LifeAnim.Idle or AislingEnum.LifeAnim.Die)
end

function AislingGameView:_playLifeAnim(lifeItem, animName)
	if not lifeItem or not lifeItem.animator or not animName then
		return
	end

	if lifeItem.animName == animName then
		return
	end

	lifeItem.animName = animName

	lifeItem.animator:Play(animName, 0, 0)
end

function AislingGameView:_ensureLifeItems(maxLives)
	for index = #self._lifeItemList, maxLives + 1, -1 do
		local lifeItem = self._lifeItemList[index]

		gohelper.destroy(lifeItem.go)
		table.remove(self._lifeItemList, index)
	end

	for index = #self._lifeItemList + 1, maxLives do
		local lifeItem = self:_createLifeItem(index)

		if not lifeItem then
			return
		end

		self._lifeItemList[index] = lifeItem
	end
end

function AislingGameView:_createLifeItem(index)
	if not self._goItem then
		logError("[AislingGameView] 生命item模板缺失, 请检查 Life/#go_Item")

		return nil
	end

	local go = gohelper.cloneInPlace(self._goItem, string.format(AislingEnum.LifeItemNodeNameFormat, index))
	local bgGo = gohelper.findChild(go, AislingEnum.LifeItemBgNodeName)

	gohelper.setActive(bgGo, true)
	gohelper.setActive(go, true)

	local lifeItem = {
		go = go,
		bgGo = bgGo,
		iconGo = gohelper.findChild(go, AislingEnum.LifeItemIconNodeName),
		animator = gohelper.findChildComponent(go, "", gohelper.Type_Animator)
	}

	self:_playLifeAnim(lifeItem, AislingEnum.LifeAnim.Idle)

	return lifeItem
end

function AislingGameView:clearLifeItems()
	for _, lifeItem in ipairs(self._lifeItemList) do
		gohelper.destroy(lifeItem.go)
	end

	self._lifeItemList = {}
	self._curLives = nil
	self._maxLives = 0
end

function AislingGameView:refreshExitState()
	local exitOpened = AislingModel.instance:isExitOpened()

	if self._exitOpened == exitOpened then
		return
	end

	self._exitOpened = exitOpened

	self:playExitState(exitOpened)

	if exitOpened then
		AislingController.instance:dispatchEvent(AislingEvent.OnAislingExitOpened)
	end
end

function AislingGameView:_checkGameWin()
	local gameMo = AislingModel.instance:getGameMo()

	if not gameMo or gameMo:getState() ~= AislingEnum.GameState.Won or self._winHandled then
		return
	end

	self._winHandled = true

	self:playGameWin()
	self:_beginScreenBlock()
	TaskDispatcher.cancelTask(self._onWinAnimFinish, self)
	TaskDispatcher.runDelay(self._onWinAnimFinish, self, AislingEnum.ExitFinishDuration)
end

function AislingGameView:_onWinAnimFinish()
	AudioMgr.instance:trigger(AudioEnum4_2.Aisling.play_ui_pkls_endpoint_arrival)
	AislingController.instance:onGameWin()
	self:_endScreenBlock()
end

function AislingGameView:_onPowerGuideReady()
	self:_requestGuidePause(AislingEnum.GuidePauseKey.Power, AislingEvent.OnAislingPowerPause, AislingEvent.OnAislingPowerContinue)
end

function AislingGameView:_onExitGuideReady()
	self:_requestGuidePause(AislingEnum.GuidePauseKey.Exit, AislingEvent.OnAislingExitPause, AislingEvent.OnAislingExitContinue)
end

function AislingGameView:_requestGuidePause(pauseKey, pauseEvent, continueEvent)
	self._guidePauseQueue = self._guidePauseQueue or {}

	table.insert(self._guidePauseQueue, {
		key = pauseKey,
		pauseEvent = pauseEvent,
		continueEvent = continueEvent
	})
	self:_startNextGuidePause()
end

function AislingGameView:_startNextGuidePause()
	if self._guidePausing or not self._guidePauseQueue or #self._guidePauseQueue == 0 then
		return
	end

	local task = table.remove(self._guidePauseQueue, 1)
	local guideParam = GuideModel.instance:getGuideParam()

	guideParam[task.key] = true

	local paused = GuideController.instance:GuideFlowPauseAndContinue(task.key, task.pauseEvent, task.continueEvent, self._onGuidePauseContinued, self)

	if not paused then
		return
	end

	self._guidePausing = task

	AislingController.instance:setGamePaused(true)
	TaskDispatcher.cancelTask(self._onGuidePauseTimeout, self)
	TaskDispatcher.runDelay(self._onGuidePauseTimeout, self, AislingEnum.GuidePauseTimeout)
end

function AislingGameView:_onGuidePauseContinued()
	TaskDispatcher.cancelTask(self._onGuidePauseTimeout, self)

	self._guidePausing = nil

	AislingController.instance:setGamePaused(false)
	self:_startNextGuidePause()
end

function AislingGameView:_onGuidePauseTimeout()
	logWarn("[AislingGameView] 指引暂停超时未收到继续事件，自动恢复推进")
	self:_onGuidePauseContinued()
end

function AislingGameView:_clearGuidePause()
	TaskDispatcher.cancelTask(self._onGuidePauseTimeout, self)

	self._guidePausing = nil
	self._guidePauseQueue = nil
end

function AislingGameView:setPlayerDirection(direction)
	AislingController.instance:onDirectionInput(direction)
end

function AislingGameView:_buildKeyboardDirectionList()
	local keyList = {}

	for _, keyInfo in ipairs(AislingEnum.KeyboardDirectionList) do
		for _, keyCode in ipairs(keyInfo.keyCodeList) do
			keyList[#keyList + 1] = {
				direction = keyInfo.direction,
				keyCode = keyCode
			}
		end
	end

	return keyList
end

function AislingGameView:_pollKeyboardInput()
	if self:_isDirectionInputBlocked() then
		return
	end

	local keyList = self._keyboardDirectionList

	if not keyList then
		return
	end

	for _, keyInfo in ipairs(keyList) do
		if UnityEngine.Input.GetKeyDown(keyInfo.keyCode) then
			self:_onArrowClick(keyInfo.direction)

			return
		end
	end
end

function AislingGameView:_isDirectionInputBlocked()
	return UIBlockMgr.instance:isBlock() or self:_isModalViewAbove() or self:_isGuideMoveLocked()
end

function AislingGameView:_isGuideMoveLocked()
	if GuideController.instance:isForbidGuides() then
		return false
	end

	local guideId = AislingEnum.GuideId.GamePlay

	if GuideModel.instance:isGuideFinish(guideId) then
		return false
	end

	return GuideModel.instance:isGuideRunning(guideId)
end

function AislingGameView:_isModalViewAbove()
	local openViewNameList = ViewMgr.instance:getOpenViewNameList()
	local selfIndex

	for index = #openViewNameList, 1, -1 do
		if openViewNameList[index] == self.viewName then
			selfIndex = index

			break
		end
	end

	if not selfIndex then
		return false
	end

	for index = selfIndex + 1, #openViewNameList do
		if ViewMgr.instance:isModal(openViewNameList[index]) then
			return true
		end
	end

	return false
end

function AislingGameView:_refreshArrowHighlight()
	if not self._btnArrowCompDict then
		return
	end

	local highlightDirection = self:_getArrowHighlightDirection()

	for _, direction in ipairs(AislingEnum.DirectionOrder) do
		self:_setArrowPressState(direction, direction == highlightDirection)
	end
end

function AislingGameView:_getArrowHighlightDirection()
	if self:_isDirectionInputBlocked() then
		return nil
	end

	local gameMo = AislingModel.instance:getGameMo()
	local playerMo = gameMo and gameMo:getPlayerMo()

	if not playerMo then
		return nil
	end

	return playerMo:getDirection() or playerMo:getNextDirection() or self._pendingDirection
end

function AislingGameView:_setArrowPressState(direction, isPressed)
	local btn = self._btnArrowCompDict and self._btnArrowCompDict[direction]

	if gohelper.isNil(btn) then
		return
	end

	local eventData = self:_getArrowPointerEventData()

	if not eventData then
		return
	end

	if isPressed then
		btn:OnPointerDown(eventData)
	else
		btn:OnPointerUp(eventData)
	end
end

function AislingGameView:_getArrowPointerEventData()
	if self._arrowPointerEventData then
		return self._arrowPointerEventData
	end

	local eventSystem = UnityEngine.EventSystems.EventSystem.current

	if not eventSystem then
		return nil
	end

	self._arrowPointerEventData = UnityEngine.EventSystems.PointerEventData.New(eventSystem)

	return self._arrowPointerEventData
end

function AislingGameView:_clearArrowHighlight()
	if not self._btnArrowCompDict then
		return
	end

	for _, direction in ipairs(AislingEnum.DirectionOrder) do
		self:_setArrowPressState(direction, false)
	end
end

function AislingGameView:_onEscapeClick()
	if self._inputLocked then
		return
	end

	if ViewMgr.instance:isOpen(ViewName.AislingResultView) then
		return
	end

	local gameMo = AislingModel.instance:getGameMo()
	local state = gameMo and gameMo:getState()

	if state == AislingEnum.GameState.Ready or state == AislingEnum.GameState.Playing then
		AislingController.instance:openExitTipView()

		return
	end

	ViewMgr.instance:closeView(self.viewName)
end

function AislingGameView:refreshMap(mapMo)
	if not mapMo then
		return
	end

	local cols, rows = mapMo:getCols(), mapMo:getRows()

	if cols <= 0 or rows <= 0 then
		logError(string.format("[AislingGameView] 地图尺寸异常, cols:%s rows:%s", tostring(cols), tostring(rows)))

		return
	end

	if self._mapCols ~= cols or self._mapRows ~= rows or #self._cellItemList == 0 then
		self:_createMapGrid(cols, rows)
	end

	self:clearUnitItems()

	for y = 0, rows - 1 do
		for x = 0, cols - 1 do
			self:_refreshMapNode(mapMo, x, y)
		end
	end

	self._exitOpened = nil

	self:refreshExitState()
	self:_refreshUnitsOrder()
end

function AislingGameView:_refreshMapNode(mapMo, x, y)
	local nodeType = mapMo:getNode(x, y)
	local cellItem = self:getCellItem(x, y)

	if cellItem then
		cellItem:setNodeType(nodeType)
		cellItem:setActive(nodeType == AislingEnum.MapNodeType.Wall)
		self:_refreshCellBaseSprite(cellItem, mapMo:getCols(), mapMo:getRows())
	end

	if nodeType and AislingEnum.NodeTypeToUnitTemplate[nodeType] then
		self:addUnitItem(nodeType, x, y)
	end
end

function AislingGameView:_applyWallMaskSprite()
	local firstCell = self._cellItemList[1]
	local wallImage = firstCell and firstCell:getWallImage()

	if wallImage then
		AislingWallMaskHelper.instance:setMaskSprite(wallImage.sprite)
	end
end

function AislingGameView:_refreshCellBaseSprite(cellItem, cols, rows)
	if not cellItem or not AislingWallMaskHelper.instance:isReady() then
		return
	end

	if cellItem:getNodeType() ~= AislingEnum.MapNodeType.Wall then
		cellItem:clearBaseSprite()

		return
	end

	local x, y = cellItem:getIndex()

	cellItem:setBaseMaterial(AislingWallMaskHelper.instance:getCellMaterial(cols, rows, x, y))
end

function AislingGameView:_initEntityVisuals()
	local gameMo = AislingModel.instance:getGameMo()

	if not gameMo then
		return
	end

	self:clearEntityItems()

	self._playerItem = self:_createEntityItem(AislingEnum.EntityType.Player, AislingEnum.EntityNodeNameFormat[AislingEnum.EntityType.Player])

	local ghostMoList = gameMo:getGhostMoList()

	for ghostIndex = 1, #ghostMoList do
		self._ghostItemList[ghostIndex] = self:_createEntityItem(AislingEnum.EntityType.Ghost, string.format(AislingEnum.EntityNodeNameFormat[AislingEnum.EntityType.Ghost], ghostIndex))
	end

	self:_refreshPlayerPos()
	self:_refreshPlayerState(true)

	for ghostIndex = 1, #ghostMoList do
		self:_refreshGhostPos(ghostIndex)
		self:_refreshGhostAppearance(self._ghostItemList[ghostIndex], ghostMoList[ghostIndex])
	end

	self:_refreshGhostStates(0)
	self:_refreshUnitsOrder()
end

function AislingGameView:_refreshPlayerState(force)
	if self._isRoleEating then
		return
	end

	if self._isRoleBorn then
		return
	end

	if self._isRoleHit then
		return
	end

	local playerState = AislingModel.instance:getPlayerState()

	if not force and playerState == self._playerState then
		return
	end

	self._playerState = playerState

	if not self._playerItem then
		return
	end

	self._playerItem:setRoleState(playerState)
end

function AislingGameView:_refreshChargingAudio()
	local gameMo = AislingModel.instance:getGameMo()
	local isCharging = false

	if gameMo and gameMo:getState() == AislingEnum.GameState.Playing then
		local playerState = AislingModel.instance:getPlayerState()

		isCharging = playerState == AislingEnum.PlayerState.Energized or playerState == AislingEnum.PlayerState.Devour
	end

	if isCharging == self._isChargingAudio then
		return
	end

	if isCharging then
		self._isChargingAudio = true

		AudioMgr.instance:trigger(AudioEnum4_2.Aisling.play_ui_xianjing_charging_start)
		AudioMgr.instance:trigger(AudioEnum4_2.Aisling.play_ui_xianjing_charging_loop)
	else
		self:_stopChargingAudio()
	end
end

function AislingGameView:_stopChargingAudio(force)
	if not force and not self._isChargingAudio then
		return
	end

	self._isChargingAudio = false

	AudioMgr.instance:trigger(AudioEnum4_2.Aisling.stop_ui_xianjing_charging_loop)
end

function AislingGameView:_refreshGhostAppearance(ghostItem, ghostMo)
	if not ghostItem or not ghostMo then
		return
	end

	local ghostCo = ghostMo:getCo()
	local icon = ghostCo and tonumber(ghostCo.icon)

	if not icon then
		logError(string.format("[AislingGameView] 幽灵配置缺少icon, ghostId:%s", tostring(ghostMo:getGhostId())))

		return
	end

	ghostItem:setIconSprite(string.format(AislingEnum.GhostIconNameFormat, icon))
end

function AislingGameView:_refreshGhostStates(dt)
	local gameMo = AislingModel.instance:getGameMo()

	if not gameMo then
		return
	end

	local isAlarm = gameMo:isPowerAlarm()
	local blinkDt = gameMo:isPaused() and 0 or dt

	self:_updatePowerAlarmBlink(blinkDt, isAlarm)
	self:_refreshPlayerPowerAlarm(isAlarm)
	self:_updateGhostRebornBlink(blinkDt)

	local ghostMoList = gameMo:getGhostMoList()

	for ghostIndex = 1, #ghostMoList do
		self:_refreshGhostState(self._ghostItemList[ghostIndex], ghostMoList[ghostIndex])
	end
end

function AislingGameView:_refreshGhostState(ghostItem, ghostMo)
	if not ghostItem or not ghostMo then
		return
	end

	if ghostMo.isReborn then
		ghostItem:changeReborn(self._ghostRebornBlinkOn)

		return
	end

	ghostItem:changePower(ghostMo.isFrightened)
end

function AislingGameView:_refreshPlayerPowerAlarm(isAlarm)
	if not self._playerItem then
		return
	end

	self._playerItem:changeRolePowerAlarm(not isAlarm or self._powerAlarmOn)
end

function AislingGameView:_updatePowerAlarmBlink(dt, isAlarm)
	if not isAlarm then
		self:_resetPowerAlarmBlink()

		return
	end

	local interval = AislingHelper.getMilliSeconds(AislingEnum.PowerAlarmBlinkInterval)

	if interval <= 0 then
		return
	end

	self._powerAlarmTimer = self._powerAlarmTimer + (dt or 0)

	while interval <= self._powerAlarmTimer do
		self._powerAlarmTimer = self._powerAlarmTimer - interval
		self._powerAlarmOn = not self._powerAlarmOn
	end
end

function AislingGameView:_resetPowerAlarmBlink()
	self._powerAlarmTimer = 0
	self._powerAlarmOn = true
end

function AislingGameView:_updateGhostRebornBlink(dt)
	local gameMo = AislingModel.instance:getGameMo()

	if not gameMo or not gameMo:hasRebornGhost() then
		if self._ghostRebornBlinkTimer ~= 0 or not self._ghostRebornBlinkOn then
			self:_resetGhostRebornBlink()
		end

		return
	end

	local interval = AislingHelper.getMilliSeconds(AislingEnum.GhostRebornBlinkInterval)

	if interval <= 0 then
		return
	end

	self._ghostRebornBlinkTimer = self._ghostRebornBlinkTimer + (dt or 0)

	while interval <= self._ghostRebornBlinkTimer do
		self._ghostRebornBlinkTimer = self._ghostRebornBlinkTimer - interval
		self._ghostRebornBlinkOn = not self._ghostRebornBlinkOn
	end
end

function AislingGameView:_resetGhostRebornBlink()
	self._ghostRebornBlinkTimer = 0
	self._ghostRebornBlinkOn = true
end

function AislingGameView:_createEntityItem(entityType, nodeName)
	local templateKey = AislingEnum.EntityTemplateKey[entityType]
	local templateGo = templateKey and self._unitTemplateDict[templateKey]

	if not templateGo then
		logError(string.format("[AislingGameView] 实体模板缺失, entityType:%s", tostring(entityType)))

		return nil
	end

	local go = gohelper.clone(templateGo, self._goUnitRoot, nodeName)
	local entityItem = AislingEntityItem.New(go, entityType)
	local sizeRate = AislingEnum.EntitySizeRate

	if entityType == AislingEnum.EntityType.Ghost then
		sizeRate = AislingEnum.GhostScale
	end

	entityItem:setScale(self:_getTemplateScaleRate(templateGo, sizeRate))
	gohelper.setActive(go, true)

	if entityType == AislingEnum.EntityType.Player then
		entityItem:initRole()
	else
		entityItem:playGhostReset(function(item)
			self:_onGhostResetFinish(item)
		end)
	end

	return entityItem
end

function AislingGameView:_getTemplateScaleRate(templateGo, sizeRate)
	local templateWidth = templateGo and recthelper.getWidth(templateGo.transform) or 0

	if templateWidth <= 0 then
		return sizeRate or 1
	end

	return self._cellSize / templateWidth * (sizeRate or 1)
end

function AislingGameView:_refreshPlayerPos()
	local gameMo = AislingModel.instance:getGameMo()
	local playerMo = gameMo and gameMo:getPlayerMo()

	if not playerMo or not self._playerItem then
		return
	end

	self:_setEntityCell(self._playerItem, playerMo)
end

function AislingGameView:_refreshGhostPos(ghostIndex)
	local gameMo = AislingModel.instance:getGameMo()
	local ghostMo = gameMo and gameMo:getGhostMo(ghostIndex)
	local ghostItem = self._ghostItemList[ghostIndex]

	if not ghostMo or not ghostItem then
		return
	end

	self:_setEntityCell(ghostItem, ghostMo)
end

function AislingGameView:_setEntityCell(entityItem, entityMo)
	local x, y = entityMo:getCell()

	if not x or not y then
		return
	end

	entityItem:setPosition(self:getCellPos(x, y))
	entityItem:setDirection(entityMo:getDirection())
end

function AislingGameView:clearEntityItems()
	if self._playerItem then
		self._playerItem:dispose()
		gohelper.destroy(self._playerItem:getGo())

		self._playerItem = nil
	end

	for _, ghostItem in ipairs(self._ghostItemList) do
		ghostItem:dispose()
		gohelper.destroy(ghostItem:getGo())
	end

	self._ghostItemList = {}
end

function AislingGameView:playPlayerCaught(ghostIndex)
	AudioMgr.instance:trigger(AudioEnum4_2.Aisling.play_ui_xianjing_role_death)

	if not self._playerItem then
		return
	end

	self._playerItem:playRoleDie()
end

function AislingGameView:playPlayerHit(ghostIndex)
	AudioMgr.instance:trigger(AudioEnum4_2.Aisling.play_ui_xianjing_role_death)

	if not self._playerItem then
		return
	end

	self:_refreshAllGhostPos()
	self:_setPlayerItemToHitCell()
	self._playerItem:playRoleDie()
end

function AislingGameView:_setPlayerItemToHitCell()
	if not self._playerItem then
		return
	end

	local gameMo = AislingModel.instance:getGameMo()

	if not gameMo then
		return
	end

	local hitX, hitY = gameMo:getHitCell()

	if not hitX then
		return
	end

	self._playerItem:setPosition(self:getCellPos(hitX, hitY))
end

function AislingGameView:_getExitUnitItem()
	local exitX, exitY = AislingModel.instance:getExitCell()

	if not exitX then
		return nil
	end

	return self:getUnitItem(exitX, exitY)
end

function AislingGameView:playExitState(isOpened)
	local unitItem = self:_getExitUnitItem()

	if unitItem then
		unitItem:setActive(isOpened)
	end

	if isOpened then
		self:playExitOpen()
	end
end

function AislingGameView:playExitOpen()
	AudioMgr.instance:trigger(AudioEnum4_2.Aisling.play_ui_xianjing_export_appear)
end

function AislingGameView:playGameWin()
	local unitItem = self:_getExitUnitItem()

	if unitItem then
		unitItem:playFinish()
	end
end

function AislingGameView:playGhostEaten(ghostIndex)
	local ghostItem = self._ghostItemList[ghostIndex]

	if not ghostItem then
		return
	end

	self:_setGhostItemToEatenCell(ghostItem)
	ghostItem:playGhostDie(function(item)
		self:_onGhostDieFinish(item)
	end)
end

function AislingGameView:_playRoleEat()
	if not self._playerItem then
		return
	end

	self._isRoleEating = true

	self._playerItem:playRoleEat()
	TaskDispatcher.cancelTask(self._onRoleEatFinish, self)
	TaskDispatcher.runDelay(self._onRoleEatFinish, self, AislingEnum.RoleEatDuration)
end

function AislingGameView:_setGhostItemToEatenCell(ghostItem)
	local gameMo = AislingModel.instance:getGameMo()
	local playerMo = gameMo and gameMo:getPlayerMo()

	if not playerMo then
		return
	end

	ghostItem:setPosition(self:getCellPos(playerMo.x, playerMo.y))
end

function AislingGameView:_onGhostDieFinish(ghostItem)
	local ghostIndex = self:_getGhostItemIndex(ghostItem)

	if not ghostIndex then
		return
	end

	self:_refreshGhostPos(ghostIndex)
	self:_playGhostReset(ghostIndex)
end

function AislingGameView:_onGhostResetFinish(ghostItem)
	ghostItem:playGhostIdle()
end

function AislingGameView:_getGhostItemIndex(ghostItem)
	for ghostIndex, item in ipairs(self._ghostItemList) do
		if item == ghostItem then
			return ghostIndex
		end
	end

	return nil
end

function AislingGameView:_playGhostReset(ghostIndex)
	local ghostItem = self._ghostItemList[ghostIndex]

	if not ghostItem then
		return
	end

	ghostItem:playGhostReset(function(item)
		self:_onGhostResetFinish(item)
	end)
end

function AislingGameView:_playAllGhostReset()
	for ghostIndex = 1, #self._ghostItemList do
		self:_playGhostReset(ghostIndex)
	end
end

function AislingGameView:_onRoleEatFinish()
	self._isRoleEating = false

	self:_refreshPlayerState(true)
end

function AislingGameView:_cancelRoleEat()
	TaskDispatcher.cancelTask(self._onRoleEatFinish, self)

	self._isRoleEating = false
end

function AislingGameView:_playRoleBorn()
	if not self._playerItem then
		return
	end

	self._isRoleBorn = true

	self._playerItem:playRoleBorn()
	TaskDispatcher.cancelTask(self._onRoleBornFinish, self)
	TaskDispatcher.runDelay(self._onRoleBornFinish, self, AislingEnum.RoleBornDuration)
end

function AislingGameView:_onRoleBornFinish()
	self._isRoleBorn = false

	self:_refreshPlayerState(true)
	self:_endScreenBlock()
end

function AislingGameView:_cancelRoleBorn()
	TaskDispatcher.cancelTask(self._onRoleBornFinish, self)

	self._isRoleBorn = false
end

function AislingGameView:_refreshUnitsOrder()
	if not self._goUnitRoot then
		return
	end

	for _, unitItem in ipairs(self._unitItemList) do
		gohelper.setAsLastSibling(unitItem:getGo())
	end

	for _, ghostItem in ipairs(self._ghostItemList) do
		gohelper.setAsLastSibling(ghostItem:getGo())
	end

	if self._playerItem then
		gohelper.setAsLastSibling(self._playerItem:getGo())
	end
end

function AislingGameView:addUnitItem(nodeType, x, y)
	local templateKey = AislingEnum.NodeTypeToUnitTemplate[nodeType]
	local templateGo = templateKey and self._unitTemplateDict[templateKey]

	if not templateGo then
		logError(string.format("[AislingGameView] 单位模板缺失, nodeType:%s", tostring(nodeType)))

		return nil
	end

	local go = gohelper.clone(templateGo, self._goUnitRoot, string.format("unit_%s_%d_%d", tostring(nodeType), x, y))
	local unitItem = AislingUnitItem.New(go, nodeType)

	unitItem:setScale(self:_getTemplateScaleRate(templateGo, AislingEnum.MapUnitSizeRate))
	unitItem:setPosition(self:getCellPos(x, y))
	gohelper.setActive(go, true)
	unitItem:playOpen()
	table.insert(self._unitItemList, unitItem)

	self._unitItemDict[self:_getUnitCellKey(x, y)] = unitItem

	return unitItem
end

function AislingGameView:_getUnitCellKey(x, y)
	return string.format("%d_%d", x, y)
end

function AislingGameView:getUnitItem(x, y)
	return self._unitItemDict[self:_getUnitCellKey(x, y)]
end

function AislingGameView:removeUnitItem(x, y)
	local unitItem = self:_detachUnitItem(x, y)

	if not unitItem then
		return
	end

	unitItem:playClose(self._onUnitCloseFinish, self)
end

function AislingGameView:_detachUnitItem(x, y)
	local key = self:_getUnitCellKey(x, y)
	local unitItem = self._unitItemDict[key]

	if not unitItem then
		return nil
	end

	self._unitItemDict[key] = nil

	return unitItem
end

function AislingGameView:_onUnitCloseFinish(unitItem)
	if not unitItem then
		return
	end

	for index, item in ipairs(self._unitItemList) do
		if item == unitItem then
			table.remove(self._unitItemList, index)

			break
		end
	end

	gohelper.destroy(unitItem:getGo())
end

function AislingGameView:getUnitItems()
	return self._unitItemList
end

function AislingGameView:clearUnitItems()
	for _, unitItem in ipairs(self._unitItemList) do
		gohelper.destroy(unitItem:getGo())
	end

	self._unitItemList = {}
	self._unitItemDict = {}
end

function AislingGameView:clearMap()
	self:clearUnitItems()
	self:clearEntityItems()

	for _, cellItem in ipairs(self._cellItemList) do
		gohelper.destroy(cellItem:getGo())
	end

	self._cellItemList = {}

	AislingWallMaskHelper.instance:clearCellMaterials()

	self._mapCols = 0
	self._mapRows = 0
	self._cellSize = 0
	self._originX = 0
	self._originY = 0
end

function AislingGameView:onClose()
	self:_cancelReadyFlow()
	self:_cancelScreenBlock()
	self:_stopChargingAudio(true)
	self:_clearArrowHighlight()
	ViewMgr.instance:closeView(ViewName.AislingStartView)
	AislingController.instance:closeBlackCurtain()
end

function AislingGameView:onDestroyView()
	self:_cancelReadyFlow()
	self:_cancelScreenBlock()
	self:_stopChargingAudio(true)
	self:_clearArrowHighlight()
	self:clearEntityItems()
	self:clearUnitItems()
	self:clearLifeItems()
	self:clearMap()
	AislingWallMaskHelper.instance:release()

	self._unitTemplateDict = {}
	self._levelCo = nil

	AislingModel.instance:clearGame()
end

return AislingGameView
