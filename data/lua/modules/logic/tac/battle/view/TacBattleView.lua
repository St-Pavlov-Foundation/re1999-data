-- chunkname: @modules/logic/tac/battle/view/TacBattleView.lua

module("modules.logic.tac.battle.view.TacBattleView", package.seeall)

local TacBattleView = class("TacBattleView", BaseView)
local KphhMinLoopCount = 1
local KphhTextStartX = 108
local KphhTextStartY = -46
local ResultHitShakeOffsetX = 8
local ResultHitShakeOffsetY = 4
local ResultHitShakeDuration = 0.12

function TacBattleView:onInitView()
	self._goHp = gohelper.findChild(self.viewGO, "hp")
	self._goPlayerVS = gohelper.findChild(self.viewGO, "playerVS")

	gohelper.setActive(self._goHp, false)
	gohelper.setActive(self._goPlayerVS, false)

	self._goSpeed = gohelper.findChild(self._goHp, "top/#btn_Speed")
	self._btnSpeed1 = gohelper.findChildButtonWithAudio(self._goSpeed, "btnSpeed1")
	self._btnSpeed2 = gohelper.findChildButtonWithAudio(self._goSpeed, "btnSpeed2")
	self._hpComp = GameFacade.createLuaCompByGo(self._goHp, TacBattlePveComp, {
		viewContainer = self.viewContainer
	}, self.viewContainer)
	self._playerVSComp = GameFacade.createLuaCompByGo(self._goPlayerVS, TacBattlePvpComp, {
		viewContainer = self.viewContainer
	}, self.viewContainer)
	self._goFever = gohelper.findChild(self.viewGO, "Fever")
	self._feverAnimatorPlayer = SLFramework.AnimatorPlayer.Get(self._goFever)
	self._goTime = gohelper.findChild(self.viewGO, "Time")
	self._timeAnimator = gohelper.findComponentAnim(self._goTime)
	self._txtTime = gohelper.findChildText(self._goTime, "#txt_time")
	self._goKphh = gohelper.findChild(self.viewGO, "Kphh")
	self._kphhAnimatorPlayer = SLFramework.AnimatorPlayer.Get(self._goKphh)
	self._goKphhText = gohelper.findChild(self.viewGO, "hp/top/#go_playerinfo/head/#txt_Kphh")

	if self._goKphhText then
		self._rtKphhText = self._goKphhText.transform:GetComponent(typeof(UnityEngine.RectTransform))
		self._cgKphhText = self._goKphhText:GetComponent(typeof(UnityEngine.CanvasGroup))

		gohelper.setActive(self._goKphhText, false)
	end

	self._goAttack = gohelper.findChild(self._goHp, "top/#attack")

	gohelper.addChild(self.viewGO, self._goAttack)
	gohelper.setActive(gohelper.findChild(self._goAttack, "flyitme"), false)

	self._attackFlying = self._goAttack:GetComponent(typeof(UnityEngine.UI.UIFlying))
	self._result = nil
	self.hpCanvasGo = gohelper.findChild(self.viewGO, "hpCanvas")
	self.hpBarTemplateGo = gohelper.findChild(self.hpCanvasGo, "TacBattleHpBar")
	self.combatCanvasGo = gohelper.findChild(self.viewGO, "CombatCanvas")
	self._combatText = MonoHelper.addNoUpdateLuaComOnceToGo(self.combatCanvasGo, TacBattleCombatText)
	self._maxHpBarPoolCount = 400
	self._hpBarCreatedCount = 0
	self._hpBarDic = {}
	self._hpHitTweens = {}
	self._dirtyHpBars = {}
	self._battleUiTimer = nil
	self._hpBarPool = LuaObjPool.New(self._maxHpBarPoolCount, function()
		return self:_newHpBar()
	end, function(hpBar)
		return
	end, function(hpBar)
		hpBar:hide()
	end)

	gohelper.setActive(self.hpBarTemplateGo, false)
end

function TacBattleView:addEvents()
	self:addClickCb(self._btnSpeed1, self._onSpeedClick, self, 2)
	self:addClickCb(self._btnSpeed2, self._onSpeedClick, self, 1)
