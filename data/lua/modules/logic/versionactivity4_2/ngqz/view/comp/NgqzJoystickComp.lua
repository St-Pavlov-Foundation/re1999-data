-- chunkname: @modules/logic/versionactivity4_2/ngqz/view/comp/NgqzJoystickComp.lua

module("modules.logic.versionactivity4_2.ngqz.view.comp.NgqzJoystickComp", package.seeall)

local NgqzJoystickComp = class("NgqzJoystickComp", LuaCompBase)

function NgqzJoystickComp:init(go)
	self.go = go
	self._pressDirection = nil
	self._lightDirection = nil
	self._btnDict = self:getUserDataTb_()
	self._btnDict[NgqzEnum.Direction.Up] = gohelper.findChildClickWithDefaultAudio(self.go, "#go_background/btn_up")
	self._btnDict[NgqzEnum.Direction.Down] = gohelper.findChildClickWithDefaultAudio(self.go, "#go_background/btn_down")
	self._btnDict[NgqzEnum.Direction.Left] = gohelper.findChildClickWithDefaultAudio(self.go, "#go_background/btn_left")
	self._btnDict[NgqzEnum.Direction.Right] = gohelper.findChildClickWithDefaultAudio(self.go, "#go_background/btn_right")
	self._selectGoTab = self:getUserDataTb_()
	self._selectGoTab[NgqzEnum.Direction.Up] = gohelper.findChild(self.go, "#go_background/btn_up/go_select")
	self._selectGoTab[NgqzEnum.Direction.Down] = gohelper.findChild(self.go, "#go_background/btn_down/go_select")
	self._selectGoTab[NgqzEnum.Direction.Left] = gohelper.findChild(self.go, "#go_background/btn_left/go_select")
	self._selectGoTab[NgqzEnum.Direction.Right] = gohelper.findChild(self.go, "#go_background/btn_right/go_select")
	self._unselectGoTab = self:getUserDataTb_()
	self._unselectGoTab[NgqzEnum.Direction.Up] = gohelper.findChild(self.go, "#go_background/btn_up/go_unselect")
	self._unselectGoTab[NgqzEnum.Direction.Down] = gohelper.findChild(self.go, "#go_background/btn_down/go_unselect")
	self._unselectGoTab[NgqzEnum.Direction.Left] = gohelper.findChild(self.go, "#go_background/btn_left/go_unselect")
	self._unselectGoTab[NgqzEnum.Direction.Right] = gohelper.findChild(self.go, "#go_background/btn_right/go_unselect")

	for _, direction in ipairs(NgqzEnum.Directions) do
		gohelper.setActive(self._selectGoTab[direction], false)
		gohelper.setActive(self._unselectGoTab[direction], true)
	end
end

function NgqzJoystickComp:initData(gameMo)
	self._gameMo = gameMo
	self._currentDirection = nil
	self._isMoving = false
	self._nextDirection = nil
	self._stepCarry = 0

	local boardSize = gameMo.boardSize
	local pos = gameMo.playerPos
	local px, py = NgqzHelper.smallCellToPixelPos(pos.x, pos.y, boardSize)

	self._smoothX = px
	self._smoothY = py
end

function NgqzJoystickComp:addEventListeners()
	for direction, btn in pairs(self._btnDict) do
		btn:AddClickDownListener(self._onArrowDown, self, direction)
		btn:AddClickUpListener(self._onArrowUp, self, direction)
	end

	self:addEventCb(NgqzController.instance, NgqzEvent.OnGameReset, self.resetData, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnMoveUndone, self.resetData, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnBoardChanged, self.resetData, self)
end

function NgqzJoystickComp:removeEventListeners()
	for _, btn in pairs(self._btnDict) do
		btn:RemoveClickDownListener()
		btn:RemoveClickUpListener()
	end

	self:removeEventCb(NgqzController.instance, NgqzEvent.OnGameReset, self.resetData, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnMoveUndone, self.resetData, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnBoardChanged, self.resetData, self)
end

