-- chunkname: @modules/logic/tac/pve/view/bottom/TacPveRecruitItem.lua

module("modules.logic.tac.pve.view.bottom.TacPveRecruitItem", package.seeall)

local TacPveRecruitItem = class("TacPveRecruitItem", SimpleListItem)

function TacPveRecruitItem:onInit(viewGO)
	self.actorGroupGO = gohelper.findChild(viewGO, "posOffset/tac_actorgroupitem")
	self._mergeBounds = gohelper.findChild(viewGO, "bg").transform
	self._actorGroupComp = MonoHelper.addNoUpdateLuaComOnceToGo(self.actorGroupGO, TacOuterActorGroupItemComp)
	self.empty = gohelper.findChild(viewGO, "empty")
end

function TacPveRecruitItem:onAddListeners()
	local owner = self.cellParam

	self._dragListener = SLFramework.UGUI.UIDragListener.Get(self.viewGO)

	self._dragListener:AddDragBeginListener(owner.onBeginDrag, owner, self)
end

function TacPveRecruitItem:onRemoveListeners()
	self._dragListener:RemoveDragBeginListener()
end

function TacPveRecruitItem:onItemShow(data)
	local chess = data.chess

	if chess and self._chess == chess and self._chessId == chess.chessId and self._chessLevel == chess.level then
		return
	end

	self._chess = chess
	self._chessId = chess and chess.chessId
	self._chessLevel = chess and chess.level

	self:getRootAnimator():Play("idle", 0, 0)
	gohelper.setActive(self.actorGroupGO, chess ~= nil)
	gohelper.setActive(self.empty.gameObject, chess == nil)

	if chess then
		local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

		self._actorGroupComp:initItem({
			id = chess.chessId,
			level = chess.level
		}, true, world.resMgr.resLoader)
		self._actorGroupComp:setLimitHeight(TacEnum.ActorHeight.FightSlot)
	end
end

function TacPveRecruitItem:onItemHide()
	self._chess = nil
end

function TacPveRecruitItem:setMergeVisible(visible)
	self._actorGroupComp:setMergeVisible(visible, self._mergeBounds)
end

function TacPveRecruitItem:playMergeAnimation()
	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_tangren_chess_buff)
	self._actorGroupComp:playMergeAnimation()
end

function TacPveRecruitItem:setDragging(isDragging)
	gohelper.setActive(self.actorGroupGO, not isDragging and self.data.chess ~= nil)
end

return TacPveRecruitItem
