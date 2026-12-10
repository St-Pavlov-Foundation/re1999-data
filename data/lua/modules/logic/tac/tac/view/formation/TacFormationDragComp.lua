-- chunkname: @modules/logic/tac/tac/view/formation/TacFormationDragComp.lua

module("modules.logic.tac.tac.view.formation.TacFormationDragComp", package.seeall)

local TacFormationDragComp = class("TacFormationDragComp", LuaCompBase)

function TacFormationDragComp:init(viewGO)
	self._viewGO = viewGO
	self._actors = nil
	self._actorStates = nil
	self._dragStartX = nil
	self._dragStartZ = nil
	self._dropWorldPosition = Vector3.New()
	self._dragPos = Vector2.New()

	gohelper.setActive(viewGO, false)
end

function TacFormationDragComp:onOpen(world, formation)
	self._world = world
	self._formation = formation
end

function TacFormationDragComp:onClose()
	self:cancelDrag()
	self:hide()

	self._world = nil
	self._formation = nil
end

function TacFormationDragComp:show(chess, screenPosition, actors)
	self._chess = chess
	self._actors = actors or chess.actors
	self._actorStates = {}

	for _, actor in ipairs(self._actors) do
		local data = actor.data

		table.insert(self._actorStates, {
			x = data.x,
			y = data.y,
			z = data.z,
			visible = data.visible
		})
	end

	local x, _, z = self._world.battleWorld.projection:screenToWorldPos(screenPosition)

	self._dragStartX, self._dragStartZ = x, z

	self._world.battleWorld.formationBoard:setGridHighlights(self._formation:getAvailableGridIds(chess))
end

function TacFormationDragComp:isDragging()
	return self._actors ~= nil
end

function TacFormationDragComp:beginDrag(chess, sourceGO, pointerEventData, startPosition, owner, onComplete, onCleanup, context)
	if self:isDragging() then
		logError(string.format("[TAC拖拽] 重复发起拖拽。curUid=%s, newUid=%s", tostring(self._chess and self._chess.uid), tostring(chess and chess.uid)))

		return
	end

	pointerEventData.eligibleForClick = false

	local pointerId = pointerEventData.pointerId

	self._dragSourceGO = sourceGO
	self._dragPointerId = pointerId
	self._dragByGamepad = pointerId == 0 and GamepadController.instance:isOpen() and GamepadController.instance:isDownA()
	self._dragStartFrame = Time.frameCount
	self._dragOwner = owner
	self._dragOnComplete = onComplete
	self._dragOnCleanup = onCleanup
	self._dragContext = context

	self:show(chess, startPosition)

	local curPos = pointerEventData.position

	self._dragPos:Set(curPos.x, curPos.y)
	self:move(self._dragPos)
	LateUpdateBeat:Add(self._onDragTick, self)
end

function TacFormationDragComp:cancelDrag(owner)
	if not self:isDragging() or owner ~= nil and self._dragOwner ~= owner then
		return
	end

	self:_endDrag()
end

function TacFormationDragComp:_onDragTick()
	if gohelper.isNil(self._dragSourceGO) or not self._dragSourceGO.activeInHierarchy then
		self:_cancelWithLog("拖拽源已失活或销毁")

		return
	end

	if self._dragByGamepad then
		if not GamepadController.instance:isOpen() then
			self:cancelDrag()

			return
		end

		local pos = GamepadController.instance:getScreenPos()

		if GamepadController.instance:isDownA() then
			self:_moveTo(pos.x, pos.y)
		else
			self:_finishDrag(pos.x, pos.y)
		end

		return
	end

	if not UnityEngine.Application.isFocused then
		self:cancelDrag()

		return
	end

	local input = UnityEngine.Input
	local pointerId = self._dragPointerId

	if pointerId < 0 then
		local button = -pointerId - 1
		local isHeld = input.GetMouseButton(button)
		local isUp = input.GetMouseButtonUp(button)
		local isOtherFrame = Time.frameCount ~= self._dragStartFrame

		if isOtherFrame and input.GetMouseButtonDown(button) then
			self:cancelDrag()

			return
		end

		local pos = input.mousePosition

		if isHeld then
			if isOtherFrame and isUp then
				self:_cancelWithLog("鼠标同帧异常按下并抬起")

				return
			end

			self:_moveTo(pos.x, pos.y)
		elseif isUp then
			self:_finishDrag(pos.x, pos.y)
		elseif pos.x < 0 or pos.x > UnityEngine.Screen.width or pos.y < 0 or pos.y > UnityEngine.Screen.height then
			self:cancelDrag()
		else
			self:_cancelWithLog(string.format("窗口内聚焦状态丢失抬起, pos=(%.0f,%.0f), dt=%.3f", pos.x, pos.y, Time.unscaledDeltaTime))
		end

		return
	end

	local touchPhase = UnityEngine.TouchPhase

	for index = 0, input.touchCount - 1 do
		local touch = input.GetTouch(index)

		if touch.fingerId == pointerId then
			local phase, pos = touch.phase, touch.position

			if phase == touchPhase.Ended then
				self:_finishDrag(pos.x, pos.y)
			elseif phase == touchPhase.Canceled or phase == touchPhase.Began and Time.frameCount ~= self._dragStartFrame then
				self:cancelDrag()
			else
				self:_moveTo(pos.x, pos.y)
			end

			return
		end
	end

	self:_cancelWithLog(string.format("触点丢失, touchCount=%d, dt=%.3f", input.touchCount, Time.unscaledDeltaTime))
