-- chunkname: @modules/logic/necrologiststory/game/v4a2/V4A2_RoleStoryLevelView.lua

module("modules.logic.necrologiststory.game.v4a2.V4A2_RoleStoryLevelView", package.seeall)

local V4A2_RoleStoryLevelView = class("V4A2_RoleStoryLevelView", BaseView)

function V4A2_RoleStoryLevelView:onInitView()
	self.btnMask = gohelper.findChildButtonWithAudio(self.viewGO, "root/mask")
	self.btnClose = gohelper.findChildButtonWithAudio(self.viewGO, "root/go_levelTips/#btn_close")
	self.txtTitle = gohelper.findChildTextMesh(self.viewGO, "root/go_levelTips/#txt_title")
	self.goLevelContent = gohelper.findChild(self.viewGO, "root/go_levelTips/levelContent")
	self.levelItemList = {}

	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4A2_RoleStoryLevelView:addEvents()
	self:addClickCb(self.btnClose, self.onClickClose, self)
	self:addClickCb(self.btnMask, self.onClickClose, self)
end

function V4A2_RoleStoryLevelView:removeEvents()
	self:removeClickCb(self.btnClose, self.onClickClose, self)
	self:removeClickCb(self.btnMask, self.onClickClose, self)
end

function V4A2_RoleStoryLevelView:_editableInitView()
	return
end

function V4A2_RoleStoryLevelView:onClickClose()
	self:closeThis()
end

function V4A2_RoleStoryLevelView:onOpen()
	AudioMgr.instance:trigger(AudioEnum.NecrologistStory.play_ui_checkpoint_resources_rebound)
	self:refreshParam()
	self:refreshView()
end

function V4A2_RoleStoryLevelView:onUpdateParam()
	self:refreshParam()
	self:refreshView()
end

function V4A2_RoleStoryLevelView:refreshParam()
	local viewParam = self.viewParam or {}

	self.config = viewParam.baseConfig
end

function V4A2_RoleStoryLevelView:refreshView()
	if not self.config then
		return
	end

	self.txtTitle.text = self.config.folderName

	self:refreshLevelList()
end

function V4A2_RoleStoryLevelView:getConfigList()
	local list = {}

	if self.config.avgId and self.config.avgId > 0 then
		table.insert(list, {
			id = self.config.avgId,
			type = NecrologistStoryEnum.V4A2ItemType.Story
		})
	end

	local bonusList = NecrologistStoryV4A2Config.instance:getBonusListByBaseId(self.config.id)

	for _, bonus in ipairs(bonusList) do
		table.insert(list, {
			id = bonus.id,
			type = NecrologistStoryEnum.V4A2ItemType.Bonus
		})
	end

	return list
end

function V4A2_RoleStoryLevelView:refreshLevelList()
	local configList = self:getConfigList()

	for i = 1, math.max(#configList, #self.levelItemList) do
		local item = self:getLevelItem(i)

		self:refreshLevelItem(item, configList[i])
	end
end

function V4A2_RoleStoryLevelView:getLevelItem(index)
	local item = self.levelItemList[index]

	if not item then
		local path = self.viewContainer:getSetting().otherRes.levelItemRes
		local go = self:getResInst(path, self.goLevelContent, tostring(index))

		item = MonoHelper.addNoUpdateLuaComOnceToGo(go, V4A2_RoleStoryItem)
		self.levelItemList[index] = item
	end

	return item
end

function V4A2_RoleStoryLevelView:refreshLevelItem(item, config)
	local itemConfig

	if not config then
		item:setData(itemConfig)

		return
	end

	if config.type == NecrologistStoryEnum.V4A2ItemType.Story then
		itemConfig = NecrologistStoryConfig.instance:getPlotGroupCo(config.id)
	else
		itemConfig = NecrologistStoryV4A2Config.instance:getBonusConfig(config.id)
	end

	item:setData(itemConfig, config.type, self.onClickLevelItem, self)

	local isSelected = config.id == self.selectId

	item:refreshSelect(isSelected)
end

function V4A2_RoleStoryLevelView:onClickLevelItem(item)
	local config = item.config

	if not config then
		return
	end

	self.selectId = config.id

	self:refreshLevelList()
end

function V4A2_RoleStoryLevelView:onClose()
	return
end

function V4A2_RoleStoryLevelView:onDestroyView()
	return
end

return V4A2_RoleStoryLevelView
