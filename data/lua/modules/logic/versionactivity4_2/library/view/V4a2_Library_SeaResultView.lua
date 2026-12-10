-- chunkname: @modules/logic/versionactivity4_2/library/view/V4a2_Library_SeaResultView.lua

module("modules.logic.versionactivity4_2.library.view.V4a2_Library_SeaResultView", package.seeall)

local V4a2_Library_SeaResultView = class("V4a2_Library_SeaResultView", BaseView)

function V4a2_Library_SeaResultView:onInitView()
	self._gowin = gohelper.findChild(self.viewGO, "root/#go_win")
	self._gotask = gohelper.findChild(self.viewGO, "root/#go_win/#go_task")
	self._txtnum1 = gohelper.findChildText(self.viewGO, "root/#go_win/#go_task/go_taskItem1/#txt_num")
	self._txtnum2 = gohelper.findChildText(self.viewGO, "root/#go_win/#go_task/go_taskItem2/#txt_num")
	self._btnclose = gohelper.findChildButtonWithAudio(self.viewGO, "root/#go_win/#btn_close")
	self._gobouns = gohelper.findChild(self.viewGO, "root/#go_win/#go_bouns")
	self._gobounsItem = gohelper.findChild(self.viewGO, "root/#go_win/go_reward")
	self._gofail = gohelper.findChild(self.viewGO, "#go_fail")
	self._btnQuit = gohelper.findChildButtonWithAudio(self.viewGO, "#go_fail/btn/#btn_Quit")
	self._btnRestart = gohelper.findChildButtonWithAudio(self.viewGO, "#go_fail/btn/#btn_Restart")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4a2_Library_SeaResultView:addEvents()
	self._btnclose:AddClickListener(self._btncloseOnClick, self)
	self._btnQuit:AddClickListener(self._btnQuitOnClick, self)
	self._btnRestart:AddClickListener(self._btnRestartOnClick, self)
	self:addEventCb(ViewMgr.instance, ViewEvent.OnOpenViewFinish, self._onOpenViewFinish, self)
	self:addEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self._onCloseView, self)
end

function V4a2_Library_SeaResultView:removeEvents()
	self._btnclose:RemoveClickListener()
	self._btnQuit:RemoveClickListener()
	self._btnRestart:RemoveClickListener()
	self:removeEventCb(ViewMgr.instance, ViewEvent.OnOpenViewFinish, self._onOpenViewFinish, self)
	self:removeEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self._onCloseView, self)
end

function V4a2_Library_SeaResultView:_btncloseOnClick()
	self:_btnQuitOnClick()
end

function V4a2_Library_SeaResultView:_btnQuitOnClick()
	V4a2_LibraryController.instance:dispatchEvent(V4a2_LibraryEvent.OnQuitGame)
end

function V4a2_Library_SeaResultView:_btnRestartOnClick()
	V4a2_LibraryController.instance:dispatchEvent(V4a2_LibraryEvent.OnResetGame)
	self:closeThis()
end

function V4a2_Library_SeaResultView:_editableInitView()
	self._bonusItems = self:getUserDataTb_()

	NavigateMgr.instance:addEscape(self.viewName, self._btnQuitOnClick, self)
end

function V4a2_Library_SeaResultView:onUpdateParam()
	return
end

function V4a2_Library_SeaResultView:_onOpenViewFinish(viewName)
	if viewName == ViewName.V4a2_Library_SeaLevelView then
		self:closeThis()
	end
end

function V4a2_Library_SeaResultView:_onCloseView(viewName)
	if viewName == ViewName.CommonPropView then
		self:_onClaimBonusCB()
	elseif viewName == ViewName.V4a2_Library_SeaGameView then
		self:closeThis()
	end
end

function V4a2_Library_SeaResultView:onOpen()
	local isWin = self.viewParam.isWin
	local actId = V4a2_LibrarySeaModel.instance:getActId()
	local level = self.viewParam.level
	local levelMo = V4a2_LibrarySeaModel.instance:getLevelMo(level)
	local gameInfo = levelMo:getGameInfo()
	local isFinish = levelMo:isFinish()

	if gameInfo then
		if isWin then
			local co = levelMo:getConfig()
			local itemDataList = ItemModel.instance:getItemDataListByConfigStr(co.bonus)

			if itemDataList then
				for i, v in ipairs(itemDataList) do
					local item = self:_getBonusItem(i)

					self:_onRewardItemShow(item.item, v)
					gohelper.setActive(item.goreceive, isFinish)
					gohelper.setActive(item.gocanget, not isFinish)
				end
			end

			local count = itemDataList and #itemDataList or 0

			for i, item in ipairs(self._bonusItems) do
				gohelper.setActive(item.go, i <= count)
			end

			self._txtnum1.text = gameInfo.leaveGreenTimes or 0

			local time = gameInfo.inGreenTime or 0

			self._txtnum2.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("percent"), math.floor(time * 100))

			if not isFinish then
				V4a2_LibraryRpc.instance:sendAct255FinishEpisodeRequest(actId, level, "1")
			end
		elseif not isFinish then
			local progress = gameInfo.progress or 0

			V4a2_LibraryRpc.instance:sendAct255SaveEpisodeProgressRequest(actId, level, tostring(progress))
		end
	end

	gohelper.setActive(self._gowin, isWin)
	gohelper.setActive(self._gofail, not isWin)
end

function V4a2_Library_SeaResultView:_onClaimBonusCB()
	for i, item in ipairs(self._bonusItems) do
		gohelper.setActive(item.goreceive, true)
		gohelper.setActive(item.gocanget, false)
	end
end

function V4a2_Library_SeaResultView:_getBonusItem(index)
	local item = self._bonusItems[index]

	if not item then
		item = self:getUserDataTb_()
		item.go = gohelper.clone(self._gobounsItem, self._gobouns)
		item.goreceive = gohelper.findChild(item.go, "go_receive")
		item.gocanget = gohelper.findChild(item.go, "go_canget")
		item.itemRoot = gohelper.findChild(item.go, "go_icon")
		item.item = IconMgr.instance:getCommonPropItemIcon(item.itemRoot)
		self._bonusItems[index] = item
	end

	return item
end

function V4a2_Library_SeaResultView:_onRewardItemShow(obj, data)
	obj:onUpdateMO(data)
	obj:setConsume(true)
	obj:showStackableNum2()
	obj:isShowEffect(true)
	obj:setAutoPlay(true)
	obj:setCountFontSize(48)
	obj:setScale(0.7)
end

function V4a2_Library_SeaResultView:onClose()
	return
end

function V4a2_Library_SeaResultView:onDestroyView()
	return
end

return V4a2_Library_SeaResultView
