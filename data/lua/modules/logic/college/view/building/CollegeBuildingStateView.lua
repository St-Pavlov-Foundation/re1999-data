-- chunkname: @modules/logic/college/view/building/CollegeBuildingStateView.lua

module("modules.logic.college.view.building.CollegeBuildingStateView", package.seeall)

local CollegeBuildingStateView = class("CollegeBuildingStateView", BaseViewExtended)

function CollegeBuildingStateView:onInitView()
	self._txtTitle = gohelper.findChildText(self.viewGO_parent_obj, "Bottom/#go_TitleArea/#txt_Title")
	self._imageLv = gohelper.findChildImage(self.viewGO_parent_obj, "Bottom/#go_TitleArea/#txt_Title/#image_college_main_level")
	self._txtDesc = gohelper.findChildTextMesh(self.viewGO_parent_obj, "Bottom/#go_TitleArea/#txt_BuildingDesc")
	self._btnRecruit = gohelper.findChildButtonWithAudio(self.viewGO_parent_obj, "Bottom/#go_Btns/#btn_Recruit")
	self._btnRefresh = gohelper.findChildButtonWithAudio(self.viewGO_parent_obj, "Bottom/#go_Btns/#btn_Refresh")
	self._btnGoBuild = gohelper.findChildButtonWithAudio(self.viewGO_parent_obj, "Bottom/#go_Btns/#btn_GoBuild")
	self._btnGoUpGrade = gohelper.findChildButtonWithAudio(self.viewGO_parent_obj, "Bottom/#go_Btns/#btn_GoUpgrade")
	self._btnMilestone = gohelper.findChildButtonWithAudio(self.viewGO_parent_obj, "Bottom/#go_Btns/#btn_Milestone")
	self._btnMarket = gohelper.findChildButtonWithAudio(self.viewGO_parent_obj, "Bottom/#go_Btns/#btn_Market")
	self._goRecruit = self._btnRecruit.gameObject
	self._goRefresh = self._btnRefresh.gameObject
	self._goGoBuild = self._btnGoBuild.gameObject
	self._goGoUpgrade = self._btnGoUpGrade.gameObject
	self._goMilestone = self._btnMilestone.gameObject
	self._goMarket = self._btnMarket.gameObject
	self._goBuildInfo = gohelper.findChild(self.viewGO, "#go_BuildInfo")
	self._goInfoDispatch = gohelper.findChild(self.viewGO, "#go_InfoDispatch")
	self._goInfoBuff = gohelper.findChild(self.viewGO, "#go_InfoBuff")
	self._compList = {}

	table.insert(self._compList, MonoHelper.addNoUpdateLuaComOnceToGo(self._goBuildInfo, CollegeBuildingInfoView))
	table.insert(self._compList, MonoHelper.addNoUpdateLuaComOnceToGo(self._goInfoDispatch, CollegeBuildingActorSlotView))
	table.insert(self._compList, MonoHelper.addNoUpdateLuaComOnceToGo(self._goInfoBuff, CollegeBuildingRefinedPropView))
end

function CollegeBuildingStateView:addEvents()
	self._btnGoBuild:AddClickListener(self._btnGoBuildOnClick, self)
	self._btnGoUpGrade:AddClickListener(self._btnGoUpGradeOnClick, self)
	self._btnRecruit:AddClickListener(self._btnRecruitOnClick, self)
	self._btnRefresh:AddClickListener(self._btnRefreshOnClick, self)
	self._btnMilestone:AddClickListener(self._btnMilestoneOnClick, self)
	self._btnMarket:AddClickListener(self._btnMarketOnClick, self)
	self:addEventCb(CollegeController.instance, CollegeEvent.OnServerMsgUpdate, self.refresh, self)
	self:addEventCb(CollegeController.instance, CollegeEvent.BuildingViewTypeChange, self.refreshDesc, self)
end

function CollegeBuildingStateView:removeEvents()
	self._btnGoBuild:RemoveClickListener()
	self._btnGoUpGrade:RemoveClickListener()
	self._btnRecruit:RemoveClickListener()
	self._btnRefresh:RemoveClickListener()
	self._btnMilestone:RemoveClickListener()
	self._btnMarket:RemoveClickListener()
end

