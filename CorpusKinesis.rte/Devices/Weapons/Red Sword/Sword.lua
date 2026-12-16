function Create(self)
	self.shootTimer = nil

	self.shootangle = 4

	self.AIaim = 0

	self.partVel = 35

	self.digger = false

	self.AITimer = nil

	--print("create")
end

function Update(self)
	if (self.AITimer == nil) or (self.shootTimer == nil) then
		self.shootTimer = Timer()
		self.AITimer = Timer()
		--print("check")
	else
		if self.Magazine ~= nil and self.Magazine.PresetName == "Magazine Sword Digger" then
			self.digger = true
		else
			self.digger = false
		end

		if self.Magazine ~= nil and self:IsActivated() and self.shootTimer:IsPastSimMS(10) then
			if not self.digger then
				local ang = 0
				local flip = 1
				if self.HFlipped then
					ang = math.pi
					flip = -1
				end

				for i = 1, 3 do
					Effect = CreateMOPixel("Knight Energy Particle Red Sword", "Heroes.rte")
					if Effect then
						local y = (2 * i) - 4
						local off = Vector(4 * flip, y)

						local x = self.partVel - math.abs(y * 4)
						local v = Vector(flip * x, 0)

						Effect.Vel = self.Vel + v:RadRotate(self.RotAngle)

						Effect.Team = self.Team
						Effect.IgnoresTeamHits = true
						Effect.Pos = Vector(self.Pos.X, self.Pos.Y) + off:RadRotate(self.RotAngle)
						MovableMan:AddParticle(Effect)
					end
				end

				for i = 1, 4 do
					Effect = CreateMOPixel("Knight Energy Particle LightB", "Heroes.rte")
					if Effect then
						local y = RangeRand(-1.5, 1.5)
						local off = Vector(4 * flip, y)

						local x = self.partVel - math.abs(y * 4)
						local v = Vector(flip * x, 0)

						Effect.Vel = self.Vel + v:RadRotate(self.RotAngle)

						Effect.Team = self.Team
						Effect.IgnoresTeamHits = true
						Effect.Pos = Vector(self.Pos.X, self.Pos.Y) + off:RadRotate(self.RotAngle)
						MovableMan:AddParticle(Effect)
					end
				end
			else
				local ang = 0
				local flip = 1
				if self.HFlipped then
					ang = math.pi
					flip = -1
				end

				for i = 1, 8 do
					local partName = "Knight Energy Particle Digger"
					if RangeRand(0, 1) < 0.6 then
						partName = "Knight Energy Particle Digger Weak"
					end

					Effect = CreateMOPixel(partName, "Heroes.rte")
					if Effect then
						local random = RangeRand(-1, 1)

						local y = random * -2 * flip
						local off = Vector(4 * flip, y)

						local x = 75 + RangeRand(-10, 10)
						local v = Vector(flip * x, 0)

						Effect.Vel = --[[self.Vel + ]]
							v:RadRotate(self.RotAngle + (random * math.pi / 5))

						Effect.Team = self.Team
						Effect.IgnoresTeamHits = true
						Effect.Pos = Vector(self.Pos.X, self.Pos.Y) + off:RadRotate(self.RotAngle)
						MovableMan:AddParticle(Effect)
					end
				end
			end
			self.shootTimer:Reset()
		end

		if self.AITimer:IsPastSimMS(1000) and self:IsAttached() then
			local ref = MovableMan:GetMOFromID(self.RootID)
			if MovableMan:IsActor(ref) then
				actor = ToActor(ref)
				if actor.ClassName == "AHuman" and not actor:IsPlayerControlled() then
					actor = ToAHuman(ref)
					if actor.EquippedItem.ID == self.ID and self.Magazine ~= nil then
						if actor.AIMode == 5 then
							if self.Magazine.PresetName == "Magazine Sword" then
								self:SetNextMagazineName("Magazine Sword Digger")
								self:Reload()
							end
						elseif self.Magazine.PresetName == "Magazine Sword Digger" then
							self:SetNextMagazineName("Magazine Sword")
							self:Reload()
						end
					end
				end
			end
			self.AITimer:Reset()
		end
	end
end
