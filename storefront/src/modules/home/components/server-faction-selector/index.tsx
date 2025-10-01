"use client"

import ToggleSwitcher from "../toggle-switch"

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
          <h2 className="text-2xl font-bold mb-6">
            Choose options of your game:
          </h2>

          <div className="flex flex-col sm:flex-row items-center justify-center gap-4 mb-4">
            {platforms.length > 0 && (
              <div className="flex items-center gap-2">
                <label className="font-medium">Platform:</label>
                <ToggleSwitcher
                  options={platforms.map((platform) => ({
                    label: platform,
                    value: platform,
                  }))}
                  selectedValue={selectedPlatform ?? ""}
                  onChange={onPlatformChange}
                  className="min-w-[120px]"
                />
              </div>
            )}
            {servers.length > 0 && (
              <div className="flex items-center gap-2">
                <label className="font-medium">Server:</label>
                <ToggleSwitcher
                  options={servers.map((server) => ({
                    label: server,
                    value: server,
                  }))}
                  selectedValue={selectedServer ?? ""}
                  onChange={onServerChange}
                  className="min-w-[120px]"
                />
              </div>
            )}
            {factions.length > 0 && (
              <div className="flex items-center gap-2">
                <label className="font-medium">Faction:</label>
                <ToggleSwitcher
                  options={factions.map((faction) => ({
                    label: faction,
                    value: faction,
                  }))}
                  selectedValue={selectedFaction ?? ""}
                  onChange={onFactionChange}
                  className="min-w-[120px]"
                />
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  )
}
