function Create(self)
	self.HealTimer = Timer()
	self.curdist = 20
	for i = 1, MovableMan:GetMOIDCount() - 1 do
		self.gun = MovableMan:GetMOFromID(i)
		if
			self.gun.PresetName == "Tracker"
			and self.gun.ClassName == "HDFirearm"
			and (self.gun.Pos - self.Pos).Magnitude < self.curdist
		then
			self.actor = MovableMan:GetMOFromID(self.gun.RootID)
			if MovableMan:IsActor(self.actor) then
				self.parent = ToActor(self.actor)
				self.parentgun = ToHDFirearm(self.gun)
				if self.parent.Health <= 100 then
					self.parentgun.ToDelete = true
					self.parent:FlashWhite(200)
					local emptybottle = CreateMOSRotating("Beacon Empty Bottle", "Heroes.rte")
					emptybottle.Pos = self.parentgun.Pos
					MovableMan:AddParticle(emptybottle)
					local cork = CreateMOSRotating("Cork", "Heroes.rte")
					cork.Pos = self.parentgun.Pos
					MovableMan:AddParticle(cork)
					local regen = CreateMOSRotating("Beacon Activate", "Heroes.rte")
					regen.Pos = self.parent.Pos
					MovableMan:AddParticle(regen)
					regen:GibThis()
				end
			end
		end
	end
	self.ToDelete = true
end
