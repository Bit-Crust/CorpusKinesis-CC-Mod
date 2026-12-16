function Create(self)
	self.recoil = 0

	self.ff = false

	self.f0 = ToMagazine(self.Magazine).RoundCount

	self.f1 = ToMagazine(self.Magazine).RoundCount
	self.LifeTimer = Timer()
	self.firetimer = Timer()
	self.triggered = false

	local actor = MovableMan:GetMOFromID(self.RootID)
	if MovableMan:IsActor(actor) then
		self.parent = ToActor(actor)
	end
end

function Update(self)
	if self.RootID ~= self.ID then
		self.RateOfFire = 300 + 300 * (0.0166667 / TimerMan.DeltaTimeSecs)

		if
			self.LifeTimer:IsPastSimMS(150)
			and (
				self.PresetName == "Redpill Punch 2"
				or self.PresetName == "Redpill Punch 3"
				or self.PresetName == "Redpill Punch 4"
			)
		then
			self.ToDelete = true
		end

		if self.triggered and self.PresetName == "Redpill Punch" and self.firetimer:IsPastSimMS(20) then
			local rand = math.random(0, 2)
			local sidearm = CreateHDFirearm("Redpill Punch 2")

			if rand == 0 then
				sidearm = CreateHDFirearm("Redpill Punch 2")
			elseif rand == 1 then
				sidearm = CreateHDFirearm("Redpill Punch 3")
			else
				sidearm = CreateHDFirearm("Redpill Punch 4")
			end

			self.parent:AddInventoryItem(sidearm)
			self.ToDelete = true
		end

		if not self.parent then
			local actor = MovableMan:GetMOFromID(self.RootID)
			if MovableMan:IsActor(actor) then
				self.parent = ToActor(actor)
			end
		end

		if self.Magazine ~= nil then
			if self.ff then
				self.f0 = ToMagazine(self.Magazine).RoundCount

				self.ff = false
			else
				self.f1 = ToMagazine(self.Magazine).RoundCount

				self.ff = true
			end

			if self.f1 ~= self.f0 then
				self.triggered = true
				self.firetimer:Reset()
			end
		end
	else
		self.ToDelete = true
	end
end
