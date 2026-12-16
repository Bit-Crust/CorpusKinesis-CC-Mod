function Create(self)
	local actor = MovableMan:GetMOFromID(self.RootID)
	if MovableMan:IsActor(actor) then
		self.parent = ToActor(actor)
	end

	self.recoil = 0

	self.ff = false

	self.f0 = ToMagazine(self.Magazine).RoundCount

	self.f1 = ToMagazine(self.Magazine).RoundCount

	self.firecounter = 0
	self.recoilcooldown = 0.00017
end

function Update(self)
	if self:IsReloading() then
		self.recoil = 0.0
		local actor = MovableMan:GetMOFromID(self.RootID)
		if MovableMan:IsActor(actor) then
			self.parent = ToActor(actor)
		end
	end

	if self.Magazine ~= nil and self.parent then
		if self.ff then
			self.f0 = ToMagazine(self.Magazine).RoundCount

			self.ff = false
		else
			self.f1 = ToMagazine(self.Magazine).RoundCount

			self.ff = true
		end

		if self:IsActivated() and self.f1 ~= self.f0 then
			--SPARKS
			local rand2 = math.random(3, 6)
			FrameMan:DrawCircleFillPrimitive(self.MuzzlePos, rand2, 117)
			local soundfx2 = CreateAEmitter("Burst Sparks Fire DE") -- Sound FX Emitter PresetName
			soundfx2.Pos = self.MuzzlePos
			soundfx2.Frame = math.random(0, 5 - 1)

			if self.HFlipped == false then
				soundfx2.RotAngle = self.RotAngle
			else
				soundfx2.RotAngle = self.RotAngle + math.pi
			end

			MovableMan:AddParticle(soundfx2)
			--END SPARKS

			local recoil2 = self.recoil
			if recoil2 < 0.021 then
				self.recoil = recoil2 + 0.0009 + (4 - math.min(4, self.parent.Sharpness)) * 0.95 * 0.0005
			end
		end

		local randb = math.random(-4, 4)

		local recoil = self.recoil
		local recoilrand = randb * recoil

		self.RotAngle = self.RotAngle + recoilrand

		if not self:IsActivated() then
			if recoil > 0 then
				self.recoil = recoil - self.recoilcooldown
			elseif recoil < 0 then
				self.recoil = 0
			end
		end
	end
end
