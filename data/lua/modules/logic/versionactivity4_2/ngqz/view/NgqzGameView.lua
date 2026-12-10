-- chunkname: @modules/logic/versionactivity4_2/ngqz/view/NgqzGameView.lua

module("modules.logic.versionactivity4_2.ngqz.view.NgqzGameView", package.seeall)

local NgqzGameView = class("NgqzGameView", BaseView)

function NgqzGameView:onInitView()
	self._txtTaskTitle = gohelper.findChildText(self.viewGO, "#go_Root/#go_TaskPanel/#go_TaskTitle/#txt_TaskTitle")
	self._goSubtaskList = gohelper.findChild(self.viewGO, "#go_Root/#go_TaskPanel/#go_SubtaskList")
	self._goSubtaskItem = gohelper.findChild(self.viewGO, "#go_Root/#go_TaskPanel/#go_SubtaskList/#go_SubtaskItem")
	self._txtSubtaskText = gohelper.findChildText(self.viewGO, "#go_Root/#go_TaskPanel/#go_SubtaskList/#go_SubtaskItem/#go_SubtaskText/#txt_SubtaskText")
	self._imageTargetBg = gohelper.findChildImage(self.viewGO, "#go_Root/#go_TaskPanel/#image_targetbg")
	self._goStateCompleted = gohelper.findChild(self.viewGO, "#go_Root/#go_TaskPanel/#go_StateCompleted")
	self._goFinish = gohelper.findChild(self.viewGO, "#go_Root/#go_TaskPanel/#go_StateCompleted/#go_Finish")
	self._goUnfinish = gohelper.findChild(self.viewGO, "#go_Root/#go_TaskPanel/#go_StateCompleted/#go_Unfinish")
	self._goMazeBoard = gohelper.findChild(self.viewGO, "#go_Root/#go_MazeBoard")
	self._imageBoardBg = gohelper.findChildImage(self.viewGO, "#go_Root/#go_MazeBoard/#go_BoardContainer/#image_BoardBg")
	self._goLargeCellLayer = gohelper.findChild(self.viewGO, "#go_Root/#go_MazeBoard/#go_BoardContainer/#go_LargeCellLayer")
	self._goLargeCell = gohelper.findChild(self.viewGO, "#go_Root/#go_MazeBoard/#go_BoardContainer/#go_LargeCellLayer/#go_LargeCell")
	self._goSmallCell = gohelper.findChild(self.viewGO, "#go_Root/#go_MazeBoard/#go_BoardContainer/#go_LargeCellLayer/#go_LargeCell/#go_SmallCellRoot/#go_SmallCell")
	self._imageSmallCell = gohelper.findChildImage(self.viewGO, "#go_Root/#go_MazeBoard/#go_BoardContainer/#go_LargeCellLayer/#go_LargeCell/#go_SmallCellRoot/#go_SmallCell/#image_SmallCell")
	self._goStateLocked = gohelper.findChild(self.viewGO, "#go_Root/#go_MazeBoard/#go_BoardContainer/#go_LargeCellLayer/#go_LargeCell/#go_StateLocked")
	self._imageLockBg = gohelper.findChildImage(self.viewGO, "#go_Root/#go_MazeBoard/#go_BoardContainer/#go_LargeCellLayer/#go_LargeCell/#go_StateLocked/#image_LockBg")
	self._imageLockIcon = gohelper.findChildImage(self.viewGO, "#go_Root/#go_MazeBoard/#go_BoardContainer/#go_LargeCellLayer/#go_LargeCell/#go_StateLocked/#image_LockIcon")
	self._goCharacterLayer = gohelper.findChild(self.viewGO, "#go_Root/#go_MazeBoard/#go_BoardContainer/#go_CharacterLayer")
	self._goCharacter = gohelper.findChild(self.viewGO, "#go_Root/#go_MazeBoard/#go_BoardContainer/#go_CharacterLayer/#go_Character")
	self._imageCharacterBody = gohelper.findChildImage(self.viewGO, "#go_Root/#go_MazeBoard/#go_BoardContainer/#go_CharacterLayer/#go_Character/#image_CharacterBody")
	self._imageCharacterDirection = gohelper.findChildImage(self.viewGO, "#go_Root/#go_MazeBoard/#go_BoardContainer/#go_CharacterLayer/#go_Character/#image_CharacterDirection")
	self._goCharacterEffect = gohelper.findChild(self.viewGO, "#go_Root/#go_MazeBoard/#go_BoardContainer/#go_CharacterLayer/#go_Character/#go_CharacterEffect")
	self._btnMechanism = gohelper.findChildButtonWithAudio(self.viewGO, "#go_Root/#go_MazeBoard/#btn_Mechanism")
	self._goActiveMechanism = gohelper.findChild(self.viewGO, "#go_Root/#go_MazeBoard/#btn_Mechanism/#go_ActiveMechanism")
	self._goUnactiveMechanism = gohelper.findChild(self.viewGO, "#go_Root/#go_MazeBoard/#btn_Mechanism/#go_UnactiveMechanism")
	self._btnSkill = gohelper.findChildButtonWithAudio(self.viewGO, "#go_Root/#go_MazeBoard/#btn_Skill")
	self._goActiveSkill = gohelper.findChild(self.viewGO, "#go_Root/#go_MazeBoard/#btn_Skill/#go_ActiveSkill")
	self._goUnactiveSkill = gohelper.findChild(self.viewGO, "#go_Root/#go_MazeBoard/#btn_Skill/#go_UnactiveSkill")
	self._btnReset = gohelper.findChildButtonWithAudio(self.viewGO, "#go_Root/#go_topright/#btn_Reset")
	self._goActiveReset = gohelper.findChild(self.viewGO, "#go_Root/#go_topright/#btn_Reset/#go_ActiveReset")
	self._goUnactiveReset = gohelper.findChild(self.viewGO, "#go_Root/#go_topright/#btn_Reset/#go_UnactiveReset")
	self._btnUndo = gohelper.findChildButtonWithAudio(self.viewGO, "#go_Root/#go_topright/#btn_Undo")
	self._goActiveUndo = gohelper.findChild(self.viewGO, "#go_Root/#go_topright/#btn_Undo/#go_ActiveUndo")
	self._goUnactiveUndo = gohelper.findChild(self.viewGO, "#go_Root/#go_topright/#btn_Undo/#go_UnactiveUndo")
	self._goJoystick = gohelper.findChild(self.viewGO, "#go_Root/#go_joyPoint/#go_joystick")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function NgqzGameView:addEvents()
	self._btnMechanism:AddClickListener(self._btnMechanismOnClick, self)
	self._btnSkill:AddClickListener(self._btnSkillOnClick, self)
	self._btnReset:AddClickListener(self._btnResetOnClick, self)
	self._btnUndo:AddClickListener(self._btnUndoOnClick, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnPlayerMoved, self.refreshPlayer, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnBoardChanged, self.refreshBoard, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnMechanismUnlocked, self.refreshLock, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnMonsterDefeated, self.refreshMonster, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnMoveUndone, self.refreshBoard, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnGameReset, self.refreshBoard, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.RefreshTaskProgress, self.refreshTaskProgress, self)
