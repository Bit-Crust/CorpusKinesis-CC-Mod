function Create(self)
	self.effect = false
	self.sparkTimer = Timer()
	self.sparkDelay = 1000

	self.blinkTime = 1000
	self.blinkTimer = Timer()
end

function Update(self)
	if self.Fuze then
		if self.sparkTimer:IsPastSimMS(self.sparkDelay) then
			self.sparkTimer:Reset()
			self.sparkDelay = self.sparkDelay * 0.75

			local spark = CreateMOPixel("Glowy Spark " .. math.random(2), "Untitled.rte")
			spark.Pos = self.Pos + Vector(math.random() * 2, 0):RadRotate(2 * math.pi * math.random())
			spark.Vel = self.Vel * math.random() + Vector(math.random() * 10, 0):RadRotate(
				math.random() * (math.pi * 2)
			)
			spark.Lifetime = spark.Lifetime * RangeRand(0.5, 1.0)
			MovableMan:AddParticle(spark)
		end

		if self.blinkTimer:IsPastSimMS(self.blinkTime) then
			self.blinkTimer:Reset()
			self.blinkTime = 500

			sfx = CreateAEmitter("Timer Beep 2", "Heroes.rte")
			sfx.Pos = self.Pos
			MovableMan:AddParticle(sfx)

			gfx = CreateMOPixel("Laser Pointer Dot Green B " .. math.random(3), "Heroes.rte")
			gfx.Pos = self.Pos
			MovableMan:AddParticle(gfx)
		end

		if self.Fuze:IsPastSimMS(4000) then
			if self.Sharpness == 1 then
				local Payload = CreateAEmitter("Hybrid Grenade Payload Gas", "Heroes.rte")
				if Payload then
					Payload.Pos = self.Pos
					Payload.Vel = self.Vel
					Payload.RotAngle = self.RotAngle
					Payload.AngularVel = math.random(-10, 10)
					Payload.HFlipped = self.HFlipped
					MovableMan:AddParticle(Payload)
					self.ToDelete = true
				end
			elseif self.Sharpness == 2 then
				local Payload = CreateMOSRotating("Hybrid Grenade Payload EMP", "Heroes.rte")
				if Payload then
					Payload.Pos = self.Pos
					MovableMan:AddParticle(Payload)
					Payload:GibThis()
					local gib = CreateMOSRotating("Hybrid Grenade Gib", "Heroes.rte")
					if gib then
						gib.Pos = self.Pos
						gib.Vel = self.Vel
						gib.RotAngle = self.RotAngle
						gib.AngularVel = math.random(-10, 10)
						gib.HFlipped = self.HFlipped
						MovableMan:AddParticle(gib)
					end
					self.ToDelete = true
				end
			else
				local Payload = CreateMOSRotating("Hybrid Grenade Payload Default", "Heroes.rte")
				if Payload then
					Payload.Pos = self.Pos
					MovableMan:AddParticle(Payload)
					Payload:GibThis()
					self:GibThis()
				end
			end
		end
	elseif self:IsActivated() then
		self.Fuze = Timer()
		self.sparkTimer:Reset()
		self.blinkTimer:Reset()
	end
end
