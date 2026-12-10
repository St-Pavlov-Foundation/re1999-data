-- chunkname: @modules/logic/tac/pve/view/formation/TacPveDragComp.lua

module("modules.logic.tac.pve.view.formation.TacPveDragComp", package.seeall)

local TacPveDragComp = class("TacPveDragComp", TacFormationDragComp)

function TacPveDragComp:ctor(param)
	self._mergeRoot = param.mergeRoot
end

function TacPveDragComp:init(viewGO)
	TacPveDragComp.super.init(self, viewGO)

	self._actorGroupComp = MonoHelper.addNoUpdateLuaComOnceToGo(gohelper.findChild(viewGO, "tac_actorgroupitem"), TacOuterActorGroupItemComp)
	self._showUI = nil
	self._uiCenter = Vector2.New()
	self._recruitStartPosition = Vector2.New()
	self._mergeArrowScreenPos = Vector2.New()
	self._hasMergeTarget = false
	self._mergeTemplate = gohelper.findChild(self._mergeRoot, "#image_Merge")

	gohelper.setActive(self._mergeTemplate, false)

	self._dragMergeArrow = gohelper.clone(self._mergeTemplate, self._mergeRoot, "dragMerge").transform
	self._mergeArrows = {}
	self._mergeCount = 0
end

function TacPveDragComp:onOpen(world, formation, bottomComp)
	TacPveDragComp.super.onOpen(self, world, formation)

	self._bottomComp = bottomComp
end

function TacPveDragComp:_onDragFrameUpdate()
	if self._hasMergeTarget and self._dragMergeArrow.gameObject.activeSelf then
		self:_updateMergeArrow(self._dragMergeArrow, self._actors)
	end
end

function TacPveDragComp:onClose()
	TacPveDragComp.super.onClose(self)

	self._bottomComp = nil
end

function TacPveDragComp:show(chess, screenPosition)
	local fromRecruit = #chess.gridIds == 0
	local actorSystem = self._world.actorSystem
	local actors = actorSystem:getChessActors(chess)

	if fromRecruit then
		local x, y, z = self._world.battleWorld.projection:screenToWorldPos(screenPosition)

		actorSystem:setChessGroupPosition(chess.uid, x, y, z)
	end

	self._actorGroupComp:initItem({
		id = chess.chessId,
		level = chess.level
	}, true, self._world.resMgr.resLoader)
	self._actorGroupComp:setLimitHeight(TacEnum.ActorHeight.FightDrag)

	local left, bottom, right, top = self._actorGroupComp:getBounds(self._viewGO.transform)

	self._uiCenter:Set((left + right) * 0.5, (bottom + top) * 0.5)
	self._bottomComp:setSellChess(chess)
	self:_showMergeArrows(chess)

	local hasSlotTarget = self._bottomComp:showMergeTargets(chess)

	self._hasMergeTarget = hasSlotTarget or self._mergeCount > 0

	self._actorGroupComp:setMergeVisible(self._hasMergeTarget)

	local startPosition = screenPosition

	if fromRecruit then
		left, bottom, right, top = self:_getActorScreenBounds(actors)

		self._recruitStartPosition:Set((left + right) * 0.5, (bottom + top) * 0.5)

		startPosition = self._recruitStartPosition
	end

	TacPveDragComp.super.show(self, chess, startPosition, actors)
end

function TacPveDragComp:move(screenPosition)
	TacPveDragComp.super.move(self, screenPosition)

	local showUI = self._bottomComp:isDragUIPosition(screenPosition)

	self:_setDragUIVisible(showUI)

	if showUI then
		local transform = self._viewGO.transform
		local position = recthelper.screenPosToAnchorPos(screenPosition, transform.parent)

		recthelper.setAnchor(transform, position.x - self._uiCenter.x, position.y - self._uiCenter.y)
	end
end

function TacPveDragComp:_updateGridSelection(screenPosition)
	if self._bottomComp:isDragUIPosition(screenPosition) or self._bottomComp:isSellPosition(screenPosition) then
		self._world.battleWorld.formationBoard:setGridSelection()
	else
		TacPveDragComp.super._updateGridSelection(self, screenPosition)
	end
end

function TacPveDragComp:hide()
	if not self._actors then
		return
	end

	self._bottomComp:setSellChess(nil)
	self._bottomComp:showMergeTargets(nil)

	for index = 1, self._mergeCount do
		gohelper.setActive(self._mergeArrows[index].gameObject, false)
	end

	self._mergeCount = 0

	self._actorGroupComp:setMergeVisible(false)
	gohelper.setActive(self._dragMergeArrow.gameObject, false)

	local deployed = #self._actors[1].data.chessData.gridIds > 0

	for _, state in ipairs(self._actorStates) do
		state.visible = deployed and self._world.actorSystem.formationVisible
	end

	TacPveDragComp.super.hide(self)

	self._showUI = nil
	self._hasMergeTarget = false
end

function TacPveDragComp:_setDragUIVisible(showUI)
	if self._showUI == showUI then
		return
	end

	self._showUI = showUI

	for _, actor in ipairs(self._actors) do
		actor.data:setVisible(not showUI)
		actor.gameObject:tickPresentation()
	end

	gohelper.setActive(self._viewGO, showUI)
	gohelper.setActive(self._dragMergeArrow.gameObject, self._hasMergeTarget and not showUI)
end

function TacPveDragComp:_showMergeArrows(chess)
	local formation = self._formation

	for _, target in ipairs(formation.deployedChess) do
		if formation:canMergeChess(chess, target) then
			self._mergeCount = self._mergeCount + 1

			if self._mergeCount > #self._mergeArrows then
				table.insert(self._mergeArrows, gohelper.clone(self._mergeTemplate, self._mergeRoot).transform)
			end

			local arrow = self._mergeArrows[self._mergeCount]

			self:_updateMergeArrow(arrow, self._world.actorSystem:getChessActors(target))
			gohelper.setActive(arrow.gameObject, true)
		end
	end
end

function TacPveDragComp:_updateMergeArrow(arrow, actors)
	local _, _, right, top = self:_getActorScreenBounds(actors)

	self._mergeArrowScreenPos:Set(right, top)

	local x, y = recthelper.screenPosToAnchorPos2(self._mergeArrowScreenPos, self._mergeRoot.transform)
	local rect = arrow.rect
	local offset = TacEnum.MergeArrowOffset

	recthelper.setAnchor(arrow, x - rect.xMin + offset.x, y - rect.yMax + offset.y)
end

return TacPveDragComp
