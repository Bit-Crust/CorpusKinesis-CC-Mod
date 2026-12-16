function Create(self)
	self.healz = Timer()
	self.jumpTimer = Timer()
	self.chargeTimer = Timer()
	self.switchTimer = Timer()
	self.rechargeTimer = Timer()
	self.jump = false

	self.doubleTapTimerPrep = Timer()
	self.doubleTapTimer = Timer()
	self.doubleTap = false
	self.enableSwitch = false
	self.tapTime = 100

	self.abilityPos = Vector(-21, -38)
	self.jumpSmallPos = Vector(-21, -8)
	self.jumpMediumPos = Vector(-21, -18)
	self.jumpBigPos = Vector(-21, -28)
	self.idlePos = Vector(0, 0)

	self.mode = 0

	-- SHIELD PROPERTIES ----------------------------------------------------------------------------------

	self.massThresholdMin = 5 -- The minimum mass the shield can take without absorbing it.			|

	self.massThresholdMax = 10 -- The maximum mass the shield can take without breaking.				|

	self.speedThreshold = 30 -- The minimum speed a MO has to be going for the shield to absorb it.	|

	self.shieldPower = 150 -- How much power the shield has.										|

	self.shieldRadius = 55 -- Maximum shield range.												|

	self.chargeWait = 5000 -- Wait time for the shield to recharge									|

	-- SHIELD PROPERTIES ----------------------------------------------------------------------------------

	self.shieldSound = false
	self.shield = true
	self.shieldCharged = false

	self.int = self.shieldPower
	self.power = self.int
	self.bubbleFX = 0

	self.shieldDieFXTimer = Timer()
	self.shieldDieFX = Timer()
	self.shieldFX = Timer()

	self.playChargeA = true
	self.playChargeB = true
	self.playChargeC = true

	self.armorEffect = CreateMOPixel("Cu Chulainn Armor Ability Glow", "CorpusKinesis.rte")
	MovableMan:AddParticle(self.armorEffect)
	self.healEffect = CreateMOPixel("Cu Chulainn Heal Ability Glow", "CorpusKinesis.rte")
	MovableMan:AddParticle(self.healEffect)

	self.jumpEffectSmall = CreateMOPixel("Cu Chulainn Jump Ability Glow", "CorpusKinesis.rte")
	MovableMan:AddParticle(self.jumpEffectSmall)
	self.jumpEffectMedium = CreateMOPixel("Cu Chulainn Jump Ability Glow", "CorpusKinesis.rte")
	MovableMan:AddParticle(self.jumpEffectMedium)
	self.jumpEffectBig = CreateMOPixel("Cu Chulainn Jump Ability Glow", "CorpusKinesis.rte")
	MovableMan:AddParticle(self.jumpEffectBig)
end

