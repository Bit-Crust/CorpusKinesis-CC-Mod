function HybridGrenadeDefault(actor)
	local grenade = ToAHuman(actor).EquippedItem
	if grenade ~= nil then
		local grenade = ToTDExplosive(grenade)
		if grenade then
			grenade.Sharpness = 0
			--grenade.Payload = CreateMOSRotating("Hybrid Grenade Payload Default", "Untitled.rte")
		end
	end
end

function HybridGrenadeGas(actor)
	local grenade = ToAHuman(actor).EquippedItem
	if grenade ~= nil then
		local grenade = ToTDExplosive(grenade)
		if grenade then
			grenade.Sharpness = 1
			--grenade.Payload = CreateAEmitter("Hybrid Grenade Payload Gas", "Untitled.rte")
		end
	end
end

function HybridGrenadeEMP(actor)
	local grenade = ToAHuman(actor).EquippedItem
	if grenade ~= nil then
		local grenade = ToTDExplosive(grenade)
		if grenade then
			grenade.Sharpness = 2
			--grenade.Payload = CreateMOSRotating("Hybrid Grenade Payload EMP", "Untitled.rte")
		end
	end
end
