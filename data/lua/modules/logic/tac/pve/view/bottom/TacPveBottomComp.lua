-- chunkname: @modules/logic/tac/pve/view/bottom/TacPveBottomComp.lua

module("modules.logic.tac.pve.view.bottom.TacPveBottomComp", package.seeall)

local TacPveBottomComp = class("TacPveBottomComp", LuaCompBase)

function TacPveBottomComp:ctor(param)
	self._viewContainer = param.viewContainer
	self._topComp = param.topComp
	self._dragComp = param.dragComp
	self._dragEnabled = true
	self._guideDragLimitGuideId = 42201
	self._guideDragLimitSteps = {
		[28] = {
			fromIndex = 2,
			targetSlotIndex = 1
		},
		[30] = {
			fromIndex = 1,
			allowBattleField = true
		}
	}
end

function TacPveBottomComp:init(viewGO)
	self._animator = viewGO:GetComponent(typeof(UnityEngine.Animator))
	self._goButtons = gohelper.findChild(viewGO, "interaction")
	self._btnHire = gohelper.findChildButtonWithAudio(self._goButtons, "#btn_Hire")
	self._btnAdd = gohelper.findChildButtonWithAudio(self._goButtons, "#btn_Add")
	self._btnTechnology = gohelper.findChildButtonWithAudio(self._goButtons, "#btn_Talent")
	self._txtTechnologyCost = gohelper.findChildTextMesh(self._goButtons, "#btn_Talent/cost/#txt_Cost")
	self._txtTechnologyLevel = gohelper.findChildTextMesh(self._goButtons, "#btn_Talent/lv/#txt_lv")
	self._goTechnologyExpBg = gohelper.findChild(self._goButtons, "#btn_Talent/expbg")
	self._txtTechnologyExp = gohelper.findChildTextMesh(self._goTechnologyExpBg, "#txt_exp")
	self._goTechnologyProgress = gohelper.findChild(self._goButtons, "#btn_Talent/progress")
	self._imageTechnologyProgress = gohelper.findChildImage(self._goTechnologyProgress, "#image_progress")
	self._technologyCostColor = self._txtTechnologyCost.color
	self._txtHireCost = gohelper.findChildTextMesh(self._goButtons, "#btn_Hire/cost/#txt_Cost")
	self._txtHireDiscount = gohelper.findChildTextMesh(self._goButtons, "#btn_Hire/cost/#txt_discount")
	self._txtHireFree = gohelper.findChildTextMesh(self._goButtons, "#btn_Hire/cost/#txt_free")
	self._txtAddCost = gohelper.findChildTextMesh(self._goButtons, "#btn_Add/cost/#txt_Cost")
	self._addCostAnchorX = recthelper.getAnchorX(self._txtAddCost.transform)
	self._goAddGoldIcon = gohelper.findChild(self._txtAddCost.gameObject, "#image_icon")
	self._goAddLifeIcon = gohelper.findChild(self._txtAddCost.gameObject, "#image_lifeIcon")
	self._txtAddLevel = gohelper.findChildTextMesh(self._goButtons, "#btn_Add/lv/#txt_lv")
	self._hireCostColor = self._txtHireCost.color
	self._addCostColor = self._txtAddCost.color
	self._lackGoldColor = GameUtil.parseColor("#ff846c")
	self._goSellL = gohelper.findChild(viewGO, "SellL")
	self._goSellR = gohelper.findChild(viewGO, "SellR")
	self._txtSellL = gohelper.findChildTextMesh(self._goSellL, "cost/#txt_Cost")
	self._txtSellR = gohelper.findChildTextMesh(self._goSellR, "cost/#txt_Cost")

	local content = gohelper.findChild(viewGO, "#go_ChessRoot/#go_ChessContent")
	local item = gohelper.findChild(content, "#go_ChessItem")
	local listParam = GameFacade.createSimpleListParam(TacPveRecruitItem, false, self)

	self._recruitList = GameFacade.createSimpleListComp(content, listParam, item, self._viewContainer)

	self._recruitList:setOnClickItem(self._onClickChess, self)
	self:_setSellVisible(false)
end

function TacPveBottomComp:addEventListeners()
	self:addClickCb(self._btnHire, self._onClickHire, self)
	self:addClickCb(self._btnAdd, self._onClickAdd, self)
	self:addClickCb(self._btnTechnology, self._onClickTechnology, self)
end

