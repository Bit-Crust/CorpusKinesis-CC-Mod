function Create(self)
	local sfx = CreateMOSRotating("Tokiomi SFX Blip", "CorpusKinesis.rte");
	sfx.Pos = self.Pos;
	sfx:GibThis();
	MovableMan:AddParticle(sfx);
end
