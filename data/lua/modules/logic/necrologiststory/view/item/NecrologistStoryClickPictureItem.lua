-- chunkname: @modules/logic/necrologiststory/view/item/NecrologistStoryClickPictureItem.lua

module("modules.logic.necrologiststory.view.item.NecrologistStoryClickPictureItem", package.seeall)

local NecrologistStoryClickPictureItem = class("NecrologistStoryClickPictureItem", NecrologistStoryControlItem)

function NecrologistStoryClickPictureItem:onInit()
	self.anim = self.viewGO:GetComponent(typeof(UnityEngine.Animator))
	self.txtContent = gohelper.findChildTextMesh(self.viewGO, "root/txtContent")
	self.btnClick = gohelper.findChildButtonWithAudio(self.viewGO, "root/go_click")
	self.simageNormal = gohelper.findChildSingleImage(self.viewGO, "root/go_click/normal")
	self.simageFinished = gohelper.findChildSingleImage(self.viewGO, "root/go_click/finished")
	self.finishAnim = gohelper.findChildAnim(self.viewGO, "root/go_click/finished")
	self.goTips = gohelper.findChild(self.viewGO, "root/go_click/tips")
end

function NecrologistStoryClickPictureItem:onAddEvent()
	self:addClickCb(self.btnClick, self.onClickClick, self)
end

function NecrologistStoryClickPictureItem:onRemoveEvent()
	self:removeClickCb(self.btnClick)
end

function NecrologistStoryClickPictureItem:onClickClick()
	if self:isDone() then
		return
	end

	self._isFinish = true

	self:refreshState()
	self:onPlayFinish()
end

function NecrologistStoryClickPictureItem:setClickEnabled(isEnabled)
	if self.btnClick then
		self.btnClick.button.interactable = isEnabled
	end
end

function NecrologistStoryClickPictureItem:onPlayStory()
	self._isFinish = false

	local desc = NecrologistStoryHelper.getDesc(self._storyId)

	self.txtContent.text = desc

	local paramList = string.split(self._controlParam, "#")

	self.simageNormal:LoadImage(ResUrl.getNecrologistStoryPicBg(paramList[1]), self.onSimageNormalLoaded, self)
	self.simageFinished:LoadImage(ResUrl.getNecrologistStoryPicBg(paramList[2]), self.onSimageFinishedLoaded, self)

	self._clickEffect = tonumber(paramList[3]) or 0

	self:refreshState()
end

function NecrologistStoryClickPictureItem:refreshState()
	local isDone = self:isDone()

	self:setClickEnabled(not isDone)
	gohelper.setActive(self.simageNormal.gameObject, not isDone)
	gohelper.setActive(self.simageFinished.gameObject, isDone)
	gohelper.setActive(self.goTips, not isDone)

	if isDone then
		self.anim:Play("finish")

		if self._clickEffect == 1 then
			self.finishAnim:Play("shake")
		end
	else
		self.anim:Play("open")
	end

	self:refreshItemSize()
end

function NecrologistStoryClickPictureItem:onSimageNormalLoaded()
	ZProj.UGUIHelper.SetImageSize(self.simageNormal.gameObject)
	self:refreshItemSize()
end

function NecrologistStoryClickPictureItem:onSimageFinishedLoaded()
	ZProj.UGUIHelper.SetImageSize(self.simageFinished.gameObject)
	self:refreshItemSize()
end

function NecrologistStoryClickPictureItem:refreshItemSize()
	local isFinish = self:isDone()
	local imgae = isFinish and self.simageFinished or self.simageNormal
	local imageHeight = recthelper.getHeight(imgae.transform)
	local txtHeight = self.txtContent.preferredHeight
	local startY = 5

	self._height = txtHeight + imageHeight + startY

	recthelper.setHeight(self.btnClick.transform, imageHeight)
	recthelper.setAnchorY(self.btnClick.transform, -txtHeight - startY)
end

function NecrologistStoryClickPictureItem:isDone()
	return self._isFinish
end

function NecrologistStoryClickPictureItem:caleHeight()
	return self._height or 400
end

function NecrologistStoryClickPictureItem:onDestroy()
	self.simageNormal:UnLoadImage()
	self.simageFinished:UnLoadImage()
end

function NecrologistStoryClickPictureItem.getResPath()
	return "ui/viewres/dungeon/rolestory/item/necrologiststoryclickpictureitem.prefab"
end

return NecrologistStoryClickPictureItem
