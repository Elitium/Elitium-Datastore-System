# Player Detailed Data System

A robust, extensible player data management system for Roblox games that handles statistics, persistence, and easy expansion.

## 🌟 Features

- **Easy Extensibility**: Add new player statistics with minimal code changes
- **Automatic Data Persistence**: Built-in DataStore integration with error handling
- **Type Validation**: Optional data type checking for integrity
- **Modular Design**: Clean, maintainable code structure
- **Bulk Operations**: Support for multiple updates and calculations
- **Event Integration**: Ready-to-use event handlers for common game scenarios

## 📁 File Structure

```
ServerScriptService/
└── PlayerDataSystem/
    ├── PlayerDetailedDataManager.lua  # Main data management system
    ├── DataExtensions.lua             # Optional extension utilities
    └── MainLoader.lua                 # System initialization
```

## 🚀 Quick Start

### Installation

1. Create a folder named `PlayerDataSystem` in `ServerScriptService`
2. Add the main manager script:

```lua
-- ServerScriptService/PlayerDataSystem/PlayerDetailedDataManager.lua
-- [Paste the complete script from the implementation]
```

3. Create the initialization script:

```lua
-- ServerScriptService/PlayerDataSystem/MainLoader.lua
local PlayerDetailedDataManager = require(script.Parent.PlayerDetailedDataManager)
local dataManager = PlayerDetailedDataManager.new()
dataManager:Init()
return dataManager
```

4. Initialize in your game:

```lua
-- ServerScriptService/Main.lua
local DataManager = require(game.ServerScriptService.PlayerDataSystem.MainLoader)
```

## 📊 Default Statistics

The system comes pre-configured with these default statistics:

| Statistic | Type | Default | Description |
|-----------|------|---------|-------------|
| `TotalKills` | number | 0 | Total player eliminations |
| `TotalDeaths` | number | 0 | Total player deaths |
| `TotalAssists` | number | 0 | Assistance in eliminations |
| `KDRatio` | number | 0 | Kill/Death ratio (calculated) |
| `PlayTime` | number | 0 | Total play time in seconds |
| `GamesPlayed` | number | 0 | Total games participated |
| `Wins` | number | 0 | Games won |
| `Losses` | number | 0 | Games lost |

## 🛠️ Basic Usage

### Accessing Player Data

```lua
local playerData = DataManager:GetPlayerData(player)
print("Kills:", playerData.TotalKills)
print("Deaths:", playerData.TotalDeaths)
```

### Updating Statistics

```lua
-- Single update
DataManager:UpdatePlayerData(player, "TotalKills", 15)

-- Increment values
DataManager:IncrementPlayerData(player, "TotalKills") -- +1
DataManager:IncrementPlayerData(player, "Coins", 50) -- +50
```

### Saving Data

```lua
-- Automatic on player leave
-- Manual save when needed:
DataManager:SavePlayerData(player)
```

## ➕ Adding New Statistics

### Method 1: Direct Modification (Simplest)

Edit the `DEFAULT_DATA` table in `PlayerDetailedDataManager.lua`:

```lua
local DEFAULT_DATA = {
    TotalKills = 0,
    TotalDeaths = 0,
    -- Add new stats here:
    Headshots = 0,
    Level = 1,
    Experience = 0,
    Coins = 100,
    IsPremium = false
}
```

### Method 2: Using Extension System

```lua
-- In DataExtensions.lua
function AddCombatStats()
    local combatStats = {
        Headshots = 0,
        MeleeKills = 0,
        CriticalHits = 0,
        DamageDealt = 0
    }
    
    for stat, defaultValue in pairs(combatStats) do
        DEFAULT_DATA[stat] = defaultValue
    end
end

-- Initialize extensions
DataExtensions.AddCombatStats()
```

## 🎮 Event Integration Examples

### Combat Events

```lua
-- Handle player kills
local function OnPlayerKilled(killer, victim, isHeadshot)
    if killer then
        DataManager:IncrementPlayerData(killer, "TotalKills")
        if isHeadshot then
            DataManager:IncrementPlayerData(killer, "Headshots")
        end
    end
    
    if victim then
        DataManager:IncrementPlayerData(victim, "TotalDeaths")
    end
end
```

### Game Session Tracking

```lua
-- Track play time
game.Players.PlayerAdded:Connect(function(player)
    local joinTime = os.time()
    
    player:GetPropertyChangedSignal("Parent"):Connect(function()
        if not player.Parent then
            local sessionTime = os.time() - joinTime
            DataManager:IncrementPlayerData(player, "PlayTime", sessionTime)
        end
    end)
end)
```

## 📊 Data Display Examples

### Server-Side Leaderboards

```lua
function GetTopPlayers(stat, limit)
    local topPlayers = {}
    
    for _, player in ipairs(Players:GetPlayers()) do
        local data = DataManager:GetPlayerData(player)
        table.insert(topPlayers, {
            Player = player,
            Value = data[stat],
            Name = player.Name
        })
    end
    
    table.sort(topPlayers, function(a, b) return a.Value > b.Value end)
    return {table.unpack(topPlayers, 1, limit or 5)}
end
```

### Client-Side GUI Updates

```lua
-- Remote function for data requests
local GetPlayerData = ReplicatedStorage:WaitForChild("GetPlayerData")

local function UpdateStatsDisplay()
    local kills = GetPlayerData:InvokeServer("TotalKills")
    local deaths = GetPlayerData:InvokeServer("TotalDeaths")
    local coins = GetPlayerData:InvokeServer("Coins")
    
    -- Update GUI elements
    script.Parent.Kills.Text = "Kills: " .. kills
    script.Parent.Coins.Text = "Coins: " .. coins
end
```

## ⚙️ Configuration

### Data Types Validation

Optional type checking can be added:

```lua
local DATA_TYPES = {
    TotalKills = "number",
    TotalDeaths = "number",
    Coins = "number",
    IsPremium = "boolean",
    FavoriteWeapon = "string"
}
```

### Custom Default Values

Modify the `DEFAULT_DATA` table to set starting values for new players:

```lua
local DEFAULT_DATA = {
    TotalKills = 0,
    Coins = 100, -- Starting currency
    Level = 1,
    InventorySlots = 20
}
```

## ✅ Best Practices

1. **Always validate data** before use
2. **Use incremental updates** for performance
3. **Batch operations** when processing multiple players
4. **Handle errors** with pcalls for DataStore operations
5. **Regularly backup data** during development

## 🔧 Troubleshooting

### Common Issues

1. **Data not saving**: Check DataStore permissions in Game Settings
2. **Nil errors**: Verify player exists before data access
3. **Type errors**: Ensure consistent data types in DEFAULT_DATA and DATA_TYPES

### Debugging

```lua
function DebugPlayerData(player)
    local data = DataManager:GetPlayerData(player)
    for key, value in pairs(data) do
        print(key .. ": " .. tostring(value))
    end
end
```

## 📝 License

This project is open source and available under the MIT License.

## 🤝 Contributing

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📞 Support

If you have any questions or issues, please open an issue on GitHub or contact the development team.

---

**Note**: Remember to enable DataStore in your Roblox game settings for persistence to work properly.
