local MarketplaceService = game:GetService("MarketplaceService")

local Prices = {}
Prices.LOADING = "..."
Prices.NONE = "--"
local bindableEvent = Instance.new("BindableEvent")
Prices.changed = bindableEvent.Event

local v = {}
local set = {}
local v2 = {}
local v3 = true
local flag = false
local thread = nil
local v4 = 2
local lastTime = -1e999

local function commas(p: number) -- 1 equivalent call inferred from this helper
	return (tostring((math.floor(p))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function set2(p: number, priceInRobux: number) -- 2 equivalent calls inferred from this helper
	v2[p] = nil

	if v[p] == priceInRobux then
		return
	end

	v[p] = priceInRobux
	bindableEvent:Fire(p, priceInRobux)
end

local function lookUpAll()
	local success, result = pcall(function()
		return MarketplaceService:GetDeveloperProductsAsync()
	end)

	if not success or typeof(result) ~= "Instance" then
		return false
	end

	while true do
		local success2, result2 = pcall(function()
			return result:GetCurrentPage()
		end)

		if not success2 or type(result2) ~= "table" then
			return false
		end

		for _, v5 in result2 do
			if not (type(v5) == "table" and type(v5.ProductId) == "number" and type(v5.PriceInRobux) == "number") then
				continue
			end

			set2(v5.ProductId, v5.PriceInRobux) -- inferred equivalent call
		end

		if result.IsFinished then
			return true
		end

		if not pcall(function()
			result:AdvanceToNextPageAsync()
		end) then
			return false
		end
	end
end

local function lookUpOne(p: number): boolean
	local success, result = pcall(function()
		return MarketplaceService:GetProductInfoAsync(p, Enum.InfoType.Product)
	end)

	if not success or type(result) ~= "table" or type(result.PriceInRobux) ~= "number" then
		return false
	end

	set2(p, result.PriceInRobux) -- inferred equivalent call
	return true
end

local function fn()
	if flag then
		return
	end

	flag = true

	if thread then
		task.cancel(thread)
		thread = nil
	end

	task.spawn(function()
		local v5 = v3
		v3 = false
		local v6 = {}

		for k in v2 do
			table.insert(v6, k)
		end

		local v7

		if v5 or #v6 > 1 then
			v7 = lookUpAll()
		else
			v7 = false
		end

		local flag2 = false

		for _, v8 in v6 do
			if not v2[v8] or lookUpOne(v8) then
				continue
			end

			flag2 = true
		end

		if v5 and not v7 and #v6 == 0 then
			v3 = true
			flag2 = true
		end

		flag = false

		if flag2 then
			local v8 = v4
			v4 = math.min(v4 * 2, 60)
			thread = task.delay(v8, function()
				thread = nil
				fn()
			end)
		else
			v4 = 2

			if v5 then
				lastTime = os.clock()
			end

			if v3 or next(v2) ~= nil then
				fn()
			end
		end
	end)
end

function Prices.get(p: number)
	if p == 0 then
		return nil
	end

	if set[p] then
		return v[p]
	end

	set[p] = true

	if v[p] == nil then
		v2[p] = true

		if not (flag or thread) then
			task.defer(fn)
		end
	end

	return v[p]
end

function Prices.text(p: number)
	if p == 0 then
		return "--"
	end

	local v5 = Prices.get(p)

	if v5 then
		return commas(v5) -- inferred equivalent call
	end

	return "..."
end

function Prices.watch(p: number, callback)
	local eventConnection = bindableEvent.Event:Connect(function(p2: number, p3: number)
		if p2 == p then
			callback(p3)
		end
	end)
	callback(Prices.get(p))
	return function()
		eventConnection:Disconnect()
	end
end

function Prices.refresh()
	if os.clock() - lastTime >= 300 and not flag then
		v3 = true

		for k in set do
			v2[k] = true
		end
	end

	if thread or not flag and (v3 or next(v2) ~= nil) then
		fn()
	end
end

function Prices.OnStart()
	fn()
end

return Prices