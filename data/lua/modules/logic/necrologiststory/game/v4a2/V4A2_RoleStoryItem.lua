-- chunkname: @modules/logic/necrologiststory/game/v4a2/V4A2_RoleStoryItem.lua

module("modules.logic.necrologiststory.game.v4a2.V4A2_RoleStoryItem", package.seeall)

local V4A2_RoleStoryItem = class("V4A2_RoleStoryItem", LuaCompBase)

function V4A2_RoleStoryItem:init(go)
	self.go = go
	self.transform = go.transform
	self.goSelect = gohelper.findChild(self.go, "root/go_levelitem/lvIcon/go_select")
	self.txtName = gohelper.findChildTextMesh(self.go, "root/go_levelitem/lvName/txt_levelName")
	self.goNameSelect = gohelper.findChild(self.go, "root/go_levelitem/lvName/go_select")
	self.btnClick = gohelper.findChildButtonWithAudio(self.go, "root/go_levelitem/#btn_click")
	self.imgIcon = gohelper.findChildImage(self.go, "root/go_levelitem/lvIcon/image_icon")
	self.imgSelectIcon = gohelper.findChildImage(self.go, "root/go_levelitem/lvIcon/go_select/image_icon")
	self.goFinishSelect = gohelper.findChild(self.go, "root/go_levelitem/lvIcon/go_finish_select")
	self.anim = gohelper.findComponentAnim(self.go)
end

function V4A2_RoleStoryItem:addEventListeners()
	self:addClickCb(self.btnClick, self.onClickBtn, self)
end

function V4A2_RoleStoryItem:removeEventListeners()
	self:removeClickCb(self.btnClick)
end

function V4A2_RoleStoryItem:onClickBtn()
	if self.callback then
		self.callback(self.callbackObj, self)
	end

	if self.itemType == NecrologistStoryEnum.V4A2ItemType.Bonus then
		ViewMgr.instance:openView(ViewName.V4A2_RoleStoryEggView, {
			config = self.config
		})
	elseif self.itemType == NecrologistStoryEnum.V4A2ItemType.Story then
		local gameMo = NecrologistStoryModel.instance:getGameMO(self.config.storyId)
		local isFinish = gameMo:isStoryFinish(self.config.id)

		NecrologistStoryController.instance:openStoryView(self.config.id, not isFinish and gameMo.id)
	end
end

function V4A2_RoleStoryItem:setData(config, type, callback, callbackObj)
	self.config = config
	self.itemType = type
	self.callback = callback
	self.callbackObj = callbackObj

	self:refreshView()
end

function V4A2_RoleStoryItem:refreshView()
	gohelper.setActive(self.go, self.config ~= nil)

	if not self.config then
		return
	end

	if self.itemType == NecrologistStoryEnum.V4A2ItemType.Episode then
		self.txtName.text = self.config.folderName
	elseif self.itemType == NecrologistStoryEnum.V4A2ItemType.Bonus then
		self.txtName.text = string.format("%s.jpg", self.config.picName)
	else
		self.txtName.text = luaLang("v4a2_rolestoryitemtxt")
	end

	self:refreshIcon()
	self:refreshAnim()
end

function V4A2_RoleStoryItem:refreshAnim()
	if self.itemType == NecrologistStoryEnum.V4A2ItemType.Episode then
		local gameMo = NecrologistStoryModel.instance:getGameMO(NecrologistStoryEnum.RoleStoryId.V4A2)
		local isFinish = gameMo:isBaseFinish(self.config.id)
		local lastIsFinish = self._isEpisodeFinish

		if isFinish then
			if lastIsFinish == false then
				self.anim:Play("finish")
			else
				self.anim:Play("finish_idle")
			end
		elseif self.hasOpen then
			self.anim:Play("normal_idle")
		else
			self.anim:Play("open")
		end

		self._isEpisodeFinish = isFinish
	end

	self.hasOpen = true
end

function V4A2_RoleStoryItem:refreshSelect(isSelect)
	if self.itemType == NecrologistStoryEnum.V4A2ItemType.Episode then
		if isSelect then
			local gameMo = NecrologistStoryModel.instance:getGameMO(NecrologistStoryEnum.RoleStoryId.V4A2)
			local isFinish = gameMo:isBaseFinish(self.config.id)

			gohelper.setActive(self.goFinishSelect, isFinish)
			gohelper.setActive(self.goSelect, not isFinish)
		else
			gohelper.setActive(self.goFinishSelect, false)
			gohelper.setActive(self.goSelect, false)
		end
	else
		gohelper.setActive(self.goSelect, isSelect)
		gohelper.setActive(self.goFinishSelect, false)
	end

	gohelper.setActive(self.goNameSelect, isSelect)

	if self.itemType ~= NecrologistStoryEnum.V4A2ItemType.Episode then
		SLFramework.UGUI.GuiHelper.SetColor(self.txtName, isSelect and "#FAF5F5" or "#000000")
	end
end

function V4A2_RoleStoryItem:refreshIcon()
	local iconName

	if self.itemType == NecrologistStoryEnum.V4A2ItemType.Episode then
		local gameMo = NecrologistStoryModel.instance:getGameMO(NecrologistStoryEnum.RoleStoryId.V4A2)
		local isUnlock = gameMo:isBaseUnlock(self.config.id)

		iconName = isUnlock and "rolestory_3118_icon_2" or "rolestory_3118_icon_1"

		local lastIsUnlock = self._isEpisodeUnlock

		self._isEpisodeUnlock = isUnlock or false

		if lastIsUnlock == false and isUnlock then
			AudioMgr.instance:trigger(AudioEnum.NecrologistStory.play_ui_checkpoint_story_cardpass)
		end
	else
		iconName = self.itemType == NecrologistStoryEnum.V4A2ItemType.Bonus and "rolestory_3118_icon_4" or "rolestory_3118_icon_3"
	end

	if not iconName then
		return
	end

	UISpriteSetMgr.instance:setRoleStorySprite(self.imgIcon, iconName)
	UISpriteSetMgr.instance:setRoleStorySprite(self.imgSelectIcon, iconName)
end

function V4A2_RoleStoryItem:onDestroy()
	return
end

return V4A2_RoleStoryItem
