local v = { "rbxassetid://104781398669483", "rbxassetid://128548898825710" }
local vector2 = Vector2.new(338, 130)
local vector2_2 = Vector2.new(340, 132)

local v2 = {
	Move = 1,
	Dribble = 2,
	Receive = 3,
	Kicking = 4,
	Power = 5,
	Curve = 6,
	Chip = 7,
	RunKicks = 8,
	Passing = 9,
	LongBalls = 10,
	Chop = 11,
	StepOver = 12,
	Elastico = 13,
	Rainbow = 14,
	Roulette = 15,
	Cruyff = 16,
	KnockOn = 17,
	Croqueta = 18,
	Chain = 19,
	Headers = 20,
	DivingHeader = 21,
	Volley = 22,
	Bicycle = 23,
	Poke = 24,
	Slide = 25,
	OneVOne = 26,
	Through = 27,
	Keeper = 28,
	Dives = 29,
	Smother = 30,
	Hands = 31,
	Shooters = 32
}

local v3 = {
	Dribble = 0.38,
	Power = 0.33,
	Curve = 0.48,
	RunKicks = 0.38,
	LongBalls = 0.34,
	StepOver = 0.48,
	Elastico = 0.5,
	Rainbow = 0.44,
	Roulette = 0.5,
	KnockOn = 0.48,
	Headers = 0.5,
	DivingHeader = 0.4,
	Volley = 0.44,
	Bicycle = 0.44,
	OneVOne = 0.45,
	Keeper = 0.44,
	Dives = 0.4,
	Hands = 0.48
}
return {
	show = function(instance, p: string, p2: number?)
		local picture = instance and instance:FindFirstChild("Picture")

		if not (picture and picture:IsA("ImageLabel")) then
			return
		end

		local v4 = v2[p]
		local image = v4 and v[(v4 - 1) // 18 + 1]

		if not image or image == "rbxassetid://0" then
			picture.Image = ""
			return
		end

		local v5 = (v4 - 1) % 18
		local v6 = v5 % 3 * vector2_2.X + 1
		local v7 = v5 // 3 * vector2_2.Y + 1
		local v8 = vector2.X

		if p2 and p2 < vector2.X / vector2.Y * 0.8 then
			v8 = math.floor(vector2.Y * p2 + 0.5)
			v6 += math.clamp(math.floor((v3[p] or 0.36) * vector2.X - v8 / 2 + 0.5), 0, vector2.X - v8)
			picture.ScaleType = Enum.ScaleType.Stretch
		else
			picture.ScaleType = Enum.ScaleType.Crop
		end

		picture.Image = image
		picture.ImageRectOffset = Vector2.new(v6, v7)
		picture.ImageRectSize = Vector2.new(v8, vector2.Y)
	end
}