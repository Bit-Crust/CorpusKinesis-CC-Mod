function Create(self)
	self.InAction = false
	self.WonderParticle = nil
	self.WonderParticle2 = nil
	self.target = nil
	self.targetHealth = 0
	self.RechargeTimer = Timer()
	self.RechargeInterval = 300
end

function Update(self)
	if not self.InAction then
		if self:IsActivated() and self.RechargeTimer:IsPastSimMS(self.RechargeInterval) then
			local mo = SceneMan:ShortestDistance(self.Pos, self.MuzzlePos, true)
			self.WonderParticle = CreateMOPixel("Knife Pixel T", "OnLine.rte")
			self.WonderParticle.Pos = self.MuzzlePos
			self.WonderParticle.Vel = Vector(mo.Normalized.X, mo.Normalized.Y):SetMagnitude(55)
			MovableMan:AddParticle(self.WonderParticle)
			self.WonderParticle2 = CreateMOPixel("Knife Pixel T", "OnLine.rte")
			self.WonderParticle2.Pos = self.MuzzlePos
			self.WonderParticle2.Vel = Vector(mo.Normalized.X, mo.Normalized.Y):SetMagnitude(55)
			MovableMan:AddParticle(self.WonderParticle2)
			self.InAction = true
			self.RechargeTimer:Reset()
			self.parent = MovableMan:GetMOFromID(MovableMan:GetRootMOID(self.ID))
			self.WonderParticle.Team = ToActor(self.parent).Team
			self.WonderParticle.IgnoresTeamHits = true
			self.WonderParticle2.Team = ToActor(self.parent).Team
			self.WonderParticle2.IgnoresTeamHits = true
			local targetPart = SceneMan:CastMORay(
				self.MuzzlePos,
				Vector(mo.Normalized.X, mo.Normalized.Y):SetMagnitude(55),
				self.ID,
				self.parent.Team,
				0,
				false,
				0
			)
			self.target = ToActor(MovableMan:GetMOFromID(MovableMan:GetRootMOID(targetPart)))
			if self.target and MovableMan:IsActor(self.target) and self.target.ID ~= 255 and self.target.Health > 0 then
				self.targetHealth = self.target.Health
			end
		end
	else
		if
			(not self.WonderParticle or not MovableMan:IsParticle(self.WonderParticle))
			and (not self.WonderParticle2 or not MovableMan:IsParticle(self.WonderParticle2))
		then
			if self.target and MovableMan:IsActor(self.target) and self.target.ID ~= 255 then
				local HealthD = self.targetHealth - self.target.Health
				self.target.Health = self.target.Health - HealthD * 2
			end
			self.InAction = false
			self.target = nil
		end
	end
	if self.RechargeTimer:IsPastSimMS(self.RechargeInterval) then
		self.InAction = false
	end
end

function Destroy(self) end
