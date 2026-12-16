function Create(self) end

function Update(self)
	local rand2 = math.random(2, 3)
	FrameMan:DrawCirclePrimitive(self.Pos, rand2, 94)
end
