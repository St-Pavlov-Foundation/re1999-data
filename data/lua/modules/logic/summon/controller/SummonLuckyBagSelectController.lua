-- chunkname: @modules/logic/summon/controller/SummonLuckyBagSelectController.lua

module("modules.logic.summon.controller.SummonLuckyBagSelectController", package.seeall)

local SummonLuckyBagSelectController = class("SummonLuckyBagSelectController", BaseController)

function SummonLuckyBagSelectController:openView(poolId)
	poolId = poolId or SummonMainModel.instance:getCurId()

	if not poolId then
		return
	end

	if not SummonConfig.poolNeedChooseLuckyBag(poolId) then
		return
	end

	if SummonLuckyBagModel.instance:hasChosenAll(poolId) then
		return
	end

	ViewMgr.instance:openView(ViewName.SummonLuckyBagSelectView, {
		poolId = poolId
	})
end

function SummonLuckyBagSelectController:onOpenView(poolId)
	self._isSending = false

	SummonLuckyBagSelectListModel.instance:initData(poolId)
end

function SummonLuckyBagSelectController:onCloseView()
	self._isSending = false
end

function SummonLuckyBagSelectController:chooseLuckyBag(luckyBagId)
	local listModel = SummonLuckyBagSelectListModel.instance

	listModel:setChooseId(luckyBagId)
	self:dispatchEvent(SummonEvent.onLuckyBagSelectChanged)
end

function SummonLuckyBagSelectController:selectSlot(index)
	local listModel = SummonLuckyBagSelectListModel.instance

	if not listModel:isSlotUnlocked(index) then
		GameFacade.showToast(ToastEnum.SummonLuckyBagNotAllChosen)

		return
	end

	if not listModel:setCurIndex(index) then
		return
	end

	self:dispatchEvent(SummonEvent.onLuckyBagSelectChanged)
end

function SummonLuckyBagSelectController:nextSlot()
	local listModel = SummonLuckyBagSelectListModel.instance
	local nextIndex = listModel:getNextEmptyIndex(listModel:getCurIndex())

	if not nextIndex then
		return
	end

	self:selectSlot(nextIndex)
end

function SummonLuckyBagSelectController:trySendChoose()
	if self._isSending then
		return
	end

	local listModel = SummonLuckyBagSelectListModel.instance

	if not listModel:isFull() then
		self:selectSlot(listModel:getEmptyIndex() or 1)

		return
	end

	self._isSending = true

	SummonRpc.instance:sendChooseLuckyBagRequest(listModel:getPoolId(), listModel:getChooseIds(), self.onChooseReply, self)
end

function SummonLuckyBagSelectController:onChooseReply(cmd, resultCode, msg)
	self._isSending = false
end

SummonLuckyBagSelectController.instance = SummonLuckyBagSelectController.New()

LuaEventSystem.addEventMechanism(SummonLuckyBagSelectController.instance)

return SummonLuckyBagSelectController