function TacPveBottomComp:onOpen()
	self._world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	self:addEventCb(self._world, TacPveEvent.OnRecruitChange_TacPve, self._refreshRecruitList, self)
	self:addEventCb(self._world, TacPveEvent.OnFreeRecruitCountChange_TacPve, self._refreshHireButton, self)
	self:addEventCb(self._world, TacPveEvent.OnChessLimitChange_TacPve, self._refreshExpandButton, self)
	self:addEventCb(self._world, TacPveEvent.OnUpgradeRuleChange_TacPve, self._refreshExpandButton, self)
	self:addEventCb(self._world, TacPveEvent.OnPlayerHpChange_TacPve, self._refreshExpandButton, self)
	self:addEventCb(self._world, TacPveEvent.OnGoldChange_TacPve, self._refreshButtons, self)
	self:addEventCb(self._world, TacPveEvent.OnTechChoicesGenerated_TacPve, self._refreshTechnologyButton, self)
	self:addEventCb(self._world, TacPveEvent.OnTechSelect_TacPve, self._refreshTechnologyButton, self)
	self:addEventCb(self._world, TacPveEvent.OnTechExpChange_TacPve, self._refreshTechnologyButton, self)
	self:_refreshRecruitList()
	self:_refreshButtons()
end

function TacPveBottomComp:onClose()
	self:_stopDrag()
	self:_closeRecruitConfirm()

	self._world = nil
end

function TacPveBottomComp:onDisable()
	self:_stopDrag()
	self:_closeRecruitConfirm()
end

function TacPveBottomComp:_onClickChess(item)
	if self._dragComp:isDragging() or self:_getGuideDragLimit() then
		return
	end

	local chess = item.data.chess

	if chess then
		ViewMgr.instance:openView(ViewName.TacActorCardView, {
			showAttributeSources = true,
			actor = self._world.actorSystem:getChessActors(chess)[1],
			chessType = chess.chessId,
			level = chess.level,
			loader = self._world.resMgr.resLoader
		})
	end
end

function TacPveBottomComp:_onClickHire()
	if self._world.playerMgr.leaderId == 20005 and self._world.leaderSkill20005.chessId == 0 and self._world.formation:canRecruitChess() then
		GameFacade.showOptionMessageBox(MessageBoxIdDefine.TacRecruitWithoutStarConfirm, MsgBoxEnum.BoxType.Yes_No, MsgBoxEnum.optionType.Daily, self._recruitChess, nil, self._onRecruitConfirmOpen, self, nil, self)

		return
	end

	self:_recruitChess()
end

function TacPveBottomComp:_onRecruitConfirmOpen(view)
	self._recruitConfirmView = view
end

function TacPveBottomComp:_closeRecruitConfirm()
	local view = self._recruitConfirmView

	self._recruitConfirmView = nil

	if view and view.viewParam.messageBoxId == MessageBoxIdDefine.TacRecruitWithoutStarConfirm and view.viewParam.yesCallbackObj == self then
		view:closeThis()
	end
end

function TacPveBottomComp:_recruitChess()
	self._recruitConfirmView = nil

	if not self._world or not self._dragEnabled or not self._btnHire.gameObject.activeInHierarchy then
		return
	end

	local formation = self._world.formation
	local chess, slotIndex = formation:recruitChess()

	if chess then
		AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_yuzhou_ball_star)

		if slotIndex then
			local item = self._recruitList:getItemByIndex(slotIndex)
			local isStarChess = self._world.leaderSkill20005:isStarChess(chess.chessId)

			item:getRootAnimator():Play(isStarChess and "up" or "add", 0, 0)
		else
			self._topComp:playChessAnimation("add")
		end
	elseif not formation:hasRecruitSpace() then
		GameFacade.showToast(ToastEnum.TacRecruitSpaceFull)
	elseif not self._world.currency:hasEnoughGold(formation:getRecruitCost()) then
		GameFacade.showToastString(GameUtil.getSubPlaceholderLuaLang(luaLang("tac_1")))
	end
end

function TacPveBottomComp:_onClickAdd()
	local chessCapacity = self._world.chessCapacity

	if not chessCapacity:upgrade() and chessCapacity.level < chessCapacity:getMaxLevelLimit() then
		local langKey = chessCapacity:getLifeCost() > 0 and "tac_3" or "tac_1"

		GameFacade.showToastString(GameUtil.getSubPlaceholderLuaLang(luaLang(langKey)))
	end
end

