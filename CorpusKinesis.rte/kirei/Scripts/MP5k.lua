function Create(self)
	self.Scale = 0.9
	local actor = MovableMan:GetMOFromID(self.RootID)
	if MovableMan:IsActor(actor) then
		self.parent = ToActor(actor)
	end

	self.recoil = 0

	self.ff = false

	self.f0 = ToMagazine(self.Magazine).RoundCount

	self.f1 = ToMagazine(self.Magazine).RoundCount

	self.firecounter = 0
	self.recoilcooldown = 0.0007
	self.firetimer = Timer()
end

function Update(self)
	self.Scale = 0.9

	if self:IsReloading() then
		self.recoil = 0.0
		local actor = MovableMan:GetMOFromID(self.RootID)
		if MovableMan:IsActor(actor) then
			self.parent = ToActor(actor)
		end
	end

	if not self:IsAtRest() then
		self.GetsHitByMOs = false
		if self.Magazine ~= nil then
			if self.ff then
				self.f0 = ToMagazine(self.Magazine).RoundCount

				self.ff = false
			else
				self.f1 = ToMagazine(self.Magazine).RoundCount

				self.ff = true
			end

			if self:IsActivated() and self.f1 ~= self.f0 then
				--SPARKS
				local rand2 = math.random(2, 3)
				FrameMan:DrawCircleFillPrimitive(self.MuzzlePos, rand2, 117)
				local soundfx2 = CreateAEmitter("Burst Sparks Fire DE") -- Sound FX Emitter PresetName
				soundfx2.Pos = self.MuzzlePos
				soundfx2.Frame = math.random(0, 5 - 1)
				soundfx2.Scale = 0.5

				if self.HFlipped == false then
					soundfx2.RotAngle = self.RotAngle
				else
					soundfx2.RotAngle = self.RotAngle + math.pi
				end

				MovableMan:AddParticle(soundfx2)
				--END SPARKS

				if not self.parent then
					local actor = MovableMan:GetMOFromID(self.RootID)
					if MovableMan:IsActor(actor) then
						self.parent = ToActor(actor)
					end
				else
					local recoil2 = self.recoil
					if recoil2 < 0.024 then
						self.recoil = recoil2 + 0.0005 + (4 - math.min(4, self.parent.Sharpness)) * 0.65 * 0.0005
						self.firetimer:Reset()
					end
				end
			end

			local randb = math.random(-4, 4)

			local recoil = self.recoil
			local recoilrand = randb * recoil

			self.RotAngle = self.RotAngle + recoilrand

			if self.firetimer:IsPastSimMS(80) then
				if recoil > 0 then
					self.recoil = recoil - self.recoilcooldown
				elseif recoil < 0 then
					self.recoil = 0
				end
			end
		end
	else
		self.GetsHitByMOs = true
	end
end