function Update(self)
	if not (self:IsDead()) then
		self.armorEffect.PinStrength = 1000
		self.armorEffect.ToDelete = false
		self.armorEffect.ToSettle = false
		self.armorEffect.Age = 1

		self.healEffect.PinStrength = 1000
		self.healEffect.ToDelete = false
		self.healEffect.ToSettle = false
		self.healEffect.Age = 1

		self.jumpEffectSmall.PinStrength = 1000
		self.jumpEffectSmall.ToSettle = false
		self.jumpEffectSmall.ToDelete = false
		self.jumpEffectSmall.Age = 1

		self.jumpEffectMedium.PinStrength = 1000
		self.jumpEffectMedium.ToSettle = false
		self.jumpEffectMedium.ToDelete = false
		self.jumpEffectMedium.Age = 1

		self.jumpEffectBig.PinStrength = 1000
		self.jumpEffectBig.ToSettle = false
		self.jumpEffectBig.ToDelete = false
		self.jumpEffectBig.Age = 1
	end

	local cont = self:GetController()

	if cont:IsState(Controller.BODY_JUMPSTART) then
		self.jump = true
		self.jumpTimer:Reset()
	end

	if self.jump then
		if self:GetAltitude(0, 0) < 40 then
			self.jumpEffectSmall.Pos = self.Pos + self.jumpSmallPos
			if self.jumpTimer:IsPastSimMS(400) then
				self.jumpEffectMedium.Pos = self.Pos + self.jumpMediumPos
			end
			if self.jumpTimer:IsPastSimMS(900) then
				self.jumpEffectBig.Pos = self.Pos + self.jumpBigPos
			end
			if not (self.jumpTimer:IsPastSimMS(500)) and not (cont:IsState(Controller.BODY_JUMP)) then
				self.Vel = self.Vel + (Vector(0, -10):RadRotate(self.RotAngle) * 100 / self.Mass)
				self.jumpFX = true
				self.jump = false
			elseif
				not (self.jumpTimer:IsPastSimMS(1000))
				and self.jumpTimer:IsPastSimMS(500)
				and not (cont:IsState(Controller.BODY_JUMP))
			then
				self.Vel = self.Vel + (Vector(0, -20):RadRotate(self.RotAngle) * 100 / self.Mass)
				self.jumpFX = true
				self.jump = false
			elseif self.jumpTimer:IsPastSimMS(1000) then
				self.Vel = self.Vel + (Vector(0, -30):RadRotate(self.RotAngle) * 100 / self.Mass)
				self.jumpFX = true
				self.jump = false
			end
			self.pushLeft = -10000 / self.Mass
			self.pushRight = 10000 / self.Mass
			if self.jumpFX then
				for i = 1, 15 do
					self.smoke = CreateMOSParticle("Small Smoke Ball 1", "Base.rte")
					self.smoke.Pos = self.Pos + Vector(math.random(-15, 15), math.random(-2, 3))
					self.smoke.Vel = Vector(math.random(-15, 15), math.random(15, 20))
					MovableMan:AddParticle(self.smoke)
					if self.jumpTimer:IsPastSimMS(1000) then
						self.bigSmoke = CreateMOSParticle("Smoke Ball 1", "Base.rte")
						self.bigSmoke.Pos = self.Pos + Vector(math.random(-15, 15), math.random(-2, 3))
						self.bigSmoke.Vel = Vector(math.random(-25, 25), math.random(15, 20))
						self.bigSmoke.HitsMOs = false
						MovableMan:AddParticle(self.bigSmoke)
					end
				end
				if cont:IsState(Controller.MOVE_LEFT) then
					self:AddImpulseForce(Vector(self.pushLeft, 0), Vector(0, 0))
				elseif cont:IsState(Controller.MOVE_RIGHT) then
					self:AddImpulseForce(Vector(self.pushRight, 0), Vector(0, 0))
				end
				self.jumpsound = CreateAEmitter("Jump Sound")
				self.jumpsound.Pos = self.Pos
				MovableMan:AddParticle(self.jumpsound)
				self.jumpFX = false
				self.jumpTimer:Reset()
			end
		else
			self.jumpTimer:Reset()
			self.jump = false
		end
		if self.playChargeA then
			self.jumpChargesoundA = CreateAEmitter("Cu Chulainn Jump Charge Sound", "CorpusKinesis.rte")
			self.jumpChargesoundA.Pos = self.Pos
			MovableMan:AddParticle(self.jumpChargesoundA)
			self.playChargeA = false
		end
		if self.jumpTimer:IsPastSimMS(500) then
			if self.playChargeB then
				self.jumpChargesoundB = CreateAEmitter("Cu Chulainn Jump Charge Sound", "CorpusKinesis.rte")
				self.jumpChargesoundB.Pos = self.Pos
				MovableMan:AddParticle(self.jumpChargesoundB)
				self.playChargeB = false
			end
		end
		if self.jumpTimer:IsPastSimMS(900) then
			if self.playChargeC then
				self.jumpChargesoundC = CreateAEmitter("Cu Chulainn Jump Charge Sound", "CorpusKinesis.rte")
				self.jumpChargesoundC.Pos = self.Pos
				MovableMan:AddParticle(self.jumpChargesoundC)
				self.playChargeC = false
			end
		end
	else
		self.jumpEffectSmall.Pos = self.idlePos
		self.jumpEffectMedium.Pos = self.idlePos
		self.jumpEffectBig.Pos = self.idlePos
		self.playChargeA = true
		self.playChargeB = true
		self.playChargeC = true
	end

	if self:GetAltitude(0, 0) > 40 then
		self.pushLeftLight = -3000 / self.Mass
		self.pushRightLight = 3000 / self.Mass
		if cont:IsState(Controller.MOVE_LEFT) and self.Vel.X > -7.5 then
			self:AddImpulseForce(Vector(self.pushLeftLight, 0), Vector(0, 0))
		elseif cont:IsState(Controller.MOVE_RIGHT) and self.Vel.X < 7.5 then
			self:AddImpulseForce(Vector(self.pushRightLight, 0), Vector(0, 0))
		end
	end

	-- UNIQUE GAMEPAD FRIENDLY DOUBLE-TAP --

	if cont:IsState(Controller.BODY_CROUCH) then
		self.doubleTapTimerPrep:Reset()
	end

	if not (self.doubleTapTimerPrep:IsPastSimMS(self.tapTime)) then
		if not (cont:IsState(Controller.BODY_CROUCH)) then
			self.doubleTapTimer:Reset()
			self.enableSwitch = true
		end
	end

	if not (self.doubleTapTimer:IsPastSimMS(self.tapTime)) then
		if cont:IsState(Controller.BODY_CROUCH) then
			if self.enableSwitch then
				if self.doubleTap then
					self.doubleTap = false
				else
					self.doubleTap = true
				end
				self.enableSwitch = false
				for i = 1, 1 do
					self.doubleTapsound = CreateAEmitter("Double Tap Sound")
					self.doubleTapsound.Pos = self.Pos
					MovableMan:AddParticle(self.doubleTapsound)
					break
				end
			end
		end
	else
		self.enableSwitch = false
	end

	-- END --

	if not (self:IsPlayerControlled()) then
		if self.Health < 800 then
			if self.switchTimer:IsPastSimMS(500) then
				self.mode = 1
				self.switchTimer:Reset()
				self.armorEffect.Pos = self.Pos + self.abilityPos
				self.healEffect.Pos = self.idlePos
			end
		elseif self.Health > 800 then
			if self.switchTimer:IsPastSimMS(500) then
				self.mode = 0
				self.switchTimer:Reset()
				self.healEffect.Pos = self.Pos + self.abilityPos
				self.armorEffect.Pos = self.idlePos
			end
		end
	else
		self.switchTimer:Reset()
		if self.doubleTap then
			self.mode = 1
			self.armorEffect.Pos = self.Pos + self.abilityPos
			self.healEffect.Pos = self.idlePos
		else
			self.mode = 0
			self.healEffect.Pos = self.Pos + self.abilityPos
			self.armorEffect.Pos = self.idlePos
		end
	end

	if self.Health < 1000 then
		if self.healz:IsPastSimMS(5000) then
			if self.mode == 1 then
				self.Health = self.Health + 10
				self.healGibEffect = CreateAEmitter("Cu Chulainn Heal Spark Gibber", "CorpusKinesis.rte")
				self.healGibEffect.Pos = self.Pos + Vector(math.random(-5, 5), math.random(-5, 5))
				MovableMan:AddParticle(self.healGibEffect)
				self.healGibEffect:GibThis()
				self.healsound = CreateAEmitter("Cu Chulainn Heal Sound", "CorpusKinesis.rte")
				self.healsound.Pos = self.Pos
				MovableMan:AddParticle(self.healsound)
			else
				for i = 1, math.random(2, 5) do
					self.healSpark = CreateMOPixel("Cu Chulainn Wound Spark", "CorpusKinesis.rte")
					self.healSpark.Pos = self.Pos + Vector(math.random(-5, 5), math.random(-5, 5))
					self.healSpark.Vel = Vector(math.random(-15, 15), math.random(-15, 15))
					MovableMan:AddParticle(self.healSpark)
				end
				self.Health = self.Health + 10
			end
			self.healz:Reset()
		end
	else
		self.Health = 1000
	end

	if self.mode == 0 then
		if self.shield then
			self.shieldDieFXTimer:Reset()
			self.shieldDieFX:Reset()
			self.chargeTimer:Reset()
			if self.rechargeTimer:IsPastSimMS(self.chargeWait) then
				if self.int < self.shieldPower then
					self.int = self.int + (self.power - self.int)
					for i = 1, 1 do
						self.shieldChargeSound = CreateAEmitter("Cu Chulainn Shield Charge Sound", "CorpusKinesis.rte")
						MovableMan:AddParticle(self.shieldChargeSound)
						self.shieldChargeSound.Pos = self.Pos
						self.shieldCharged = false
						break
					end
				end
				self.rechargeTimer:Reset()
			end
			for particle in MovableMan.Particles do
				if
					particle.Vel.Magnitude >= self.speedThreshold
					and SceneMan:ShortestDistance(self.Pos, particle.Pos, true).Magnitude <= self.shieldRadius
					and particle.RootID ~= self
					and particle.HitsMOs == true
				then
					if particle.Mass <= self.massThresholdMin then
						if particle.ClassName == "MOPixel" then
							self.particle = ToMOPixel(particle)
						elseif particle.ClassName == "MOSParticle" then
							self.particle = ToMOSParticle(particle)
						elseif particle.ClassName == "MOSRotating" then
							self.particle = ToMOSRotating(particle)
						elseif particle.ClassName == "AEmitter" then
							self.particle = ToAEmitter(particle)
						end
						for i = 1, 1 do
							self.shieldGlow = CreateMOPixel("Cu Chulainn Shield Hit Glow", "CorpusKinesis.rte")
							MovableMan:AddParticle(self.shieldGlow)
							self.shieldGlow.Pos = self.particle.Pos
							self.particle.ToDelete = true
							self.int = self.int - 1
							for i = 1, math.random(5, 8) do
								self.shieldParticle = CreateMOPixel("Cu Chulainn Tiny Effect", "CorpusKinesis.rte")
								self.shieldParticle.Pos = self.particle.Pos
								self.shieldParticle.Vel = Vector(math.random(-10, 10), math.random(-10, 10))
								MovableMan:AddParticle(self.shieldParticle)
							end
							for i = 1, 15 do
								local castHit_A = Vector()
								local castLast_A = Vector()
								local castAngle_A = Vector(self.shieldRadius, 0):RadRotate(
									SceneMan:ShortestDistance(self.Pos, self.particle.Pos, true).AbsRadAngle
										+ math.rad(math.random(-35, 35))
								)
								local rayCast_A = SceneMan:CastObstacleRay(
									self.Pos,
									castAngle_A,
									castHit_A,
									castLast_A,
									self.ID,
									-2,
									-1,
									0
								)
								self.static_A = CreateMOPixel("CorpusKinesis.rte/Shield Pixel Tiny")
								self.static_A.Pos = castLast_A
								MovableMan:AddParticle(self.static_A)
							end
							if self.int <= 0 then
								self.shieldSound = true
								self.shield = false
								self.bubbleFX = 0
							end
							break
						end
						self.rechargeTimer:Reset()
					elseif particle.Mass <= self.massThresholdMax then
						self.particle.Vel.Magnitude = self.particle.Vel.Magnitude / -2
						self.int = self.int - 5
					elseif particle.Mass > self.massThresholdMax then
						self.int = 0
					end
				end
			end
			--			if self.shieldFX:IsPastSimMS(1000) then
			--				self.shieldFX:Reset()
			--			end
		else
			if not (self.shieldDieFXTimer:IsPastSimMS(1000)) then
				if not (self.shieldDieFXTimer:IsPastSimMS(750)) then
					for i = 1, 2 do
						self.static = CreateMOPixel("CorpusKinesis.rte/Laser Pixel")
						self.static.Pos = self.Pos
							+ Vector(math.random(-30, 30), math.random(-30, 30)):RadRotate(math.rad(math.random(360)))
						MovableMan:AddParticle(self.static)
					end
					if not (self.shieldDieFXTimer:IsPastSimMS(500)) then
						for i = 1, 2 do
							self.static = CreateMOPixel("CorpusKinesis.rte/Laser Pixel")
							self.static.Pos = self.Pos
								+ Vector(math.random(-30, 30), math.random(-30, 30)):RadRotate(
									math.rad(math.random(360))
								)
							MovableMan:AddParticle(self.static)
						end
					end
				end
				for i = 1, 3 do
					self.static = CreateMOPixel("CorpusKinesis.rte/Laser Pixel")
					self.static.Pos = self.Pos
						+ Vector(math.random(-30, 30), math.random(-30, 30)):RadRotate(math.rad(math.random(360)))
					MovableMan:AddParticle(self.static)
				end
			end
			if self.chargeTimer:IsPastSimMS(self.chargeWait) then
				self.int = self.int + 1
				if self.int >= self.power then
					self.shield = true
					self.int = self.power
					self.shieldCharged = true
				end
				if self.shieldCharged then
					self.shieldChargeSound = CreateAEmitter("Cu Chulainn Shield Charge Sound", "CorpusKinesis.rte")
					MovableMan:AddParticle(self.shieldChargeSound)
					self.shieldChargeSound.Pos = self.Pos
					self.shieldCharged = false
				end
			end
			if self.shieldSound then
				self.shieldBreakSound = CreateAEmitter("Cu Chulainn Shield Break Sound", "CorpusKinesis.rte")
				MovableMan:AddParticle(self.shieldBreakSound)
				self.shieldBreakSound.Pos = self.Pos
				self.shieldSound = false
			end
			self.shieldFX:Reset()
		end
	end

	if not (self:IsDead()) or self.Health > 0 then
		if self.shield and self.mode == 0 then
			for i = 1, math.ceil(self.int / 5) + 1 do
				local castHit_C = Vector()
				local castLast_C = Vector()
				local castAngle_C = Vector(self.shieldRadius, 0):RadRotate(math.rad(math.random(360)))
				local rayCast_C = SceneMan:CastObstacleRay(
					self.Pos,
					castAngle_C,
					castHit_C,
					castLast_C,
					self.ID,
					-2,
					-1,
					0
				)
				if SceneMan:ShortestDistance(self.Pos, castHit_C, true).Magnitude <= self.shieldRadius then
					local castHit_D = Vector()
					local castLast_D = Vector()
					local castAngle_D = Vector(self.shieldRadius, 0):RadRotate(
						SceneMan:ShortestDistance(self.Pos, castHit_C, true).AbsRadAngle
							+ math.rad(math.random(-55, 55))
					)
					local rayCast_D = SceneMan:CastObstacleRay(
						self.Pos,
						castAngle_D,
						castHit_D,
						castLast_D,
						self.ID,
						-2,
						-1,
						0
					)
					for i = 1, 3 do
						local castHit_E = Vector()
						local castLast_E = Vector()
						local castAngle_E = Vector(self.shieldRadius, 0):RadRotate(
							SceneMan:ShortestDistance(self.Pos, castHit_C, true).AbsRadAngle
								+ math.rad(math.random(-25, 25))
						)
						local rayCast_E = SceneMan:CastObstacleRay(
							self.Pos,
							castAngle_E,
							castHit_E,
							castLast_E,
							self.ID,
							-2,
							-1,
							0
						)
						self.static_C = CreateMOPixel("CorpusKinesis.rte/Shield Pixel Tiny")
						self.static_C.Pos = castLast_E
						MovableMan:AddParticle(self.static_C)
					end
				end
			end
		end
		if self.mode == 0 then
			self.armorEffect.Pos = self.Pos + self.abilityPos
			self.healEffect.Pos = self.idlePos
		elseif self.mode == 1 then
			self.healEffect.Pos = self.Pos + self.abilityPos
			self.armorEffect.Pos = self.idlePos
			self.chargeTimer:Reset()
		end
	end
end

function Destroy(self)
	self.healEffect.ToDelete = true
	self.armorEffect.ToDelete = true
	self.jumpEffectSmall.ToDelete = true
	self.jumpEffectMedium.ToDelete = true
	self.jumpEffectBig.ToDelete = true
end