function TacPveBottomComp:_onClickTechnology()
	local tech = self._world.techMgr

	if #tech.choices == 0 and not tech:tryStartTraining() then
		if not self._world.currency:hasEnoughGold(tech:getTrainingCost()) then
			GameFacade.showToastString(GameUtil.getSubPlaceholderLuaLang(luaLang("tac_1")))
		end

		return
	end

	ViewMgr.instance:openView(ViewName.TacPveTechSelectView)
end

function TacPveBottomComp:_refreshRecruitList(mergedChess)
	self:_stopDrag()
	self._recruitList:setData(self._world.formation.slots)

	if mergedChess then
		for _, item in ipairs(self._recruitList:getItems()) do
			if item.data.chess == mergedChess then
				item:playMergeAnimation()

				break
			end
		end
	end
end

function TacPveBottomComp:_refreshButtons()
	self:_refreshHireButton()
	self:_refreshExpandButton()
	self:_refreshTechnologyButton()
end

function TacPveBottomComp:_refreshHireButton()
	local formation = self._world.formation
	local freeCount = formation.freeRecruitCount
	local isFree = freeCount > 0
	local cost = formation:getRecruitCost()
	local showDiscount = not isFree and cost < formation.baseRecruitCost

	gohelper.setActive(self._txtHireFree.gameObject, isFree)
	gohelper.setActive(self._txtHireCost.gameObject, not isFree)
	gohelper.setActive(self._txtHireDiscount.gameObject, showDiscount)

	if isFree then
		self._txtHireFree.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("TacPveBottomComp_2"), freeCount)

		return
	end

	if showDiscount then
		self._txtHireDiscount.text = tostring(formation.baseRecruitCost)
	end

	self._txtHireCost.text = tostring(cost)
	self._txtHireCost.color = self._world.currency:hasEnoughGold(cost) and self._hireCostColor or self._lackGoldColor
end

function TacPveBottomComp:_refreshExpandButton()
	local chessCapacity = self._world.chessCapacity
	local lifeCost = chessCapacity:getLifeCost()
	local useLife = lifeCost > 0
	local isMax = chessCapacity.level >= chessCapacity:getMaxLevelLimit()

	gohelper.setActive(self._goAddGoldIcon, not isMax and not useLife)
	gohelper.setActive(self._goAddLifeIcon, not isMax and useLife)
	recthelper.setAnchorX(self._txtAddCost.transform, isMax and 0 or self._addCostAnchorX)

	local cost = useLife and lifeCost or TacPveConfig.instance:getBattlefieldConfig(chessCapacity.level).cost
	local hasEnough = isMax or chessCapacity:canUpgrade() ~= nil

	self._txtAddCost.text = isMax and GameUtil.getSubPlaceholderLuaLang(luaLang("TacPveBottomComp_1")) or tostring(cost)
	self._txtAddCost.color = hasEnough and self._addCostColor or self._lackGoldColor
	self._txtAddLevel.text = "Lv." .. chessCapacity.level
end

function TacPveBottomComp:_refreshTechnologyButton()
	local tech = self._world.techMgr
	local config = TacPveConfig.instance:getTechnologyConfig(tech.level)
	local hasChoices = #tech.choices > 0
	local isMax = config.totalExp == 0
	local cost = tech:getTrainingCost()
	local showLackGold = not hasChoices and not self._world.currency:hasEnoughGold(cost)

	self._btnTechnology.button.interactable = hasChoices or tech:canGenerateChoices() ~= nil
	self._txtTechnologyCost.text = tostring(cost)
	self._txtTechnologyCost.color = showLackGold and self._lackGoldColor or self._technologyCostColor
	self._txtTechnologyLevel.text = "Lv." .. tech.level

	gohelper.setActive(self._goTechnologyExpBg, not isMax)
	gohelper.setActive(self._goTechnologyProgress, not isMax)

	if not isMax then
		self._txtTechnologyExp.text = string.format("%d/%d", tech.exp, config.totalExp)
		self._imageTechnologyProgress.fillAmount = tech.exp / config.totalExp
	end
end

function TacPveBottomComp:setDragEnabled(enabled)
	self._dragEnabled = enabled

	if not enabled then
		self:_stopDrag()
		self:_closeRecruitConfirm()
	end
end

function TacPveBottomComp:onBeginDrag(item, pointerEventData)
	if not self._dragEnabled or self._dragComp:isDragging() or not item.data.chess then
		return
	end

	local limit = self:_getGuideDragLimit()

	if limit and limit.fromIndex and item.itemIndex ~= limit.fromIndex then
		return
	end

	item:setDragging(true)
	self._dragComp:beginDrag(item.data.chess, item.viewGO, pointerEventData, pointerEventData.position, self, self._onDragComplete, self._onDragCleanup, item)