end

function NgqzGameView:removeEvents()
	self._btnMechanism:RemoveClickListener()
	self._btnSkill:RemoveClickListener()
	self._btnReset:RemoveClickListener()
	self._btnUndo:RemoveClickListener()
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnPlayerMoved, self.refreshPlayer, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnBoardChanged, self.refreshBoard, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnMechanismUnlocked, self.refreshLock, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnMonsterDefeated, self.refreshMonster, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnMoveUndone, self.refreshBoard, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnGameReset, self.refreshBoard, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.RefreshTaskProgress, self.refreshTaskProgress, self)
end

function NgqzGameView:_btnMechanismOnClick()
	for _, action in ipairs(self._cachedActions or {}) do
		if action.type == NgqzEnum.AvailableActionType.Pickup then
			NgqzController.instance:onActionClick(action)

			return
		end
	end
end

function NgqzGameView:_btnSkillOnClick()
	for _, action in ipairs(self._cachedActions or {}) do
		if action.type == NgqzEnum.AvailableActionType.Defeat then
			NgqzController.instance:onActionClick(action)

			return
		end
	end
end

function NgqzGameView:_btnResetOnClick()
	if not self._gameMo:canUndo() then
		return
	end

	NgqzController.instance:lockMoveInput(true)
	GameFacade.showMessageBox(MessageBoxIdDefine.DungeonPuzzleResetGame, MsgBoxEnum.BoxType.Yes_No, self._onResetConfirm, self._onNotResetConfirm, nil, self, self)
