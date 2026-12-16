function Create(self)
	self.mapwrapx = SceneMan.SceneWrapsX

	local curdist = 20
	for i = 1, MovableMan:GetMOIDCount() - 1 do
		gun = MovableMan:GetMOFromID(i)
		if
			gun.PresetName == "Reflector Gun"
			and gun.ClassName == "HDFirearm"
			and (gun.Pos - self.Pos).Magnitude < curdist
		then
			actor = MovableMan:GetMOFromID(gun.RootID)
			if MovableMan:IsActor(actor) then
				self.parent = ToActor(actor)
				self.parentgun = ToHDFirearm(gun)
			end
		end
	end
end

function Update(self)
	if not (MovableMan:IsParticle(self.glowfx)) then
		self.glowfx = CreateMOPixel("Particle Reflector Gun Glow", "Reflector Gun.rte")
		self.glowfx.Pos = self.Pos
		MovableMan:AddParticle(self.glowfx)
	elseif MovableMan:IsParticle(self.glowfx) then
		self.glowfx.ToDelete = false
		self.glowfx.ToSettle = false
		self.glowfx.PinStrength = 1000
		self.glowfx.Pos = self.Pos
	end

	if MovableMan:IsActor(self.parent) and self.parentgun ~= nil and self.parentgun.RootID == self.parent.ID then
		if self.parent:GetController():IsState(Controller.WEAPON_FIRE) then
			self.ToDelete = false
			self.ToSettle = false
			self.Pos = self.parentgun.MuzzlePos
			for particle in MovableMan.Particles do
				local pardist = SceneMan:ShortestDistance(self.parentgun.MuzzlePos, particle.Pos, self.mapwrapx)
				if particle.HitsMOs == true and pardist.Magnitude < 40 then
					if particle.ClassName == "MOPixel" then
						self.counterpar = CreateMOPixel(particle.PresetName)
					elseif particle.ClassName == "MOSParticle" then
						self.counterpar = CreateMOSParticle(particle.PresetName)
					elseif particle.ClassName == "MOSRotating" then
						self.counterpar = CreateMOSRotating(particle.PresetName)
					elseif particle.ClassName == "AEmitter" then
						self.counterpar = CreateAEmitter(particle.PresetName)
					end
					self.counterpar.Vel = Vector(particle.Vel.Magnitude, 0):RadRotate(self.parent:GetAimAngle(true))
					self.counterpar.Pos = particle.Pos
					self.counterpar:SetWhichMOToNotHit(self.parent, -1)
					particle.ToDelete = true
					MovableMan:AddParticle(self.counterpar)
				end
			end
		elseif not (self.parent:GetController():IsState(Controller.WEAPON_FIRE)) then
			self.ToDelete = true
		end
	else
		self.ToDelete = true
	end
end

function Destroy(self)
	if MovableMan:IsParticle(self.glowfx) then
		self.glowfx.ToDelete = true
	end
end
