-- chunkname: @modules/logic/summon/view/luckybag/SummonLuckyBagSelectViewContainer.lua

module("modules.logic.summon.view.luckybag.SummonLuckyBagSelectViewContainer", package.seeall)

local SummonLuckyBagSelectViewContainer = class("SummonLuckyBagSelectViewContainer", BaseViewContainer)

function SummonLuckyBagSelectViewContainer:buildViews()
	local views = {}

	table.insert(views, SummonLuckyBagSelectView.New())

	return views
end

return SummonLuckyBagSelectViewContainer
