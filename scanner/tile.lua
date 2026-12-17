
local path = GetParentPath(...)
local Scan = require(path.."scan")
local utils = require(path.."utils")

local inheritClass = utils.inheritClass
local boardExists = utils.boardExists
local randomCleanPoint = utils.randomCleanPoint
local randomUniqueBuildingPoint = utils.randomUniqueBuildingPoint
local randomNonUniqueBuildingPoint = utils.randomNonUniqueBuildingPoint
local requireScanMovePlayerPawn = utils.requireScanMovePlayerPawn
local cleanupScanMovePawn = utils.cleanupScanMovePawn
local randomTileWithPeople = utils.randomTileWithPeople
local getCurrentRegion = utils.getCurrentRegion
local scans = {}


local tilePreRequisites = {
	"vital.size_tile",
	"vital.delta_rows",
	"vital.step_rows"
}


scans.acid = inheritClass(Scan, {
	id = "Acid",
	name = "Tile Acid",
	prerequisiteScans = tilePreRequisites,
	access = "RW",
	dataType = "bool",
	condition = boardExists,
	actions = {
		function(self)
			local p = randomCleanPoint()
			local isAcid = math.random(0,1)
			Board:SetAcid(p, isAcid == 1)
			self:searchTile(p, isAcid, "byte")
			self:evaluateResults()
			Board:ClearSpace(p)
		end
	},
})

scans.fireType = inheritClass(Scan, {
	id = "FireType",
	name = "Tile Fire Type",
	prerequisiteScans = tilePreRequisites,
	access = "RW",
	dataType = "byte",
	condition = boardExists,
	actions = {
		function(self)
			local p = randomCleanPoint()
			local isFire = math.random(0,1)
			Board:SetFire(p, isFire == 1)
			self:searchTile(p, isFire)
			self:evaluateResults()
			Board:ClearSpace(p)
		end
	},
})

scans.frozen = inheritClass(Scan, {
	id = "Frozen",
	name = "Tile Frozen",
	prerequisiteScans = tilePreRequisites,
	access = "RW",
	dataType = "bool",
	condition = boardExists,
	cleanup = function(self)
		if self.data then
			if Board then
				Board:ClearSpace(self.data.p)
			end
			self.data = nil
		end
	end,
	actions = {
		function(self)
			local p = randomCleanPoint()
			local isFrozen = math.random(0,1)
			Board:SetTerrain(p, TERRAIN_MOUNTAIN)
			Board:SetFrozen(p, isFrozen == 1)
			self.data = {
				p = p,
				isFrozen = isFrozen
			}
		end,
		function(self)
			self:searchTile(self.data.p, self.data.isFrozen, "byte")
			self:evaluateResults()
			self:cleanup()
		end
	},
})

scans.health = inheritClass(Scan, {
	id = "Health",
	name = "Tile Health",
	prerequisiteScans = tilePreRequisites,
	access = "RW",
	dataType = "int",
	condition = boardExists,
	actions = {
		function(self)
			local p = randomNonUniqueBuildingPoint()
			local health = math.random(1,3)
			Board:SetTerrain(p, TERRAIN_BUILDING)
			Board:SetHealth(p, health, 4)
			self:searchTile(p, health)
			self:evaluateResults()
			Board:SetTerrain(p, TERRAIN_ROAD)
		end
	},
})

scans.highlighted = inheritClass(Scan, {
	id = "Highlighted",
	name = "Tile Highlighted",
	prerequisiteScans = tilePreRequisites,
	access = "R",
	dataType = "bool",
	condition = boardExists,
	cleanup = function(self)
		cleanupScanMovePawn()
		if memedit_scanMove.Caller == self then
			memedit_scanMove:TeardownEvent()
		end
	end,
	actions = {
		function(self)
			local pawn, waitInstruction = requireScanMovePlayerPawn()

			if self.iteration == 1 then
				memedit_scanMove:SetEvents{
					TargetEvent = self.onMoveHighlighted,
					Caller = self,
				}
			end

			if pawn then
				self.instruction = "Hover tiles with the provided ScanPawn's Move skill"
			else
				self.instruction = waitInstruction
			end
		end
	},
	onMoveHighlighted = function(self, pawn, p1, p2)
		for i,p in ipairs(Board) do
			if p == p2 then
				self:searchTile(p, true, "bool")
			else
				self:searchTile(p, false, "bool")
			end
			self:evaluateResults()
		end
	end,
})

