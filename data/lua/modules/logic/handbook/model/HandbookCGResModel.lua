-- chunkname: @modules/logic/handbook/model/HandbookCGResModel.lua

module("modules.logic.handbook.model.HandbookCGResModel", package.seeall)

local HandbookCGResModel = class("HandbookCGResModel")

function HandbookCGResModel:getResList()
	if not self.resList then
		self.resList = {}

		local cgList = HandbookConfig.instance:getCGList()

		for i, co in pairs(cgList) do
			local bgZoneMo = StoryBgZoneModel.instance:getBgZoneByPath(co.image)

			if bgZoneMo then
				table.insert(self.resList, ResUrl.getStoryRes(bgZoneMo.path))
				table.insert(self.resList, ResUrl.getStoryRes(bgZoneMo.sourcePath))
			else
				table.insert(self.resList, ResUrl.getStoryRes(co.image))
			end
		end
	end

	return self.resList
end

HandbookCGResModel.instance = HandbookCGResModel.New()

return HandbookCGResModel
