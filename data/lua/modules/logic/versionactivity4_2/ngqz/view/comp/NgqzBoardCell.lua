-- chunkname: @modules/logic/versionactivity4_2/ngqz/view/comp/NgqzBoardCell.lua

module("modules.logic.versionactivity4_2.ngqz.view.comp.NgqzBoardCell", package.seeall)

local NgqzBoardCell = class("NgqzBoardCell", ListScrollCellExtend)

function NgqzBoardCell:onInitView()
	self._transform = self.viewGO.transform
	self._goLockState = gohelper.findChild(self.viewGO, "#go_StateLocked")
	self._imageLockIcon = gohelper.findChildImage(self.viewGO, "#go_StateLocked/#image_LockIcon")

	gohelper.setActive(self._goLockState, false)
	UISpriteSetMgr.instance:setV4a2NgqzSprite(self._imageLockIcon, "v4a2_ngqz_game_lock3", true)

	self._imageBoardBg = gohelper.findChildImage(self.viewGO, "#image_BoardBg")
	self._tranBoardBg = self._imageBoardBg.transform
	self._goElementRoot = gohelper.findChild(self.viewGO, "#go_ElementRoot")
	self._elementTemplate = gohelper.findChild(self.viewGO, "#go_ElementRoot/#go_ElementItem")
	self._goTrail = gohelper.findChild(self.viewGO, "#go_Trail")

	gohelper.setActive(self._goTrail, false)

	self._dragHelper = UIDragListenerHelper.New()

	self._dragHelper:create(self.viewGO)
	self._dragHelper:registerCallback(UIDragListenerHelper.EventBegin, self._onDragBegin, self)
	self._dragHelper:registerCallback(UIDragListenerHelper.EventDragging, self._onDragging, self)
	self._dragHelper:registerCallback(UIDragListenerHelper.EventEnd, self._onDragEnd, self)

	self._pendingMove = {
		fromX = 0,
		toY = 0,
		fromY = 0,
		toX = 0
	}
	self._btnClick = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_Click")
	self._lockAnimator = ZProj.ProjAnimatorPlayer.Get(self._goLockState)
	self._lockAnim = gohelper.onceAddComponent(self._goLockState, gohelper.Type_Animator)
	self._goSelect = gohelper.findChild(self.viewGO, "#go_selected")

	gohelper.setActive(self._goSelect, false)
end

function NgqzBoardCell:addEvents()
	self:addEventCb(NgqzController.instance, NgqzEvent.OnMechanismUnlocked, self._onLockChanged, self)
	self._btnClick:AddClickListener(self._onClickMove, self)
end

function NgqzBoardCell:removeEvents()
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnMechanismUnlocked, self._onLockChanged, self)
	self._btnClick:RemoveClickListener()
end

function NgqzBoardCell:setUnitData(gameMo, cellData)
	if not cellData then
		return
	end

	if self._moveTweenId then
		GameUtil.onDestroyViewMember_TweenId(self, "_moveTweenId")
		NgqzController.instance:lockMoveInput(false)
	end

	self._cellData = cellData
	self._gameMo = gameMo

	gohelper.setActive(self.viewGO, true)
	self:_refreshPosition()
	self:_refreshLockState()
	self:_refreshSmallCells()
	self:_refreshElements()
end

function NgqzBoardCell:_onLockChanged(lockId)
	if self._cellData and self._cellData.lock == lockId then
		gohelper.setActive(self._goLockState, true)
		UIBlockHelper.instance:startBlock(self.__cname, 0.5, ViewName.NgqzGameView)
		self._lockAnimator:Play("unlock", self._refreshLockState, self)
	end
end

function NgqzBoardCell:_onClickMove()
	if not self._cellData or not self._cellData.pos or not self._gameMo then
		return
	end

	if self._gameMo.isGameOver or NgqzController.instance:isMoveInputLocked() then
		return
	end

	local fromX, fromY = self._cellData.pos.x, self._cellData.pos.y
	local failReason

	for _, direction in ipairs(NgqzEnum.Directions) do
		local dx, dy = NgqzHelper.getDirectionOffset(direction)
		local toX, toY = fromX + dx, fromY + dy
		local canDrag, reason = NgqzActionHelper.canDragCell(self._gameMo, fromX, fromY, toX, toY)

		if canDrag then
			self:_playMoveTween(fromX, fromY, toX, toY)

			return
		end

		failReason = failReason or reason
	end

	NgqzHelper.showRejectToast(failReason)
