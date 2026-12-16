dofile("Base.rte/Constants.lua")
require("AI/NativeHumanAI") --dofile("Base.rte/Actors/AI/NativeHumanAI.lua")

function Create(self)
	self.AI = NativeHumanAI:Create(self)
	self.acc = 1.25 --acceleration while running
	self.vel = 6.00 --maximum velocity while running
	self.alta = 20
	self.c = self:GetController()
	self.JTr = Timer()
	self.JT = 750
	self.JTr2 = Timer()
	self.JT2 = 250
	self.JumpVel = 20 --Jumping velocity

	self.MaxVel = 6 --maximum velocity while rolling
	self.Acceleration = 3 --acceleration velocity while rolling

	self.timer = Timer()
	self.healtime = 750
end
function Update(self)
	self.c:SetState(9, false)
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
		self.Vel.Y = 0.9925 * self.Vel.Y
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
		if self.timer:IsPastSimMS(self.healtime) and self.Health > 0 then
			if self.Health < 200 then
				self.Health = self.Health + 2
			end
			self.timer:Reset()
		end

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

		if self.Vel.Y > 12.5 then
			local lr = CreateMOPixel("AB2", "Mobility.rte")
			lr.HitsMOs = true
			lr.Mass = 25 * self.Vel.Y
			lr.Pos = self.Pos + Vector(math.random(-self.alt, self.alt), math.random(self.alt, 2 * self.alt))
			lr.Vel = Vector(2.5 * self.Vel.X, 2.5 * self.Vel.Y)
			lr:SetWhichMOToNotHit(self, -1)
			MovableMan:AddMO(lr)
		end
		local i = 0
		while i < 3 do
			local lr = CreateMOPixel("AB2", "Mobility.rte")
			lr.HitsMOs = false
			lr.Mass = 1
			lr.Sharpness = 0.075
			lr.Pos = self.Pos + Vector(0, -25)
			lr.Vel = Vector(math.random(-150, 150), 200) + self.Vel
			MovableMan:AddMO(lr)
			i = i + 1
		end
		for particle in MovableMan.Particles do
			local dist = SceneMan:ShortestDistance(particle.Pos, self.Pos, true).Magnitude
			if dist < 150 and particle.PresetName == "None" then
				particle.ToDelete = true
			end
		end
	end
end

function UpdateAI(self)
	self.AI:Update(self)
end
