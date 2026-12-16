function Create(self)
	self.fuzet = Timer()
	self.lifet = Timer()
	self.tigger = 1
end
function Update(self)
	self.ToDelete = false
	self.ToSettle = false
	if self.fuzet:IsPastSimMS(2000) and self.tigger == 1 then
		local effect = CreateMOSRotating("Warp Grenade Effect", "Techion.rte")
		effect.Pos = self.Pos
		MovableMan:AddParticle(effect)
		effect:GibThis()
		self.tigger = 0
		for actor in MovableMan.Actors do
			local avgx = actor.Pos.X - self.Pos.X
			local avgy = actor.Pos.Y - self.Pos.Y
			local dist = math.sqrt(avgx ^ 2 + avgy ^ 2)
			if dist < 225 then
				if actor.ClassName == "AHuman" or actor.ClassName == "ACrab" then
					if actor.Team ~= self.Sharpness then
						actor.Pos = self.Pos + Vector(0, -20)
						ToActor(actor):FlashWhite(250)
						self.ToDelete = true
					end
				end
			else
				self.ToDelete = true
			end
		end
	end
end