end

function NgqzGameView:_onResetConfirm()
	self._viewAnimator:Play("reset", nil, nil)
	TaskDispatcher.runDelay(self._reallyResetConfirm, self, 0.333)
	UIBlockHelper.instance:startBlock(self.viewName, 0.333, self.viewName)
end

function NgqzGameView:_reallyResetConfirm()
	NgqzController.instance:lockMoveInput(false)
	NgqzController.instance:reportGameEnd(StatEnum.Result.Reset)
	NgqzModel.instance:resetGame()
end

function NgqzGameView:_onNotResetConfirm()
	NgqzController.instance:lockMoveInput(false)
end

function NgqzGameView:_btnUndoOnClick()
	if not self._gameMo:canUndo() then
		return
	end

	NgqzModel.instance:undoMove()
end

function NgqzGameView:_editableInitView()
	self._viewAnimator = ZProj.ProjAnimatorPlayer.Get(self.viewGO)
end

function NgqzGameView:onOpen()
	self._gameMo = NgqzModel.instance:getGameMo()
	self._gameCo = self._gameMo and self._gameMo.gameCo

	self:refreshBoard()
end

function NgqzGameView:refreshBoard()
	if not self._gameMo then
		return
	end

	self:_refreshLargeCells()
	self:_refreshCharacter()
	self:_refreshActionButtonState()
	self:refreshTaskProgress()
end

function NgqzGameView:refreshPlayer()
	if not self._gameMo then
		return
	end

	self:_refreshActionButtonState()
end

function NgqzGameView:refreshLock()
	if not self._gameMo then
		return
	end

	self:_refreshActionButtonState()
	self:refreshTaskProgress()
end

function NgqzGameView:refreshMonster()
	if not self._gameMo then
		return
	end

	self:_refreshActionButtonState()
	self:refreshTaskProgress()
end

function NgqzGameView:refreshTaskProgress()
	if not self._gameMo then
		return
	end

	local taskIds = NgqzConfig.instance:getTaskIds(self._gameMo.activityId, self._gameMo.gameId) or {}

	gohelper.CreateObjList(self, self._onSubtaskItemCreate, taskIds, self._goSubtaskList, self._goSubtaskItem)

	local isSuccess = self._gameMo.isSuccess
	local isGameOver = self._gameMo.isGameOver

	gohelper.setActive(self._goStateCompleted, isGameOver)
	gohelper.setActive(self._goFinish, isGameOver and isSuccess)
	gohelper.setActive(self._goUnfinish, isGameOver and not isSuccess)

	local taskBgName = "v4a2_ngqz_game_targetbg1"

	if isGameOver then
		taskBgName = isSuccess and "v4a2_ngqz_game_targetbg2" or "v4a2_ngqz_game_targetbg3"
	end

	UISpriteSetMgr.instance:setV4a2NgqzSprite(self._imageTargetBg, taskBgName)

	self._txtTaskTitle.text = self._gameCo and self._gameCo.desc
