function Create(self)
	local sfx = CreateMOSRotating("Tokiomi SFX Blip")
	sfx.Pos = self.Pos
	sfx:GibThis()
	MovableMan:AddParticle(sfx)
end
