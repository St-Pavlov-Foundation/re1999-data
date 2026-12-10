-- chunkname: @modules/common/utils/TextTagParser.lua

module("modules.common.utils.TextTagParser", package.seeall)

local TextTagParser = {}

TextTagParser.SEG_TAG_CONFIGS = {
	{
		pattern = "<wait=(%d+%.?%d*)>",
		key = "wait",
		tagType = 0
	},
	{
		pattern = "</wait>",
		key = "wait",
		tagType = 1
	},
	{
		pattern = "<speed=(%d+%.?%d*)>",
		key = "speed",
		tagType = 0
	},
	{
		pattern = "</speed>",
		key = "speed",
		tagType = 1
	}
}
TextTagParser.SEG_TAG_DEFAULTS = {
	wait = 0,
	speed = 1
}

local function matchSegmentTag(tag, configs)
	for _, cfg in ipairs(configs) do
		local value = string.match(tag, string.format("^%s$", cfg.pattern))

		if value then
			return cfg, value
		end
	end

	return nil, nil
end

local function looksLikeTag(tag)
	return string.match(tag, "^</?[A-Za-z]") ~= nil
end

local function addRegionChar(state)
	if state.curRun.charCount == 0 then
		state.curRun.wait = state.segStart and state.curWait or 0
		state.segStart = false
	end

	state.curRun.charCount = state.curRun.charCount + 1
end

local function flushRun(state)
	if state.curRun.charCount > 0 then
		table.insert(state.data.regions, state.curRun)
	end
end

local function breakRun(state)
	flushRun(state)

	state.curRun = {
		charCount = 0,
		speed = state.curSpeed
	}
end

function TextTagParser.strip(text, configs)
	configs = configs or TextTagParser.SEG_TAG_CONFIGS

	local result = text

	for _, cfg in ipairs(configs) do
		result = string.gsub(result, cfg.pattern, "")
	end

	return result
end

function TextTagParser.parseRegions(text, configs, defaults)
	configs = configs or TextTagParser.SEG_TAG_CONFIGS
	defaults = defaults or TextTagParser.SEG_TAG_DEFAULTS

	local data = {
		text = TextTagParser.strip(text, configs),
		regions = {}
	}

	if string.nilorempty(text) then
		return data
	end

	local state = {
		segStart = true,
		data = data,
		curWait = defaults.wait,
		curSpeed = defaults.speed,
		waitStack = {},
		speedStack = {},
		curRun = {
			charCount = 0,
			speed = defaults.speed
		}
	}
	local len, pos = #text, 1

	while pos <= len do
		local ch = string.sub(text, pos, pos)

		if ch == "<" then
			local tagEnd = string.find(text, ">", pos)

			if tagEnd then
				local tag = string.sub(text, pos, tagEnd)
				local cfg, value = matchSegmentTag(tag, configs)

				if cfg then
					if cfg.key == "wait" then
						breakRun(state)

						if cfg.tagType == 0 then
							table.insert(state.waitStack, state.curWait)

							state.curWait = tonumber(value) or defaults.wait
						else
							state.curWait = #state.waitStack > 0 and table.remove(state.waitStack) or defaults.wait
						end

						state.segStart = true
					else
						if cfg.tagType == 0 then
							table.insert(state.speedStack, state.curSpeed)

							state.curSpeed = tonumber(value) or defaults.speed
						else
							state.curSpeed = #state.speedStack > 0 and table.remove(state.speedStack) or defaults.speed
						end

						breakRun(state)
					end
				elseif not looksLikeTag(tag) then
					addRegionChar(state)
				end

				pos = tagEnd + 1
			else
				addRegionChar(state)

				pos = pos + 1
			end
		else
			addRegionChar(state)

			pos = pos + GameUtil.charsize(string.byte(text, pos))
		end
	end

	flushRun(state)

	local start = 1

	for _, region in ipairs(data.regions) do
		region.startChar = start
		region.endChar = start + region.charCount - 1
		start = region.endChar + 1
	end

	data.charCount = start - 1

	return data
end

return TextTagParser