scans.item = inheritClass(Scan, {
	id = "Item",
	name = "Tile Item",
	prerequisiteScans = tilePreRequisites,
	access = "W",
	dataType = "string",
	condition = boardExists,
	action = function(self)
		local p = randomCleanPoint()
		local item = "memedit_scanItem"
		Board:SetItem(p, item)
		self:searchTile(p, item)
		self:evaluateResults()
		Board:ClearSpace(p)
	end
})

scans.maxHealth = inheritClass(Scan, {
	id = "MaxHealth",
	name = "Tile Max Health",
	prerequisiteScans = tilePreRequisites,
	access = "RW",
	dataType = "int",
	condition = boardExists,
	actions = {
		function(self)
			local p = randomNonUniqueBuildingPoint()
			local maxHealth = math.random(2,4)
			Board:SetTerrain(p, TERRAIN_BUILDING)
			Board:SetHealth(p, 1, maxHealth)
			self:searchTile(p, maxHealth)
			self:evaluateResults()
			Board:SetTerrain(p, TERRAIN_ROAD)
		end
	},
})

scans.rubbleType = inheritClass(Scan, {
	id = "RubbleType",
	name = "Tile Rubble Type",
	prerequisiteScans = tilePreRequisites,
	access = "RW",
	dataType = "byte",
	condition = boardExists,
	actions = {
		function(self)
			local p = randomNonUniqueBuildingPoint()
			local rubbleType = math.random(0,1)
			if rubbleType == 0 then
				Board:SetTerrain(p, TERRAIN_BUILDING)
				Board:SetTerrain(p, TERRAIN_RUBBLE)
			else
				Board:SetTerrain(p, TERRAIN_MOUNTAIN)
				Board:SetTerrain(p, TERRAIN_RUBBLE)
			end
			self:searchTile(p, rubbleType)
			self:evaluateResults()
			Board:ClearSpace(p)
		end
	},
})

scans.shield = inheritClass(Scan, {
	id = "Shield",
	name = "Tile Shield",
	prerequisiteScans = tilePreRequisites,
	access = "RW",
	dataType = "bool",
	condition = boardExists,
	actions = {
		function(self)
			local p = randomCleanPoint()
			local isShield = math.random(0,1) * 2
			Board:SetTerrain(p, TERRAIN_MOUNTAIN)
			Board:SetShield(p, isShield == 2)
			self:searchTile(p, isShield, "byte")
			self:evaluateResults()
			Board:ClearSpace(p)
		end
	},
})

scans.smoke = inheritClass(Scan, {
	id = "Smoke",
	name = "Tile Smoke",
	prerequisiteScans = tilePreRequisites,
	access = "RW",
	dataType = "bool",
	condition = boardExists,
	actions = {
		function(self)
			local p = randomCleanPoint()
			local isSmoke = math.random(0,1)
			Board:SetSmoke(p, isSmoke == 1, true)
			self:searchTile(p, isSmoke, "byte")
			self:evaluateResults()
			Board:ClearSpace(p)
		end
	},
})

scans.terrain = inheritClass(Scan, {
	id = "Terrain",
	name = "Tile Terrain",
	prerequisiteScans = tilePreRequisites,
	access = "RW",
	dataType = "int",
	condition = boardExists,
	actions = {
		function(self)
			local p = randomCleanPoint()
			local terrain = math.random(0,1) == 1 and TERRAIN_MOUNTAIN or TERRAIN_ICE
			Board:SetTerrain(p, terrain)
			self:searchTile(p, terrain)
			self:evaluateResults()
			Board:ClearSpace(p)
		end
	},
})

scans.terrainIcon = inheritClass(Scan, {
	id = "TerrainIcon",
	name = "Tile Terrain Icon",
	prerequisiteScans = tilePreRequisites,
	access = "RW",
	dataType = "string",
	condition = boardExists,
	actions = {
		function(self)
			local p = randomCleanPoint()
			local terrainIcon = "testIcon"
			Board:SetTerrainIcon(p, terrainIcon)
			self:searchTile(p, terrainIcon)
			self:evaluateResults()
			Board:SetTerrainIcon(p, "")
		end
	},
})

