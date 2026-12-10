-- chunkname: @modules/logic/dlc/model/DLCTypeInfoMO.lua

module("modules.logic.dlc.model.DLCTypeInfoMO", package.seeall)

local DLCTypeInfoMO = pureTable("DLCTypeInfoMO")

function DLCTypeInfoMO:init(dlcType)
	self._dlcType = dlcType
	self._co = DLCConfig.instance:getDLCResSplitInfo(dlcType)
	self._name = self._co.name or self._co.packName
	self._dlcSize = OptionPackageDownloadMgr.instance:checkDlcTotalSize(dlcType)
	self._totalDownloadSize = self._dlcSize
	self._playerPrefsKey = string.format(PlayerPrefsKey.DLCTypeInfoMOCurSize, self._dlcType)
	self._curSize = tonumber(PlayerPrefsHelper.getString(self._playerPrefsKey, "0")) or 0
	self._status = DLCEnum.Status.NotDownload

	self:updateNeedDownloadSize()
end

function DLCTypeInfoMO:getName()
	return self._name
end

function DLCTypeInfoMO:getImgPath()
	if string.nilorempty(self._co.img) then
		return "singlebg/dungeon/main_pic_102.png"
	end

	return self._co.img
end

function DLCTypeInfoMO:getDesc()
	return self._co.desc
end

function DLCTypeInfoMO:updateNeedDownloadSize()
	local diffList, allSize, dlcTypeList = OptionPackageDownloadMgr.instance:getDLCDiff(self._dlcType)

	self._needDownloadSize = allSize
	self._totalDownloadSize = self._curSize + self._needDownloadSize

	if self._needDownloadSize == 0 and self:isLocalPackSetNameRecorded() then
		self._status = DLCEnum.Status.Downloaded
	end
end

function DLCTypeInfoMO:isLocalPackSetNameRecorded()
	local packSetName = HotUpdateOptionPackageMgr.SaveTypeReplaceDic[self._dlcType] or self._dlcType

	return tabletool.indexOf(HotUpdateOptionPackageMgr.instance:getPackageNameList(), packSetName) ~= nil
end

function DLCTypeInfoMO:getCurSize()
	if self._status == DLCEnum.Status.Downloaded then
		self._curSize = self._dlcSize
	end

	return self._curSize
end

function DLCTypeInfoMO:getNeedDownloadSize()
	if self._status == DLCEnum.Status.Downloaded then
		self._needDownloadSize = 0
	end

	return self._needDownloadSize
end

function DLCTypeInfoMO:getTotalSize()
	if self._status == DLCEnum.Status.Downloaded then
		return self._dlcSize
	else
		return self._totalDownloadSize
	end
end

function DLCTypeInfoMO:getTotalDownloadSize()
	return self._totalDownloadSize
end

function DLCTypeInfoMO:getDLCType()
	return self._dlcType
end

function DLCTypeInfoMO:getPriority()
	return self._co.priority
end

function DLCTypeInfoMO:getStatus()
	return self._status
end

function DLCTypeInfoMO:setStatus(status)
	self._status = status

	if self._status == DLCEnum.Status.Downloaded then
		self._curSize = self._dlcSize
		self._needDownloadSize = 0
	elseif self._status == DLCEnum.Status.NotDownload then
		self._curSize = 0

		self:updateNeedDownloadSize()
	end
end

function DLCTypeInfoMO:updateSize(curSize, allSize)
	self._needDownloadSize = allSize - curSize
	self._curSize = self._totalDownloadSize - self._needDownloadSize

	if self._needDownloadSize <= 0 then
		self._status = DLCEnum.Status.Downloaded
	else
		self._status = DLCEnum.Status.Downloading
	end
end

function DLCTypeInfoMO:markLastDownloadedSize()
	PlayerPrefsHelper.setString(self._playerPrefsKey, self._curSize)
end

return DLCTypeInfoMO
