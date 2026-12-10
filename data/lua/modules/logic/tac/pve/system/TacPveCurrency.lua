-- chunkname: @modules/logic/tac/pve/system/TacPveCurrency.lua

module("modules.logic.tac.pve.system.TacPveCurrency", package.seeall)

local TacPveCurrency = class("TacPveCurrency", QComponent)

function TacPveCurrency:onInitData(gold, eventToken)
	self.gold = gold
	self.eventToken = eventToken or 0
	self._extraGoldCounts = {}
end

function TacPveCurrency:onRelease()
	self._extraGoldCounts = nil
end

function TacPveCurrency:setExtraGoldCount(sourceId, count)
	self._extraGoldCounts[sourceId] = count
end

function TacPveCurrency:removeExtraGoldCount(sourceId)
	self._extraGoldCounts[sourceId] = nil
end

function TacPveCurrency:getExtraGoldCount()
	local extra = 0

	for _, count in pairs(self._extraGoldCounts) do
		extra = extra + count
	end

	return extra
end

function TacPveCurrency:hasEnoughGold(cost)
	return cost <= self.gold
end

function TacPveCurrency:getBalanceAfterChange(delta)
	local eventToken = self.eventToken

	if delta > 0 then
		local extraGoldCount = self:getExtraGoldCount()

		if extraGoldCount > 0 then
			local total = eventToken + delta
			local extraGold = (math.floor(total / 10) - math.floor(eventToken / 10)) * extraGoldCount

			eventToken = total
			delta = delta + extraGold
		end
	end

	return self.gold + delta, eventToken
end

function TacPveCurrency:changeGold(delta)
	local oldGold = self.gold

	self.gold, self.eventToken = self:getBalanceAfterChange(delta)

	self.world:dispatchEvent(TacPveEvent.OnGoldChange_TacPve, self.gold - oldGold)
end

return TacPveCurrency
