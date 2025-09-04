"use client"

import { useState } from "react"

interface ServerFactionSelectorProps {
  onServerChange?: (server: string) => void
  onFactionChange?: (faction: string) => void
}

export default function ServerFactionSelector({
  onServerChange,
  onFactionChange,
}: ServerFactionSelectorProps) {
  const [selectedServer, setSelectedServer] = useState("EU - Howling Fjord")
  const [selectedFaction, setSelectedFaction] = useState("Alliance")

  const servers = [
    "EU - Howling Fjord",
    "EU - Stormrage",
    "EU - Silvermoon",
    "US - Tichondrius",
    "US - Stormrage",
    "US - Area 52"
  ]

  const factions = ["Alliance", "Horde"]

  const handleServerChange = (server: string) => {
    setSelectedServer(server)
    onServerChange?.(server)
  }

  const handleFactionChange = (faction: string) => {
    setSelectedFaction(faction)
    onFactionChange?.(faction)
  }

  return (
    <div className="py-8">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="text-center mb-8">
          <h2 className="text-2xl font-bold text-white mb-6">Select Server & Faction</h2>
          
          <div className="flex flex-col sm:flex-row items-center justify-center gap-4 mb-4">
            <div className="flex items-center gap-2">
              <label className="text-gray-300 font-medium">Server:</label>
              <select
                value={selectedServer}
                onChange={(e) => handleServerChange(e.target.value)}
                className="bg-gray-600/50 text-white border border-gray-500 rounded-lg px-3 py-2 focus:outline-none focus:border-blue-500"
              >
                {servers.map((server) => (
                  <option key={server} value={server}>
                    {server}
                  </option>
                ))}
              </select>
            </div>
            
            <div className="flex items-center gap-2">
              <label className="text-gray-300 font-medium">Faction:</label>
              <select
                value={selectedFaction}
                onChange={(e) => handleFactionChange(e.target.value)}
                className="bg-gray-600/50 text-white border border-gray-500 rounded-lg px-3 py-2 focus:outline-none focus:border-blue-500"
              >
                {factions.map((faction) => (
                  <option key={faction} value={faction}>
                    {faction}
                  </option>
                ))}
              </select>
            </div>
            
            <div className="text-gray-400 text-sm">
              Estimated Delivery Time: 2-4 hours
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}
