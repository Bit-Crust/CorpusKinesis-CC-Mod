function Create(self)
	self.setTimer = Timer()
end

function Update(self)
	if self.setTimer:IsPastSimMS(250) then
		self.PinStrength = 99999
		local set = CreateMOSParticle("Ice Set")
		set.Pos = self.Pos
		MovableMan:AddParticle(set)
		set.ToSettle = true
		set = nil
	end
end
