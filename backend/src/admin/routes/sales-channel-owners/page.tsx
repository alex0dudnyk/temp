import { defineRouteConfig } from "@medusajs/admin-sdk"
import { ChatBubbleLeftRight } from "@medusajs/icons"
import { Button, Container, Heading, Input } from "@medusajs/ui"
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query"
import { useEffect, useMemo, useState } from "react"
import { sdk } from "../../lib/client"

type SalesChannel = { id: string; name: string }
type VendorOwner = { sales_channel_id: string; customer_id: string; customer?: { email?: string } }

const SalesChannelOwnersPage = () => {
  const queryClient = useQueryClient()
  const [expanded, setExpanded] = useState<Record<string, boolean>>({})
  const [newOwnerEmail, setNewOwnerEmail] = useState("")
  const [targetChannelId, setTargetChannelId] = useState<string>("")

  const { data: channelsData } = useQuery({
    queryKey: ["admin", "sales-channels"],
    queryFn: async () => {
      const res = await (sdk as any).admin.salesChannel.list()
      return res?.sales_channels as SalesChannel[]
    },
  })

  const { data: ownersData, refetch } = useQuery({
    queryKey: ["admin", "vendor-owners"],
    queryFn: async () => {
      const res = await (sdk as any).client.fetch("/admin/vendor-owners")
      return (res?.vendor_owners || []) as VendorOwner[]
    },
  })

  const ownersCount = useMemo(() => {
    const map: Record<string, number> = {};
    (ownersData || []).forEach((o) => {
      map[o.sales_channel_id] = (map[o.sales_channel_id] || 0) + 1
    })
    return map
  }, [ownersData])

  const createOwner = useMutation({
    mutationFn: async (payload: { email: string; sales_channel_id: string }) => {
      return (sdk as any).client.fetch("/admin/vendor-owners", { method: "POST", body: payload })
    },
    onSuccess: async () => {
      setNewOwnerEmail("")

      setTargetChannelId("")
      queryClient.invalidateQueries({ queryKey: ["admin", "vendor-owners"] })
    },
  })

  useEffect(() => {
    if (!targetChannelId && channelsData?.length) {
      setTargetChannelId(channelsData[0].id)
    }
  }, [channelsData, targetChannelId])

  const handleDeleteVendorOwner = (customer_id: string, sales_channel_id: string) =>
    (sdk as any).client.fetch(`/admin/vendor-owners/${customer_id}?sales_channel_id=${sales_channel_id}`, { method: "DELETE" }).then(() => {
      refetch()
      queryClient.invalidateQueries({ queryKey: ["admin", "vendor-owners"] })
    }
  )

  return (
    <Container>
      <Heading level="h1">Sales Channel Owners</Heading>
      <div className="mt-4 flex flex-col gap-3">
        {(channelsData || []).map((sc) => {
          const owners = (ownersData || []).filter((o) => o.sales_channel_id === sc.id)
          const count = owners.length
          const isOpen = !!expanded[sc.id]
          const toggle = () => setExpanded((prev) => ({ ...prev, [sc.id]: !prev[sc.id] }))

          return (
            <div key={sc.id} className="border rounded">
              <div className="flex items-center justify-between p-3 cursor-pointer" onClick={toggle}>
                <div className="font-medium">{sc.name}</div>
                <div className="text-sm text-gray-600">Owners: {count}</div>
              </div>
              {isOpen && (
                <div className="px-3 pb-3 flex flex-col gap-3">
                  <div className="text-sm">
                    {owners.length === 0 ? (
                      <div>No owners</div>
                    ) : (
                      <ul className="pl-0">
                        {owners.map((o) => (
                          <li key={`${o.sales_channel_id}-${o.customer_id}`} className="flex items-center justify-between py-1">
                            <span className="truncate mr-2">{o.customer?.email || o.customer_id}</span>
                            <Button
                              variant="transparent"
                              onClick={() => handleDeleteVendorOwner(o.customer_id, sc.id)}
                            >
                              Delete
                            </Button>
                          </li>
                        ))}
                      </ul>
                    )}
                  </div>
                  {owners.length === 0 && (
                    <div className="flex items-center gap-2">
                      <Input
                        placeholder="email"
                        value={targetChannelId === sc.id ? newOwnerEmail : ""}
                        onChange={(e) => {
                          setTargetChannelId(sc.id)
                          setNewOwnerEmail(e.target.value)
                        }}
                      />
                      <Button
                        disabled={!newOwnerEmail || targetChannelId !== sc.id || createOwner.isPending}
                        onClick={() => createOwner.mutate({ email: newOwnerEmail, sales_channel_id: sc.id })}
                      >
                        Add owner
                      </Button>
                    </div>
                  )}
                </div>
              )}
            </div>
          )
        })}
      </div>
    </Container>
  )
}

export const config = defineRouteConfig({
  label: "Sales Channel Owners",
  icon: ChatBubbleLeftRight,
})

export default SalesChannelOwnersPage
