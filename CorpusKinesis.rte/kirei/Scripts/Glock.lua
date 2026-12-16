function Create(self)
	self.recoil = 0

	self.ff = false

	self.f0 = ToMagazine(self.Magazine).RoundCount

	self.f1 = ToMagazine(self.Magazine).RoundCount
end

function Update(self)
	if self.RootID ~= self.ID then
		if self:IsReloading() then
			self.recoil = 0.0
		end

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
				local rand2 = math.random(5, 9)
				FrameMan:DrawCircleFillPrimitive(self.MuzzlePos, rand2, 117)
				local soundfx2 = CreateAEmitter("Burst Sparks Fire DE") -- Sound FX Emitter PresetName
				soundfx2.Pos = self.MuzzlePos
				soundfx2.Frame = math.random(0, 5 - 1)
				soundfx2.Scale = 0.7

				if self.HFlipped == false then
					soundfx2.RotAngle = self.RotAngle
				else
					soundfx2.RotAngle = self.RotAngle + math.pi
				end

				MovableMan:AddParticle(soundfx2)
				--END SPARKS

				local recoil2 = self.recoil
				if recoil2 < 0.03 then
					local actor = MovableMan:GetMOFromID(self.RootID)
					self.recoil = recoil2 + 0.001 + (4 - math.min(4, actor.Sharpness)) * 0.65 * 0.0015
				end
			end

			local randb = math.random(-4, 4)

			local recoil = self.recoil
			local recoilrand = randb * recoil

			self.RotAngle = self.RotAngle + recoilrand

			if recoil > 0 then
				self.recoil = recoil - 0.00013
			elseif recoil < 0 then
				self.recoil = 0
			end
		end
	end
end