end

function TacFormationDragComp:_moveTo(x, y)
	if x ~= self._dragPos.x or y ~= self._dragPos.y then
		self._dragPos:Set(x, y)
		self:move(self._dragPos)
	end

	self:_onDragFrameUpdate()
end

function TacFormationDragComp:_onDragFrameUpdate()
	return
end

function TacFormationDragComp:_finishDrag(x, y)
	if x ~= self._dragPos.x or y ~= self._dragPos.y then
		self._dragPos:Set(x, y)
		self:move(self._dragPos)
	end

	local dropPosition = self:getDropScreenPosition()
	local chess, owner, onComplete, context = self._chess, self._dragOwner, self._dragOnComplete, self._dragContext

	self:_endDrag()

	if onComplete then
		onComplete(owner, chess, dropPosition, self._dragPos, context)
	end
end

function TacFormationDragComp:_endDrag()
	local owner, onCleanup, context = self._dragOwner, self._dragOnCleanup, self._dragContext

	LateUpdateBeat:Remove(self._onDragTick, self)

	self._dragSourceGO = nil
	self._dragPointerId = nil
	self._dragByGamepad = nil
	self._dragStartFrame = nil
	self._dragOwner = nil
	self._dragOnComplete = nil
	self._dragOnCleanup = nil
	self._dragContext = nil

	self:hide()

	if onCleanup then
		onCleanup(owner, context)
	end
end

function TacFormationDragComp:_cancelWithLog(reason)
	local message = string.format("[TAC拖拽保底恢复] %s。uid=%s, chessId=%s, source=%s, pointerId=%s", reason, tostring(self._chess and self._chess.uid), tostring(self._chess and self._chess.chessId), tostring(self._dragSourceGO), tostring(self._dragPointerId))

	self:_endDrag()
	logError(message)
end

function TacFormationDragComp:move(screenPosition)
	local x, _, z = self._world.battleWorld.projection:screenToWorldPos(screenPosition)

	for index, actor in ipairs(self._actors) do
		local state = self._actorStates[index]

		actor.data:setPosition(state.x + x - self._dragStartX, state.y, state.z + z - self._dragStartZ)
	end

	self:_updateGridSelection(screenPosition)
end

function TacFormationDragComp:_updateGridSelection(screenPosition)
	local gridIds = self._formation:getPlacementGridIds(self._chess, self:getDropScreenPosition())

	self._world.battleWorld.formationBoard:setGridSelection(gridIds)
end

function TacFormationDragComp:hide()
	if not self._actors then
		return
	end

	local battleWorld = self._world.battleWorld

	if not battleWorld.isDispose then
		for index, actor in ipairs(self._actors) do
			local state = self._actorStates[index]

			actor.data:setPosition(state.x, state.y, state.z)
			actor.data:setVisible(state.visible)
			actor.gameObject:tickPresentation()
		end

		battleWorld.formationBoard:setGridHighlights()
	end

	self._actors = nil
	self._chess = nil
	self._actorStates = nil
	self._dragStartX = nil
	self._dragStartZ = nil

	gohelper.setActive(self._viewGO, false)
end

function TacFormationDragComp:getDropScreenPosition()
	local data = self._actors[1].data
	local x, y, z = data:getPosition()
	local offset = data.chessData.groupOffset

	self._dropWorldPosition:Set(x - offset.x, y - offset.y, z - offset.z)

	return CameraMgr.instance:getMainCamera():WorldToScreenPoint(self._dropWorldPosition)
end

function TacFormationDragComp:_getActorScreenBounds(actors)
	local camera = CameraMgr.instance:getMainCamera()
	local left, bottom = math.huge, math.huge
	local right, top = -math.huge, -math.huge

	for _, actor in ipairs(actors) do
		local gameObject = actor.gameObject
		local minX, minY, maxX, maxY = gameObject:getSpriteLocalRect()
		local spriteTransform = gameObject:getSpriteTransform()

		for corner = 1, 4 do
			local x = corner <= 2 and minX or maxX
			local y = corner % 2 == 1 and minY or maxY

			x = actor.data.flipX and -x or x

			local position = spriteTransform:TransformPoint(x, y, 0)
			local screenPosition = camera:WorldToScreenPoint(position)

			left = math.min(left, screenPosition.x)
			bottom = math.min(bottom, screenPosition.y)
			right = math.max(right, screenPosition.x)
			top = math.max(top, screenPosition.y)
		end
	end

	return left, bottom, right, top
end

return TacFormationDragComp
