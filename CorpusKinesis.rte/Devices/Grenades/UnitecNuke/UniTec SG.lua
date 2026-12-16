function Create(self)
	self.mapwrapx = SceneMan.SceneWrapsX
	self.startchargetimer = Timer()
	self.chargetimer = Timer()
	self.energycounter = 0
	self.startcharge = false

	self.startchargedelay = 2000 -- time before the shield starts to charge up after it got hit.
	self.chargedelay = 25 -- charges one energy point after every X miliseconds.
	self.maxenergy = 50 -- maximum amount of energy for the shield.
	self.shieldradius = 50 -- pixel radius of shield.

	for i = 1, MovableMan:GetMOIDCount() - 1 do
		self.gun = MovableMan:GetMOFromID(i)
		if
			self.gun.PresetName == "UniTec SG"
			and self.gun.ClassName == "HDFirearm"
			and SceneMan:ShortestDistance(ToHDFirearm(self.gun).MuzzlePos, self.Pos, self.mapwrapx).Magnitude < 5
		then
			self.actor = MovableMan:GetMOFromID(self.gun.RootID)
			if MovableMan:IsActor(self.actor) then
				self.parent = ToActor(self.actor)
				self.parentgun = ToHDFirearm(self.gun)
				if self.parentgun.Sharpness == 1 then
					self.parentgun.Sharpness = 0
					self.ToDelete = true
					self.parent = nil
				else
					self.parentgun.Sharpness = 1
				end
			end
		end
	end

	self.gun = nil
	self.actor = nil
end

function Update(self)
	if
		MovableMan:IsActor(self.parent)
		and self.parentgun.ID ~= 255
		and self.parent:HasObject("UniTec SG")
		and self.parentgun.Sharpness == 1
	then
		self.ToDelete = false
		self.ToSettle = false
		self.Pos = self.parent.Pos
		self.PinStrength = 1000

		if not (MovableMan:IsParticle(self.energymeter)) then
			self.energymeter = CreateMOSRotating("UniTec SG Shield Meter", "Heroes.rte")
			self.energymeter.Pos = self.parent.AboveHUDPos + Vector(5, 7)
			MovableMan:AddParticle(self.energymeter)
		elseif MovableMan:IsParticle(self.energymeter) then
			self.energymeter.ToDelete = false
			self.energymeter.ToSettle = false
			self.energymeter.HitsMOs = false
			self.energymeter.PinStrength = 1000
			self.energymeter.Pos = self.parent.AboveHUDPos + Vector(5, 7)
			self.energymeter.Frame = math.ceil((self.energycounter / self.maxenergy) * 10)
		end

		if
			self.startchargetimer:IsPastSimMS(self.startchargedelay)
			and self.chargetimer:IsPastSimMS(self.chargedelay)
			and self.energycounter < self.maxenergy
		then
			if self.startcharge == true then
				self.startcharge = false
			end
			self.chargetimer:Reset()
			self.energycounter = self.energycounter + 1
		end

		if self.energycounter > 0 then
			for item in MovableMan.Items do
				if item.ClassName == "TDExplosive" and ToTDExplosive(item):IsActivated() == true then
					self.pardist = SceneMan:ShortestDistance(self.parent.Pos, item.Pos, self.mapwrapx)

					if self.pardist.Magnitude < self.shieldradius then
						self.pullamountnumber = item.Vel.AbsRadAngle - self.pardist.AbsRadAngle
						if self.pullamountnumber < 0 then
							self.pullamountnumber = self.pullamountnumber * -1
						end
						self.pullamountnumber = self.pullamountnumber / (math.pi * 2)

						if self.pullamountnumber > 0.2 and self.pardist.Magnitude < self.shieldradius then
							if self.energycounter >= math.ceil(item.Mass) then
								local shieldflash = CreateMOPixel("Particle UniTec SG Shield Hit Glow", "Heroes.rte")
								shieldflash.Pos = item.Pos
								MovableMan:AddParticle(shieldflash)
								local shieldsound = CreateAEmitter("UniTec SG Sound Shield Hit", "Heroes.rte")
								shieldsound.Pos = item.Pos
								MovableMan:AddParticle(shieldsound)

								item.Vel = item.Vel + self.pardist:SetMagnitude(item.Vel.Magnitude)

								self.energycounter = self.energycounter - math.ceil(item.Mass)
								self.chargetimer:Reset()
								self.startchargetimer:Reset()
								self.startcharge = true
							elseif self.energycounter < math.ceil(item.Mass) then
								self.energycounter = 0
								self.chargetimer:Reset()
								break
							end
						end
					end
				end
			end
		end

		if self.energycounter > 0 then
			for particle in MovableMan.Particles do
				if particle.HitsMOs == true then
					self.pardist = SceneMan:ShortestDistance(self.parent.Pos, particle.Pos, self.mapwrapx)

					if self.pardist.Magnitude < self.shieldradius then
						self.pullamountnumber = particle.Vel.AbsRadAngle - self.pardist.AbsRadAngle
						if self.pullamountnumber < 0 then
							self.pullamountnumber = self.pullamountnumber * -1
						end
						self.pullamountnumber = self.pullamountnumber / (math.pi * 2)

						if self.pullamountnumber > 0.2 then
							if particle.ClassName == "MOPixel" or particle.ClassName == "MOSParticle" then
								local shieldflash = CreateMOPixel("Particle UniTec SG Shield Hit Glow", "Heroes.rte")
								shieldflash.Pos = particle.Pos
								MovableMan:AddParticle(shieldflash)
								local shieldsound = CreateAEmitter("UniTec SG Sound Shield Hit", "Heroes.rte")
								shieldsound.Pos = particle.Pos
								MovableMan:AddParticle(shieldsound)

								particle.ToDelete = true

								self.energycounter = self.energycounter - 1
								self.chargetimer:Reset()
								self.startchargetimer:Reset()
								self.startcharge = true

								if self.energycounter <= 0 then
									break
								end
							elseif particle.ClassName == "MOSRotating" or particle.ClassName == "AEmitter" then
								if self.energycounter >= math.ceil(particle.Mass) then
									local shieldflash = CreateMOPixel(
										"Particle UniTec SG Shield Hit Glow",
										"Heroes.rte"
									)
									shieldflash.Pos = particle.Pos
									MovableMan:AddParticle(shieldflash)
									local shieldsound = CreateAEmitter("UniTec SG Sound Shield Hit", "Heroes.rte")
									shieldsound.Pos = particle.Pos
									MovableMan:AddParticle(shieldsound)

									particle.Vel = particle.Vel + self.pardist:SetMagnitude(particle.Vel.Magnitude)

									self.energycounter = self.energycounter - math.ceil(particle.Mass)
									self.chargetimer:Reset()
									self.startchargetimer:Reset()
									self.startcharge = true
								elseif self.energycounter < math.ceil(particle.Mass) then
									self.energycounter = 0
									self.chargetimer:Reset()
									break
								end
							end
						end
					end
				end
			end
		end
	else
		self.ToDelete = true
	end
end

function Destroy(self)
	if MovableMan:IsParticle(self.energymeter) then
		self.energymeter.ToDelete = true
	end
end