end

function TacBattleView:removeEvents()
	self:removeClickCb(self._btnSpeed1)
	self:removeClickCb(self._btnSpeed2)
end

function TacBattleView:_addBattleEvents()
	self:addEventCb(TacController.instance, TacBattleEvent.OnKphhInspire_TacBattle, self._onKphhInspire, self)
	self:addEventCb(self.world.simulation, TacBattleEvent.OnSpeedLevelChange_TacBattle, self._refreshSpeedButtons, self)
	self:addEventCb(self.world, TacBattleEvent.OnFeverStart_TacBattle, self._refreshFever, self)
	self:addEventCb(self.world, TacBattleEvent.OnBattlePrepare_TacBattle, self._onBattlePrepare, self)
	self:addEventCb(self.world, TacBattleEvent.OnBattleStart_TacBattle, self._onBattleStart, self)
	self:addEventCb(self.world, TacBattleEvent.OnBattleEnd_TacBattle, self._hideKphh, self)
	self:addEventCb(self.world, TacBattleEvent.OnActorDead_TacBattle, self.destroyHpBar, self)
	self:addEventCb(self.world, TacBattleEvent.OnActorDestroy_TacBattle, self.destroyHpBar, self)
	self:addEventCb(self.world, TacBattleEvent.OnMapCameraChange_TacBattle, self.onMapCameraChange, self)
	self:addEventCb(self.world, TacBattleEvent.OnChessCreate_TacBattle, self._onChessCreate, self)
	self:addEventCb(self.world, TacBattleEvent.OnEngineerCoinProduced_TacBattle, self._onEngineerCoinProduced, self)
	self._attackFlying:SetAllFlyItemDoneCallback(self._onAttackHit, self)
	self._attackFlying:SetALlFlyItemDoneAndRecycleDoneCallback(self._onAttackFinish, self)
	self._attackFlying:SetOneFlyItemDoneCallback(self._onOneAttackHit, self)
end

function TacBattleView:_removeBattleEvents()
	self:removeEventCb(TacController.instance, TacBattleEvent.OnKphhInspire_TacBattle, self._onKphhInspire, self)
	self:removeEventCb(self.world.simulation, TacBattleEvent.OnSpeedLevelChange_TacBattle, self._refreshSpeedButtons, self)
	self:removeEventCb(self.world, TacBattleEvent.OnFeverStart_TacBattle, self._refreshFever, self)
	self:removeEventCb(self.world, TacBattleEvent.OnBattlePrepare_TacBattle, self._onBattlePrepare, self)
	self:removeEventCb(self.world, TacBattleEvent.OnBattleStart_TacBattle, self._onBattleStart, self)
	self:removeEventCb(self.world, TacBattleEvent.OnBattleEnd_TacBattle, self._hideKphh, self)
	self:removeEventCb(self.world, TacBattleEvent.OnActorDead_TacBattle, self.destroyHpBar, self)
	self:removeEventCb(self.world, TacBattleEvent.OnActorDestroy_TacBattle, self.destroyHpBar, self)
	self:removeEventCb(self.world, TacBattleEvent.OnMapCameraChange_TacBattle, self.onMapCameraChange, self)
	self:removeEventCb(self.world, TacBattleEvent.OnChessCreate_TacBattle, self._onChessCreate, self)
	self:removeEventCb(self.world, TacBattleEvent.OnEngineerCoinProduced_TacBattle, self._onEngineerCoinProduced, self)
	self._attackFlying:RemoveAllFlyItemDoneCallback()
	self._attackFlying:RemoveAllFlyItemDoneAndRecycleDoneCallback()
	self._attackFlying:RemoveOneFlyItemDoneCallback()
end

function TacBattleView:onOpen()
	self.world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacBattle)

	self:_addBattleEvents()
	self:_hideKphh()

	self._hpOpened = false
	self._playerVSOpened = false

	gohelper.setActive(self._goHp, false)
	gohelper.setActive(self._goPlayerVS, false)
	self:_refreshSpeedButtons()

	self._playerHead = gohelper.findChild(self._goHp, "top/#go_playerinfo/head").transform
	self._enemyHead = gohelper.findChild(self._goHp, "top/#go_enemyinfo/head").transform
	self._isOpening = true

	self:_onBattlePrepare()

	if self.world.simulation:isRunning() then
		self:_onBattleStart()
	end

	self:_refreshFever()
