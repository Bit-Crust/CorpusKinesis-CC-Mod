function Create(self)
	self.mapwrapx = SceneMan.SceneWrapsX
	--Set the beacon's team
	for actor in MovableMan.Actors do
		if actor.ClassName == "AHuman" then
			if SceneMan:ShortestDistance(self.Pos, actor.Pos, self.mapwrapx).Magnitude < 20 then
				self.Team = actor.Team
			end
		end
	end
	--Set the beacon effect if enemy far from you
	for actor in MovableMan.Actors do
		if (actor.ClassName == "AHuman" or actor.ClassName == "ACrab") and (actor.Team ~= self.Team) then
			if
				SceneMan:ShortestDistance(self.Pos, actor.Pos, self.mapwrapx).Magnitude < 1200
				and SceneMan:ShortestDistance(self.Pos, actor.Pos, self.mapwrapx).Magnitude > 275
			then
				local farglow = CreateMOPixel("Fate Beacon Glow Far", "CorpusKinesis.rte")
				farglow.Pos = actor.Pos
				MovableMan:AddParticle(farglow)
				local farpoint = CreateMOPixel("Fate Beacon Pointer Far", "CorpusKinesis.rte")
				farpoint.Pos = self.Pos
				farpoint.Vel = SceneMan:ShortestDistance(self.Pos, actor.Pos, self.mapwrapx):SetMagnitude(20)
				MovableMan:AddParticle(farpoint)
				local farbeep = CreateMOSRotating("Beacon Sound Far", "Heroes.rte")
				farbeep.Pos = actor.Pos
				MovableMan:AddParticle(farbeep)
				farbeep:GibThis()
			end
		end
	end
	--Set the beacon effect if enemy is close to you
	for actor in MovableMan.Actors do
		if (actor.ClassName == "AHuman" or actor.ClassName == "ACrab") and (actor.Team ~= self.Team) then
			if SceneMan:ShortestDistance(self.Pos, actor.Pos, self.mapwrapx).Magnitude < 275 then
				local nearglow = CreateMOPixel("Fate Beacon Glow Near", "CorpusKinesis.rte")
				nearglow.Pos = actor.Pos
				MovableMan:AddParticle(nearglow)
				local nearpoint = CreateMOPixel("Fate Beacon Pointer Near", "CorpusKinesis.rte")
				nearpoint.Pos = self.Pos
				nearpoint.Vel = SceneMan:ShortestDistance(self.Pos, actor.Pos, self.mapwrapx):SetMagnitude(30)
				MovableMan:AddParticle(nearpoint)
				local nearbeep = CreateMOSRotating("Beacon Sound Near", "Heroes.rte")
				nearbeep.Pos = actor.Pos
				MovableMan:AddParticle(nearbeep)
				nearbeep:GibThis()
			end
		end
	end
	self.ToDelete = false
end
