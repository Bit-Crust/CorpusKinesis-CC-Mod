function Create(self)
	local sfx = CreateMOSRotating("CorpusKinesis.rte/Thuban SFX Blip")
	sfx.Pos = self.Pos
	sfx:GibThis()
	MovableMan:AddParticle(sfx)
end
