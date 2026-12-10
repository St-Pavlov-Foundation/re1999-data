-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterRankView.lua

module("modules.logic.tac.tac.view.outer.TacOuterRankView", package.seeall)

local TacOuterRankView = class("TacOuterRankView", BaseView)

function TacOuterRankView:onInitView()
	self._gorankItem = gohelper.findChild(self.viewGO, "root/#go_rankItem")
	self._scrollplayerRank = gohelper.findChildScrollRect(self.viewGO, "root/#scroll_playerRank")
	self._gocontent = gohelper.findChild(self.viewGO, "root/#scroll_playerRank/Viewport/#go_content")
	self._gomyRank = gohelper.findChild(self.viewGO, "root/#go_myRank")
	self._goempty = gohelper.findChild(self.viewGO, "root/#go_empty")
	self._gotopleft = gohelper.findChild(self.viewGO, "#go_topleft")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterRankView:addEvents()
	self:addEventCb(TacController.instance, TacOuterEvent.OnLineUpDataShow, self.openRecordPreviewView, self)
end

function TacOuterRankView:removeEvents()
	self:removeEventCb(TacController.instance, TacOuterEvent.OnLineUpDataShow, self.openRecordPreviewView, self)
end

function TacOuterRankView:openRecordPreviewView(userLineUpMo)
	if not userLineUpMo then
		return
	end

	local recordData = userLineUpMo:getRecordData()
	local param = {}
	local userId = TacOuterRankModel.instance:getTargetUserId()

	param.actorDataList = userLineUpMo:getRecordActorList()
	param.leaderId = recordData.commanderId
	param.viewAbLoader = self.viewContainer._abLoader
	param.isPlayIdle = true
	param.playerData = self:buildPlayerData(userId)
	param.userLineUpMo = userLineUpMo

	TacOuterModel.instance:setPlayMode(TacEnum.PlayMode.Pvp)

	local techIdList = userLineUpMo:getTechIdList()
	local eventEffectIdList = userLineUpMo:getEventEffectIdList()

	TacOuterTechModel.instance:updateTechPropDataList(techIdList, eventEffectIdList)
	TacController.instance:openTacOuterRecordPreviewView(param)
	TacOuterRankModel.instance:setTargetUserId(0)
end

function TacOuterRankView:buildPlayerData(userId)
	local rankData = TacOuterRankModel.instance:getTargetRankData(userId)
	local playerData = {}

	playerData.userId = userId
	playerData.name = rankData and rankData.playerName or ""
	playerData.portrait = rankData and rankData.portrait or 0

	return playerData
end

function TacOuterRankView:_editableInitView()
	gohelper.setActive(self._gorankItem, false)
end

function TacOuterRankView:onUpdateParam()
	return
end

function TacOuterRankView:onOpen()
	self:refreshUI()
end

function TacOuterRankView:refreshUI()
	if not self.myRankItem then
		self.myRankItem = {}
		self.myRankItem.go = gohelper.clone(self._gorankItem, self._gomyRank, "myRankItem")
		self.myRankItem.comp = MonoHelper.addLuaComOnceToGo(self.myRankItem.go, TacOuterRankItem)

		self.myRankItem.comp:init(self.myRankItem.go)
	end

	gohelper.setActive(self.myRankItem.go, true)

	local rankDataList = TacOuterRankModel.instance:getList()

	if #rankDataList == 0 then
		self:refreshEmptyDataUI()

		return
	end

	self.rankInfoMo = TacOuterRankModel.instance:getRankInfoMo()

	gohelper.setActive(self._goempty, #self.rankInfoMo.rankDataList == 1 and self.rankInfoMo.rankDataList[1].rankRate == 0)

	local myUserId = PlayerModel.instance:getMyUserId()
	local myRankData = TacOuterRankModel.instance:getTargetRankData(myUserId)

	if myRankData then
		self.myRankItem.comp:onUpdateMO(myRankData)
	end

	self.myRankItem.comp:setRankBgShowState(false)

	if #self.rankInfoMo.rankDataList == 1 and self.rankInfoMo.rankDataList[1].rankRate == 0 then
		self.myRankItem.comp:setRankNumShowState(false)
	end
end

function TacOuterRankView:refreshEmptyDataUI()
	gohelper.setActive(self._goempty, true)
	self.myRankItem.comp:onUpdateMO()
	self.myRankItem.comp:setRankBgShowState(false)
	self.myRankItem.comp:setRankNumShowState(false)
end

function TacOuterRankView:onClose()
	TacOuterModel.instance:setPlayMode(TacEnum.PlayMode.None)
end

function TacOuterRankView:onDestroyView()
	return
end

return TacOuterRankView
