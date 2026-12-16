dofile("Base.rte/Constants.lua")
require("AI/NativeHumanAI") --dofile("Base.rte/AI/NativeHumanAI.lua")

function Create(self)
	self.mapwrapx = SceneMan.SceneWrapsX

	self.garbTimer = Timer()

	self.DashTapTimer = Timer()
	self.Alternate = true

	self.AI = NativeHumanAI:Create(self)

	--ESTABLISH CAPE
	self.apx = {}
	self.apy = {}

	self.lastX = {}
	self.lastY = {}

	self.usefriction = 0.96

	local px = self.Pos.X
	local py = self.Pos.Y
	for i = 0, 11 do
		self.apx[i] = px
		self.apy[i] = py
		self.lastX[i] = px
		self.lastY[i] = py
	end
	--slots 0 and 11 are ANCHOR POINTS

	--CREATE FUNCTIONS
	function lengthdir_x(dist, ang)
		return dist * math.cos(-ang)
	end

	function self.drawcape()
		local drawverts = {}
		for i = 0, 9 do
			drawverts[i] = Vector(self.apx[i + 1] - self.apx[0], self.apy[i + 1] - self.apy[0])
		end
		drawverts[10] = Vector(0, 0)
		local startpos = Vector(self.apx[0], self.apy[0])
		PrimitiveMan:DrawPolygonFillPrimitive(startpos, 21, drawverts)
	end
end

