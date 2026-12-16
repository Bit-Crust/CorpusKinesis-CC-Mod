-- This script serves as an example of a custom faction file for Void Wanderers!

-- Unique Faction ID
local factionid = "Stick"

CF_Factions[#CF_Factions + 1] = factionid

-- Faction name
CF_FactionNames[factionid] = "Stick"
-- Faction description
CF_FactionDescriptions[factionid] = "Behold, the Hallowed Stick of Halloween."
-- Set true if faction is selectable by player or AI
CF_FactionPlayable[factionid] = false

-- Modules needed for this faction
CF_RequiredModules[factionid] = { "Base.rte", "Stick.rte" }

-- Prefered brain inventory items. Brain gets the best available items of the classes specified in list for free.
-- Default - {CF_WeaponTypes.DIGGER, CF_WeaponTypes.RIFLE}
CF_PreferedBrainInventory[factionid] = { CF_WeaponTypes.HEAVY, CF_WeaponTypes.RIFLE }

-- Define brain unit
CF_Brains[factionid] = "Brain Robot"
CF_BrainModules[factionid] = "Base.rte"
CF_BrainClasses[factionid] = "AHuman"
CF_BrainPrices[factionid] = 500

-- Define dropship
CF_Crafts[factionid] = "Dropship MK1"
CF_CraftModules[factionid] = "Base.rte"
CF_CraftClasses[factionid] = "ACDropShip"
CF_CraftPrices[factionid] = 500

-- Define buyable actors available for purchase or unlocks
CF_ActNames[factionid] = {}
CF_ActPresets[factionid] = {}
CF_ActModules[factionid] = {}
CF_ActPrices[factionid] = {}
CF_ActDescriptions[factionid] = {}
CF_ActUnlockData[factionid] = {}
CF_ActClasses[factionid] = {}
CF_ActTypes[factionid] = {} -- AI will select different weapons based on this value
CF_ActPowers[factionid] = {} -- AI will select weapons based on this value 1 - weakest, 10 - toughest, 0 - never use
CF_ActOffsets[factionid] = {}

-- Available values ORGANIC, SYNTHETIC: both are automatically mildly disliked by each other at the start of the game
CF_FactionNatures[factionid] = CF_FactionTypes.ORGANIC

-- Available actor types
-- LIGHT, HEAVY, ARMOR, TURRET

local i = 0

-- Define buyable items available for purchase or unlocks

CF_ItmNames[factionid] = {}
CF_ItmPresets[factionid] = {}
CF_ItmModules[factionid] = {}
CF_ItmPrices[factionid] = {}
CF_ItmDescriptions[factionid] = {}
CF_ItmUnlockData[factionid] = {}
CF_ItmClasses[factionid] = {}
CF_ItmTypes[factionid] = {}
CF_ItmPowers[factionid] = {} -- AI will select weapons based on this value 1 - weakest, 10 toughest, 0 never use

-- Available weapon types
-- PISTOL, RIFLE, SHOTGUN, SNIPER, HEAVY, SHIELD, DIGGER, GRENADE, TOOL

local i = 0

-- Base actors and items (automatic stuff, no need to change these unless you want to)

local baseActors = {}
baseActors[#baseActors + 1] = { presetName = "Medic Drone", class = "ACrab", unlockData = 1000, actorPowers = 0 }

local baseItems = {}
baseItems[#baseItems + 1] = { presetName = "Remote Explosive", class = "TDExplosive", unlockData = 500, itemPowers = 0 }
baseItems[#baseItems + 1] = {
	presetName = "Anti Personnel Mine",
	class = "TDExplosive",
	unlockData = 900,
	itemPowers = 0,
}
baseItems[#baseItems + 1] = {
	presetName = "Light Digger",
	class = "HDFirearm",
	unlockData = 0,
	itemPowers = 1,
	weaponType = CF_WeaponTypes.DIGGER,
}
baseItems[#baseItems + 1] = {
	presetName = "Medium Digger",
	class = "HDFirearm",
	unlockData = 600,
	itemPowers = 3,
	weaponType = CF_WeaponTypes.DIGGER,
}
baseItems[#baseItems + 1] = {
	presetName = "Heavy Digger",
	class = "HDFirearm",
	unlockData = 1200,
	itemPowers = 5,
	weaponType = CF_WeaponTypes.DIGGER,
}
baseItems[#baseItems + 1] = { presetName = "Detonator", class = "HDFirearm", unlockData = 500, itemPowers = 0 }
baseItems[#baseItems + 1] = { presetName = "Grapple Gun", class = "HDFirearm", unlockData = 1100, itemPowers = 0 }
baseItems[#baseItems + 1] = { presetName = "Medikit", class = "HDFirearm", unlockData = 700, itemPowers = 3 }
baseItems[#baseItems + 1] = { presetName = "Disarmer", class = "HDFirearm", unlockData = 900, itemPowers = 0 }
baseItems[#baseItems + 1] = { presetName = "Constructor", class = "HDFirearm", unlockData = 1000, itemPowers = 0 }
if CF_FogOfWar then
	baseItems[#baseItems + 1] = { presetName = "Scanner", class = "HDFirearm", unlockData = 600, itemPowers = 0 }
end
baseItems[#baseItems + 1] = { presetName = "Riot Shield", class = "HeldDevice", unlockData = 500, itemPowers = 1 }
-- Add said actors and items
for j = 1, #baseActors do
	local actor
	i = #CF_ActNames[factionid] + 1
	if baseActors[j].class == "ACrab" then
		actor = CreateACrab(baseActors[j].presetName, "Base.rte")
		CF_ActTypes[factionid][i] = CF_ActorTypes.ARMOR
		CF_ActOffsets[factionid][i] = Vector(0, 12)
	elseif baseActors[j].class == "AHuman" then
		actor = CreateAHuman(baseActors[j].presetName, "Base.rte")
		CF_ActTypes[factionid][i] = CF_ActorTypes.LIGHT
	end
	if actor then
		CF_ActNames[factionid][i] = actor.PresetName
		CF_ActPresets[factionid][i] = actor.PresetName
		CF_ActModules[factionid][i] = "Base.rte"
		CF_ActPrices[factionid][i] = actor:GetGoldValue(0, 1, 1)
		CF_ActDescriptions[factionid][i] = actor.Description

		CF_ActUnlockData[factionid][i] = baseActors[j].unlockData
		CF_ActPowers[factionid][i] = baseActors[j].actorPowers
		CF_ActClasses[factionid][i] = actor.ClassName
		DeleteEntity(actor)
	end
end
for j = 1, #baseItems do
	local item
	i = #CF_ItmNames[factionid] + 1
	if baseItems[j].class == "TDExplosive" then
		item = CreateTDExplosive(baseItems[j].presetName, "Base.rte")
		CF_ItmTypes[factionid][i] = baseItems[j].weaponType and baseItems[j].weaponType or CF_WeaponTypes.GRENADE
	elseif baseItems[j].class == "HDFirearm" then
		item = CreateHDFirearm(baseItems[j].presetName, "Base.rte")
		CF_ItmTypes[factionid][i] = baseItems[j].weaponType and baseItems[j].weaponType or CF_WeaponTypes.TOOL
	elseif baseItems[j].class == "HeldDevice" then
		item = CreateHeldDevice(baseItems[j].presetName, "Base.rte")
		CF_ItmTypes[factionid][i] = baseItems[j].weaponType and baseItems[j].weaponType or CF_WeaponTypes.SHIELD
	end
	if item then
		CF_ItmNames[factionid][i] = item.PresetName
		CF_ItmPresets[factionid][i] = item.PresetName
		CF_ItmModules[factionid][i] = "Base.rte"
		CF_ItmPrices[factionid][i] = item:GetGoldValue(0, 1, 1)
		CF_ItmDescriptions[factionid][i] = item.Description
		CF_ItmClasses[factionid][i] = item.ClassName

		CF_ItmUnlockData[factionid][i] = baseItems[j].unlockData
		CF_ItmPowers[factionid][i] = baseItems[j].itemPowers
		DeleteEntity(item)
	end
end

-- Faction items

i = #CF_ItmNames[factionid] + 1
CF_ItmNames[factionid][i] = "Stick"
CF_ItmPresets[factionid][i] = "Stick"
CF_ItmModules[factionid][i] = "Stick.rte"
CF_ItmPrices[factionid][i] = 10000
CF_ItmDescriptions[factionid][i] = "Behold, the Hallowed Stick of Halloween."
CF_ItmUnlockData[factionid][i] = 0
CF_ItmTypes[factionid][i] = CF_WeaponTypes.HEAVY
CF_ItmPowers[factionid][i] = 10
