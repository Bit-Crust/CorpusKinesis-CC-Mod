dofile("Base.rte/Constants.lua")
require("AI/NativeHumanAI") --dofile("Base.rte/Actors/AI/NativeHumanAI.lua")

function Create(self)
	self.Frame = math.random(0, 3)

	self.ATimer = Timer()
	self.JTimer = Timer()
	self.FTimer = Timer()

	--Whether this is in slowed mode or not.
	self.active = false

	--Whether the activate button was pressed last frame.
	self.wasPressed = false

	--Store the original delta time.
	self.deltaTime = 0.0166667

	--The multiplier of delta time at its slowest.
	self.lowestMult = 0.35 --0.05;

	--The actor's last aim angle.
	self.lastAimAng = 0

	self.mapwrapx = SceneMan.SceneWrapsX
	self.energycounter = 1000

	self.acc = 1.25
	self.vel = 6.00
	self.alta = 20
	self.c = self:GetController()
	self.JTr = Timer()
	self.JT = 750
	self.JTr2 = Timer()
	self.JT2 = 250
	self.JumpVel = 15

	self.MaxVel = 6
	self.Acceleration = 3

	self.healtimer = Timer()
	self.healtime = 750

	self.AI = NativeHumanAI:Create(self)
end

function Update(self)
	if self.Health > 0 then
		--REDPILL PUNCH PUNCH
		if self:HasObject("Redpill Punch 2") then
			if self.EquippedItem then
				if self.EquippedItem.PresetName ~= "Redpill Punch 2" then
					local movename = "Redpill Punch 2"
					self:EquipNamedDevice(movename, true)
				end
			else
				local movename = "Redpill Punch 2"
				self:EquipNamedDevice(movename, true)
			end
		end

		if self:HasObject("Redpill Punch 3") then
			if self.EquippedItem then
				if self.EquippedItem.PresetName ~= "Redpill Punch 3" then
					local movename = "Redpill Punch 3"
					self:EquipNamedDevice(movename, true)
				end
			else
				local movename = "Redpill Punch 3"
				self:EquipNamedDevice(movename, true)
			end
		end

		if self:HasObject("Redpill Punch 4") then
			if self.EquippedItem then
				if self.EquippedItem.PresetName ~= "Redpill Punch 4" then
					local movename = "Redpill Punch 4"
					self:EquipNamedDevice(movename, true)
				end
			else
				local movename = "Redpill Punch 4"
				self:EquipNamedDevice(movename, true)
			end
		end

		if self:HasObject("Redpill Punch 5") then
			if self.EquippedItem then
				if self.EquippedItem.PresetName ~= "Redpill Punch 5" then
					local movename = "Redpill Punch 5"
					self:EquipNamedDevice(movename, true)
				end
			else
				local movename = "Redpill Punch 5"
				self:EquipNamedDevice(movename, true)
			end
		end

		if
			not self:HasObject("Redpill Punch")
			and not self:HasObject("Redpill Punch 2")
			and not self:HasObject("Redpill Punch 3")
			and not self:HasObject("Redpill Punch 4")
			and not self:HasObject("Redpill Punch 5")
		then
			local sidearm = CreateHDFirearm("Redpill Punch")
			self:AddInventoryItem(sidearm)
			local gunname = "Redpill Punch"
			self:EquipNamedDevice(gunname, true)
		end

		if not self.EquippedItem and self:HasObject("Redpill Punch") then
			local gunname = "Redpill Punch"
			self:EquipNamedDevice(gunname, true)
		end

		--END REDPILL PUNCH

		local ownCont = self:GetController()

		if ownCont:IsState(Controller.PRESS_UP) then
			self.JTimer:Reset()
		end

		--FOCUS METER

		if not self.energycounter then
			self.energycounter = 1000
		end

		if not self.lowestMult then
			self.lowestMult = 0.35 --0.05;
		end

		if not self.AI then
			self.AI = NativeHumanAI:Create(self)
		end

		--update energy icon
		if MovableMan:ValidMO(self.icon) then
			self.icon.Pos = self.Pos + self.iconOffset
			self.icon:NotResting()
			self.icon.Age = 0
			self.icon.ToSettle = false
		else
			self.iconOffset = Vector(25, -25)
			self.icon = nil
			self.icon = CreateMOSParticle("Focus Energy Icon")
			self.icon.Pos = self.Pos + self.iconOffset
			MovableMan:AddParticle(self.icon)
		end

		--animate focus energy meter
		if MovableMan:ValidMO(self.meter) then
			self.meter.Pos = self.Pos + self.meterOffset
			self.meter.Frame = (self.energycounter / (200 * self.Sharpness)) * (self.meter.FrameCount - 1)
			self.meter:NotResting()
			self.meter.Age = 0
			self.meter.ToSettle = false
		else
			self.meterOffset = Vector(10, -25)
			self.meter = nil
			self.meter = CreateMOSParticle("Meter")
			self.meter.Pos = self.Pos + self.meterOffset
			self.meter.Frame = self.meter.FrameCount - 1
			MovableMan:AddParticle(self.meter)
		end
		--END METER

		local actor = ActivityMan:GetActivity():GetControlledActor(self.Team)

		if MovableMan:IsActor(actor) then
			--Slow the actor's aiming when in slow motion.
			local aimAngle = actor:GetAimAngle(false)

			if self.active then
				actor:SetAimAngle(aimAngle * self.lowestMult + self.lastAimAng * (1 - self.lowestMult))
			end

			self.lastAimAng = aimAngle
		end

		local ownCont = self:GetController()

		--get focus key
		FocusKeyNum = -1
		if ownCont.Player == 0 then
			FocusKeyNum = 6
		elseif ownCont.Player == 1 then
			FocusKeyNum = 27
		elseif ownCont.Player == 2 then
			FocusKeyNum = 27
		elseif ownCont.Player == 3 and PlayerFourFocusTrigger ~= nil then
			FocusKeyNum = PlayerFourFocusTrigger
		end

		--If the button is pressed, activate
		if UInputMan:KeyPressed(FocusKeyNum) and ownCont.Player ~= -1 and self:IsPlayerControlled() then
			if self.wasPressed == false then
				self.active = not self.active

				--If this is active, slow time.
				if self.active then
					local p = CreateMOPixel("Slow Time Particle")
					p.Mass = self.deltaTime
					p.Sharpness = self.lowestMult
					MovableMan:AddParticle(p)
					self.ATimer:Reset()
				else
					--Speed back up.
					local p = CreateMOPixel("Normal Time Particle")
					p.Mass = self.deltaTime
					p.Sharpness = self.lowestMult
					MovableMan:AddParticle(p)
					self.Vel.X = self.Vel.X * 0.80
				end
				self.wasPressed = true
			end
		else
			self.wasPressed = false
		end

		if self.energycounter > 0 and not self:IsPlayerControlled() then -- and ownCont.Player == -1 then
			if not self.active == true then
				self.active = true
				self.wasPressed = true
				TimerMan.DeltaTimeSecs = self.deltaTime
			end
		end

		--If slow motion is activated, then do these things
		if self.active == true then
			--IF YOU'VE GOT POWER, THEN:

			if self.FGLeg ~= nil and self.BGLeg ~= nil then
				self.aim = self:GetAimAngle(false)
				for actor in MovableMan.Actors do
					if actor.ClassName == "ACDropShip" then
						local dist = SceneMan:ShortestDistance(actor.Pos, self.Pos, true)
						if math.abs(dist.X) < 100 and math.abs(dist.Y) < 50 and (actor.Pos.Y - self.Pos.Y) > 0 then
							local ray = SceneMan:CastObstacleRay(
								self.Pos,
								Vector(0, self.alt),
								Vector(),
								Vector(),
								self.ID,
								self.Team,
								128,
								0
							)
							if ray >= 0 then
								self.Vel = actor.Vel
							end
							if self.c:IsState(3) and self.Vel.X < self.vel then
								self.Vel.X = self.Vel.X + self.acc
							elseif self.c:IsState(4) and self.Vel.X > -self.vel then
								self.Vel.X = self.Vel.X - self.acc
							end
						end
					end
				end
				if self.c:IsState(3) or self.c:IsState(4) then
					self.alt = self.alta
				else
					self.alt = self.alta - 2
				end

				if SceneMan.SceneWidth > self.Pos.X + 12 and 0 < self.Pos.X - 12 then
					self.dx = 12
					if self.Vel.X < 0 then
						self.dx = -12
					end
					if math.abs(self.Vel.X) < 1 then
						self.dx = 0
					end
				else
					self.dx = 0
				end

				if not self.c:IsState(10) and not self.c:IsState(5) and self.Health > 0 then
					self.ray = SceneMan:CastObstacleRay(
						self.Pos,
						Vector(0, self.alt * 1.5),
						Vector(),
						Vector(),
						self.ID,
						self.Team,
						128,
						0
					)
					if self.ray > 0 then
						if math.abs(self.Vel.Y) < 5 then
							local ray = SceneMan:CastObstacleRay(
								Vector(self.Pos.X + self.dx, self.Pos.Y),
								Vector(0, self.alt * 1.5),
								Vector(),
								Vector(),
								self.ID,
								self.Team,
								128,
								0
							)
							if ray <= 0 then
								ray = ((2 * self.alt) / 3)
							end
							local ray2 = SceneMan:CastObstacleRay(
								Vector(self.Pos.X + (0.9 * self.dx), self.Pos.Y),
								Vector(0, self.alt * 1.5),
								Vector(),
								Vector(),
								self.ID,
								self.Team,
								128,
								0
							)
							if ray2 <= 0 then
								ray2 = ((2 * self.alt) / 3)
							end
							local ray3 = SceneMan:CastObstacleRay(
								Vector(self.Pos.X + (0.8 * self.dx), self.Pos.Y),
								Vector(0, self.alt * 1.5),
								Vector(),
								Vector(),
								self.ID,
								self.Team,
								128,
								0
							)
							if ray3 <= 0 then
								ray3 = ((2 * self.alt) / 3)
							end
							local ray4 = SceneMan:CastObstacleRay(
								Vector(self.Pos.X + (0.7 * self.dx), self.Pos.Y),
								Vector(0, self.alt * 1.5),
								Vector(),
								Vector(),
								self.ID,
								self.Team,
								128,
								0
							)
							if ray4 <= 0 then
								ray4 = ((2 * self.alt) / 3)
							end
							local ray = (ray + ray2 + ray3 + ray4) / 4
							if math.abs(self.alt - ray) < 15 then
								self.Vel.Y = self.Vel.Y - (0.25 * (self.alt - ray))
							end
						end
						if self.c:IsState(3) and self.Vel.X < self.vel then
							self.Vel.X = self.Vel.X + self.acc
						elseif self.c:IsState(4) and self.Vel.X > -self.vel then
							self.Vel.X = self.Vel.X - self.acc
						end
					end
				end
				--self.Vel.Y = 0.9925*self.Vel.Y;
				if self.c:IsState(10) and self.c:IsState(3) then
					if self.AngularVel > -self.MaxVel then
						self.AngularVel = self.AngularVel - self.Acceleration
					end
				elseif self.c:IsState(10) and self.c:IsState(4) then
					if self.AngularVel < self.MaxVel then
						self.AngularVel = self.AngularVel + self.Acceleration
					end
				else
					self.AngularVel = 0.95 * self.AngularVel
				end

				local Health = self.Health
				if self.healtimer:IsPastSimMS(750 + (Health * 2)) and Health > 0 then
					if Health < 100 then
						self.Health = Health + 1
					end
					self.healtimer:Reset()
				end
				self.c:SetState(9, false)
				if self.c:IsState(5) and math.abs(self.Vel.Y) < 2 and math.abs(self.Vel.X) < (1.15 * self.vel) then
					local ray = SceneMan:CastObstacleRay(
						self.Pos,
						Vector(0, 1.5 * self.alt),
						Vector(),
						Vector(),
						self.ID,
						self.Team,
						128,
						0
					)
					local rayd = SceneMan:CastObstacleRay(
						self.Pos,
						Vector(self.alt, 0),
						Vector(),
						Vector(),
						self.ID,
						self.Team,
						128,
						0
					)
					local rayg = SceneMan:CastObstacleRay(
						self.Pos,
						Vector(-self.alt, 0),
						Vector(),
						Vector(),
						self.ID,
						self.Team,
						128,
						0
					)
					if ray > 0 and ray <= self.alt then
						if self.HFlipped and self.JTr:IsPastSimMS(self.JT) then
							local v = Vector(-self.JumpVel * math.cos(self.aim), -self.JumpVel * math.sin(self.aim))
							self.Vel = self.Vel + v
						else
							local v = Vector(self.JumpVel * math.cos(self.aim), -self.JumpVel * math.sin(self.aim))
							self.Vel = self.Vel + v
						end
						self.JTr:Reset()
					elseif rayd > 0 and self.JTr2:IsPastSimMS(self.JT2) and self.Vel.Magnitude < self.vel then
						local v = Vector(-self.JumpVel * 0.5, -self.JumpVel)
						self.Vel.X = 0
						self.Vel = self.Vel + v
						self.JTr2:Reset()
					elseif rayg > 0 and self.JTr2:IsPastSimMS(self.JT2) and self.Vel.Magnitude < self.vel then
						local v = Vector(self.JumpVel * 0.5, -self.JumpVel)
						self.Vel.X = 0
						self.Vel = self.Vel + v
						self.JTr2:Reset()
					end
				end
				for particle in MovableMan.Particles do
					local dist = SceneMan:ShortestDistance(particle.Pos, self.Pos, true).Magnitude
					if dist < 150 and particle.PresetName == "None" then
						particle.ToDelete = true
					end
				end
			end

			local ownCont = self:GetController()

			if self.ATimer:IsPastSimMS(75) and self:IsPlayerControlled() then
				if TimerMan.DeltaTimeSecs > 0.016 then
					TimerMan.DeltaTimeSecs = self.deltaTime * self.lowestMult
				end
			end

			--FOCUS MOVEMENT
			if
				-1
				< SceneMan:CastObstacleRay(
					self.Pos,
					Vector(0, self.Height / 4),
					Vector(),
					Vector(),
					self.ID,
					self.Team,
					128,
					3
				)
			then
				if ownCont:IsState(Controller.PRESS_UP) then
					if self.Vel.Y > -1 then
						self.Vel.Y = self.Vel.Y - 7.35
					else
						self.Vel.Y = self.Vel.Y - 0.55
					end
				end
			end

			if self.JTimer:IsPastSimMS(75) and not self.JTimer:IsPastSimMS(395) then
				if ownCont:IsState(Controller.HOLD_UP) then
					if self.Vel.Y < 0 and self.Vel.Y > -45 then
						self.Vel.Y = self.Vel.Y * 1.005
						self.energycounter = self.energycounter - 1
					end
					if self.Vel.Y > 0 then
						self.Vel.Y = self.Vel.Y - 0.25
					end
				end

				if ownCont:IsState(Controller.HOLD_DOWN) then
					if self.Vel.Y < 0 then
						self.Vel.Y = self.Vel.Y + 0.35
					else
						self.Vel.Y = self.Vel.Y + 0.25
					end
				end

				if ownCont:IsState(Controller.HOLD_RIGHT) then
					if self.Vel.X > 0 and self.Vel.X < 15 then
						self.Vel.X = self.Vel.X + 0.35
					end
					if self.Vel.X < 0 then
						self.Vel.X = self.Vel.X + 0.25
					end
				end

				if ownCont:IsState(Controller.HOLD_LEFT) then
					if self.Vel.X < 0 and self.Vel.X > -15 then
						self.Vel.X = self.Vel.X - 0.35
					end
					if self.Vel.X > 0 then
						self.Vel.X = self.Vel.X - 0.25
					end
				end
			end
			--END FOCUS MOVEMENT

			--FOCUS DODGE
			for particle in MovableMan.Particles do
				if
					particle.HitsMOs == true
					and particle.PresetName ~= "AB2"
					and particle.IgnoresWhichTeam ~= self.Team
				then
					self.parvector = SceneMan:ShortestDistance(self.Pos, particle.Pos, self.mapwrapx)
					self.pardist = self.parvector.Magnitude
					if self.pardist < 34 and particle.Vel.Magnitude > 35 then
						self.anglecheck = (self.parvector * -1).AbsDegAngle - particle.Vel.AbsDegAngle
						if self.anglecheck > -160 and self.anglecheck < 160 then
							if particle.ClassName == "MOPixel" or particle.ClassName == "MOSParticle" then
								self:SetWhichMOToNotHit(particle, -1)
								particle:SetWhichMOToNotHit(self, -1)

								self.RotAngle = math.random(-1.35, 1.35)

								local shieldsound = CreateAEmitter("Redpill Bullet Dodge", "Redpill.rte")
								shieldsound.Pos = self.Pos
								MovableMan:AddParticle(shieldsound)

								if particle.Mass > 0.08 then
									local bulletdodge = CreateAEmitter("Bullet Dodge Path", "Redpill.rte")
									bulletdodge.Pos = particle.Pos
									bulletdodge.Vel = particle.Vel
									MovableMan:AddParticle(bulletdodge)
								end

								--self.JTimer:Reset();

								self.energycounter = self.energycounter - 3 --14;
								self.FTimer:Reset()

								self.DodgeTimer = Timer()
							elseif particle.ClassName == "MOSRotating" or particle.ClassName == "AEmitter" then
								self:SetWhichMOToNotHit(particle, -1)
								particle:SetWhichMOToNotHit(self, -1)

								self.RotAngle = math.random(-1.35, 1.35)

								local shieldsound = CreateAEmitter("Redpill Bullet Dodge", "Redpill.rte")
								shieldsound.Pos = self.Pos
								MovableMan:AddParticle(shieldsound)

								if particle.Mass > 0.08 then
									local bulletdodge = CreateAEmitter("Bullet Dodge Path", "Redpill.rte")
									bulletdodge.Pos = particle.Pos
									bulletdodge.Vel = particle.Vel
									MovableMan:AddParticle(bulletdodge)
								end

								self.JTimer:Reset()

								self.energycounter = self.energycounter - 4
								self.FTimer:Reset()

								self.DodgeTimer = Timer()
							end
						end
					end
				end
			end
			--END FOCUS DODGE
			--IF YOU HAVE POWERS, END

			if ownCont.Player ~= -1 and self:IsPlayerControlled() and self.FTimer:IsPastSimMS(10) then
				self.energycounter = self.energycounter - (0.5 + 0.25 * self.Sharpness)
				self.FTimer:Reset()
			else
				if self.energycounter < (200 * self.Sharpness) and self.FTimer:IsPastSimMS(20) then
					self.energycounter = self.energycounter + (0.5 + 0.15 * self.Sharpness)
					self.FTimer:Reset()
				end
			end

			self.icon.Frame = 1

			--for actor in MovableMan.Actors do
			--	if actor:IsDead() == true then
			--		actor.AngularVel = actor.AngularVel * self.lowestMult;
			--	end
			--end

			if self.energycounter < 0 then
				local p = CreateMOPixel("Normal Time Particle")
				p.Mass = self.deltaTime
				p.Sharpness = self.lowestMult
				MovableMan:AddParticle(p)
				self.Vel = self.Vel * 0.9
				self.active = false
			end
		else
			self.icon.Frame = 0

			if self.energycounter < (200 * self.Sharpness) and self.FTimer:IsPastSimMS(20) then
				self.energycounter = self.energycounter + (0.5 + 1.45 * self.Sharpness)
				self.FTimer:Reset()
			end
		end
	else
		self.icon.ToDelete = true
		self.meter.ToDelete = true

		TimerMan.DeltaTimeSecs = self.deltaTime
	end
end

function UpdateAI(self)
	self.AI:Update(self)
end
