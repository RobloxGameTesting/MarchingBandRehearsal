local loopRegions = {
	Db1 = NumberRange.new(0.786508, 2.071043),
	D1 = NumberRange.new(0.781587, 1.752993),
	Eb1 = NumberRange.new(0.572404, 1.622154),
	E1 = NumberRange.new(0.923583, 1.591247),
	F1 = NumberRange.new(0.88322, 1.832132),
	Gb1 = NumberRange.new(0.786916, 1.345941),
	G1 = NumberRange.new(0.871156, 1.684444),
	Ab1 = NumberRange.new(0.590544, 1.495986),
	A1 = NumberRange.new(0.51542, 1.886825),
	Bb1 = NumberRange.new(0.856757, 1.913447),
	B1 = NumberRange.new(0.824762, 1.635079),
	C2 = NumberRange.new(0.740748, 1.560839),
	Db2 = NumberRange.new(0.915556, 1.549297),
	D2 = NumberRange.new(0.833764, 1.697596),
	Eb2 = NumberRange.new(0.963515, 1.681043),
	E2 = NumberRange.new(0.551519, 1.811905),
	F2 = NumberRange.new(0.818141, 1.512517),
	Gb2 = NumberRange.new(0.860612, 1.68288),
	G2 = NumberRange.new(0.87034, 1.698571),
	Ab2 = NumberRange.new(0.735397, 1.746848),
	A2 = NumberRange.new(0.661882, 1.690544),
	Bb2 = NumberRange.new(0.79034, 1.649955),
	B2 = NumberRange.new(0.777143, 1.491837),
	C3 = NumberRange.new(0.950499, 1.650068),
	Db3 = NumberRange.new(0.900884, 1.813288),
	D3 = NumberRange.new(0.879909, 1.408866),
	Eb3 = NumberRange.new(0.875533, 1.51322)
}

local anchors = {}

for k in loopRegions do
	anchors[k] = k
end

return {
	InstrumentId = "BassTrombone",
	InstrumentFamily = "Brass",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 0 },
	Range = {
		ConcertMin = "Bb0",
		ConcertMax = "Bb4",
		ConcertDefault = "Bb2",
		WrittenDefault = "Bb2"
	},
	Sound = {
		Library = "Winds",
		Set = "BassTrombone",
		SampleMode = "Anchors",
		Volume = 3.5,
		Anchors = anchors,
		LoopRegions = loopRegions
	}
}