-- chunkname: @modules/logic/necrologiststory/game/v4a2/V4A2_RoleStoryGameView.lua

module("modules.logic.necrologiststory.game.v4a2.V4A2_RoleStoryGameView", package.seeall)

local V4A2_RoleStoryGameView = class("V4A2_RoleStoryGameView", BaseView)

function V4A2_RoleStoryGameView:onInitView()
	self.anim = gohelper.findComponentAnim(self.viewGO)
	self.goUnopen = gohelper.findChild(self.viewGO, "root/go_unopen")
	self.goOpened = gohelper.findChild(self.viewGO, "root/go_opened")
	self.goComplete = gohelper.findChild(self.viewGO, "root/go_opened/completed")
	self.goLevelContent = gohelper.findChild(self.viewGO, "root/go_opened/levelContent")
	self.levelItemList = {}
	self.goEggItem = gohelper.findChild(self.goLevelContent, "eggItem")
	self.goEggItemSelect = gohelper.findChild(self.goEggItem, "root/go_levelitem/lvIcon/go_select")
	self.goEggItemNameSelect = gohelper.findChild(self.goEggItem, "root/go_levelitem/lvName/go_select")
	self.btnEgg = gohelper.findChildButtonWithAudio(self.goEggItem, "root/go_levelitem/#btn_click")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4A2_RoleStoryGameView:addEvents()
	self:addEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self._onCloseViewFinish, self)
	self:addClickCb(self.btnEgg, self.onClickEgg, self)
end

function V4A2_RoleStoryGameView:removeEvents()
	self:removeEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self._onCloseViewFinish, self)
	self:removeClickCb(self.btnEgg)
end

function V4A2_RoleStoryGameView:_editableInitView()
	return
end

function V4A2_RoleStoryGameView:onClickLevelItem(item)
	if self.isPlayingFirstOpen then
		return
	end

	local config = item.config

	if not config then
		return
	end

	local isUnlock = self.gameBaseMO:isBaseUnlock(config.id)

	if not isUnlock then
		ViewMgr.instance:openView(ViewName.V4A2_RoleStoryTipView)

		return
	end

	self.selectId = config.id

	ViewMgr.instance:openView(ViewName.V4A2_RoleStoryLevelView, {
		baseConfig = config
	})
	self:refreshLevelList()
end

function V4A2_RoleStoryGameView:_onCloseViewFinish(viewName)
	local isTop = ViewHelper.instance:checkViewOnTheTop(self.viewName)

	if not isTop then
		return
	end

	self.selectId = nil

	self:refreshView()
end

function V4A2_RoleStoryGameView:onOpen()
	self:refreshAnim()
	self:refreshParam()
	self:refreshView()
end

function V4A2_RoleStoryGameView:refreshAnim()
	local hasOpen = NecrologistStoryPlayerPrefs.instance:isExist(NecrologistStoryEnum.PrefsKey.V4A2FirstOpen, true)

	if hasOpen then
		self.anim:Play("open")
	else
		self.isPlayingFirstOpen = true

		self.anim:Play("firstopen")
		NecrologistStoryPlayerPrefs.instance:setExist(NecrologistStoryEnum.PrefsKey.V4A2FirstOpen, true)
		TaskDispatcher.runDelay(self.onFirstOpenFinish, self, 5.2)
		AudioMgr.instance:trigger(AudioEnum.NecrologistStory.play_ui_xianjing_yishi_click)
	end
end

function V4A2_RoleStoryGameView:onFirstOpenFinish()
	self.isPlayingFirstOpen = false
end

function V4A2_RoleStoryGameView:refreshView()
	self:refreshLevelList()
	self:refreshEggItem()
	self:refreshComplete()
end

function V4A2_RoleStoryGameView:refreshParam()
	local viewParam = self.viewParam or {}
	local storyId = viewParam.roleStoryId

	self.heroStoryId = storyId

	if storyId then
		self.gameBaseMO = NecrologistStoryModel.instance:getGameMO(storyId)
	end
end

function V4A2_RoleStoryGameView:refreshLevelList()
	local levelList = NecrologistStoryV4A2Config.instance:getBaseConfigList()

	for i = 1, math.max(#levelList, #self.levelItemList) do
		local item = self:getLevelItem(i)

		self:refreshLevelItem(item, levelList[i])
	end
end

function V4A2_RoleStoryGameView:getLevelItem(index)
	local item = self.levelItemList[index]

	if not item then
		local path = self.viewContainer:getSetting().otherRes.levelItemRes
		local go = self:getResInst(path, self.goLevelContent, tostring(index))

		item = MonoHelper.addNoUpdateLuaComOnceToGo(go, V4A2_RoleStoryItem)
		self.levelItemList[index] = item
	end

	return item
end

function V4A2_RoleStoryGameView:refreshLevelItem(item, levelConfig)
	item:setData(levelConfig, NecrologistStoryEnum.V4A2ItemType.Episode, self.onClickLevelItem, self)

	local config = item.config

	if not config then
		return
	end

	local isSelected = config.id == self.selectId

	item:refreshSelect(isSelected)
end

function V4A2_RoleStoryGameView:refreshComplete()
	local isComplete = self.gameBaseMO:isComplete()

	gohelper.setActive(self.goComplete, isComplete)
end

function V4A2_RoleStoryGameView:refreshEggItem()
	local unlock = RoleStoryModel.instance:isCGUnlock(self.heroStoryId)

	gohelper.setActive(self.goEggItem, unlock)

	if not unlock then
		return
	end

	local isSelect = self.selectId == 0

	gohelper.setActive(self.goEggItemNameSelect, isSelect)
	gohelper.setActive(self.goEggItemSelect, isSelect)
end

function V4A2_RoleStoryGameView:onClickEgg()
	local unlock = RoleStoryModel.instance:isCGUnlock(self.heroStoryId)

	if unlock then
		self.selectId = 0

		NecrologistStoryController.instance:openCgUnlockView(self.heroStoryId)
	end
end

function V4A2_RoleStoryGameView:onClose()
	return
end

function V4A2_RoleStoryGameView:onDestroyView()
	TaskDispatcher.cancelTask(self.onFirstOpenFinish, self)
end

return V4A2_RoleStoryGameView
