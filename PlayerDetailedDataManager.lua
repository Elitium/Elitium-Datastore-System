local PlayerDetailedDataManager = {}
PlayerDetailedDataManager.__index = PlayerDetailedDataManager

-- Default values for player data (easily extendable)
local DEFAULT_DATA = {
    TotalKills = 0,
    TotalDeaths = 0,
    -- Add more default values here as needed
    TotalAssists = 0,
    KDRatio = 0,
    PlayTime = 0,
    GamesPlayed = 0,
    Wins = 0,
    Losses = 0
}

-- Data types for validation (optional but recommended)
local DATA_TYPES = {
    TotalKills = "number",
    TotalDeaths = "number",
    TotalAssists = "number",
    KDRatio = "number",
    PlayTime = "number",
    GamesPlayed = "number",
    Wins = "number",
    Losses = "number"
}

function PlayerDetailedDataManager.new()
    local self = setmetatable({}, PlayerDetailedDataManager)
    self.playersData = {}
    return self
end

-- Initialize player data with default values
function PlayerDetailedDataManager:InitializePlayer(player)
    if not player then return end
    
    local playerId = tostring(player.UserId)
    if not self.playersData[playerId] then
        self.playersData[playerId] = self:LoadPlayerData(playerId) or self:CreateDefaultData()
    end
end

-- Create default data structure
function PlayerDetailedDataManager:CreateDefaultData()
    local defaultData = {}
    for key, value in pairs(DEFAULT_DATA) do
        defaultData[key] = value
    end
    return defaultData
end

-- Get player data
function PlayerDetailedDataManager:GetPlayerData(player)
    local playerId = tostring(player.UserId)
    return self.playersData[playerId]
end

-- Update player data
function PlayerDetailedDataManager:UpdatePlayerData(player, key, value)
    local playerData = self:GetPlayerData(player)
    if playerData and DEFAULT_DATA[key] ~= nil then
        -- Type validation (optional)
        if DATA_TYPES[key] and type(value) ~= DATA_TYPES[key] then
            warn(string.format("Invalid type for %s. Expected %s, got %s", 
                 key, DATA_TYPES[key], type(value)))
            return false
        end
        
        playerData[key] = value
        self:SavePlayerData(player)
        return true
    end
    return false
end

-- Increment player data (useful for kills, deaths, etc.)
function PlayerDetailedDataManager:IncrementPlayerData(player, key, amount)
    amount = amount or 1
    local playerData = self:GetPlayerData(player)
    if playerData and DEFAULT_DATA[key] ~= nil then
        playerData[key] = (playerData[key] or 0) + amount
        self:SavePlayerData(player)
        return true
    end
    return false
end

-- Calculate derived statistics
function PlayerDetailedDataManager:CalculateKDRatio(player)
    local playerData = self:GetPlayerData(player)
    if playerData then
        if playerData.TotalDeaths > 0 then
            playerData.KDRatio = playerData.TotalKills / playerData.TotalDeaths
        else
            playerData.KDRatio = playerData.TotalKills
        end
        self:SavePlayerData(player)
    end
end

-- Save player data
function PlayerDetailedDataManager:SavePlayerData(player)
    local playerId = tostring(player.UserId)
    local playerData = self:GetPlayerData(player)
    
    if playerData then
        local success, message = pcall(function()
            local dataStore = game:GetService("DataStoreService"):GetDataStore("PlayerDetailedData")
            dataStore:SetAsync(playerId, playerData)
        end)
        
        if not success then
            warn("Failed to save player data: " .. message)
        end
    end
end

-- Load player data
function PlayerDetailedDataManager:LoadPlayerData(playerId)
    local success, data = pcall(function()
        local dataStore = game:GetService("DataStoreService"):GetDataStore("PlayerDetailedData")
        return dataStore:GetAsync(playerId)
    end)
    
    if success and data then
        -- Merge with default data to ensure all fields exist
        return self:MergeWithDefault(data)
    end
    
    return nil
end

-- Merge loaded data with default values
function PlayerDetailedDataManager:MergeWithDefault(loadedData)
    local mergedData = self:CreateDefaultData()
    
    for key, value in pairs(loadedData or {}) do
        if mergedData[key] ~= nil then
            mergedData[key] = value
        end
    end
    
    return mergedData
end

-- Player joined handler
function PlayerDetailedDataManager:OnPlayerJoined(player)
    self:InitializePlayer(player)
    
    -- Example: Set up player removal handler
    player:GetPropertyChangedSignal("Parent"):Connect(function()
        if not player.Parent then
            self:SavePlayerData(player)
        end
    end)
end

-- Initialize the manager
function PlayerDetailedDataManager:Init()
    game.Players.PlayerAdded:Connect(function(player)
        self:OnPlayerJoined(player)
    end)
    
    -- Handle existing players
    for _, player in ipairs(game.Players:GetPlayers()) do
        self:OnPlayerJoined(player)
    end
end

return PlayerDetailedDataManager
