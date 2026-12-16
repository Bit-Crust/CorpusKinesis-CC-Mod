function Create(self)
	self.addedGrenade = false
end

function Update(self)
	if self.RootID ~= self.ID then
		local actor = MovableMan:GetMOFromID(self.RootID)
		if MovableMan:IsActor(actor) then
			self.parent = ToActor(actor)
		end
	else
		if self.addedGrenade == false and self:IsActivated() and MovableMan:IsActor(self.parent) then
			self.addedGrenade = true
			local bomb = self.parent:AddInventoryItem(CreateTDExplosive(self.PresetName))
			if self.parent:IsInventoryEmpty() == false then
				self.parent:GetController():SetState(Controller.WEAPON_CHANGE_PREV, false)
			end
		end
	end
end
