-- chunkname: @modules/logic/fight/controller/FightTLHelper.lua

module("modules.logic.fight.controller.FightTLHelper", package.seeall)

local FightTLHelper = _M

function FightTLHelper.getTableParam(paramStr, delimiter, isNumber)
	if isNumber then
		return FightStrUtil.instance:getSplitToNumberCache(paramStr, delimiter)
	else
		return FightStrUtil.instance:getSplitCache(paramStr, delimiter)
	end
end

function FightTLHelper.getBoolParam(paramStr)
	return paramStr == "1"
end

function FightTLHelper.getNumberParam(paramStr)
	return tonumber(paramStr)
end

local DefaultEmptyTable = {}
local TimelineJsonCacheDict = {}

function FightTLHelper.getTLJsonData(assetItem, timelineUrl)
	if not assetItem then
		return DefaultEmptyTable
	end

	if not timelineUrl then
		return DefaultEmptyTable
	end

	local cacheJson = TimelineJsonCacheDict[timelineUrl]

	if cacheJson then
		return cacheJson
	end

	local jsonStr = ZProj.SkillTimelineAssetHelper.GeAssetJson(assetItem, timelineUrl)

	if not string.nilorempty(jsonStr) then
		cacheJson = cjson.decode(jsonStr)
	else
		cacheJson = DefaultEmptyTable
	end

	TimelineJsonCacheDict[timelineUrl] = cacheJson

	return cacheJson
end

function FightTLHelper.clearCache()
	tabletool.clear(TimelineJsonCacheDict)
end

function FightTLHelper.addHangEffect(entity, effectRes, hangPoint, releaseTime, offset)
	if not entity then
		return
	end

	if not releaseTime or not (releaseTime > 0) then
		releaseTime = nil
	end

	local effectWrap = entity.effect:addHangEffect(effectRes, hangPoint, nil, releaseTime)

	if not string.nilorempty(offset) then
		local arr = FightStrUtil.instance:getSplitToNumberCache(offset, ",")

		effectWrap:setLocalPos(arr[1] or 0, arr[2] or 0, arr[3] or 0)
	else
		effectWrap:setLocalPos(0, 0, 0)
	end

	return effectWrap
end

function FightTLHelper.addGlobalEffect(entity, effectRes, releaseTime, offset)
	if not entity then
		return
	end

	if not releaseTime or not (releaseTime > 0) then
		releaseTime = nil
	end

	local effectWrap = entity.effect:addGlobalEffect(effectRes, nil, releaseTime)

	if not string.nilorempty(offset) then
		local arr = FightStrUtil.instance:getSplitToNumberCache(offset, ",")

		effectWrap:setLocalPos(arr[1] or 0, arr[2] or 0, arr[3] or 0)
	else
		effectWrap:setLocalPos(0, 0, 0)
	end

	return effectWrap
end

function FightTLHelper.addWorldPosEffect(entity, effectRes, hangParam, releaseTime, offset)
	if not entity then
		return
	end

	if not releaseTime or not (releaseTime > 0) then
		releaseTime = nil
	end

	local effectWrap = entity.effect:addGlobalEffect(effectRes, nil, releaseTime)
	local posX, posY, posZ

	if hangParam == "1" then
		posX, posY, posZ = FightHelper.getEntityWorldTopPos(entity)
	elseif hangParam == "2" then
		posX, posY, posZ = FightHelper.getEntityWorldCenterPos(entity)
	elseif hangParam == "3" then
		posX, posY, posZ = FightHelper.getEntityWorldBottomPos(entity)
	else
		posX, posY, posZ = FightHelper.getProcessEntitySpinePos(entity)
	end

	local offsetX = 0
	local offsetY = 0
	local offsetZ = 0

	if not string.nilorempty(offset) then
		local arr = FightStrUtil.instance:getSplitToNumberCache(offset, ",")

		offsetX = arr[1] or 0
		offsetY = arr[2] or 0
		offsetZ = arr[3] or 0
	end

	effectWrap:setLocalPos(posX + offsetX, posY + offsetY, posZ + offsetZ)

	return effectWrap
end

return FightTLHelper
