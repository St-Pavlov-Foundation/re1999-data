-- chunkname: @modules/logic/necrologiststory/view/item/V4A2NecrologistStoryConnectionItem.lua

module("modules.logic.necrologiststory.view.item.V4A2NecrologistStoryConnectionItem", package.seeall)

local V4A2NecrologistStoryConnectionItem = class("V4A2NecrologistStoryConnectionItem", NecrologistStoryBaseItem)

function V4A2NecrologistStoryConnectionItem:onInit()
	self.goLineComp1 = gohelper.findChildComponent(self.viewGO, "root/go_click/line1", typeof(ZProj.UILine))
	self.goLineComp2 = gohelper.findChildComponent(self.viewGO, "root/go_click/line2", typeof(ZProj.UILine))

	self.goLineComp1:SetPointCount(0)
	self.goLineComp2:SetPointCount(0)

	self._isFinish = false
	self.goNormal = gohelper.findChild(self.viewGO, "root/go_click/normal")
	self._drag = SLFramework.UGUI.UIDragListener.Get(self.goNormal)

	self._drag:AddDragBeginListener(self._onDragBegin, self)
	self._drag:AddDragEndListener(self._onDragEnd, self)
	self._drag:AddDragListener(self._onDrag, self)

	self.starList = {}
	self._connectedStarSet = {}

	for i = 1, 4 do
		local item = self:getUserDataTb_()

		item.go = gohelper.findChild(self.viewGO, string.format("root/go_click/star_%d", i))
		item.goLight = gohelper.findChild(item.go, "light")
		item.goDark = gohelper.findChild(item.go, "dark")
		self.starList[i] = item

		self:_setStarLight(i, false)
	end

	self._lineDoneSet = {}
	self._lineFinishCount = 0
	self._dragStarIndex = nil
end

function V4A2NecrologistStoryConnectionItem:onAddEvent()
	return
end

function V4A2NecrologistStoryConnectionItem:onRemoveEvent()
	return
end

function V4A2NecrologistStoryConnectionItem:onPlayStory(isSkip)
	return
end

function V4A2NecrologistStoryConnectionItem:_onDragBegin(param, pointerEventData)
	self._dragStarIndex = self:_getStarIndexByScreenPos(pointerEventData.pressPosition)

	if not self._dragStarIndex then
		return
	end

	if self._lineFinishCount >= 2 then
		return
	end

	local lineComp = self:_getLineComp()
	local startPos = self:_toLinePos(lineComp, self.starList[self._dragStarIndex])

	lineComp:SetPointCount(0)
	lineComp:SetPointCount(2)
	lineComp:SetPointAt(0, startPos.x, startPos.y)
	lineComp:SetPointAt(1, startPos.x, startPos.y)
end

function V4A2NecrologistStoryConnectionItem:_onDragEnd(param, pointerEventData)
	if not self._dragStarIndex then
		return
	end

	local startIndex = self._dragStarIndex

	self._dragStarIndex = nil

	local lineComp = self:_getLineComp()
	local endIndex = self:_getStarIndexByScreenPos(pointerEventData.position)

	if not endIndex or not self:_isValidPair(startIndex, endIndex) then
		lineComp:SetPointCount(0)
		self:_refreshStarLight(startIndex)

		if endIndex then
			self:_refreshStarLight(endIndex)
		end

		return
	end

	local key = self:_getPairKey(startIndex, endIndex)

	if self._lineDoneSet[key] then
		lineComp:SetPointCount(0)
		self:_refreshStarLight(startIndex)
		self:_refreshStarLight(endIndex)

		return
	end

	self._lineDoneSet[key] = true
	self._lineFinishCount = self._lineFinishCount + 1
	self._connectedStarSet[startIndex] = true
	self._connectedStarSet[endIndex] = true

	self:_setStarLight(startIndex, true)
	self:_setStarLight(endIndex, true)

	local startPos = self:_toLinePos(lineComp, self.starList[startIndex])
	local endPos = self:_toLinePos(lineComp, self.starList[endIndex])

	lineComp:SetPointCount(2)
	lineComp:SetPointAt(0, startPos.x, startPos.y)
	lineComp:SetPointAt(1, endPos.x, endPos.y)
	AudioMgr.instance:trigger(AudioEnum.NecrologistStory.play_ui_hero_skill_fight)

	if self._lineFinishCount >= 2 then
		self._isFinish = true

		self:onPlayFinish(true)
	end
end

function V4A2NecrologistStoryConnectionItem:_onDrag(param, pointerEventData)
	if not self._dragStarIndex then
		return
	end

	local lineComp = self:_getLineComp()
	local posX, posY = recthelper.screenPosToAnchorPos2(pointerEventData.position, lineComp.transform)

	lineComp:SetPointAt(1, posX, posY)
end

function V4A2NecrologistStoryConnectionItem:_getStarIndexByScreenPos(screenPos)
	for i = 1, 4 do
		local item = self.starList[i]

		if recthelper.screenPosInRect(item.go.transform, nil, screenPos.x, screenPos.y) then
			return i
		end
	end

	return nil
end

function V4A2NecrologistStoryConnectionItem:_getLineComp()
	if self._lineFinishCount >= 1 then
		return self.goLineComp2
	end

	return self.goLineComp1
end

function V4A2NecrologistStoryConnectionItem:_getPairKey(a, b)
	if b < a then
		a, b = b, a
	end

	return a .. "_" .. b
end

function V4A2NecrologistStoryConnectionItem:_isValidPair(a, b)
	local key = self:_getPairKey(a, b)

	return key == "1_4" or key == "2_3"
end

function V4A2NecrologistStoryConnectionItem:_toLinePos(lineComp, starItem)
	return recthelper.rectToRelativeAnchorPos(starItem.go.transform.position, lineComp.transform)
end

function V4A2NecrologistStoryConnectionItem:_setStarLight(index, isLight)
	local item = self.starList[index]

	if not item then
		return
	end

	gohelper.setActive(item.goLight, isLight)
	gohelper.setActive(item.goDark, not isLight)
end

function V4A2NecrologistStoryConnectionItem:_refreshStarLight(index)
	self:_setStarLight(index, self._connectedStarSet[index] == true)
end

function V4A2NecrologistStoryConnectionItem:caleHeight()
	return 420
end

function V4A2NecrologistStoryConnectionItem:isDone()
	return self._isFinish
end

function V4A2NecrologistStoryConnectionItem:onDestroy()
	if self._drag then
		self._drag:RemoveDragBeginListener()
		self._drag:RemoveDragEndListener()
		self._drag:RemoveDragListener()
	end
end

function V4A2NecrologistStoryConnectionItem.getResPath()
	return "ui/viewres/dungeon/rolestory/item/v4a2_rolestoryinteractitem.prefab"
end

return V4A2NecrologistStoryConnectionItem
