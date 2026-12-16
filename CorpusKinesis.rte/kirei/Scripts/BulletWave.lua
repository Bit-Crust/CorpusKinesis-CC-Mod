function Create(self) end

function Update(self)
	local bulletdodge = CreateMOPixel("Kotomine Bullet Wave", "CorpusKinesis.rte")
	bulletdodge.Pos = self.Pos
	bulletdodge.Vel = self.Vel * 0.5
	MovableMan:AddParticle(bulletdodge)
end