end

function TacBattleView:onOpenFinish()
	self._isOpening = false

	if self._result then
		self:_playResultAttack()
	end
end

function TacBattleView:onClose()
	self:_removeBattleEvents()
	self:_resetHeadShake()

	self._isOpening = false

	self._feverAnimatorPlayer:Stop()
	self._kphhAnimatorPlayer:Stop()
	self:_hideKphh()
	gohelper.setActive(self._goAttack, false)
	gohelper.setActive(self._goFever, false)

	self._result = nil

	if self._hpOpened then
		self._hpComp:onClose()

		self._hpOpened = false
	end

	self:_hidePlayerVS()
	gohelper.setActive(self._goHp, false)
	self:_onBattlePrepare()
	self:clearHpBars()
	self._combatText:releaseResources()

	self.world = nil
end

function TacBattleView:createPlayerVSOpenFlow()
	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_Action.New(self, self._showPlayerVS))
	sequence:addNode(QBPNode_Animator.New(self._goPlayerVS, "open"))

	return sequence
end

function TacBattleView:_showPlayerVS()
	self._playerVSComp:onOpen()

	self._playerVSOpened = true

	gohelper.setActive(self._goPlayerVS, true)
	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_pvp_oppose)
end

function TacBattleView:_hidePlayerVS()
	if self._playerVSOpened then
		self._playerVSComp:onClose()

		self._playerVSOpened = false
	end

	gohelper.setActive(self._goPlayerVS, false)
end

function TacBattleView:createHpOpenFlow()
	local sequence = QBPNode_Sequence.New()

	if self._playerVSOpened then
		sequence:addNode(QBPNode_Animator.New(self._goPlayerVS, "close"))
		sequence:addNode(QBPNode_Action.New(self, self._hidePlayerVS))
	end

	sequence:addNode(QBPNode_Action.New(self, self._showHp))
	sequence:addNode(QBPNode_Animator.New(self._goHp, "open"))

	return sequence
end

function TacBattleView:_showHp()
	if self._hpOpened then
		self._hpComp:onClose()
	end

	gohelper.setActive(self._goHp, true)
	self._hpComp:onOpen()

	self._hpOpened = true

	self:_refreshSpeedButtons()
end

function TacBattleView:onDestroyView()
	self:_stopBattleUiTimer()
	self:clearHpBars()
	self._combatText:releaseResources()
	self._hpBarPool:dispose()

	self._hpBarPool = nil
	self._combatText = nil
	self._hpBarDic = nil
	self._hpHitTweens = nil
	self._dirtyHpBars = nil
	self._maxHpBarPoolCount = nil
	self._hpBarCreatedCount = nil
	self.world = nil
end

function TacBattleView:_onSpeedClick(speedLevel)
	local simulation = self.world.simulation

	if simulation.isFever and simulation:isRunning() then
		return
	end

	simulation:setSpeedLevel(speedLevel)
	GameUtil.playerPrefsSetNumberByUserId(PlayerPrefsKey.TacBattleSpeedLevel, speedLevel)
end

function TacBattleView:_refreshSpeedButtons()
	gohelper.setActive(self._goSpeed, true)

	local speedLevel = self.world.simulation.speedLevel

	gohelper.setActive(self._btnSpeed1.gameObject, speedLevel == 1)
	gohelper.setActive(self._btnSpeed2.gameObject, speedLevel ~= 1)
end

function TacBattleView:_refreshFever()
	local isFever = self.world.simulation.isFever and self.world.simulation:isRunning()

	self._feverAnimatorPlayer:Stop()
	gohelper.setActive(self._goFever, isFever)

	if isFever then
		self._timeAnimator:Play("fever", 0, 0)
		self:_refreshBattleTime()

		local animator = self._feverAnimatorPlayer.animator

		animator.enabled = true

		animator:Play("open", 0, 0)
		animator:Update(0)
		AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_wulu_kerandian_monster02_stand)
	end
