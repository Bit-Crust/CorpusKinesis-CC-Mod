function Create(self)
	self.mapwrapx = SceneMan.SceneWrapsX
	self.switchtimer = Timer()
	self.fueltimer = Timer()
	self.didswitch = false
	self.releasedfire = false
	self.parentplayer = 0
	self.currentfuel = 0

	self.switchtime = 230
	self.switchondestroy = true
	self.missilefuel = 1000
	self.smarthome = true
	self.turnsharpness = 0.75

	self.halfPi = math.pi * 0.5

	self.explodeTimer = Timer()

	local curdist = 10
	for i = 1, MovableMan:GetMOIDCount() - 1 do
		local gun = MovableMan:GetMOFromID(i)
		if
			gun
			and gun.PresetName == "Dantes Stick"
			and gun.ClassName == "HDFirearm"
			and SceneMan:ShortestDistance(self.Pos, ToHDFirearm(gun).MuzzlePos, self.mapwrapx).Magnitude < curdist
		then
			self.actor = MovableMan:GetMOFromID(gun.RootID)
			if MovableMan:IsActor(self.actor) then
				self.parent = ToActor(self.actor)
				self.parentgun = ToHDFirearm(gun)
				self.currentfuel = self.missilefuel
				self.Vel = self.parent.Vel + Vector(15, 0):RadRotate(self.parent:GetAimAngle(true))
				self.RotAngle = self.parent:GetAimAngle(true) - (self.HFlipped and math.pi or 0)
			end
		end
	end
end

function Update(self)
	if MovableMan:IsActor(self.parent) and self.parent:HasObject("Dantes Stick") then
		if self.fueltimer:IsPastSimMS(100) then
			self.fueltimer:Reset()
			self.currentfuel = self.currentfuel - 1
		end

		if self.currentfuel <= 0 then
			self:GibThis()
		end

		if self.didswitch == false then
			if self.switchtimer.ElapsedSimTimeMS < self.switchtime then
				if self.parent:GetController():IsState(Controller.WEAPON_FIRE) == false then
					self.releasedfire = true
				end
			end

			if
				self.switchtimer.ElapsedSimTimeMS >= self.switchtime
				and self.releasedfire == false
				and self.parent:GetController():IsState(Controller.WEAPON_FIRE) == true
				and self.parent:IsPlayerControlled() == true
			then
				self:EnableEmission(true)

				self.controller = CreateACrab("Dantes Stick Remote Control", "CorpusKinesis.rte")
				self.controller.Team = self.parent.Team
				self.controller.Pos = self.Pos
				self.controller.HFlipped = self.parent.HFlipped
				self.controller:SetAimAngle(self.parent:GetAimAngle(false))
				MovableMan:AddActor(self.controller)

				self.parentplayer = self.parent:GetController().Player
				ActivityMan:GetActivity():SwitchToActor(self.controller, self.parentplayer, self.parent.Team)

				self.didswitch = true
				self.switchtimer:Reset()
			elseif self.switchtimer.ElapsedSimTimeMS >= self.switchtime and self.didswitch == false then
				self:EnableEmission(true)

				if MovableMan:IsActor(self.target) then
					if self.smarthome == true then
						local targetPosition = self.target.Pos

						if self.target.Vel.Magnitude > 5 then
							local time = SceneMan:ShortestDistance(self.Pos, self.target.Pos, self.mapwrapx).Magnitude
								/ self.Vel.Magnitude

							local endPoint = Vector(self.target.Vel.Magnitude * time, 0):RadRotate(
								self.target.Vel.AbsRadAngle
							)
							local distance = endPoint.Magnitude
							local dotSpacing = 5
							local dots = distance / dotSpacing

							for i = 1, dots do
								local checkPos = self.target.Pos
									+ Vector(endPoint.X, endPoint.Y):SetMagnitude((i / dots) * distance)
								if SceneMan.SceneWrapsX == true then
									if checkPos.X > SceneMan.SceneWidth then
										checkPos = Vector(checkPos.X - SceneMan.SceneWidth, checkPos.Y)
									elseif checkPos.X < 0 then
										checkPos = Vector(SceneMan.SceneWidth + checkPos.X, checkPos.Y)
									end
								end
								local terrCheck = SceneMan:GetTerrMatter(checkPos.X, checkPos.Y)
								if terrCheck == 0 then
									targetPosition = checkPos
								else
									break
								end
							end
						end

						local aimVector = SceneMan:ShortestDistance(self.Pos, targetPosition, self.mapwrapx)
						local angleCheck = ((aimVector.AbsRadAngle - self.Vel.AbsRadAngle) * self.turnsharpness)
						if math.abs(angleCheck) > self.halfPi then
							self.RotAngle = self.Vel.AbsRadAngle + (self.halfPi * -1) - (self.HFlipped and math.pi or 0)
						else
							self.RotAngle = aimVector.AbsRadAngle + angleCheck - (self.HFlipped and math.pi or 0)
						end
					else
						local aimVector = SceneMan:ShortestDistance(self.Pos, self.target.Pos, self.mapwrapx)
						self.RotAngle = aimVector.AbsRadAngle - (self.HFlipped and math.pi or 0)
					end
				end
			end
		elseif self.didswitch == true then
			if MovableMan:IsActor(self.controller) and MovableMan:IsActor(self.parent) then
				if self.controller:IsPlayerControlled() == true then
					self.controller.Health = self.currentfuel
					self.controller.Pos = self.Pos
					self.RotAngle = self.controller:GetAimAngle(true) - (self.HFlipped and math.pi or 0)

					if self.switchtimer:IsPastSimMS(500) == true then
						if self.controller:GetController():IsState(Controller.WEAPON_FIRE) == false then
							self.releasedfire = true
						end
					end

					if
						self.controller:GetController():IsState(Controller.WEAPON_FIRE)
						and self.releasedfire == true
					then
						if self.switchondestroy == true then
							ActivityMan:GetActivity():SwitchToActor(self.parent, self.parentplayer, self.parent.Team)
						end
						self:GibThis()
						self.controller.ToDelete = true
					end

					if self.controller:GetController():IsState(Controller.BODY_CROUCH) then
						self.didswitch = false
						ActivityMan:GetActivity():SwitchToActor(self.parent, self.parentplayer, self.parent.Team)
						self.controller.ToDelete = true
					end
				else
					self.didswitch = false
					self.controller.ToDelete = true
				end
			else
				self:GibThis()
			end
		end
	else
		self:GibThis()
	end
	if self.explodeTimer:IsPastSimMS(600000) then
		self:GibThis()
	end
end

function Destroy(self)
	if MovableMan:IsActor(self.controller) and MovableMan:IsActor(self.parent) then
		if MovableMan:IsActor(self.parent) and self.switchondestroy == true then
			ActivityMan:GetActivity():SwitchToActor(self.parent, self.parentplayer, self.parent.Team)
		end
		self.controller.ToDelete = true
	end
end
