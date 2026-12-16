function Create(self)
	self.Mass = 0.10
	self.Sharpness = 9
	self.lifetimer = Timer()

	local speed = math.abs(self.Vel.Magnitude)

	if speed > 10 then
		local velFactor = GetPPM()
			* TimerMan.DeltaTimeSecs
			* 0.25
			* (1 / (self.lifetimer.ElapsedSimTimeMS + 1))
			* (0.1 / TimerMan.DeltaTimeSecs)
		local checkVect = self.Vel * velFactor
		local moid = SceneMan:CastMORay(self.Pos, checkVect, self.ID, self.Team, 0, false, 0)

		if moid ~= 255 and moid ~= 0 then
			self.Mass = 1.95
			self.Sharpness = 10 --50 --30 --90
			local hitMO = MovableMan:GetMOFromID(moid)
			local root = MovableMan:GetMOFromID(hitMO.RootID)

			--DISARM
			if
				hitMO:IsHeldDevice()
				and hitMO.Mass > 1
				and hitMO.ClassName == "HDFirearm"
				and hitMO.PresetName ~= ""
			then
				hitMO:AddImpulseForce(
					(checkVect / velFactor) * (self.Mass * 0.25 * (0.005 / TimerMan.DeltaTimeSecs)),
					Vector(0, 0)
				)
			end
			--end DISARM

			--IMPACT
			hitMO:AddImpulseForce(
				(checkVect / velFactor) * (self.Mass * 0.95 * (0.005 / TimerMan.DeltaTimeSecs)),
				Vector(0, 0)
			)
			hitMO.AngularVel = 0
			hitMO:AddAbsForce(
				(checkVect / velFactor) * ((self.Mass * 2.35 * (0.005 / TimerMan.DeltaTimeSecs)) + (hitMO.Mass * 0.1)),
				Vector(0, 0)
			)

			hitMO.Vel = self.Vel * 0.4 * (0.005 / TimerMan.DeltaTimeSecs)

			local punchsound = CreateAEmitter("Agent Punch Wav", "CorpusKinesis.rte")
			punchsound.Pos = hitMO.Pos
			MovableMan:AddParticle(punchsound)
			--end IMPACT

			--KILLING HIT

			if root:IsActor() and (root.ClassName == "AHuman" or root.ClassName == "ACrab") and root.Mass < 120 then
				local part1 = (250 / root.Mass) * (0.005 / TimerMan.DeltaTimeSecs)
				if part1 > 45 then
					part1 = 45 / root.Sharpness
				end
				ToActor(root).Health = ToActor(root).Health - part1

				ToActor(root).Vel = self.Vel * 0.35 * (0.005 / TimerMan.DeltaTimeSecs)
				ToActor(root).Vel.Y = ToActor(root).Vel.Y - 5

				ToActor(root):ClearMovePath()
				ToActor(root):SetAimAngle(ToActor(root):GetAimAngle(true) + 0.35)

				if TimerMan.DeltaTimeSecs < 0.016 then
					ToActor(root):GetController():SetState(Controller.WEAPON_DROP, true)
					ToActor(root):SetAlarmPoint(self.Pos)
				end
			end
			--end KILLING HIT

			--KNOCKBACK LIMBS
			if
				(hitMO.ClassName == "Attachable")
				and hitMO.Mass < 45
				and ((string.find(hitMO.PresetName, "Arm") ~= nil) or (string.find(hitMO.PresetName, "Leg") ~= nil))
			then
				hitMO:AddAbsForce(
					(checkVect / velFactor)
						* ((self.Mass * 2.35 * (0.005 / TimerMan.DeltaTimeSecs)) + (hitMO.Mass * 0.1)),
					Vector(0, 0)
				)
			end
		else
			self.Mass = 0.14
			self.Sharpness = 10
		end
	end
end

function Update(self)
	local speed = math.abs(self.Vel.Magnitude)

	if speed > 10 then
		local velFactor = GetPPM()
			* TimerMan.DeltaTimeSecs
			* 0.25
			* (1 / (self.lifetimer.ElapsedSimTimeMS + 1))
			* (0.1 / TimerMan.DeltaTimeSecs)
		local checkVect = self.Vel * velFactor
		local moid = SceneMan:CastMORay(self.Pos, checkVect, self.ID, self.Team, 0, false, 0)

		if moid ~= 255 and moid ~= 0 then
			self.Mass = 1.85
			self.Sharpness = 1 --5 --3 --9
			local hitMO = MovableMan:GetMOFromID(moid)
			local root = MovableMan:GetMOFromID(hitMO.RootID)

			--DISARM
			if
				hitMO:IsHeldDevice()
				and hitMO.Mass > 5
				and hitMO.ClassName == "HDFirearm"
				and hitMO.PresetName ~= ""
			then
				hitMO:AddImpulseForce(
					(checkVect / velFactor) * (self.Mass * 0.25 * (0.005 / TimerMan.DeltaTimeSecs)),
					Vector(0, 0)
				)
			end
			--end DISARM

			--IMPACT
			hitMO:AddImpulseForce(
				(checkVect / velFactor) * (self.Mass * 0.95 * (0.005 / TimerMan.DeltaTimeSecs)),
				Vector(0, 0)
			)
			hitMO.AngularVel = 0
			hitMO:AddAbsForce(
				(checkVect / velFactor) * ((self.Mass * 2.35 * (0.005 / TimerMan.DeltaTimeSecs)) + (hitMO.Mass * 0.1)),
				Vector(0, 0)
			)

			hitMO.Vel = self.Vel * 0.4 * (0.005 / TimerMan.DeltaTimeSecs)

			local punchsound = CreateAEmitter("Agent Punch Wav", "CorpusKinesis.rte")
			punchsound.Pos = hitMO.Pos
			MovableMan:AddParticle(punchsound)
			--end IMPACT

			--KILLING HIT

			if root:IsActor() and root.ClassName == "AHuman" and root.Mass < 100 then
				local part1 = (250 / root.Mass) * (0.005 / TimerMan.DeltaTimeSecs)
				if part1 > 45 then
					part1 = 45 / root.Sharpness
				end
				ToActor(root).Health = ToActor(root).Health - part1

				ToActor(root).Vel = self.Vel * 0.35 * (0.005 / TimerMan.DeltaTimeSecs)
				ToActor(root).Vel.Y = ToActor(root).Vel.Y - 5

				ToActor(root):ClearMovePath()
				ToActor(root):SetAimAngle(ToActor(root):GetAimAngle(true) + 0.35)

				if TimerMan.DeltaTimeSecs < 0.016 then
					ToActor(root):GetController():SetState(Controller.WEAPON_DROP, true)
					ToActor(root):SetAlarmPoint(self.Pos)
				end
			end

			--end KILLING HIT

			--KNOCKBACK LIMBS
			if
				(hitMO.ClassName == "Attachable")
				and hitMO.Mass < 45
				and ((string.find(hitMO.PresetName, "Arm") ~= nil) or (string.find(hitMO.PresetName, "Leg") ~= nil))
			then
				hitMO:AddAbsForce(
					(checkVect / velFactor)
						* ((self.Mass * 2.35 * (0.005 / TimerMan.DeltaTimeSecs)) + (hitMO.Mass * 0.1)),
					Vector(0, 0)
				)
			end
		else
			self.Mass = 0.14
			self.Sharpness = 1
		end
	end
end
