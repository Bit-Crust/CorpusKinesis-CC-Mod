dofile("Base.rte/Constants.lua")
require("AI/NativeHumanAI") --dofile("Base.rte/AI/NativeHumanAI.lua")

function Create(self)
	self.AI = NativeHumanAI:Create(self)
	self.Head.Scale = 0.925

	self.RearmTimer = Timer()
	self.rechargeTimer = Timer()
	self.dodgeTimer = Timer()
	self.dodgebar = 0
	self.dodgesound = CreateSoundContainer("Kiritsugu Nearmiss", "CorpusKinesis.rte")
end

function Update(self)
	--HEAD MANAGEMENT
	if self.Head then
		if not self:IsDead() then
			self.Frame = math.random(1, 2)
			self.Head.Frame = math.random(1, 2)
		else
			self.Frame = 0
			self.Head.Frame = 0
		end
	else
		self.Frame = 0
	end

	--HANDLE DODGE and DETONATORS
	if self.Health > 0 then
		--DRAW DODGE BAR
		PrimitiveMan:DrawLinePrimitive(self.Pos + Vector(-11, -33), self.Pos + Vector(-10 + 70 * 0.35, -33), 245)
		PrimitiveMan:DrawLinePrimitive(
			self.Pos + Vector(-10, -34),
			self.Pos + Vector(-10 + self.dodgebar * 0.35, -34),
			86
		)

		--RECHARGE DODGE
		if self.dodgebar < 70 and self.rechargeTimer:IsPastSimMS(35) and self.dodgeTimer:IsPastSimMS(130) then
			self.rechargeTimer:Reset()
			self.dodgebar = self.dodgebar + 1
		end

		--REARM DETONATOR
		if not self:HasObject("Kiritsugu Grenade") then
			if self.RearmTimer:IsPastSimMS(9350) then
				local hook = CreateTDExplosive("Kiritsugu Grenade", "CorpusKinesis.rte")
				self:AddInventoryItem(hook)
				self.RearmTimer:Reset()
			end
		else
			self.RearmTimer:Reset()
		end
	end

	--DODGE
	if self.dodgebar > 3 then
		for particle in MovableMan:GetMOsInRadius(self.Pos, 63, self.Team) do
			if particle.HitsMOs == true then
				--DODGE PROJECTILES
				if particle.ClassName == "MOPixel" and particle.Vel:MagnitudeIsGreaterThan(30) then
					local moid = SceneMan:CastMORay(
						particle.Pos,
						particle.Vel * 1.5,
						particle.ID,
						particle.Team,
						0,
						false,
						3
					)
					if moid ~= 255 and moid ~= 0 then
						local hitMO = MovableMan:GetMOFromID(moid)
						local root = MovableMan:GetMOFromID(hitMO.RootID)

						if hitMO and (MovableMan:IsActor(root)) then
							particle.HitsMOs = false
							self.dodgebar = self.dodgebar - 3

							local getang = math.random(-4, 6)
							self.AngularVel = self.AngularVel + getang

							self.dodgesound:Play(self.Pos)
							self.dodgesound.PitchVariation = math.random(0.5, 1)
							self.dodgeTimer:Reset()
						end
					end
				end
			end
		end
	end
end

function UpdateAI(self)
	self.AI:Update(self)
end
