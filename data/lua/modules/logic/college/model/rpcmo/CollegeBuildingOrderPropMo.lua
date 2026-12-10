-- chunkname: @modules/logic/college/model/rpcmo/CollegeBuildingOrderPropMo.lua

module("modules.logic.college.model.rpcmo.CollegeBuildingOrderPropMo", package.seeall)

local CollegeBuildingOrderPropMo = pureTable("CollegeBuildingOrderPropMo")

function CollegeBuildingOrderPropMo:init(data)
	self.orders = GameUtil.rpcInfosToList(data.orders, CollegeBuildingOrderMo)
end

function CollegeBuildingOrderPropMo:compareWith(otherMo)
	if type(otherMo) ~= "table" or otherMo.__cname ~= "CollegeBuildingOrderPropMo" then
		return false
	end

	local isSame = true

	if #self.orders ~= #otherMo.orders then
		isSame = false

		logError(string.format("CollegeBuildingOrderPropMo compareWith orders count not same: %s >> %s", #self.orders, #otherMo.orders))
	else
		for i = 1, #self.orders do
			local otherAttrMo = otherMo.orders[i]

			if not otherAttrMo or not self.orders[i]:compareWith(otherAttrMo) then
				isSame = false

				logError(string.format("CollegeBuildingOrderPropMo compareWith orders not same: index=%s", i))

				break
			end
		end
	end

	return isSame
end

return CollegeBuildingOrderPropMo
