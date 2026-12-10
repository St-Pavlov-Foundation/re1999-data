-- chunkname: @modules/logic/tac/pve/view/tech/TacPveTechSelectView.lua

module("modules.logic.tac.pve.view.tech.TacPveTechSelectView", package.seeall)

local TacPveTechSelectView = class("TacPveTechSelectView", BaseView)

function TacPveTechSelectView:onInitView()
	self._btnCheck = gohelper.findChildButtonWithAudio(self.viewGO, "root/#btn_Check")
	self._txtLevel = gohelper.findChildTextMesh(self.viewGO, "root/level/#txt_level")
	self._txtRefresh = gohelper.findChildTextMesh(self.viewGO, "root/#txt_Refresh")

	local listParam = GameFacade.createSimpleListParam(TacTechItem, false, {
		onClickCallback = self._onClickRefresh,
		onClickObj = self
	})

	self._skillList = GameFacade.createSimpleListComp(gohelper.findChild(self.viewGO, "root/layout"), listParam, self.viewContainer._viewSetting.otherRes[1], self.viewContainer)

	self._skillList:setRes(self.viewContainer._viewSetting.otherRes[1])
	self._skillList:setOnClickItem(self._onClickTechnology, self)

	self.refreshInfoDelay = 0.16
end

function TacPveTechSelectView:addEvents()
	self:addClickCb(self._btnCheck, self._onClickCheck, self)
end

function TacPveTechSelectView:onOpen()
	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_wenming_cards_cover)

	self._tech = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve).techMgr

	self._skillList:setRefreshAnimation(true, 0)
	self:_refresh()
	self._skillList:setRefreshAnimation(false)
end

function TacPveTechSelectView:onClose()
	if self._selectedItem then
		self._selectedItem:getRootAnimatorPlayer():Stop()

		self._selectedItem = nil
	end

	TaskDispatcher.cancelTask(self._onRefreshInfo, self)

	self._isRefreshing = false
	self._tech = nil
end

function TacPveTechSelectView:_onClickCheck()
	if self._selectedItem then
		return
	end

	self._tech.world:dispatchEvent(TacPveEvent.OnShowBoard_TacPve, self.viewName, self.viewParam)
	self:closeThis()
end

function TacPveTechSelectView:_refresh()
	self._txtLevel.text = GameUtil.getSubPlaceholderLuaLang(luaLang("TacPveTechSelectView_1"), {
		self._tech.level
	})

	local canRefresh = self._tech:isRefreshEnabled()
	local remainingFreeCount = self._tech:getRemainingFreeTrainingHintCount()
	local hint = ""

	if canRefresh and remainingFreeCount then
		logError("TacPveTechSelectView 当前免费训练同时开启了刷新与剩余次数提示，界面不允许拼接2个多语言（策划说太丑），所以要重新解决这个问题")

		local refreshText = GameUtil.getSubPlaceholderLuaLang(luaLang("TacPveTechSelectView_2"), {
			self._tech.refreshCount,
			self._tech:getMaxRefreshCount()
		})
		local freeText = GameUtil.getSubPlaceholderLuaLang(luaLang("TacPveTechSelectView_3"), {
			remainingFreeCount
		})

		hint = refreshText .. "  " .. freeText
	elseif canRefresh then
		hint = GameUtil.getSubPlaceholderLuaLang(luaLang("TacPveTechSelectView_2"), {
			self._tech.refreshCount,
			self._tech:getMaxRefreshCount()
		})
	elseif remainingFreeCount then
		hint = GameUtil.getSubPlaceholderLuaLang(luaLang("TacPveTechSelectView_3"), {
			remainingFreeCount
		})
	end

	self._txtRefresh.text = hint

	gohelper.setActive(self._txtRefresh.gameObject, hint ~= "")

	local itemParams = {}

	for index, techConfig in ipairs(self._tech.choices) do
		local itemParam = TacTechItemParam.New()

		itemParam.techId = techConfig.id
		itemParam.showRefresh = self._tech:canRefreshChoice(index) ~= nil
		itemParam.resLoader = self._tech.world.resMgr.resLoader

		table.insert(itemParams, itemParam)
	end

	self._skillList:setData(itemParams)
end

function TacPveTechSelectView:_onClickTechnology(item)
	if self._isRefreshing or self._selectedItem then
		return
	end

	self._selectedItem = item

	item:getRootAnimatorPlayer():Play("click", self._onSelectAnimationFinish, self)
	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_event_choose)
end

function TacPveTechSelectView:_onSelectAnimationFinish()
	local index = self._selectedItem.itemIndex

	self._selectedItem = nil

	local tech = self._tech
	local technologyId = tech.choices[index].id
	local optionalTechIds = {}

	for _, techConfig in ipairs(tech.choices) do
		table.insert(optionalTechIds, techConfig.id)
	end

	local costToken = tech:getTrainingCost()

	self:closeThis()
	tech:selectTechnology(index)
	TacStatHelper.instance:sendPveSelectTechnology(technologyId, optionalTechIds, costToken)
end

function TacPveTechSelectView:_onClickRefresh(item)
	if self._isRefreshing or self._selectedItem then
		return
	end

	local pools = self._tech:canRefreshChoice(item.itemIndex)

	if pools then
		self._tech:refreshChoice(item.itemIndex, pools)

		self._isRefreshing = true

		item:playRefreshAnimation()
		TaskDispatcher.runDelay(self._onRefreshInfo, self, self.refreshInfoDelay)
	end
end

function TacPveTechSelectView:_onRefreshInfo()
	self._isRefreshing = false

	self:_refresh()
end

return TacPveTechSelectView