end

function NgqzBoardCell:_playMoveTween(fromX, fromY, toX, toY)
	NgqzController.instance:lockMoveInput(true, true)
	gohelper.setActive(self._goSelect, true)

	local originX, originY = NgqzHelper.gridToPixelPos(fromX, fromY, self._gameMo.boardSize)
	local startX, startY = recthelper.getAnchor(self._transform)
	local endX, endY = NgqzHelper.gridToPixelPos(toX, toY, self._gameMo.boardSize)

	self._originalAnchorX = originX
	self._originalAnchorY = originY
	self._moveTweenFromX = fromX
	self._moveTweenFromY = fromY
	self._moveTweenToX = toX
	self._moveTweenToY = toY
	self._moveTweenStartX = startX
	self._moveTweenStartY = startY
	self._moveTweenEndX = endX
	self._moveTweenEndY = endY

	local distance = math.sqrt((endX - startX)^2 + (endY - startY)^2)
	local duration = distance / NgqzEnum.CellMoveSpeed

	self._moveTweenId = ZProj.TweenHelper.DOTweenFloat(0, 1, duration, self._onMoveTweenFrame, self._onMoveTweenFinish, self)
end

function NgqzBoardCell:_onMoveTweenFrame(t)
	local x = self._moveTweenStartX + (self._moveTweenEndX - self._moveTweenStartX) * t
	local y = self._moveTweenStartY + (self._moveTweenEndY - self._moveTweenStartY) * t

	self:_applyDragOffset(x - self._originalAnchorX, y - self._originalAnchorY)
end

function NgqzBoardCell:_onMoveTweenFinish()
	self._moveTweenId = nil

	recthelper.setAnchor(self._transform, self._moveTweenEndX, self._moveTweenEndY)

	self._dragOffsetX = 0
	self._dragOffsetY = 0

	gohelper.setActive(self._goTrail, false)
	gohelper.setActive(self._goSelect, false)
	NgqzController.instance:onDragCell(self._moveTweenFromX, self._moveTweenFromY, self._moveTweenToX, self._moveTweenToY)
	NgqzController.instance:lockMoveInput(false)
end

function NgqzBoardCell:_refreshPosition()
	local pos = self._cellData.pos
	local boardSize = self._gameMo.boardSize
	local cellW, cellH = NgqzHelper.getCellPixelSize(boardSize)

	if cellW <= 0 or cellH <= 0 then
		return
	end

	if self._cellW ~= cellW or self._cellH ~= cellH then
		self._cellW = cellW
		self._cellH = cellH

		recthelper.setSize(self._transform, cellW, cellH)
	end

	local x, y = NgqzHelper.gridToPixelPos(pos.x, pos.y, boardSize)

	recthelper.setAnchor(self._transform, x, y)

	self._dragOffsetX = 0
	self._dragOffsetY = 0
end

function NgqzBoardCell:_refreshLockState()
	local cellData = self._cellData
	local hasLock = cellData.lock and cellData.lock ~= 0
	local isUnlocked = hasLock and self._gameMo:isLockUnlocked(cellData.lock)
	local showLock = hasLock and not isUnlocked

	gohelper.setActive(self._goLockState, showLock)
	self._lockAnim:Play(showLock and "locked" or "unlock", 0, 1)
end

function NgqzBoardCell:_refreshSmallCells()
	local blockCo = NgqzConfig.instance:getBlockGroupConfig(self._gameMo.gameId, self._cellData.blockId)
	local resName = blockCo and blockCo.res
	local forward = blockCo and blockCo.forward or 1

	UISpriteSetMgr.instance:setV4a2NgqzSprite(self._imageBoardBg, resName)
	transformhelper.setLocalRotation(self._tranBoardBg, 0, 0, (forward - 1) * 90)
end