function NgqzJoystickComp:_onArrowDown(direction)
	self._pressDirection = direction
end

function NgqzJoystickComp:_onArrowUp(direction)
	if self._pressDirection ~= direction then
		return
	end

	self._pressDirection = nil
end

function NgqzJoystickComp:getInput()
	local direction = self._pressDirection

	if direction == NgqzEnum.Direction.Up then
		return 0, 1
	elseif direction == NgqzEnum.Direction.Down then
		return 0, -1
	elseif direction == NgqzEnum.Direction.Left then
		return -1, 0
	elseif direction == NgqzEnum.Direction.Right then
		return 1, 0
	end

	return UnityEngine.Input.GetAxisRaw("Horizontal"), UnityEngine.Input.GetAxisRaw("Vertical")
end

function NgqzJoystickComp:_getPressedDirection()
	if self._pressDirection then
		return self._pressDirection
	end

	local inputX = UnityEngine.Input.GetAxisRaw("Horizontal")
	local inputY = UnityEngine.Input.GetAxisRaw("Vertical")
	local primaryDir = self:_getInputDirections(inputX, inputY)

	return primaryDir
end

function NgqzJoystickComp:_refreshArrowLight(direction)
	if self._lightDirection == direction then
		return
	end

	self._lightDirection = direction

	for dir, goSelect in pairs(self._selectGoTab) do
		gohelper.setActive(goSelect, dir == direction)
		gohelper.setActive(self._unselectGoTab[dir], dir ~= direction)
	end
end

function NgqzJoystickComp:onUpdate()
	local direction = self:_getPressedDirection()

	self:_refreshArrowLight(direction)

	if not self._gameMo or self._gameMo.isGameOver or NgqzController.instance:isMoveInputLocked() or GuideController.instance:isAnyGuideRunning() then
		self._stepCarry = 0

		self:_setMoving(false)

		return
	end

	if not self._targetCellX and not self:_tryStartMove() then
		self._stepCarry = 0

		self:_setMoving(false)

		return
	end

	self:_updateMove()
	self:_setMoving(self._targetCellX ~= nil or direction ~= nil)
end

function NgqzJoystickComp:_updateMove()
	local cellW, cellH = NgqzHelper.getCellPixelSize(self._gameMo.boardSize)
	local smallPx = cellH

	if self._currentDirection == NgqzEnum.Direction.Left or self._currentDirection == NgqzEnum.Direction.Right then
		smallPx = cellW
	end

	local speed = smallPx / NgqzEnum.SmallGridSize / NgqzEnum.CharacterMoveDuration
	local targetPx, targetPy = NgqzHelper.smallCellToPixelPos(self._targetCellX, self._targetCellY, self._gameMo.boardSize)
	local dx = targetPx - self._smoothX
	local dy = targetPy - self._smoothY
	local dist = math.sqrt(dx * dx + dy * dy)
	local step = self._stepCarry + speed * UnityEngine.Time.deltaTime

	self._stepCarry = 0

	if step < dist then
		self._smoothX = self._smoothX + dx / dist * step
		self._smoothY = self._smoothY + dy / dist * step

		self:_dispatchPixelPos()

		return
	end

	self._smoothX = targetPx
	self._smoothY = targetPy
	self._stepCarry = step - dist
	self._targetCellX = nil
	self._targetCellY = nil

	NgqzController.instance:onMoveInput(self._currentDirection)
	self:_dispatchPixelPos()
	self:_tryStartQueuedMove()
end

function NgqzJoystickComp:_tryStartMove()
	local inputX, inputY = self:getInput()
	local primaryDir, secondaryDir = self:_getInputDirections(inputX, inputY)

	if not primaryDir then
		return false
	end

	local firstDir, secondDir, failReason = self:_findMoveOrder(primaryDir, secondaryDir)

	if not firstDir then
		NgqzHelper.showRejectToast(failReason)

		return false
	end

	self._nextDirection = secondDir

	self:_startMove(firstDir)

	return true
end

