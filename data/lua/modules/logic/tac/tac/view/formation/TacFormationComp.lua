-- chunkname: @modules/logic/tac/tac/view/formation/TacFormationComp.lua

module("modules.logic.tac.tac.view.formation.TacFormationComp", package.seeall)

local TacFormationComp = class("TacFormationComp", LuaCompBase)

function TacFormationComp:ctor(param)
	self._dragComp = param.dragComp
	self._dragEnabled = true
end

function TacFormationComp:init(viewGO)
	self._viewGO = viewGO
	self._click = gohelper.getClick(viewGO)
	self._dragListener = SLFramework.UGUI.UIDragListener.Get(viewGO)
end

function TacFormationComp:addEventListeners()
	self:addClickCb(self._click, self._onClickChess, self)
	self._dragListener:AddDragBeginListener(self._onBeginDrag, self)
end

function TacFormationComp:removeEventListeners()
	self:_stopDrag()
	self._dragListener:RemoveDragBeginListener()
end

function TacFormationComp:onOpen(world, formation)
	self._world = world
	self._formation = formation
end

function TacFormationComp:onDisable()
	self:_stopDrag()
end

function TacFormationComp:onClose()
	self:_stopDrag()

	self._world = nil
	self._formation = nil
end

function TacFormationComp:setDragEnabled(enabled)
	self._dragEnabled = enabled

	if not enabled then
		self:_stopDrag()
	end
end

function TacFormationComp:_getPlayerActors()
	return self._world.battleWorld:getCamp(TacBattleAssetEnum.CampId.Player).previewActors
end

function TacFormationComp:_getActorAtPosition(position)
	local battleWorld = self._world.battleWorld
	local playerActors = self:_getPlayerActors()
	local enemyActors = battleWorld:getCamp(TacBattleAssetEnum.CampId.Enemy).previewActors
	local actor = battleWorld.formationBoard:getActorAtPosition(position, {
		playerActors,
		enemyActors
	})

	if actor then
		return actor
	end

	local gridId, campId = battleWorld.formationBoard:screenToGridId(position)

	if not gridId then
		return
	end

	for _, target in ipairs(campId == TacBattleAssetEnum.CampId.Player and playerActors or enemyActors) do
		if tabletool.indexOf(target.data.chessData.gridIds, gridId) then
			return target
		end
	end
end

function TacFormationComp:_onClickChess(_, position)
	if self._dragComp:isDragging() then
		return
	end

	local actor = self:_getActorAtPosition(position)

	if actor then
		local debugger = package.loaded["modules.logic.tac.debug.TacBattleDebug"]

		if type(debugger) == "table" and type(debugger.select) == "function" then
			pcall(debugger.select, self._world, actor)
		end

		ViewMgr.instance:openView(ViewName.TacActorCardView, {
			showAttributeSources = true,
			actor = actor,
			flipX = actor.data.flipX,
			chessType = actor.data.chessType,
			level = actor.data.level,
			loader = self._world.resMgr.resLoader
		})
	end
end

function TacFormationComp:_onBeginDrag(_, pointerEventData)
	if not self._dragEnabled or self._dragComp:isDragging() then
		return
	end

	pointerEventData.eligibleForClick = false

	local actor = self:_getActorAtPosition(pointerEventData.pressPosition)

	if not actor or actor.data.campId ~= TacBattleAssetEnum.CampId.Player then
		return
	end

	local chess = self._formation:getChessAtGrid(actor.data.chessData.gridIds[1])

	self._dragComp:beginDrag(chess, self._viewGO, pointerEventData, pointerEventData.pressPosition, self, self._onDragComplete)
end

function TacFormationComp:_onDragComplete(chess, dropPosition, screenPosition)
	self:_dropChess(chess, dropPosition, screenPosition)
end

function TacFormationComp:_dropChess(chess, position)
	local gridIds, targetChess = self._formation:getPlacementGridIds(chess, position)

	if gridIds then
		self:_placeChess(chess, gridIds, targetChess)
	end
end

function TacFormationComp:_placeChess(chess, gridIds, targetChess)
	if targetChess then
		self._formation:swapChess(chess, targetChess)
	else
		self._formation:moveChess(chess, gridIds)
	end
end

function TacFormationComp:_stopDrag()
	self._dragComp:cancelDrag(self)
end

return TacFormationComp
