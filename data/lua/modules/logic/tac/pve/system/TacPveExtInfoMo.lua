-- chunkname: @modules/logic/tac/pve/system/TacPveExtInfoMo.lua

module("modules.logic.tac.pve.system.TacPveExtInfoMo", package.seeall)

local TacPveExtInfoMo = pureTable("TacPveExtInfoMo")

function TacPveExtInfoMo:ctor()
	self.keyReplace = {
		"settledRound",
		"freeSource",
		"mergeCount",
		"freeQueue",
		"freeQuality"
	}
	self.settledRound = 0
	self.freeSource = TacEnum.FreeTrainingSource.None
	self.freeQuality = nil
	self.freeQueue = {}
	self.mergeCount = 0
	self._giftGoldRounds = nil
	self._dirty = true
	self._encodedCache = nil
end

function TacPveExtInfoMo:init(json, pveHandler)
	if pveHandler and pveHandler.isGM then
		self._gmGiftGoldRounds = {}
	end

	if string.nilorempty(json) then
		return
	end

	local data = cjson.decode(json)

	if data.tacPveGiftRounds ~= nil then
		self:_restoreGiftGoldRounds(data.tacPveGiftRounds, pveHandler)
	end

	if data.tacPve then
		data = cjson.decode(data.tacPve)
	end

	if data[1] ~= nil then
		data = self:decompressionTable(data)
	end

	self.settledRound = data.settledRound or 0
	self.freeSource = data.freeSource or TacEnum.FreeTrainingSource.None
	self.freeQuality = data.freeQuality
	self.mergeCount = data.mergeCount or 0
	self.freeQueue = data.freeQueue or {}
end

local function decodeGiftGoldRounds(value)
	if type(value) ~= "string" then
		return type(value) == "table" and value or nil
	end

	if not value:find("^%s*{") then
		return nil
	end

	local ok, rounds = pcall(cjson.decode, value)

	return ok and rounds or nil
end

function TacPveExtInfoMo:_restoreGiftGoldRounds(value, pveHandler)
	local currentRound = pveHandler and pveHandler.curLevel
	local rounds = decodeGiftGoldRounds(value)
	local hasUnreadableKeys = not rounds

	self._giftGoldRounds = {}

	for key, savedRound in pairs(rounds or {}) do
		if type(key) == "string" and key:match("^[1-9]%d*$") then
			local round = tonumber(savedRound)

			if round and round >= 1 and round % 1 == 0 and (not currentRound or round <= currentRound) then
				self._giftGoldRounds[key] = round
			end
		else
			hasUnreadableKeys = true
		end
	end

	if pveHandler and pveHandler.effects then
		for _, id in ipairs(pveHandler.effects.eventEffectIds or {}) do
			if id == 60014 or id == 60015 then
				local key = tostring(id)

				if not self._giftGoldRounds[key] and (hasUnreadableKeys or rounds[key] ~= nil) then
					self._giftGoldRounds[key] = currentRound
				end
			end
		end
	end
end

function TacPveExtInfoMo:tryClaimGiftGold(encounterId, round)
	if type(round) ~= "number" or round < 1 or round % 1 ~= 0 then
		return false
	end

	local key = tostring(encounterId)

	if self._giftGoldRounds and round <= (self._giftGoldRounds[key] or 0) then
		return false
	end

	if self._gmGiftGoldRounds then
		local claimed = self._gmGiftGoldRounds[key]

		if not claimed then
			claimed = {}
			self._gmGiftGoldRounds[key] = claimed
		end

		if claimed[round] then
			return false
		end

		claimed[round] = true

		return true
	end

	self._giftGoldRounds = self._giftGoldRounds or {}
	self._giftGoldRounds[key] = round
	self._dirty = true

	return true
end

function TacPveExtInfoMo:setSettledRound(round)
	if self.settledRound ~= round then
		self.settledRound = round
		self._dirty = true
	end
end

function TacPveExtInfoMo:setActiveFreeTraining(source, quality)
	if self.freeSource ~= source or self.freeQuality ~= quality then
		self.freeSource = source
		self.freeQuality = quality
		self._dirty = true
	end
end

function TacPveExtInfoMo:clearActiveFreeTraining()
	self:setActiveFreeTraining(TacEnum.FreeTrainingSource.None)
end

function TacPveExtInfoMo:setMergeCount(count)
	if self.mergeCount ~= count then
		self.mergeCount = count
		self._dirty = true
	end
end

function TacPveExtInfoMo:markDirty()
	self._dirty = true
end

function TacPveExtInfoMo:encode()
	if self._dirty then
		local newData = self:compressTable({
			settledRound = self.settledRound,
			freeSource = self.freeSource,
			mergeCount = self.mergeCount,
			freeQueue = (#self.freeQueue > 0 or self.freeQuality ~= nil) and self.freeQueue or nil,
			freeQuality = self.freeQuality
		})
		local extInfo = {
			tacPve = cjson.encode(newData)
		}

		if self._giftGoldRounds then
			extInfo.tacPveGiftRounds = cjson.encode(self._giftGoldRounds)
		end

		self._encodedCache = cjson.encode(extInfo)
		self._dirty = false
	end

	return self._encodedCache
end

function TacPveExtInfoMo:compressTable(data)
	local newData = {}

	for key, v in pairs(data) do
		local index = self:compressKey(key)

		newData[index] = v
	end

	return newData
end

function TacPveExtInfoMo:decompressionTable(data)
	local newData = {}

	for i, v in ipairs(data) do
		local index = self:deCompressKey(i)

		newData[index] = v
	end

	return newData
end

function TacPveExtInfoMo:compressKey(key)
	for i, k in ipairs(self.keyReplace) do
		if k == key then
			return i
		end
	end
end

function TacPveExtInfoMo:deCompressKey(index)
	return self.keyReplace[index]
end

return TacPveExtInfoMo