end

function NgqzGameView:_onSubtaskItemCreate(itemGo, taskId, index)
	local progress = self._gameMo:getTaskProgress(taskId)
	local txt = gohelper.findChildText(itemGo, "#txt_SubtaskText")

	txt.text = progress.displayText

	local goFailEffect = gohelper.findChild(itemGo, "#Fail")

	gohelper.setActive(goFailEffect, progress.state == NgqzEnum.TaskState.Failed)
end

function NgqzGameView:_refreshActionButtonState()
	local gameId = self._gameMo.gameId
	local showMechanism = NgqzConfig.instance:hasElementType(gameId, NgqzEnum.ElementType.Key)
	local showSkill = NgqzConfig.instance:hasElementType(gameId, NgqzEnum.ElementType.Monster)

	gohelper.setActive(self._btnMechanism.gameObject, showMechanism)
	gohelper.setActive(self._btnSkill.gameObject, showSkill)

	if showMechanism or showSkill then
		self._cachedActions = NgqzModel.instance:getAvailableActions()

		local hasKey, hasDefeat = false, false

		for _, action in ipairs(self._cachedActions) do
			if showMechanism and action.type == NgqzEnum.AvailableActionType.Pickup then
				hasKey = true
			elseif showSkill and action.type == NgqzEnum.AvailableActionType.Defeat then
				hasDefeat = true
			end
		end

		gohelper.setActive(self._goActiveMechanism, hasKey)
		gohelper.setActive(self._goUnactiveMechanism, not hasKey)
		gohelper.setActive(self._goActiveSkill, hasDefeat)
		gohelper.setActive(self._goUnactiveSkill, not hasDefeat)

		if not self._hasKey and hasKey or not self._hasDefeat and hasDefeat then
			AudioMgr.instance:trigger(AudioEnum4_2.Ngqz.LightInteract)
		end

		self._hasKey, self._hasDefeat = hasKey, hasDefeat
	end

	local canUndo = self._gameMo:canUndo()

	gohelper.setActive(self._goActiveUndo, canUndo)
	gohelper.setActive(self._goUnactiveUndo, not canUndo)
	gohelper.setActive(self._goActiveReset, canUndo)
	gohelper.setActive(self._goUnactiveReset, not canUndo)
end

function NgqzGameView:_refreshLargeCells()
	gohelper.CreateObjList(self, self._onLargeCellCreate, self._gameMo.blocks, self._goLargeCellLayer, self._goLargeCell, NgqzBoardCell)
end

function NgqzGameView:_onLargeCellCreate(cell, block, index)
	if self._gameMo then
		cell:setUnitData(self._gameMo, block)
	end
end

function NgqzGameView:_refreshCharacter()
	if not self._characterItem then
		gohelper.setActive(self._goCharacter, true)

		self._characterItem = MonoHelper.addNoUpdateLuaComOnceToGo(self._goCharacter, NgqzCharacterItem)
		self._characterData = {
			pos = self._gameMo.playerPos,
			unitId = self._gameMo.playerUnitId
		}
		self._joystickComp = MonoHelper.addLuaComOnceToGo(self._goJoystick, NgqzJoystickComp)

		self._joystickComp:initData(self._gameMo)
	end

	self._characterData.pos = self._gameMo.playerPos

	self._characterItem:setUnitData(self._gameMo, self._characterData)
end

function NgqzGameView:onClose()
	TaskDispatcher.cancelTask(self._reallyResetConfirm, self)
	NgqzController.instance:reInit()
	AudioMgr.instance:trigger(AudioEnum4_2.Ngqz.EndDrag)
	AudioMgr.instance:trigger(AudioEnum4_2.Ngqz.stop_ui_qiutu_skating_loop)
end

function NgqzGameView:onDestroyView()
	return
end

return NgqzGameView
