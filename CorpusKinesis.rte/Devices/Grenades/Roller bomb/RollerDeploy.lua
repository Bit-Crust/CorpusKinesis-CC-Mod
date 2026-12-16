function Create(self)
	self.alliedTeam = -1
	self.rolldirect = -1
	--self.actorAngle = -1;
end

function Update(self)
	if self.ID ~= self.RootID then
		local actor = MovableMan:GetMOFromID(self.RootID)
		if MovableMan:IsActor(actor) then
			self.alliedTeam = ToActor(actor).Team
		end
	end

	if self:IsActivated() and self.ID == self.RootID then
		--[[		if self.rolldirect == -1 then
			if self.HFlipped == false then
				self.rolldirect = 1
			else 
				self.rolldirect = 2
			end
		end]]

		local explosive = CreateMOSRotating("Particle Active Roller Bomb")
		explosive.Pos = self.Pos
		explosive.Vel = self.Vel
		explosive.RotAngle = self.RotAngle
		explosive.Sharpness = self.alliedTeam
		explosive.HFlipped = self.HFlipped
		MovableMan:AddParticle(explosive)

		self.ToDelete = true
	end
end
