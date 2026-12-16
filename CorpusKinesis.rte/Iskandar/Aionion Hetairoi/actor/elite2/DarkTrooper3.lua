dofile("Base.rte/Constants.lua")
require("AI/NativeHumanAI") --dofile("Base.rte/AI/NativeHumanAI.lua")

function Create(self)
	self.AI = NativeHumanAI:Create(self)
	self.Head.Scale = 0.8
end

function Update(self)
	--HEAD MANAGEMENT
	if self.Head then
		if not self:IsDead() then
			self.Frame = math.random(1, 2)
			self.Head.Frame = math.random(1, 2)
		else
			self.Frame = 0
			self.Head.Frame = 0
		end
	else
		self.Frame = 0
	end

	if self.Jetpack and self.Jetpack:IsEmitting() then
		if self.FGLeg and self.FGFoot then
			local strikePoint = Vector(0, -1)
			local jetVect = Vector(0, -75):RadRotate(self.Jetpack.RotAngle)
			self.FGFoot:AddImpulseForce(jetVect, strikePoint)

			local jetfx = CreateAEmitter("Darktrooper Foot Booster")
			jetfx.Pos = self.FGFoot.Pos
			jetfx.RotAngle = self.Jetpack.RotAngle
			jetfx.Vel = Vector(0, 0)
			jetfx.Frame = math.random(0, jetfx.FrameCount - 1)
			jetfx.Scale = 0.6
			MovableMan:AddParticle(jetfx)
		end

		if self.BGLeg and self.BGFoot then
			local strikePoint = Vector(0, -1)
			local jetVect = Vector(0, -75):RadRotate(self.Jetpack.RotAngle)
			self.BGFoot:AddImpulseForce(jetVect, strikePoint)

			local jetfx = CreateAEmitter("Darktrooper Foot Booster")
			jetfx.Pos = self.BGFoot.Pos
			jetfx.RotAngle = self.Jetpack.RotAngle
			jetfx.Vel = Vector(0, 0)
			jetfx.Frame = math.random(0, jetfx.FrameCount - 1)
			jetfx.Scale = 0.6
			MovableMan:AddParticle(jetfx)
		end
	end
end

function UpdateAI(self)
	self.AI:Update(self)
end
