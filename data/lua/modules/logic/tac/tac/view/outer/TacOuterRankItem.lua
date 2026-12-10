-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterRankItem.lua

module("modules.logic.tac.tac.view.outer.TacOuterRankItem", package.seeall)

local TacOuterRankItem = class("TacOuterRankItem", ListScrollCellExtend)

function TacOuterRankItem:onInitView()
	self._gobg = gohelper.findChild(self.viewGO, "#bg")
	self._txtRankNum = gohelper.findChildText(self.viewGO, "#txt_RankNum")
	self._goRankTop = gohelper.findChild(self.viewGO, "#go_RankTop")
	self._imagerank = gohelper.findChildImage(self.viewGO, "#go_RankTop/#image_rank")
	self._simagehead = gohelper.findChildSingleImage(self.viewGO, "#simage_head")
	self._txtname = gohelper.findChildText(self.viewGO, "#txt_name")
	self._txtwinCount = gohelper.findChildText(self.viewGO, "go_winCount/#txt_winCount")
	self._txtRankStr = gohelper.findChildText(self.viewGO, "go_rank/#txt_RankStr")
	self._btndetail = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_detail")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterRankItem:addEvents()
	self._btndetail:AddClickListener(self._btnDetailOnClick, self)
end

function TacOuterRankItem:removeEvents()
	self._btndetail:RemoveClickListener()
end

function TacOuterRankItem:_btnDetailOnClick()
	local targetUserId = TacOuterRankModel.instance:getTargetUserId()

	if targetUserId == self.mo.userId then
		return
	end

	Activity249Rpc.instance:sendGetAct249PvpPlayerDetailRequest(TacOuterModel.instance:getActivityId(), self.mo.userId)
	TacOuterRankModel.instance:setTargetUserId(self.mo.userId)
end

function TacOuterRankItem:_editableInitView()
	gohelper.setActive(self.viewGO, true)

	self._animator = self.viewGO:GetComponent(typeof(UnityEngine.Animator))
end

function TacOuterRankItem:onUpdateMO(mo)
	if not self.liveHeadIcon then
		local commonLiveIcon = IconMgr.instance:getCommonLiveHeadIcon(self._simagehead)

		self.liveHeadIcon = commonLiveIcon
	end

	if mo == nil then
		self:showPlayerInfo()

		return
	end

	self.isClick = false
	self.mo = mo
	self._txtRankNum.text = self.mo.rank

	if self.mo.rank <= 3 then
		UISpriteSetMgr.instance:setTacIconSprite(self._imagerank, "tac_rank_" .. self.mo.rank)
	end

	gohelper.setActive(self._goRankTop, self.mo.rank <= 3)
	gohelper.setActive(self._txtRankNum.gameObject, self.mo.rank > 3)
	self.liveHeadIcon:setLiveHead(self.mo.portrait)

	self._txtname.text = self.mo.playerName
	self._txtwinCount.text = self.mo.wins > 0 and self.mo.rankRate > 0 and self.mo.wins or "--"
	self._txtRankStr.text = self.mo.rankRate == 0 and luaLang("tac_rank_notInRank") or GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("tac_rank"), self.mo.rankRate / 10)

	gohelper.setActive(self._btndetail.gameObject, self.mo.rankRate > 0)
end

function TacOuterRankItem:showPlayerInfo()
	gohelper.setActive(self._btndetail.gameObject, false)

	self._txtwinCount.text = "--"
	self._txtRankStr.text = luaLang("tac_rank_notInRank")

	local playerInfo = PlayerModel.instance:getPlayinfo()

	self._txtname.text = playerInfo.name

	self.liveHeadIcon:setLiveHead(playerInfo.portrait)
end

function TacOuterRankItem:setRankBgShowState(state)
	gohelper.setActive(self._gobg, state)
end

function TacOuterRankItem:setRankNumShowState(state)
	gohelper.setActive(self._goRankTop, state)
	gohelper.setActive(self._txtRankNum.gameObject, state)
end

function TacOuterRankItem:getAnimator()
	return self._animator
end

function TacOuterRankItem:onDestroyView()
	return
end

return TacOuterRankItem
