import { ModuleProvider, Modules } from "@medusajs/framework/utils"
import PaytabsProviderService from "./services/paytabs-provider"

const services = [PaytabsProviderService]

export default ModuleProvider(Modules.PAYMENT, {
  services,
})
