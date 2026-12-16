function Create(self)
	self.mapwrapx = SceneMan.SceneWrapsX
	self.switchTimer = Timer()
	self.climbtimer = Timer()
	self.actionmode = 0
	self.clingpos = Vector(0, 0)
	self.parentaimangle = 0
	self.parentflipped = false
	self.makehitsound = false

	local curdist = 30
	for i = 1, MovableMan:GetMOIDCount() - 1 do
		gun = MovableMan:GetMOFromID(i)
		if
			gun.PresetName == "OnLine Breacher Charge Detonator"
			and gun.ClassName == "HDFirearm"
			and (gun.Pos - self.Pos).Magnitude < curdist
		then
			actor = MovableMan:GetMOFromID(gun.RootID)
			if MovableMan:IsActor(actor) then
				self.parent = ToActor(actor)
				self.parentgun = ToHDFirearm(gun)
				--      for i = 1, 6 do
				--	local hitpar = CreateMOPixel("Particle Climbing Axe Spike","Climbing Axe.rte");
				--	hitpar.Pos = self.parentgun.Pos;
				--	hitpar.Vel = (Vector(100,0):RadRotate(self.parent:GetAimAngle(true))):DegRotate((math.random(-100,100)/100)*45);
				--	hitpar:SetWhichMOToNotHit(self.parent,-1);
				--	MovableMan:AddParticle(hitpar);
				--	local hitpar = nil;
				--      end
				print("BB-1 detonator function started!")
				--Make sure the green C-4 list exists.
				if bombListBB1 ~= nil then
					--Go through the list of green C-4
					print("BB-1 search started!")
					for i = 1, #bombListBB1 do
						--Make sure the C-4 still exists, it may have been destroyed.
						if MovableMan:IsParticle(bombListBB1[i]) then
							print("BB-1 bomb detonated!")
							--Detonate the C-4!
							bombListBB1[i]:GibThis()
						end
					end
				end
				--Empty/create the green C-4 list.
				bombListBB1 = {}
				self.parentgun.ToDelete = true
				self.parentgun.LifeTime = 0
				local Detonator = self.parent:AddInventoryItem(CreateHDFirearm("OnLine Breacher Charge", "OnLine.rte"))
			end
		end
	end
	if self.parentgun == nil then
		self.ToDelete = true
		self.LifeTime = 0
	end
end

function Update(self)
	self.ToDelete = false
	self.ToSettle = false
	if MovableMan:IsActor(self.parent) then
		if self.switchTimer:IsPastSimMS(10) then
			self.parent:GetController():SetState(Controller.WEAPON_CHANGE_PREV, true)
			self.ToDelete = true
			self.LifeTime = 0
		end
	end
end
