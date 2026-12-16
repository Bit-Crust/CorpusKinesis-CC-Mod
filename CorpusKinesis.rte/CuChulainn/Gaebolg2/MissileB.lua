function Create(self)
	self.lifeTimer = Timer()
	self.lifeLength = 10000

	self.delayTimer = Timer()
	self.startDelay = 250 -- Time before the missile thrust starts
	self.turnSharpness = 400

	self.started = false
end

function Update(self)
	if self.lifeTimer:IsPastSimMS(self.lifeLength) then
		self:GibThis()
	end

	if self.started then
		if self.target ~= nil and MovableMan:IsActor(self.target) then
			local dist = SceneMan:ShortestDistance(self.Pos, self.target.Pos, SceneMan.SceneWrapsX)
			self.RotAngle = (Vector(1, 0):RadRotate(self.RotAngle) + Vector(
				self.turnSharpness * (self.delayTimer.ElapsedSimTimeMS / 1000),
				0
			):RadRotate(dist.AbsRadAngle)).AbsRadAngle

			self.delayTimer:Reset()
		end
	else
		if self.delayTimer:IsPastSimMS(self.startDelay) then
			self.delayTimer:Reset()
			self:EnableEmission(true)
			self.started = true

			for actor in MovableMan.Actors do
				if actor.UniqueID == self.Sharpness then
					self.target = actor
					self.lastDist = SceneMan:ShortestDistance(self.Pos, self.target.Pos, SceneMan.SceneWrapsX).Magnitude
					break
				end
			end
		end
	end
end
