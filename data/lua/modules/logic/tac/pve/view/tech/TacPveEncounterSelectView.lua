-- chunkname: @modules/logic/tac/pve/view/tech/TacPveEncounterSelectView.lua

module("modules.logic.tac.pve.view.tech.TacPveEncounterSelectView", package.seeall)

local TacPveEncounterSelectView = class("TacPveEncounterSelectView", BaseView)

function TacPveEncounterSelectView:onInitView()
	self._selectedItem = nil

	gohelper.setActive(gohelper.findChild(self.viewGO, "root/#btn_Check"), false)

	local content = gohelper.findChild(self.viewGO, "root/#go_eventContent")
	local listParam = GameFacade.createSimpleListParam(TacEncounterItem, false)

	self._encounterList = GameFacade.createSimpleListComp(content, listParam, self.viewContainer._viewSetting.otherRes[1], self.viewContainer)

	self._encounterList:setOnClickItem(self._onClickEncounter, self)
end

function TacPveEncounterSelectView:onOpen()
	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_wenming_cards_cover)

	self._encounter = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve).encounter

	self:addEventCb(self._encounter.world, TacPveEvent.OnEncounterSelectFinish_TacPve, self.closeThis, self, LuaEventSystem.High)

	local dataList = {}

	for _, encounterId in ipairs(self._encounter.choiceIds) do
		table.insert(dataList, {
			encounterId = encounterId
		})
	end

	self._encounterList:setRefreshAnimation(true, 0)
	self._encounterList:setData(dataList)
	self._encounterList:setRefreshAnimation(false)
end

function TacPveEncounterSelectView:onClose()
	if self._selectedItem then
		self._selectedItem:getRootAnimatorPlayer():Stop()

		self._selectedItem = nil
	end

	self:removeEventCb(self._encounter.world, TacPveEvent.OnEncounterSelectFinish_TacPve, self.closeThis, self)
	MessageBoxController.instance:dispatchEvent(MessageBoxEvent.CloseSpecificMessageBoxView, MessageBoxIdDefine.TacRewardChessSellConfirm)
	self._encounter:clearRewardPreview()

	self._encounter = nil
end

function TacPveEncounterSelectView:_onClickEncounter(item)
	if self._selectedItem or self._encounter:isSelectionPending() or self._encounter.world.rpc:hasPendingEventChoice() then
		return
	end

	self._selectedItem = item

	if self._encounter:willSellInitialReward(item.data.encounterId) then
		GameFacade.showMessageBox(MessageBoxIdDefine.TacRewardChessSellConfirm, MsgBoxEnum.BoxType.Yes_No, self._playSelectAnim, self._cancelEncounter, nil, self, self)

		return
	end

	self:_playSelectAnim()
end

function TacPveEncounterSelectView:_playSelectAnim()
	self._selectedItem:getRootAnimatorPlayer():Play("click", self._onSelectAnimationFinish, self)
	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_event_choose)
end

function TacPveEncounterSelectView:_onSelectAnimationFinish()
	self._encounter:selectEncounter(self._selectedItem.data.encounterId)
end

function TacPveEncounterSelectView:_cancelEncounter()
	self._selectedItem = nil

	self._encounter:clearRewardPreview()
end

return TacPveEncounterSelectView