function NgqzBoardCell:_refreshElements()
	local scaleX, scaleY = NgqzHelper.getUnitScale(self._gameMo.boardSize)

	transformhelper.setLocalScale(self._goElementRoot.transform, scaleX, scaleY, 1)

	if not self._elementTemplate then
		return
	end

	gohelper.CreateObjList(self, self._onElementCreate, self._cellData.elements, self._goElementRoot, self._elementTemplate, NgqzElementItem)
end

function NgqzBoardCell:_onElementCreate(item, element, index)
	item:setUnitData(self._gameMo, element, self._cellData)
end

function NgqzBoardCell:_onDragBegin()
	NgqzController.instance:lockMoveInput(true, true)

	self._originalAnchorX, self._originalAnchorY = recthelper.getAnchor(self._transform)
	self._hasPendingMove = false

	gohelper.setActive(self._goTrail, true)
end

function NgqzBoardCell:_onDragging()
	if not self._cellData or not self._cellData.pos then
		return
	end

	local t = self._dragHelper:dragInfo()

	if not t.screenPos_st or not t.screenPos then
		return
	end

	local dx = t.screenPos.x - t.screenPos_st.x
	local dy = t.screenPos.y - t.screenPos_st.y

	if dx == 0 and dy == 0 then
		return
	end

	local dirX, dirY = 0, 0

	if math.abs(dx) > math.abs(dy) then
		dirX = dx > 0 and 1 or -1
	else
		dirY = dy > 0 and -1 or 1
	end

	local fromX, fromY = self._cellData.pos.x, self._cellData.pos.y
	local toX, toY = fromX + dirX, fromY + dirY
	local canDrag, failReason = NgqzActionHelper.canDragCell(self._gameMo, fromX, fromY, toX, toY)

	if not canDrag then
		self:_applyDragOffset(0, 0)

		self._hasPendingMove = false

		NgqzHelper.showRejectToast(failReason)

		return
	end

	local emptyX, emptyY = NgqzHelper.gridToPixelPos(toX, toY, self._gameMo.boardSize)
	local offsetX, offsetY = 0, 0

	if dirX ~= 0 then
		local minX = math.min(0, emptyX - self._originalAnchorX)
		local maxX = math.max(0, emptyX - self._originalAnchorX)

		offsetX = math.max(math.min(dx, maxX), minX)
	else
		local minY = math.min(0, emptyY - self._originalAnchorY)
		local maxY = math.max(0, emptyY - self._originalAnchorY)

		offsetY = math.max(math.min(dy, maxY), minY)
	end

	if not self._hasPendingMove then
		AudioMgr.instance:trigger(AudioEnum4_2.Ngqz.BeginDrag)
	end

	self:_applyDragOffset(offsetX, offsetY)

	self._pendingMove.fromX = fromX
	self._pendingMove.fromY = fromY
	self._pendingMove.toX = toX
	self._pendingMove.toY = toY
	self._hasPendingMove = true

	gohelper.setActive(self._goSelect, true)
end

function NgqzBoardCell:_applyDragOffset(offsetX, offsetY)
	self._dragOffsetX = offsetX
	self._dragOffsetY = offsetY

	recthelper.setAnchor(self._transform, self._originalAnchorX + offsetX, self._originalAnchorY + offsetY)
	NgqzController.instance:dispatchEvent(NgqzEvent.OnCellDragged, self._cellData.pos.x, self._cellData.pos.y, offsetX, offsetY)
end

function NgqzBoardCell:_onDragEnd()
	gohelper.setActive(self._goTrail, false)
	gohelper.setActive(self._goSelect, false)
	NgqzController.instance:lockMoveInput(false)
	AudioMgr.instance:trigger(AudioEnum4_2.Ngqz.EndDrag)

	if self._hasPendingMove then
		self._hasPendingMove = false

		self:_playMoveTween(self._pendingMove.fromX, self._pendingMove.fromY, self._pendingMove.toX, self._pendingMove.toY)
	end
end

function NgqzBoardCell:onDestroyView()
	if self._moveTweenId then
		GameUtil.onDestroyViewMember_TweenId(self, "_moveTweenId")
		NgqzController.instance:lockMoveInput(false)
	end

	if self._dragHelper then
		self._dragHelper:release()

		self._dragHelper = nil
	end
end

return NgqzBoardCell
