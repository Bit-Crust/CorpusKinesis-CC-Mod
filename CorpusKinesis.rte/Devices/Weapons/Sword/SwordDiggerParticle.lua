function Create(self) end

function Update(self)
	if self.ToDelete then
		self.ToDelete = true

		for i = 1, math.ceil(RangeRand(1, 3)) do
			Effect = CreateMOPixel("Knight Digger Glow Short", "Heroes.rte")
			if Effect then
				Effect.Vel = Vector(0, 0)
				Effect.Pos = self.Pos
				MovableMan:AddParticle(Effect)
			end
		end
	end
end
