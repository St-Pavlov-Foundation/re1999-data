-- chunkname: @modules/logic/tac/pve/view/levelroute/TacRouteComp.lua

module("modules.logic.tac.pve.view.levelroute.TacRouteComp", package.seeall)

local TacRouteComp = class("TacRouteComp", LuaCompBase)

function TacRouteComp:ctor(param)
	self._viewContainer = param.viewContainer
	self._nodeStartX = 266.6
	self._nodes = nil
	self._currentIndex = 1
	self._fillAmount = 0
	self._tweenId = nil
	self._callback = nil
	self._callbackObj = nil
end

function TacRouteComp:init(viewGO)
	self._txtRound = gohelper.findChildText(viewGO, "#txt_round")

	local scrollGO = gohelper.findChild(viewGO, "progress/Scroll View")
	local content = gohelper.findChild(scrollGO, "Viewport/Content")
	local item = gohelper.findChild(content, "#go_progressitem")

	self._imageFill = gohelper.findChildImage(content, "#image_fill")
	self._contentTransform = content.transform
	self._contentTransform.anchorMax = self._contentTransform.anchorMin
	self._nodeStep = recthelper.getWidth(item.transform) + 120
	self._nodeList = GameFacade.createSimpleListComp(scrollGO, GameFacade.createSimpleListParam(TacRouteItem, false), item, self._viewContainer)
end

function TacRouteComp:setRoute(difficultyId)
	self._nodes = TacPveConfig.instance:getRouteNodes(difficultyId)

	local nodeCount = #self._nodes

	recthelper.setWidth(self._contentTransform, self._nodeStartX * 2 + (nodeCount - 1) * self._nodeStep)
	self._nodeList.scrollRect:StopMovement()
end

function TacRouteComp:setRound(currentRound, totalRound, nodeResults)
	self._txtRound.text = string.format("%d/%d", currentRound, totalRound)

	local datas = {}
	local currentIndex = 1

	for index = 1, #self._nodes do
		local nodeConfig = self._nodes[index]

		table.insert(datas, {
			nodeConfig = nodeConfig,
			currentRound = currentRound,
			result = nodeResults[nodeConfig.node],
			isLoading = currentRound <= nodeConfig.node
		})

		if currentRound >= nodeConfig.node then
			currentIndex = index
		end
	end

	self._nodeList:setData(datas)

	for index = 1, #datas do
		local item = self._nodeList:getItemByIndex(index)

		recthelper.setAnchorX(item.transform, self._nodeStartX + (index - 1) * self._nodeStep)
	end

	local nodeX = self._nodeStartX + (currentIndex - 1) * self._nodeStep
	local contentWidth = recthelper.getWidth(self._contentTransform)

	self._currentIndex = currentIndex
	self._fillAmount = nodeX / contentWidth

	local previousNodeX = 0

	if currentIndex > 1 then
		previousNodeX = self._nodeStartX + (currentIndex - 2) * self._nodeStep
	end

	self:_onFillUpdate(previousNodeX / contentWidth)
end

function TacRouteComp:showDefaultState()
	for index = self._currentIndex, #self._nodes do
		local animator = self._nodeList:getItemByIndex(index):getRootAnimator()

		animator.enabled = true

		animator:Play("normal", 0, 1)
		animator:Update(0)

		animator.enabled = false
	end
end

function TacRouteComp:playOpenAnimation()
	self._nodeList:setRefreshAnimation(true, 0.1, 1, -self._currentIndex * 0.1, "normal")

	for index = self._currentIndex, #self._nodes do
		self._nodeList:tryPlayShowAnim(self._nodeList:getItemByIndex(index))
	end

	self._nodeList:setRefreshAnimation(false)

	local animator = self._nodeList:getItemByIndex(#self._nodes):getRootAnimator()

	return (#self._nodes - self._currentIndex) * 0.1 + animator:GetCurrentAnimatorStateInfo(0).length
end

function TacRouteComp:playProgress(callback, callbackObj)
	self._callback = callback
	self._callbackObj = callbackObj

	self._nodeList.scrollRect:StopMovement()

	self._tweenId = ZProj.TweenHelper.DOTweenFloat(self._imageFill.fillAmount, self._fillAmount, 0.2, self._onFillUpdate, self._onFillFinish, self, nil, EaseType.OutQuad)
end

function TacRouteComp:_onFillUpdate(value)
	self._imageFill.fillAmount = value

	local scrollRect = self._nodeList.scrollRect
	local contentWidth = recthelper.getWidth(self._contentTransform)
	local viewportWidth = recthelper.getWidth(scrollRect.viewport)

	if #self._nodes < 5 then
		recthelper.setAnchorX(self._contentTransform, (viewportWidth - contentWidth) / 2)

		return
	end

	local scrollWidth = contentWidth - viewportWidth
	local position = 0

	if scrollWidth > 0 then
		position = GameUtil.clamp((value * contentWidth - viewportWidth / 2) / scrollWidth, 0, 1)
	end

	scrollRect.horizontalNormalizedPosition = position
end

function TacRouteComp:_onFillFinish()
	self._tweenId = nil

	self._nodeList:getItemByIndex(self._currentIndex):playStateAnimation(self._onProgressFinish, self)
end

function TacRouteComp:_onProgressFinish()
	TaskDispatcher.runDelay(self._finishProgress, self, 1)
end

function TacRouteComp:_finishProgress()
	local callback, callbackObj = self._callback, self._callbackObj

	self._callback = nil
	self._callbackObj = nil

	callback(callbackObj)
end

function TacRouteComp:stopAnimation()
	TaskDispatcher.cancelTask(self._finishProgress, self)

	if self._tweenId then
		ZProj.TweenHelper.KillById(self._tweenId, false)

		self._tweenId = nil
	end

	for index = 1, #self._nodes do
		self._nodeList:getItemByIndex(index):getRootAnimatorPlayer():Stop()
	end

	self._callback = nil
	self._callbackObj = nil
end

return TacRouteComp