end

function TacBattleView:_closeFever()
	self._feverAnimatorPlayer:Play("close", self._hideFever, self)
end

function TacBattleView:_hideFever()
	gohelper.setActive(self._goFever, false)

	if self._result and not self._isOpening then
		self:_playResultAttack()
	end
end

function TacBattleView:_onKphhInspire(durationS)
	if not self.world or not self.world.simulation:isRunning() then
		return
	end

	TaskDispatcher.cancelTask(self._closeKphh, self)
	self._kphhAnimatorPlayer:Stop()
	gohelper.setActive(self._goKphh, true)
	self:_playKphhText()

	local animator = self._kphhAnimatorPlayer.animator

	animator.enabled = true

	animator:Play("open", 0, 0)
	animator:Update(0)

	local openDuration = GameUtil.getMotionDuration(animator, "tacbattleview_kphh_open")
	local loopDuration = GameUtil.getMotionDuration(animator, "tacbattleview_kphh_loop")
	local closeDuration = GameUtil.getMotionDuration(animator, "tacbattleview_kphh_close")
	local closeDelay = math.max(openDuration, durationS - closeDuration)

	if loopDuration > 0 then
		local requiredLoops = (durationS - openDuration - closeDuration + 1e-06) / loopDuration
		local loopCount = math.max(KphhMinLoopCount, math.floor(requiredLoops) + 1)

		closeDelay = openDuration + loopDuration * loopCount
	end

	TaskDispatcher.runDelay(self._closeKphh, self, closeDelay)
end

function TacBattleView:_closeKphh()
	self._kphhAnimatorPlayer:Play("close", self._hideKphh, self)
end

function TacBattleView:_hideKphh()
	TaskDispatcher.cancelTask(self._closeKphh, self)
	self:_stopKphhText()
	gohelper.setActive(self._goKphh, false)
end

function TacBattleView:_playKphhText()
	if not self._goKphhText then
		return
	end

	gohelper.setActive(self._goKphhText, true)

	self._rtKphhText.anchoredPosition = Vector2.New(KphhTextStartX, KphhTextStartY)
	self._cgKphhText.alpha = 1
end

function TacBattleView:_stopKphhText()
	if not self._goKphhText then
		return
	end

	gohelper.setActive(self._goKphhText, false)

	self._rtKphhText.anchoredPosition = Vector2.New(KphhTextStartX, KphhTextStartY)
	self._cgKphhText.alpha = 1
end

function TacBattleView:playBattleEnd(result)
	self:_onBattlePrepare()

	self._result = result

	if not self._isOpening then
		self:_playResultAttack()
	end
end

function TacBattleView:_playResultAttack()
	if self._goFever.activeSelf then
		self:_closeFever()

		return
	end

	local winnerCampId = self._result.winnerCampId

	if not winnerCampId then
		self:closeBattleInfo()

		return
	end

	local playerWin = winnerCampId == TacBattleAssetEnum.CampId.Player
	local startHead = playerWin and self._playerHead or self._enemyHead
	local endHead = playerWin and self._enemyHead or self._playerHead

	self._resultHitHead = endHead and endHead:GetComponent(typeof(UnityEngine.RectTransform)) or endHead
	self._resultHeadBasePos = nil
	self._shakeDir = nil

	local startX, startY = recthelper.rectToRelativeAnchorPos2(startHead.position, self._goAttack.transform)
	local endX, endY = recthelper.rectToRelativeAnchorPos2(endHead.position, self._goAttack.transform)

	self._attackFlying.startPosition = Vector2.New(startX, startY)
	self._attackFlying.endPosition = Vector2.New(endX, endY)

	gohelper.setActive(self._goAttack, true)
	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_harm_settle)
end

