"use client"

interface ServerFactionSelectorProps {
  platforms: string[]
  servers: string[]
  factions: string[]
  selectedPlatform: string | undefined
  selectedServer: string | undefined
  selectedFaction: string | undefined
  onServerChange: (server: string) => void
  onFactionChange: (faction: string) => void
  onPlatformChange: (platform: string) => void
}

export default function ServerFactionSelector({
  platforms,
  servers,
  factions,
  selectedPlatform,
  selectedServer,
  selectedFaction,
  onServerChange,
  onFactionChange,
  onPlatformChange,
}: ServerFactionSelectorProps) {
  return (
    <div className="py-8">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="text-center mb-8">
          <h2 className="text-2xl font-bold text-white mb-6">
            Select Platform, Server And Faction
          </h2>

          <div className="flex flex-col sm:flex-row items-center justify-center gap-4 mb-4">
            {platforms.length > 0 && (
              <div className="flex items-center gap-2">
                <label className="text-gray-300 font-medium">Platform:</label>
                <select
                  value={selectedPlatform}
                  onChange={(e) => onPlatformChange(e.target.value)}
                  className="bg-gray-600/50 text-white border border-gray-500 rounded-lg px-3 py-2 focus:outline-none focus:border-blue-500"
                >
                  {platforms.map((platform) => (
                    <option key={platform} value={platform}>
                      {platform}
                    </option>
                  ))}
                </select>
              </div>
            )}
            {servers.length > 0 && (
              <div className="flex items-center gap-2">
                <label className="text-gray-300 font-medium">Server:</label>
                <select
                  value={selectedServer}
                  onChange={(e) => onServerChange(e.target.value)}
                  className="bg-gray-600/50 text-white border border-gray-500 rounded-lg px-3 py-2 focus:outline-none focus:border-blue-500"
                >
                  {servers.map((server) => (
                    <option key={server} value={server}>
                      {server}
                    </option>
                  ))}
                </select>
              </div>
            )}
            {factions.length > 0 && (
              <div className="flex items-center gap-2">
                <label className="text-gray-300 font-medium">Faction:</label>
                <select
                  value={selectedFaction}
                  onChange={(e) => onFactionChange(e.target.value)}
                  className="bg-gray-600/50 text-white border border-gray-500 rounded-lg px-3 py-2 focus:outline-none focus:border-blue-500"
                >
                  {factions.map((faction) => (
                    <option key={faction} value={faction}>
                      {faction}
                    </option>
                  ))}
                </select>
              </div>
            )}

            <div className="text-gray-400 text-sm">
              Estimated Delivery Time: 2-4 hours
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}
