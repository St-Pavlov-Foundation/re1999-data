-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelGetView.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelGetView", package.seeall)

local Act191WheelGetView = class("Act191WheelGetView", BaseView)

function Act191WheelGetView:onInitView()
	self._scrollHero = gohelper.findChildScrollRect(self.viewGO, "root/#scroll_Hero")
	self._goContent = gohelper.findChild(self.viewGO, "root/#scroll_Hero/Viewport/#go_Content")
	self._scrollReward = gohelper.findChildScrollRect(self.viewGO, "root/#scroll_Reward")
	self._goEnhanceItem = gohelper.findChild(self.viewGO, "root/#scroll_Reward/Viewport/Content/#go_EnhanceItem")
	self._goTips = gohelper.findChild(self.viewGO, "root/#go_Tips")
	self._txtTips = gohelper.findChildText(self.viewGO, "root/#go_Tips/#txt_Tips")
	self._gotopright = gohelper.findChild(self.viewGO, "root/#go_topright")
	self._txtCoin = gohelper.findChildText(self.viewGO, "root/#go_topright/Coin/#txt_Coin")
	self._goFlyEffect = gohelper.findChild(self.viewGO, "root/#go_topright/#go_FlyEffect")
	self._gotopleft = gohelper.findChild(self.viewGO, "root/#go_topleft")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function Act191WheelGetView:onClickModalMask()
	if self.flying then
		self:interruptFlyAnim()
	end

	if self.hasHero and self.hasEnhance then
		self.hasHero = false

		gohelper.setActive(self._scrollHero, false)
		gohelper.setActive(self._scrollReward, true)

		if self.enhcance2Coin > 0 then
			self:_playEnhanceFly()
		end

		return
	end

	self:closeThis()
end

function Act191WheelGetView:_editableInitView()
	self.actId = Activity191Model.instance:getActId()
	self.effectCoinAdd = gohelper.findChild(self.viewGO, "root/#go_topright/Coin/#effect_CoinAdd")
	self.imageCoinPos = gohelper.findChildSingleImage(self.viewGO, "root/#go_topright/Coin/image").transform.position

	gohelper.setActive(self._goFlyEffect, false)

	self.flyEffectTblList = {}
	self._coinTweenId = nil

	gohelper.setActive(self._goTips, false)
end

