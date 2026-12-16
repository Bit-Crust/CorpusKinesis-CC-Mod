function Create(self)
	self.childMade = false
end

function Update(self)
	if self.RootID ~= self.ID then
		local actor = MovableMan:GetMOFromID(self.RootID)
		if MovableMan:IsActor(actor) then
			self.parent = ToActor(actor)
		end
	else
		if self.childMade == false and self:IsActivated() and MovableMan:IsActor(self.parent) then
			self.childMade = true
			local child = CreateMOPixel("Grenade Script V2", "Heroes.rte")
			child.Pos = self.parent.Pos
			child.Sharpness = self.parent.ID
			child.PinStrength = 10000
			MovableMan:AddParticle(child)
		end
	end
end