function NgqzJoystickComp:_findMoveOrder(primaryDir, secondaryDir)
	local px, py = self._gameMo.playerPos.x, self._gameMo.playerPos.y
	local canPrimary, primaryFailReason = NgqzActionHelper.canMoveFrom(self._gameMo, px, py, primaryDir)

	if not secondaryDir then
		if canPrimary then
			return primaryDir, nil
		end

		return nil, nil, primaryFailReason
	end

	local canSecondary, secondaryFailReason = NgqzActionHelper.canMoveFrom(self._gameMo, px, py, secondaryDir)

	if canPrimary and self:_canMoveAfterStep(px, py, primaryDir, secondaryDir) then
		return primaryDir, secondaryDir
	end

	if canSecondary and self:_canMoveAfterStep(px, py, secondaryDir, primaryDir) then
		return secondaryDir, primaryDir
	end

	if canPrimary then
		return primaryDir, nil
	end

	if canSecondary then
		return secondaryDir, nil
	end

	return nil, nil, primaryFailReason or secondaryFailReason
end

function NgqzJoystickComp:_canMoveAfterStep(fromX, fromY, firstDir, secondDir)
	local dx, dy = NgqzHelper.getDirectionOffset(firstDir)

	return NgqzActionHelper.canMoveFrom(self._gameMo, fromX + dx, fromY + dy, secondDir)
end

function NgqzJoystickComp:_tryStartQueuedMove()
	local direction = self._nextDirection

	self._nextDirection = nil

	if not direction then
		return
	end

	if self._gameMo.isGameOver or NgqzController.instance:isMoveInputLocked() then
		return
	end

	if NgqzActionHelper.canMove(self._gameMo, direction) then
		self:_startMove(direction)
	end
end

function NgqzJoystickComp:_getInputDirections(inputX, inputY)
	local deadZone = NgqzEnum.JoystickDeadZone
	local dirX, dirY

	if deadZone <= math.abs(inputX) then
		dirX = inputX > 0 and NgqzEnum.Direction.Right or NgqzEnum.Direction.Left
	end

	if deadZone <= math.abs(inputY) then
		dirY = inputY > 0 and NgqzEnum.Direction.Up or NgqzEnum.Direction.Down
	end

	if not dirX then
		return dirY, nil
	end

	if not dirY then
		return dirX, nil
	end

	if math.abs(inputX) > math.abs(inputY) then
		return dirX, dirY
	end

	return dirY, dirX
end

function NgqzJoystickComp:_startMove(direction)
	self._currentDirection = direction

	local dirDx, dirDy = NgqzHelper.getDirectionOffset(direction)
	local playerPos = self._gameMo.playerPos

	self._targetCellX = playerPos.x + dirDx
	self._targetCellY = playerPos.y + dirDy
end

function NgqzJoystickComp:_dispatchPixelPos()
	NgqzController.instance:dispatchEvent(NgqzEvent.OnCharacterPixelPos, self._smoothX, self._smoothY)
end

function NgqzJoystickComp:resetData()
	if not self._gameMo then
		return
	end

	local pos = self._gameMo.playerPos
	local px, py = NgqzHelper.smallCellToPixelPos(pos.x, pos.y, self._gameMo.boardSize)

	self._smoothX = px
	self._smoothY = py
	self._currentDirection = nil
	self._nextDirection = nil
	self._stepCarry = 0
	self._targetCellX = nil
	self._targetCellY = nil

	self:_dispatchPixelPos()
	self:_setMoving(false)
end

function NgqzJoystickComp:_setMoving(moving)
	if self._isMoving == moving then
		return
	end

	self._isMoving = moving

	local audioId = moving and AudioEnum4_2.Ngqz.play_ui_qiutu_skating_loop or AudioEnum4_2.Ngqz.stop_ui_qiutu_skating_loop

	AudioMgr.instance:trigger(audioId)
	NgqzController.instance:dispatchEvent(NgqzEvent.OnCharacterMoveState, moving)
end

return NgqzJoystickComp
