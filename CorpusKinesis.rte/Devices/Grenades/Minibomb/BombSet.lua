function Create(self)
	self.mapwrapx = SceneMan.SceneWrapsX
	self.switchTimer = Timer()
	self.climbtimer = Timer()
	self.actionmode = 0
	self.PlacePos = Vector(0, 0)
	self.parentaimangle = 0
	self.parentflipped = false
	self.BombMade = false

	local curdist = 30
	for i = 1, MovableMan:GetMOIDCount() - 1 do
		gun = MovableMan:GetMOFromID(i)
		if
			gun.PresetName == "OnLine Breacher Charge"
			and gun.ClassName == "HDFirearm"
			and (gun.Pos - self.Pos).Magnitude < curdist
		then
			actor = MovableMan:GetMOFromID(gun.RootID)
			if MovableMan:IsActor(actor) then
				self.parent = ToActor(actor)
				self.parentgun = ToHDFirearm(gun)
				if
					SceneMan:CastStrengthRay(
						self.parentgun.MuzzlePos + Vector(-10, 0):RadRotate(self.parent:GetAimAngle(true)),
						Vector(30, 0):RadRotate(self.parent:GetAimAngle(true)),
						0,
						self.PlacePos,
						0,
						0,
						self.mapwrapx
					) == true
				then
					local Bomb = CreateMOSRotating("Blast Bomb BB-1 Ready", "OnLine.rte")
					Bomb.Pos = self.PlacePos --self.parentgun.MuzzlePos+Vector(8,0):RadRotate(self.parent:GetAimAngle(true)); -- self.parentgun.Pos+
					Bomb.HFlipped = self.parent.HFlipped
					Bomb.RotAngle = self.parent:GetAimAngle(true)
					Bomb.Sharpness = 255
					if self.parent.HFlipped then
						Bomb.RotAngle = Bomb.RotAngle + 3.14
					end
					MovableMan:AddParticle(Bomb)
					self.parentgun.ToDelete = true
					self.parentgun.LifeTime = 0
					local Detonator = self.parent:AddInventoryItem(
						CreateHDFirearm("OnLine Breacher Charge Detonator", "OnLine.rte")
					)
					self.BombMade = true
				else
					self.objectdetect = SceneMan:CastMORay(
						self.parentgun.MuzzlePos + Vector(-10, 0):RadRotate(self.parent:GetAimAngle(true)),
						Vector(30, 0):RadRotate(self.parent:GetAimAngle(true)),
						self.parent.ID,
						self.parent.Team,
						0,
						false,
						0
					)
					if self.objectdetect ~= 255 then
						self.target = MovableMan:GetMOFromID(self.objectdetect)
						if self.target.GetsHitByMOs then
							SceneMan:CastFindMORay(
								self.parentgun.MuzzlePos + Vector(-10, 0):RadRotate(self.parent:GetAimAngle(true)),
								Vector(30, 0):RadRotate(self.parent:GetAimAngle(true)),
								self.objectdetect,
								self.PlacePos,
								0,
								false,
								0
							)
							local Bomb = CreateMOSRotating("Blast Bomb BB-1 Ready", "OnLine.rte")
							Bomb.Pos = self.PlacePos
							Bomb.HFlipped = self.parent.HFlipped
							Bomb.RotAngle = self.parent:GetAimAngle(true)
							if self.parent.HFlipped then
								Bomb.RotAngle = Bomb.RotAngle + 3.14
							end
							Bomb.Sharpness = self.objectdetect
							MovableMan:AddParticle(Bomb)
							self.parentgun.ToDelete = true
							self.parentgun.LifeTime = 0
							local Detonator = self.parent:AddInventoryItem(
								CreateHDFirearm("OnLine Breacher Charge Detonator", "OnLine.rte")
							)
							self.BombMade = true
						end
					end
				end
			end
		end
	end
	if not self.BombMade then
		self.ToDelete = true
		self.LifeTime = 0
	end
end

function Update(self)
	self.ToDelete = false
	self.ToSettle = false
	if MovableMan:IsActor(self.parent) and self.BombMade then
		if self.switchTimer:IsPastSimMS(10) then
			self.parent:GetController():SetState(Controller.WEAPON_CHANGE_PREV, true)
			self.ToDelete = true
			self.LifeTime = 0
		end
	else
		self.ToDelete = true
	end
end
