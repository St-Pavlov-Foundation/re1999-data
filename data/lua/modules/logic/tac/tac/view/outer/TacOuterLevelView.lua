-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterLevelView.lua

module("modules.logic.tac.tac.view.outer.TacOuterLevelView", package.seeall)

local TacOuterLevelView = class("TacOuterLevelView", BaseView)

function TacOuterLevelView:onInitView()
	self._scrollLevel = gohelper.findChildScrollRect(self.viewGO, "root/#scroll_Level")
	self._goLevelContent = gohelper.findChild(self.viewGO, "root/#scroll_Level/viewport/#go_LevelContent")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterLevelView:addEvents()
	self._drag:AddDragBeginListener(self._onDragBegin, self)
	self._drag:AddDragEndListener(self._onDragEnd, self)
	self._touch:AddClickDownListener(self._onClickDown, self)
end

function TacOuterLevelView:removeEvents()
	self._drag:RemoveDragBeginListener()
	self._drag:RemoveDragEndListener()
	self._touch:RemoveClickDownListener()
end

function TacOuterLevelView:_onDragBeginHandler()
	self._audioScroll:onDragBegin()
end

function TacOuterLevelView:_onDragEndHandler()
	self._audioScroll:onDragEnd()
end

function TacOuterLevelView:_onClickDownHandler()
	self._audioScroll:onClickDown()
end

function TacOuterLevelView:_editableInitView()
	self._scrollLevelGo = self._scrollLevel.gameObject
	self._drag = SLFramework.UGUI.UIDragListener.Get(self._scrollLevelGo)

	self._drag:AddDragBeginListener(self._onDragBeginHandler, self)
	self._drag:AddDragEndListener(self._onDragEndHandler, self)

	self._touch = SLFramework.UGUI.UIClickListener.Get(self._scrollLevelGo)

	self._touch:AddClickDownListener(self._onClickDownHandler, self)

	self._audioScroll = MonoHelper.addLuaComOnceToGo(self._scrollLevelGo, DungeonMapEpisodeAudio, self._scrollLevel)
	self._levelItemMap = self:getUserDataTb_()
	self.levelItemPrefabUrl = self.viewContainer:getSetting().otherRes[1]
end

function TacOuterLevelView:onUpdateParam()
	return
end

function TacOuterLevelView:onOpen()
	self:refreshUI()

	local levelInfo = TacOuterModel.instance:getLevelInfo()

	recthelper.setAnchorX(self._goLevelContent.transform, -516 * (levelInfo.level - 1))
end

function TacOuterLevelView:onClose()
	return
end

function TacOuterLevelView:refreshUI()
	local levelTaskList = TacOuterTaskModel.instance:getLevelTaskList()

	for index, taskMo in ipairs(levelTaskList) do
		local levelItem = self._levelItemMap[taskMo.id]

		if not levelItem then
			levelItem = {
				go = self.viewContainer:getResInst(self.levelItemPrefabUrl, self._goLevelContent, "level" .. index)
			}
			levelItem.comp = MonoHelper.addLuaComOnceToGo(levelItem.go, TacOuterLevelItem)
			self._levelItemMap[taskMo.id] = levelItem
		end

		levelItem.comp:refreshUI(taskMo)
	end
end

function TacOuterLevelView:onDestroyView()
	if self._drag then
		self._drag:RemoveDragBeginListener()
		self._drag:RemoveDragEndListener()

		self._drag = nil
	end

	if self._touch then
		self._touch:RemoveClickDownListener()

		self._touch = nil
	end
end

return TacOuterLevelView