function TacBattleView:createResultHitFlow(winnerCampId)
	local targetHead = winnerCampId == TacBattleAssetEnum.CampId.Player and self._enemyHead or self._playerHead
	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_EventWait.New(self.world, TacBattleEvent.OnResultAttackHit_TacBattle))
	sequence:addNode(QBPNode_Animator.New(targetHead.parent.gameObject, "hit"))
	sequence:addNode(QBPNode_Action.New(self, self.closeBattleInfo))

	return sequence
end

function TacBattleView:_onAttackHit()
	self._hpComp:refreshResultHp(self._result.winnerCampId)
	self.world:dispatchEvent(TacBattleEvent.OnResultAttackHit_TacBattle)
end

function TacBattleView:_onOneAttackHit()
	self:_shakeResultHead()
end

function TacBattleView:_shakeResultHead()
	local tr = self._resultHitHead

	if not tr then
		return
	end

	if not self._resultHeadBasePos then
		local pos = tr.anchoredPosition

		self._resultHeadBasePos = {
			x = pos.x,
			y = pos.y
		}
	end

	if self._shakeTweenId then
		ZProj.TweenHelper.KillById(self._shakeTweenId)

		self._shakeTweenId = nil
	end

	local base = self._resultHeadBasePos

	self._shakeDir = -(self._shakeDir or 1)
	tr.anchoredPosition = Vector2.New(base.x + ResultHitShakeOffsetX * self._shakeDir, base.y + ResultHitShakeOffsetY)
	self._shakeTweenId = ZProj.TweenHelper.DOAnchorPos(tr, base.x, base.y, ResultHitShakeDuration)
end

function TacBattleView:_resetHeadShake()
	if self._shakeTweenId then
		ZProj.TweenHelper.KillById(self._shakeTweenId)

		self._shakeTweenId = nil
	end

	if self._resultHitHead and self._resultHeadBasePos then
		self._resultHitHead.anchoredPosition = Vector2.New(self._resultHeadBasePos.x, self._resultHeadBasePos.y)
	end

	self._resultHitHead = nil
	self._resultHeadBasePos = nil
	self._shakeDir = nil
end

function TacBattleView:_onAttackFinish()
	self:_resetHeadShake()
	gohelper.setActive(self._goAttack, false)
end

function TacBattleView:closeBattleInfo()
	self._hpComp:playCloseAnimation(self._onBattleEndAnimationFinish, self)
end

function TacBattleView:_onBattleEndAnimationFinish()
	gohelper.setActive(self._goHp, false)

	self._result = nil

	self.world:dispatchEvent(TacBattleEvent.OnBattleEndAnimFinish_TacBattle)
end

function TacBattleView:_onBattlePrepare()
	self._showChessHp = false
	self._showEngineerCoin = false

	self:_stopBattleUiTimer()
	self._combatText:clear()
	gohelper.setActive(self._goTime, false)
	gohelper.setActive(self.hpCanvasGo, false)
end

function TacBattleView:_onBattleStart()
	self._showChessHp = true
	self._showEngineerCoin = not QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPvp)

	self._combatText:clear()

	if self._showEngineerCoin then
		self._combatText:prepareCoinIcon()
	end

	gohelper.setActive(self._goTime, true)
	self._timeAnimator:Play("open", 0, 0)

	self._remainingSeconds = nil

	self:_refreshBattleTime()
	gohelper.setActive(self.hpCanvasGo, true)

	for _, actor in ipairs(self.world.actorMgr:getAliveCharacterList()) do
		self:createHpBar(actor)
	end

	self:_stopBattleUiTimer()

	self._battleUiTimer = self.world.timerMgr:scheduleRepeat(self._updateBattleUi, self, 0, true)
end

function TacBattleView:_onChessCreate(actor)
	if self._showChessHp then
		self:createHpBar(actor)
	end
end

function TacBattleView:_onEngineerCoinProduced(actor, coinCount)
	if self._showEngineerCoin and coinCount > 0 then
		self._combatText:showCoin(actor, coinCount)
	end
end

function TacBattleView:onMapCameraChange()
	for _, hpBar in pairs(self._hpBarDic) do
		hpBar:refreshLayout()
	end

	self._combatText:refreshLayout()
end