end

function TacPveBottomComp:_onDragComplete(chess, dropPosition, screenPosition, item)
	local fromIndex = item.itemIndex
	local isSell = self:isSellPosition(screenPosition)
	local slotIndex = self:getDropSlotIndex(screenPosition)
	local isUIPosition = self:isDragUIPosition(screenPosition)

	if not self:_canDropInGuide(isSell, slotIndex, isUIPosition) then
		return
	end

	local formation = self._world.formation

	if isSell then
		if not formation:sellSlotChess(fromIndex) then
			GameFacade.showToast(ToastEnum.TacHeroCommanderCannotSell)
		end
	elseif slotIndex then
		if slotIndex ~= fromIndex then
			local targetChess = formation.slots[slotIndex].chess

			if formation:canMergeChess(chess, targetChess) then
				formation:mergeChess(chess, targetChess)
			else
				formation:swapSlotChess(fromIndex, slotIndex)
			end
		end
	elseif not isUIPosition then
		local gridIds, targetChess = formation:getPlacementGridIds(chess, dropPosition)

		if gridIds then
			if formation:canMergeChess(chess, targetChess) then
				formation:mergeChess(chess, targetChess)
			else
				formation:deployChess(fromIndex, gridIds, targetChess)
				self._topComp:playChessAnimation("add")
				AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_gudu_kaishi)
			end
		elseif not formation:canDeployChess() then
			local gridId, campId = self._world.battleWorld.formationBoard:screenToGridId(dropPosition)

			if gridId and campId == TacBattleAssetEnum.CampId.Player and not formation:getChessAtGrid(gridId) then
				self._topComp:playChessAnimation("error")
			end
		end
	end
end

function TacPveBottomComp:_getGuideDragLimit()
	if GuideController.instance:isForbidGuides() then
		return nil
	end

	local guideMO = GuideModel.instance:getById(self._guideDragLimitGuideId)

	if not guideMO or guideMO.currStepId <= 0 then
		return nil
	end

	return self._guideDragLimitSteps[guideMO.currStepId]
end

function TacPveBottomComp:_canDropInGuide(isSell, slotIndex, isUIPosition)
	local limit = self:_getGuideDragLimit()

	if not limit then
		return true
	end

	if isSell then
		return false
	end

	if limit.targetSlotIndex then
		return slotIndex == limit.targetSlotIndex
	end

	if limit.allowBattleField then
		return not slotIndex and not isUIPosition
	end

	return true
end

function TacPveBottomComp:_onDragCleanup(item)
	item:setDragging(false)
end

function TacPveBottomComp:_stopDrag()
	self._dragComp:cancelDrag(self)
end

function TacPveBottomComp:showMergeTargets(chess)
	local hasTarget = false

	for _, item in ipairs(self._recruitList:getItems()) do
		local visible = chess ~= nil and self._world.formation:canMergeChess(chess, item.data.chess)

		item:setMergeVisible(visible)

		hasTarget = hasTarget or visible
	end

	return hasTarget
end

function TacPveBottomComp:setSellChess(chess)
	if chess then
		local currency = self._world.currency
		local balance = currency:getBalanceAfterChange(self._world.formation:getSellPrice(chess.level))
		local price = "+" .. balance - currency.gold

		self._txtSellL.text = price
		self._txtSellR.text = price
	end

	self:_setSellVisible(chess ~= nil)
end

function TacPveBottomComp:isDragUIPosition(position)
	local bounds = self._recruitList:getItemByIndex(1).transform
	local localPosition = recthelper.screenPosToAnchorPos(position, bounds)

	return localPosition.y <= bounds.rect.yMax + 10
end

function TacPveBottomComp:isSellPosition(position)
	return recthelper.screenPosInRect(self._goSellL.transform, nil, position.x, position.y) or recthelper.screenPosInRect(self._goSellR.transform, nil, position.x, position.y)
end

function TacPveBottomComp:getDropSlotIndex(position)
	for index, item in ipairs(self._recruitList:getItems()) do
		if recthelper.screenPosInRect(item.transform, nil, position.x, position.y) then
			return index
		end
	end
end

function TacPveBottomComp:_setSellVisible(visible)
	gohelper.setActive(self._goButtons, not visible)
	gohelper.setActive(self._goSellL, visible)
	gohelper.setActive(self._goSellR, visible)
	self._animator:Play(visible and "to_scell" or "to_main", 0, 0)
end

return TacPveBottomComp