function Act191WheelGetView:onOpen()
	self.hero2Coin = 0
	self.enhcance2Coin = 0
	self.hasHero = false
	self.hasEnhance = false
	self.exchangeHeroItemList = {}
	self.exchangeCoinList = {}
	self.rewards = self.viewParam

	for i = 1, #self.rewards do
		local mo = self.rewards[i]

		if mo.type == Activity191Enum.WheelRewardType.Hero then
			local go = self:getResInst(Activity191Enum.PrefabPath.HeroHeadItem, self._goContent)
			local item = MonoHelper.addNoUpdateLuaComOnceToGo(go, Act191HeroHeadItem)

			item:setData(mo.heroId)

			self.hasHero = true
		elseif mo.type == Activity191Enum.WheelRewardType.Hero2Coin then
			local go = self:getResInst(Activity191Enum.PrefabPath.HeroHeadItem, self._goContent)
			local item = MonoHelper.addNoUpdateLuaComOnceToGo(go, Act191HeroHeadItem)

			item:setData(mo.heroId)

			self.hero2Coin = self.hero2Coin + mo.coin
			self.hasHero = true
			self.exchangeHeroItemList[#self.exchangeHeroItemList + 1] = item
			self.exchangeCoinList[#self.exchangeCoinList + 1] = mo.coin
		elseif mo.type == Activity191Enum.WheelRewardType.Enhance then
			self.hasEnhance = true

			local enhanceCo = Activity191Config.instance:getEnhanceCo(self.actId, mo.enhanceId)

			if enhanceCo then
				local go = gohelper.cloneInPlace(self._goEnhanceItem)
				local simageIcon = gohelper.findChildSingleImage(go, "simage_Icon")

				simageIcon:LoadImage(ResUrl.getAct174BuffIcon(enhanceCo.icon))

				local txtDesc = gohelper.findChildText(go, "scroll_desc/Viewport/go_content/txt_Desc")

				txtDesc.text = enhanceCo.desc
			end
		elseif mo.type == Activity191Enum.WheelRewardType.Enhance2Coin then
			self.enhcance2Coin = self.enhcance2Coin + mo.coin
		end
	end

	gohelper.setActive(self._goEnhanceItem, false)
	gohelper.setActive(self._scrollHero, self.hasHero)
	gohelper.setActive(self._scrollReward, not self.hasHero)

	local gameInfo = Activity191Model.instance:getActInfo():getGameInfo()

	self.finalCoin = gameInfo.coin
	self.coinValue = gameInfo.coin - self.hero2Coin - self.enhcance2Coin
	self.flyTargetCoin = nil
	self._txtCoin.text = self.coinValue

	if next(self.exchangeHeroItemList) then
		self.flying = true
		self.flyTargetCoin = self.finalCoin - self.enhcance2Coin

		TaskDispatcher.runDelay(self.delayExchange, self, 0.3)
	elseif not self.hasHero and self.enhcance2Coin > 0 then
		self:_playEnhanceFly()
	end
end

function Act191WheelGetView:onDestroyView()
	self:_stopFlyAnim()
end

function Act191WheelGetView:_stopFlyAnim()
	TaskDispatcher.cancelTask(self.delayExchange, self)
	TaskDispatcher.cancelTask(self.delayFly, self)
	TaskDispatcher.cancelTask(self.delayEnhanceFly, self)
	TaskDispatcher.cancelTask(self.delayUpdateCoin, self)
	TaskDispatcher.cancelTask(self.endFly, self)

	if self._coinTweenId then
		ZProj.TweenHelper.KillById(self._coinTweenId)

		self._coinTweenId = nil
	end

	self.flying = false

	self:_hideFlyEffect()
end

function Act191WheelGetView:interruptFlyAnim()
	self:_stopFlyAnim()

	if self.flyTargetCoin then
		self.coinValue = self.flyTargetCoin
		self._txtCoin.text = self.coinValue
	end
end

function Act191WheelGetView:_playEnhanceFly()
	self._txtTips.text = luaLang("act191wheelgetview_exchange1")

	gohelper.setActive(self._goTips, true)

	self.flyTargetCoin = self.finalCoin

	TaskDispatcher.runDelay(self.delayEnhanceFly, self, 0.3)
end

function Act191WheelGetView:delayEnhanceFly()
	self.flying = true

	local parentTrs = self._goFlyEffect.transform

	if not self.enhanceFlyTbl then
		local tbl = self:getUserDataTb_()

		tbl.go = gohelper.cloneInPlace(self._goFlyEffect)
		tbl.comp = tbl.go:GetComponent(typeof(UnityEngine.UI.UIFlying))
		self.enhanceFlyTbl = tbl
	end

	local startPos = recthelper.rectToRelativeAnchorPos(self._goTips.transform.position, parentTrs)

	self.enhanceFlyTbl.comp.startPosition = startPos

	gohelper.setActive(self.enhanceFlyTbl.go, true)
	self.enhanceFlyTbl.comp:StartFlying()
	TaskDispatcher.runDelay(self.delayUpdateCoin, self, 0.66)
	TaskDispatcher.runDelay(self.endFly, self, 1.16)
end

function Act191WheelGetView:delayExchange()
	self._txtTips.text = luaLang("act191wheelgetview_exchange1")

	gohelper.setActive(self._goTips, true)

	for i, item in ipairs(self.exchangeHeroItemList) do
		local coin = self.exchangeCoinList[i]

		item:setExchange(coin)
	end

	TaskDispatcher.runDelay(self.delayFly, self, 0.16)
end

function Act191WheelGetView:delayFly()
	local parentTrs = self._goFlyEffect.transform

	for i, item in ipairs(self.exchangeHeroItemList) do
		local tbl = self.flyEffectTblList[i]

		if not tbl then
			tbl = self:getUserDataTb_()
			tbl.go = gohelper.cloneInPlace(self._goFlyEffect)
			tbl.comp = tbl.go:GetComponent(typeof(UnityEngine.UI.UIFlying))
			self.flyEffectTblList[i] = tbl
		end

		local startPos = recthelper.rectToRelativeAnchorPos(item.go.transform.position, parentTrs)

		tbl.comp.startPosition = startPos

		gohelper.setActive(tbl.go, true)
		tbl.comp:StartFlying()
	end

	TaskDispatcher.runDelay(self.delayUpdateCoin, self, 0.66)
	TaskDispatcher.runDelay(self.endFly, self, 1.16)
end

function Act191WheelGetView:delayUpdateCoin()
	self._coinTweenId = ZProj.TweenHelper.DOTweenFloat(self.coinValue, self.flyTargetCoin, 0.5, self.onCoinTweenUpdate, self.onCoinTweenDone, self, nil, EaseType.OutQuart)
end

function Act191WheelGetView:onCoinTweenUpdate(value)
	self.coinValue = value
	self._txtCoin.text = math.floor(value)
end

function Act191WheelGetView:onCoinTweenDone()
	self._coinTweenId = nil
	self.coinValue = self.flyTargetCoin
	self._txtCoin.text = self.coinValue
end

function Act191WheelGetView:endFly()
	gohelper.setActive(self._goTips, false)

	self.flying = false

	self:_hideFlyEffect()
end

function Act191WheelGetView:_hideFlyEffect()
	for i, _ in ipairs(self.exchangeHeroItemList) do
		local tbl = self.flyEffectTblList[i]

		if tbl then
			gohelper.setActive(tbl.go, false)
		end
	end

	if self.enhanceFlyTbl then
		gohelper.setActive(self.enhanceFlyTbl.go, false)
	end
end

return Act191WheelGetView
