-- chunkname: @modules/logic/tac/pve/view/formation/TacPveFormationComp.lua

module("modules.logic.tac.pve.view.formation.TacPveFormationComp", package.seeall)

local TacPveFormationComp = class("TacPveFormationComp", TacFormationComp)

function TacPveFormationComp:ctor(param)
	TacPveFormationComp.super.ctor(self, param)

	self._bottomComp = param.bottomComp
end

function TacPveFormationComp:_getPlayerActors()
	return self._world.actorSystem:getFormationActors()
end

function TacPveFormationComp:_dropChess(chess, position, mousePosition)
	local formation = self._formation

	if self._bottomComp:isSellPosition(mousePosition) then
		if not formation:sellDeployedChess(chess) then
			GameFacade.showToast(ToastEnum.TacHeroCommanderCannotSell)
		end

		return
	end

	local slotIndex = self._bottomComp:getDropSlotIndex(mousePosition)

	if slotIndex then
		local targetChess = formation.slots[slotIndex].chess

		if formation:canMergeChess(chess, targetChess) then
			formation:mergeChess(chess, targetChess)
		elseif not targetChess then
			formation:returnChess(chess, slotIndex)
		elseif formation:canSwapChess(chess, targetChess) then
			formation:deployChess(slotIndex, chess.gridIds, chess)
		end
	elseif not self._bottomComp:isDragUIPosition(mousePosition) then
		TacPveFormationComp.super._dropChess(self, chess, position)
	end
end

function TacPveFormationComp:_placeChess(chess, gridIds, targetChess)
	if self._formation:canMergeChess(chess, targetChess) then
		self._formation:mergeChess(chess, targetChess)
	else
		TacPveFormationComp.super._placeChess(self, chess, gridIds, targetChess)
	end
end

return TacPveFormationComp
