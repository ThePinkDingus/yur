
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

--// SETTINGS
local HOP_INTERVAL = 15
local FILE_NAME = "VisitedServers_" .. game.PlaceId .. ".json"

--// VISITED SERVERS
local VisitedServers = {}

if isfile(FILE_NAME) then
    local Success, Result = pcall(function()
        return HttpService:JSONDecode(readfile(FILE_NAME))
    end)

    if Success and type(Result) == "table" then
        VisitedServers = Result
    end
end

--// SAVE VISITED SERVERS
local function SaveVisited()
    writefile(FILE_NAME, HttpService:JSONEncode(VisitedServers))
end

--// SERVER HOP
local function ServerHop()

    local PlaceId = game.PlaceId
    local Servers = {}
    local Cursor = ""

    -- Remember current server
    VisitedServers[game.JobId] = true
    SaveVisited()

    -- Get available servers
    repeat
        local URL = "https://games.roblox.com/v1/games/" .. PlaceId ..
            "/servers/Public?sortOrder=Asc&limit=100" ..
            (Cursor ~= "" and "&cursor=" .. Cursor or "")

        local Success, Result = pcall(function()
            return HttpService:JSONDecode(game:HttpGet(URL))
        end)

        if Success and Result then

            for _, Server in ipairs(Result.data) do

                if Server.playing < Server.maxPlayers
                and not VisitedServers[Server.id] then

                    table.insert(Servers, Server.id)

                end
            end

            Cursor = Result.nextPageCursor or ""

        else
            warn("Failed to retrieve server list!")
            return false
        end

    until Cursor == ""

    -- No unvisited servers remaining
    if #Servers == 0 then

        warn("No unvisited servers remaining!")

        if isfile(FILE_NAME) then
            delfile(FILE_NAME)
            print("Visited server history deleted!")
        end

        return false
    end

    -- Pick random unvisited server
    local RandomServer = Servers[math.random(1, #Servers)]

    -- Save before teleporting
    VisitedServers[RandomServer] = true
    SaveVisited()

    print("Hopping to server:", RandomServer)

    TeleportService:TeleportToPlaceInstance(
        PlaceId,
        RandomServer,
        LocalPlayer
    )

    return true
end

--// MAIN LOOP
while true do

    task.wait(HOP_INTERVAL)

    local Success = ServerHop()

    if not Success then
        break
    end

end
