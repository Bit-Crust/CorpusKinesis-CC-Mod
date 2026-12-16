function Create(self)
	self.RecreateTime = 30000
	self.GrenadeName = "Vortex Grenade"

	self.RecreateTimer = Timer()

	if self.Sharpness ~= 255 then
		local actor = MovableMan:GetMOFromID(self.Sharpness)
		if actor:IsActor() then
			self.parent = ToActor(actor)
		else
			self.ToDelete = true
		end
	else
		self.ToDelete = true
	end
end

function Update(self)
	if self.parent ~= nil and self.parent.ID ~= 255 then
		self.ToDelete = false
		self.ToSettle = false
		self:NotResting()
		self.PinStrength = 10000
		if self.RecreateTimer:IsPastSimMS(self.RecreateTime) then
			local bomb = CreateTDExplosive(self.GrenadeName, "Heroes.rte")
			self.parent:AddInventoryItem(bomb)
			self.ToDelete = true
		end
	else
		self.ToDelete = true
	end
end
