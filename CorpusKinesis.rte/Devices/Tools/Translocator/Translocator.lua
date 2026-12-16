function UTTranslocatorSpeedToggle(actor)
	local gun = ToAHuman(actor).EquippedItem
	if gun ~= nil then
		if gun.Sharpness == 0 then
			gun.Sharpness = 4
		else
			gun.Sharpness = 0
		end
	end
end

function Create(self)
	self.laserTimer = Timer()
	self.particleTable = {}

	self.projectileVel = 30
	self.maxTrajectoryPars = 60
end

function Update(self)
	if self.Sharpness == 0 then
		if self.Magazine ~= nil then
			self.Magazine.Scale = 1
		end
	else
		if self.Magazine ~= nil then
			self.Magazine.Scale = 0
		end
	end

	if self.Sharpness == 4 then
		self.PresetName = "UT Translocator (Speed)"
	else
		self.PresetName = "UT Translocator"
	end

	if self.laserTimer:IsPastSimMS(25) then
		self.laserTimer:Reset()

		for i = 1, #self.particleTable do
			if MovableMan:IsParticle(self.particleTable[i]) then
				self.particleTable[i].ToDelete = true
			end
		end
		self.particleTable = {}

		local actor = MovableMan:GetMOFromID(self.RootID)
		if
			MovableMan:IsActor(actor)
			and ToActor(actor):IsPlayerControlled()
			and ToActor(actor):GetController():IsState(Controller.AIM_SHARP)
		then
			local actor = ToActor(actor)
			self.guideParPos = self.MuzzlePos
			self.guideParVel = Vector(self.projectileVel, 0):RadRotate(actor:GetAimAngle(true))
			for i = 1, self.maxTrajectoryPars do
				if SceneMan:GetTerrMatter(self.guideParPos.X, self.guideParPos.Y) == 0 then
					self.guideParVel = self.guideParVel
						+ Vector((SceneMan.GlobalAcc.X / GetPPM()), (SceneMan.GlobalAcc.Y / GetPPM()))
					self.guideParPos = self.guideParPos + self.guideParVel
					local laserParticle = CreateMOSParticle("UT Trajectory Guide Particle")
					laserParticle.Pos = self.guideParPos
					MovableMan:AddParticle(laserParticle)
					self.particleTable[#self.particleTable + 1] = laserParticle
				else
					break
				end
			end
		end
	end
end
