function Create(self)
	--Get the delta time from mass.
	self.deltaTime = self.Mass

	--Times how long this has existed.
	self.timer = Timer()

	--How long this should take to reach full slowness.
	self.slowTime = 250

	--The multiplier of delta time at its slowest.
	self.lowestMult = self.Sharpness
end

function Update(self)
	--If this is set is mass 0, it was likely set by the master script, which should override this.
	if self.Mass ~= 0 then
		--Slow time gradually.
		local mult = self.lowestMult + (1 - self.lowestMult) * self.timer:LeftTillSimMS(self.slowTime) / self.slowTime
		TimerMan.DeltaTimeSecs = self.deltaTime * mult

		--Remove this when time is up.
		if self.timer:IsPastSimMS(self.slowTime) then
			self.ToDelete = true
			TimerMan.DeltaTimeSecs = self.deltaTime * self.lowestMult
		else
			self.ToDelete = false
			self.Lifetime = 100
		end
	end
end