function Update(self)
	--HANDLE CAPE
	local i = 11
	--HANDLE ALL CAPE JOINTS
	while i > -1 do
		if i == 0 or i == 11 or (i == 2 and self.FGLeg) or (i == 9 and self.BGLeg) then
			if i == 0 or i == 11 then
				local usenum = math.max(i, 5)
				local usepos = self.Pos + Vector((-9 + usenum) * self.FlipFactor, 5):RadRotate(self.RotAngle)
				self.apx[i] = usepos.X
				self.apy[i] = usepos.Y
				--self.lastX[i] = usepos.X
				--self.lastY[i] = usepos.Y
			end
			if i == 2 then
				local usenum = math.max(i, 5)
				local usepos = self.FGLeg.Pos
				if self.HFlipped then
					usepos = self.BGLeg.Pos
				end
				self.apx[i] = usepos.X - 3
				self.apy[i] = usepos.Y
				--self.lastX[i] = usepos.X
				--self.lastY[i] = usepos.Y
			end
			if i == 9 then
				local usenum = math.max(i, 5)
				local usepos = self.BGLeg.Pos
				if self.HFlipped then
					usepos = self.FGLeg.Pos
				end
				self.apx[i] = usepos.X + 3
				self.apy[i] = usepos.Y
				--self.lastX[i] = usepos.X
				--self.lastY[i] = usepos.Y
			end
		else
			--CALCULATE BASIC PHYSICS
			local accX = 0
			local accY = 0.05

			local velX = self.apx[i] - self.lastX[i]
			local velY = self.apy[i] - self.lastY[i]

			local nextX = self.apx[i] + (velX + accX) * self.usefriction
			local nextY = self.apy[i] + (velY + accY) * self.usefriction

			self.lastX[i] = self.apx[i]
			self.lastY[i] = self.apy[i]

			self.apx[i] = nextX
			self.apy[i] = nextY
		end

		local j = 0

		while j < 2 do
			if i < 11 then
				local cablelength = 4

				if i == 5 then
					cablelength = 15
				end

				--FROM i+1
				-- calculate the distance
				local diffX = self.apx[i + 1] - self.apx[i]
				local diffY = self.apy[i + 1] - self.apy[i]
				local d = math.sqrt(math.abs((diffX * diffX) + (diffY * diffY)))
				local dmin = math.max(d, 0.000001)

				-- difference scalar
				local difference = (cablelength - d) / dmin

				-- translation for each PointMass. They'll be pushed 1/2 the required distance to match their resting distances.
				local usespring = 0.4 --0.05 + cablespring * 2

				local translateX = diffX * usespring * difference * self.usefriction
				local translateY = diffY * usespring * difference * self.usefriction

				self.apx[i + 1] = self.apx[i + 1] + translateX
				self.apy[i + 1] = self.apy[i + 1] + translateY
				self.apx[i + 1] = self.apx[i + 1] - translateX
				self.apy[i + 1] = self.apy[i + 1] - translateY

				--TO i+1
				-- calculate the distance
				local diffX = self.apx[i] - self.apx[i + 1]
				local diffY = self.apy[i] - self.apy[i + 1]
				local d = math.sqrt(math.abs((diffX * diffX) + (diffY * diffY)))
				local dmin = math.max(d, 0.000001)

				-- difference scalar
				local difference = (cablelength - d) / dmin
				local usespring = 0.45 --0.05 + cablespring * 2

				local translateX = diffX * usespring * difference * self.usefriction
				local translateY = diffY * usespring * difference * self.usefriction

				local nextX = self.apx[i] + translateX
				local nextY = self.apy[i] + translateY
				self.apx[i] = nextX
				self.apy[i] = nextY

				local nextX = self.apx[i + 1] - translateX
				local nextY = self.apy[i + 1] - translateY
				self.apx[i + 1] = nextX
				self.apy[i + 1] = nextY
			end
			j = j + 1
		end
		i = i - 1
	end

	--DRAW CAPE
	self.drawcape()

	local health = self.Health

	if health > 0 then
		self:ClearForces()
		if self.Head then
			if self.Head then
				self.Head:ClearForces()
			end
		end
		if self.FGArm then
			if self.FGArm then
				self.FGArm:ClearForces()
			end
		end
		if self.BGArm then
			if self.BGArm then
				self.BGArm:ClearForces()
			end
		end
		if self.FGLeg then
			if self.FGLeg then
				self.FGLeg:ClearForces()
			end
		end
		if self.BGLeg then
			if self.BGLeg then
				self.BGLeg:ClearForces()
			end
		end
		if self.RotAngle < 1.05 then
			self.AngularVel = self.AngularVel * 0.95
		end
		if self.RotAngle > -1.05 then
			self.AngularVel = self.AngularVel * 0.95
		end

		if self.RotAngle > 1.05 then
			self.AngularVel = self.AngularVel * 1.02
		end
		if self.RotAngle < -1.05 then
			self.AngularVel = self.AngularVel * 1.02
		end

		local terrcheck = Vector(0, 0)
		local ray = SceneMan:CastStrengthRay(self.Pos, Vector(0, 5), 0, terrcheck, 1, 0, true)
		if ray == true then
			self.Vel.X = self.Vel.X * 0.97
		else
		end

		local terrcheck = Vector(0, 0)
		local ray = SceneMan:CastStrengthRay(self.Pos, Vector(0, 5), 0, terrcheck, 1, 0, true)
		if ray == true then
			local landonfeet = 6
			self.Vel.Y = self.Vel.Y - landonfeet
		else
		end

		self:MoveOutOfTerrain(-20)

		if self.FGLeg then
			local terrcheck = Vector(0, 0)
			local ray = SceneMan:CastStrengthRay(self.FGLeg.Pos, Vector(0, 25), 0, terrcheck, 1, 0, true)
			if ray == true then
				local ownCont = self:GetController()
				if ownCont:IsState(Controller.PRESS_RIGHT) then
					if self.DashTapTimer:IsPastSimMS(250) then
						self.DashTapTimer:Reset()
					else
						self.RotAngle = -0.01
						self.Vel.Y = self.Vel.Y - 3
						self.Vel.X = lengthdir_x(14, 0)

						self:ClearForces()
						if self.Head then
							if self.Head then
								self.Head:ClearForces()
							end
						end
						if self.FGArm then
							if self.FGArm then
								self.FGArm:ClearForces()
							end
						end
						if self.BGArm then
							if self.BGArm then
								self.BGArm:ClearForces()
							end
						end
						if self.FGLeg then
							if self.FGLeg then
								self.FGLeg:ClearForces()
							end
						end
						if self.BGLeg then
							if self.BGLeg then
								self.BGLeg:ClearForces()
							end
						end
					end
				end

				local ownCont = self:GetController()
				if ownCont:IsState(Controller.PRESS_LEFT) then
					if self.DashTapTimer:IsPastSimMS(250) then
						self.DashTapTimer:Reset()
					else
						self.RotAngle = 0.01
						self.Vel.Y = self.Vel.Y - 3
						self.Vel.X = lengthdir_x(-14, 0)

						self:ClearForces()
						if self.Head then
							if self.Head then
								self.Head:ClearForces()
							end
						end
						if self.FGArm then
							if self.FGArm then
								self.FGArm:ClearForces()
							end
						end
						if self.BGArm then
							if self.BGArm then
								self.BGArm:ClearForces()
							end
						end
						if self.FGLeg then
							if self.FGLeg then
								self.FGLeg:ClearForces()
							end
						end
						if self.BGLeg then
							if self.BGLeg then
								self.BGLeg:ClearForces()
							end
						end
					end
				end
			end
		end

		if self.garbTimer:IsPastSimMS(1000 - (100 - health) * 3) then
			self.garbTimer:Reset()
			if health < 100 then
				self.Health = health + 1
			end
		end
	end
end

function UpdateAI(self)
	self.AI:Update(self)
end