function CollegeBuildingStateView:_btnGoBuildOnClick()
	if not self._isEnough then
		GameFacade.showToast(ToastEnum.CollegeItemNotEnough)

		return
	end

	self:getParentView():switchViewType(CollegeBuildingView.ViewType.Upgrade)
end

function CollegeBuildingStateView:_btnGoUpGradeOnClick()
	if not self._isEnough then
		GameFacade.showToast(ToastEnum.CollegeItemNotEnough)

		return
	end

	self:getParentView():switchViewType(CollegeBuildingView.ViewType.Upgrade)
end

function CollegeBuildingStateView:_btnRecruitOnClick()
	ViewMgr.instance:openView(ViewName.CollegeRoleRecruitView)
end

function CollegeBuildingStateView:_btnRefreshOnClick()
	ViewMgr.instance:openView(ViewName.CollegeRoleRefinedView)
end

function CollegeBuildingStateView:_btnMilestoneOnClick()
	ViewMgr.instance:openView(ViewName.CollegeMilestoneView)
end

function CollegeBuildingStateView:_btnMarketOnClick()
	ViewMgr.instance:openView(ViewName.CollegeOrderView)
end

function CollegeBuildingStateView:onOpen()
	self:refresh()
end

function CollegeBuildingStateView:onClose()
	return
end

function CollegeBuildingStateView:onSetExclusiveViewVisible(state)
	self:setViewVisible(state)

	if not state then
		return
	end

	self:refresh()
end

function CollegeBuildingStateView:refresh()
	self:initData()
	self:refreshUI()
end

function CollegeBuildingStateView:initData()
	self._buildingMo = self.viewContainer.viewParam.data
	self._buildingCo = self._buildingMo.co
	self._buildingId = self._buildingMo.id
	self._buildingLv = self._buildingMo.level
	self._maxLvCo = CollegeConfig.instance:getBuildingMaxLvConfig(self._buildingId)
	self._maxLv = self._maxLvCo and self._maxLvCo.level or 0
	self._isMaxLv = self._buildingLv >= self._maxLv
	self._upgradeCost = self._buildingMo.upgradeCost
	self._isCanUse = self._buildingLv > 0
end

function CollegeBuildingStateView:refreshUI()
	self:refreshOtherBtn()
	gohelper.setActive(self._goGoBuild, not self._isCanUse)
	gohelper.setActive(self._goGoUpgrade, self._isCanUse and not self._isMaxLv)
	self:getParentView():refreshCost(self._upgradeCost)

	if not self._isMaxLv then
		self._isEnough = CollegeModel.instance:isEnoughItemsTb(self._upgradeCost)

		ZProj.UGUIHelper.SetGrayscale(self._goGoBuild, not self._isEnough)
		ZProj.UGUIHelper.SetGrayscale(self._goGoUpgrade, not self._isEnough)
	end

	self._txtTitle.text = self._buildingCo and self._buildingCo.name

	self:refreshDesc(self:getParentView()._viewType)
	CollegeIconHelper.setBuildingLv(self._imageLv, self._buildingLv)

	for _, comp in ipairs(self._compList) do
		comp:onUpdateMO(self._buildingMo)
	end
end

function CollegeBuildingStateView:refreshDesc(viewType)
	local showDesc = viewType == CollegeBuildingView.ViewType.Info and CollegeConfig.instance:getBuildingSlotInfo(self._buildingMo.id).maxSlotNum > 0

	gohelper.setActive(self._txtDesc, showDesc)

	if showDesc then
		local lvCo = self._buildingMo.lvCo or self._buildingMo.nextLvCo

		self._txtDesc.text = CollegeHelper.instance:getBuildingDesc(lvCo)
	end
end

function CollegeBuildingStateView:refreshOtherBtn()
	local buildingType = self._buildingCo.buildingType

	gohelper.setActive(self._goRefresh, self._isCanUse and buildingType == CollegeEnum.BuildingType.TrainCharacter)
	gohelper.setActive(self._goRecruit, self._isCanUse and buildingType == CollegeEnum.BuildingType.RecruitCharacter)
	gohelper.setActive(self._goMilestone, self._isCanUse and buildingType == CollegeEnum.BuildingType.OpenReward)
	gohelper.setActive(self._goMarket, self._isCanUse and buildingType == CollegeEnum.BuildingType.Market)
end

return CollegeBuildingStateView
