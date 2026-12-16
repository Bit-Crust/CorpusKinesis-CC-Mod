function Create(self)
	self.shootangle = 4

	self.AIaim = 0

	self.partVel = 35

	self.BoostRecharge = 1000

	self.BoostImpulse = 50750

	self.activated = false

	self.BoostTimer = nil
	self.shootTimer = nil
end

function Update(self)
	if not self.BoostTimer or not self.shootTimer then
		self.BoostTimer = Timer()
		self.shootTimer = Timer()
		self.BoostTimer.ElapsedSimTimeMS = self.BoostRecharge
	end

	if self.BoostTimer ~= nil and self.shootTimer ~= nil and self:IsActivated() and self.Magazine ~= nil then
		if self.shootTimer:IsPastSimMS(10) then
			local ang = 0
			local flip = 1
			local particle = "Diarmuid Energy Particle Clockwise"
			if self.HFlipped then
				particle = "Diarmuid Energy Particle CounterClockwise"
				ang = math.pi
				flip = -1
			end

			for i = 1, 4 do
				local Effect = CreateMOPixel(particle, "CorpusKinesis.rte")
				if Effect then
					local y = 2 + RangeRand(-1, 1)
					local off = Vector(18 * flip, y)

					local x = self.partVel

					local v = Vector(x, 0)
					if self.HFlipped then
						v = Vector(-x, 0)
					end

					Effect.Vel = self.Vel + v:RadRotate(self.RotAngle)

					Effect.Team = self.Team
					Effect.IgnoresTeamHits = true
					Effect.Pos = Vector(self.Pos.X, self.Pos.Y) + off:RadRotate(self.RotAngle)
					MovableMan:AddParticle(Effect)
				end
			end

			for i = 1, 4 do
				local Effect = CreateMOPixel("Diarmuid Energy Particle LightP", "CorpusKinesis.rte")
				if Effect then
					local y = -2 + RangeRand(-0.5, 0.5)
					local off = Vector(20 * flip, y)

					local x = self.partVel

					local v = Vector(x, 0)
					if self.HFlipped then
						v = Vector(-x, 0)
					end

					Effect.Vel = self.Vel + v:RadRotate(self.RotAngle)

					Effect.Team = self.Team
					Effect.IgnoresTeamHits = true
					Effect.Pos = Vector(self.Pos.X, self.Pos.Y) + off:RadRotate(self.RotAngle)
					MovableMan:AddParticle(Effect)
				end
			end

			self.shootTimer:Reset()
		end

		--------------------Booster

		if self.BoostTimer:IsPastSimMS(self.BoostRecharge) and not self.activated then
			local flip = 1
			if self.HFlipped then
				flip = -1
			end

			local actor = ToAHuman(MovableMan:GetMOFromID(self.RootID))

			local force = Vector(1750 * flip, 0):RadRotate(self.RotAngle)
			actor:AddImpulseForce(force, Vector(0, 0))

			--check if we're on the ground and add an upward force

			if
				-1
				< SceneMan:CastObstacleRay(
					self.Pos,
					Vector(0, actor.Height / 4),
					Vector(),
					Vector(),
					actor.ID,
					actor.IgnoresWhichTeam,
					128,
					3
				)
			then
				actor:AddImpulseForce(Vector(500, 0):RadRotate(math.pi / 2), Vector(0, 0))
				actor.Status = 1
			end

			--also create AEmitter for the boost effect
			local Effect = CreateAEmitter("Diarmuid Boost Effect", "CorpusKinesis.rte")
			if Effect then
				local turn = 0
				if self.HFlipped then
					turn = math.pi
				end

				Effect.RotAngle = self.RotAngle + turn
				Effect.Vel = Vector(0, 0)
				Effect.Pos = ToMovableObject(MovableMan:GetMOFromID(self.RootID)).Pos
				Effect:AddImpulseForce(
					Vector(-1 * (self.BoostImpulse * flip), 0):RadRotate(self.RotAngle),
					Vector(0, 0)
				)
				MovableMan:AddParticle(Effect)
			end

			self.BoostTimer:Reset()
		end
		self.activated = true
	else
		self.activated = false
	end
end