scans.uniqueBuildingName = inheritClass(Scan, {
	id = "UniqueBuildingName",
	name = "Tile Unique Building Name",
	prerequisiteScans = tilePreRequisites,
	access = "RW",
	dataType = "string",
	condition = boardExists,
	actions = {
		function(self)
			local unique = randomUniqueBuildingPoint()
			-- local nonUnique = randomNonUniqueBuildingPoint()
			-- Board:SetTerrain(unique, TERRAIN_BUILDING)
			self:searchTile(unique, "str_bar1")
			-- self:searchTile(nonUnique, "")
			self:evaluateResults()
		end
	},
})

scans.populated = inheritClass(Scan, {
	id = "Populated",
	name = "Tile Building Populated",
	prerequisiteScans = tilePreRequisites,
	access = "RW",
	dataType = "bool",
	condition = boardExists,
	actions = {
		function(self)
			local p = randomCleanPoint()
			Board:SetTerrain(p, TERRAIN_BUILDING)
			local isPopulated = math.random(0, 1)
			Board:SetPopulated(isPopulated == 1, p)
			self:searchTile(p, isPopulated, "byte")
			self:evaluateResults()
			Board:ClearSpace(p)
		end
	},
})

scans.peopleEvacuated = inheritClass(Scan, {
	id = "PeopleEvacuated",
	name = "Tile population evacuated value (people2 for buildings)",
	prerequisiteScans = tilePreRequisites,
	access = "RW",
	dataType = "int",
	instruction = "Enter new mission (press tab, type 'win', press enter, then tab to close)",
	condition = function(self)
		local ret = boardExists()
		if ret ~= true then
			return ret
		-- Wait for player turn to ensure the current region info is updated
		elseif Game:GetTeamTurn() ~= TEAM_PLAYER then
			return false, "Wait for player's turn..."
		end
		return true
	end,
	actions = {
		function(self)
			local tile = randomTileWithPeople()
			if tile then
				-- The tile must be a building for set populated to work
				Board:SetTerrain(tile.loc, TERRAIN_BUILDING)
				-- We can't fully undo after setting populated to false so we need to make
				-- sure we have a fresh tile
				if Board:IsPowered(tile.loc) then
					local people = tile.people1
					
					self:searchTile(tile.loc, 0)
					
					-- Evacuating moves value from people1 to people2 and sets people1 to 0
					Board:SetPopulated(false, tile.loc)
					-- people2 should now hold the people value
					self:searchTile(tile.loc, people)
					
					self:evaluateResults()
				end
			end
		end
	},
})

scans.peoplePopulated = inheritClass(Scan, {
	id = "PeoplePopulated",
	name = "Tile population value (people1 for buildings)",
	prerequisiteScans = tilePreRequisites,
	access = "RW",
	dataType = "int",
	instruction = "Enter new mission (press tab, type 'win', press enter, then tab to close)",
	condition = function(self)
		local ret = boardExists()
		if ret ~= true then
			return ret
		-- Wait for player turn to ensure the current region info is updated
		elseif Game:GetTeamTurn() ~= TEAM_PLAYER then
			return false, "Wait for player's turn..."
		end
		return true
	end,
	actions = {
		function(self)
			local tile = randomTileWithPeople()
			if tile then
				-- The tile must be a building for set populated to work
				Board:SetTerrain(tile.loc, TERRAIN_BUILDING)
				-- We can't fully undo after setting populated to false so we need to make
				-- sure we have a fresh tile
				if Board:IsPowered(tile.loc) then
					self:searchTile(tile.loc, tile.people1)

					-- Evacuating moves value from people1 to people2 and sets people1 to 0
					-- The tile must be a building for set populated to work
					Board:SetTerrain(tile.loc, TERRAIN_BUILDING)
					Board:SetPopulated(false, tile.loc)
					self:searchTile(tile.loc, 0)
					
					self:evaluateResults()
				end
			end
		end
	},
})

return scans