function TacBattleView:_newHpBar()
	self._hpBarCreatedCount = self._hpBarCreatedCount + 1

	local barGo = gohelper.clone(self.hpBarTemplateGo, self.hpCanvasGo, "TacBattleHpBar")

	gohelper.setActive(barGo, true)

	return MonoHelper.addNoUpdateLuaComOnceToGo(barGo, TacBattleHpBar)
end

function TacBattleView:getHpBarCount()
	return self._hpBarCreatedCount
end

function TacBattleView:prewarmHpBar()
	if self._hpBarCreatedCount >= self._maxHpBarPoolCount then
		return
	end

	self._hpBarPool:putObject(self:_newHpBar())
end

function TacBattleView:getCoinTextCount()
	return self._combatText:getCreatedCount()
end

function TacBattleView:prewarmCoinText()
	self._combatText:prewarm()
end

function TacBattleView:createHpBar(actor)
	if self._hpBarDic[actor] then
		return
	end

	local hpBar = self._hpBarPool:getObject()

	hpBar:show(actor, self)

	self._hpBarDic[actor] = hpBar
end

function TacBattleView:destroyHpBar(actor)
	local hpBar = self._hpBarDic[actor]

	if not hpBar then
		return
	end

	self._hpBarDic[actor] = nil

	self._hpBarPool:putObject(hpBar)
end

function TacBattleView:clearHpBars()
	for _, hpBar in pairs(self._hpBarDic) do
		self._hpBarPool:putObject(hpBar)
	end

	self._hpBarDic = {}

	tabletool.clear(self._dirtyHpBars)
end

function TacBattleView:markHpBarDirty(hpBar)
	if hpBar.dirtyIndex then
		return
	end

	local list = self._dirtyHpBars
	local index = #list + 1

	list[index] = hpBar
	hpBar.dirtyIndex = index
end

function TacBattleView:removeDirtyHpBar(hpBar)
	local index = hpBar.dirtyIndex

	if not index then
		return
	end

	local list = self._dirtyHpBars
	local lastIndex = #list

	if index < lastIndex then
		local lastBar = list[lastIndex]

		list[index] = lastBar
		lastBar.dirtyIndex = index
	end

	list[lastIndex] = nil
	hpBar.dirtyIndex = nil
end

function TacBattleView:_flushDirtyHpBars()
	local list = self._dirtyHpBars
	local count = #list

	if count == 0 then
		return
	end

	for index = 1, count do
		local hpBar = list[index]

		list[index] = nil
		hpBar.dirtyIndex = nil

		hpBar:flushDirty()
	end
end

function TacBattleView:_refreshBattleTime()
	local seconds = self.world.simulation:getPhaseRemainingSeconds()

	if seconds ~= self._remainingSeconds then
		self._remainingSeconds = seconds
		self._txtTime.text = string.format("%ds", seconds)
	end
end

function TacBattleView:_stopBattleUiTimer()
	if not self._battleUiTimer then
		return
	end

	local timerMgr = self.world.timerMgr

	if timerMgr then
		timerMgr:cancel(self._battleUiTimer)
	end

	self._battleUiTimer = nil
end

function TacBattleView:addHpHitTween(tween)
	if tween.activeIndex then
		return
	end

	local index = #self._hpHitTweens + 1

	self._hpHitTweens[index] = tween
	tween.activeIndex = index
end

function TacBattleView:removeHpHitTween(tween)
	local index = tween.activeIndex

	if not index then
		return
	end

	local tweens = self._hpHitTweens
	local lastIndex = #tweens
	local lastTween = tweens[lastIndex]

	tweens[index] = lastTween
	lastTween.activeIndex = index
	tweens[lastIndex] = nil
	tween.activeIndex = nil
end

function TacBattleView:_updateBattleUi(dt)
	self:_refreshBattleTime()
	self:_flushDirtyHpBars()

	local tweens = self._hpHitTweens

	for index = #tweens, 1, -1 do
		local tween = tweens[index]

		tween:update(dt)

		if not tween:isPlaying() then
			self:removeHpHitTween(tween)
		end
	end

	self._combatText:update(dt)
end

return TacBattleView
