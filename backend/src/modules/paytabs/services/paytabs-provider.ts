import type {
  AuthorizePaymentInput,
  AuthorizePaymentOutput,
  CancelPaymentInput,
  CancelPaymentOutput,
  CapturePaymentInput,
  CapturePaymentOutput,
  DeletePaymentInput,
  DeletePaymentOutput,
  GetPaymentStatusInput,
  GetPaymentStatusOutput,
  InitiatePaymentInput,
  InitiatePaymentOutput,
  ProviderWebhookPayload,
  RefundPaymentInput,
  RefundPaymentOutput,
  RetrievePaymentInput,
  RetrievePaymentOutput,
  SavePaymentMethodInput,
  SavePaymentMethodOutput,
  UpdatePaymentInput,
  UpdatePaymentOutput,
  WebhookActionResult,
} from "@medusajs/framework/types"
import {
  AbstractPaymentProvider,
  PaymentActions,
  PaymentSessionStatus,
} from "@medusajs/framework/utils"
import { paytabsCredentials } from "../../../paytabs-credentials"
import { paytabsVerify } from "../utils/api"
import { getPaytabsBaseUrl } from "../utils/endpoints"
import { verifyPaytabsSignature } from "../utils/signature"

export const PAYTABS_IDENTIFIER = "paytabs"

type PaytabsOptions = {
  profileId?: string
  serverKey?: string
  clientKey?: string
  region?: string
  mode?: "sandbox" | "production"
  returnUrl?: string
  domain?: string
  defaultSignatureKey?: string
}

class PaytabsProviderService extends AbstractPaymentProvider<PaytabsOptions> {
  static identifier = PAYTABS_IDENTIFIER

  protected options_: PaytabsOptions

  constructor(container: any, options: PaytabsOptions) {
    // @ts-ignore
    super(...arguments)

    // Просте джерело правди поки що: credentials файл (пізніше перенесемо в env)
    this.options_ = {
      profileId: paytabsCredentials.profileId,
      serverKey: paytabsCredentials.serverKey,
      clientKey: paytabsCredentials.clientKey,
      region: paytabsCredentials.region,
      mode: paytabsCredentials.mode,
      returnUrl: paytabsCredentials.returnUrl,
      domain: paytabsCredentials.domain,
      defaultSignatureKey: paytabsCredentials.defaultSignatureKey,
      ...options,
    }
  }

  get options(): PaytabsOptions {
    return this.options_
  }

  // KISS: Hosted Page / Redirect-only зараз; manual-capture не робимо
  async initiatePayment(input: InitiatePaymentInput): Promise<InitiatePaymentOutput> {
    const { currency_code, amount, data } = input

    const baseUrl = getPaytabsBaseUrl(this.options_.region!, this.options_.mode!)
    const url = `${baseUrl}/payment/request`

    const cartAmount = Math.round(Number(amount) * 100) / 100
    const body: Record<string, any> = {
      profile_id: this.options_.profileId,
      tran_type: "sale",
      tran_class: "ecom",
      cart_id: (data?.session_id as string) || `cart_${Date.now()}`,
      cart_description: (data?.cart_description as string) || "Order payment",
      cart_currency: currency_code,
      cart_amount: cartAmount,
      callback: `https://${this.options_.domain}/hooks/payment/${PAYTABS_IDENTIFIER}_${PAYTABS_IDENTIFIER}`,
      return: this.options_.returnUrl,
    }

    const resp = await fetch(url, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        authorization: this.options_.serverKey!,
      },
      body: JSON.stringify(body),
    })

    if (!resp.ok) {
      console.log("resp", await resp.json())
      throw new Error(`PayTabs request failed: ${resp.status}`)
    }

    const json = (await resp.json()) as any

    return {
      id: json?.tran_ref || (data?.session_id as string) || "",
      data: {
        session_id: data?.session_id,
        tran_ref: json?.tran_ref,
        redirect_url: json?.redirect_url,
        cart_id: body.cart_id,
        amount,
        currency: currency_code,
      } as any,
    } as unknown as InitiatePaymentOutput
  }

  async getPaymentStatus(input: GetPaymentStatusInput): Promise<GetPaymentStatusOutput> {
    const tranRef = (input?.data as any)?.tran_ref as string | undefined
    console.log('--------------------------------');
    console.log("getPaymentStatus input", input)
    console.log('--------------------------------');
    if (!tranRef) {
      return { data: input?.data as any, status: PaymentSessionStatus.PENDING }
    }

    const res = await paytabsVerify(
      this.options_.region!,
      this.options_.mode!,
      this.options_.serverKey!,
      this.options_.profileId!,
      tranRef
    )

    return { data: { ...input?.data, verify: res } } as unknown as GetPaymentStatusOutput
  }

  async authorizePayment(input: AuthorizePaymentInput): Promise<AuthorizePaymentOutput> {
    // Не робимо manual authorize; повертаємо поточний статус

    console.log('--------------------------------');
    console.log("authorizePayment input", input)
    console.log('--------------------------------');

    return this.getPaymentStatus(input)
  }

  async capturePayment(_: CapturePaymentInput): Promise<CapturePaymentOutput> {
    // Manual capture наразі не імплементуємо
    console.log('--------------------------------');
    console.log("capturePayment input", input)
    console.log('--------------------------------');
    return { data: {} }
  }

  async refundPayment(_: RefundPaymentInput): Promise<RefundPaymentOutput> {
    // Буде додано пізніше
    return { data: {} }
  }

  async cancelPayment(input: CancelPaymentInput): Promise<CancelPaymentOutput> {
    // Hosted Page flow: скасування — пізніше, за потреби
    return { data: input?.data as any }
  }

  async deletePayment(input: DeletePaymentInput): Promise<DeletePaymentOutput> {
    return this.cancelPayment(input)
  }

  async retrievePayment(input: RetrievePaymentInput): Promise<RetrievePaymentOutput> {
    return { data: input?.data as any }
  }

  async updatePayment(input: UpdatePaymentInput): Promise<UpdatePaymentOutput> {
    return { data: input?.data as any }
  }

  async savePaymentMethod(_: SavePaymentMethodInput): Promise<SavePaymentMethodOutput> {
    return { id: "", data: {} }
  }

  async getWebhookActionAndData(
    webhookData: ProviderWebhookPayload["payload"]
  ): Promise<WebhookActionResult> {
    const isValid = verifyPaytabsSignature(
      webhookData.headers as any,
      webhookData.rawData as any,
      [this.options_.serverKey, this.options_.defaultSignatureKey]
    )

    if (!isValid) {
      console.log('--------------------------------');
      console.log("isValid", isValid)
      console.log('--------------------------------');
      return { action: PaymentActions.NOT_SUPPORTED }
    }

    const payload = webhookData as any
    const tranRef = payload?.data?.tran_ref || payload?.query?.tran_ref
    const responseStatus = payload?.data?.payment_result?.response_status
    const amount = payload?.data?.cart_amount
    const sessionId = payload?.data?.cart_id

    const action = mapPaytabsAction(responseStatus)
    if (!action) {
      console.log('--------------------------------');
      console.log("!action", action)
      console.log('--------------------------------');
      console.log("payload", payload)
      console.log('--------------------------------');
      console.log("data", payload?.data)
      console.log('--------------------------------');
      console.log(" payload?.data?.payment_result",  payload?.data?.payment_result)
      console.log('--------------------------------');
      console.log("payload?.data?.payment_result?.response_status", payload?.data?.payment_result?.response_status)
      console.log('--------------------------------');
      return { action: PaymentActions.NOT_SUPPORTED }
    }

    const status =
      mapPaytabsStatusToMedusa(responseStatus)

    const result = {
      action,
      status,
      data: {
        session_id: sessionId,
        amount,
      },
    };

    console.log('--------------------------------');
    console.log("result", result)
    console.log('--------------------------------');

    return result;
  }
}

function mapPaytabsStatusToMedusa(responseStatus?: string) {
  switch ((responseStatus || "").toUpperCase()) {
    case "A": // Authorized / Captured depending on flow; для Hosted sale вважаємо captured
    case "CAPTURED":
    case "SUCCESS":
      return PaymentSessionStatus.CAPTURED
    case "H": // On Hold / Pending
    case "PENDING":
      return PaymentSessionStatus.PENDING
    case "E": // Error / Failed
    case "FAILED":
      return PaymentSessionStatus.ERROR
    case "C": // Canceled
    case "CANCELLED":
      return PaymentSessionStatus.CANCELED
    default:
      return PaymentSessionStatus.PENDING
  }
}

function mapPaytabsAction(responseStatus?: string) {
  switch ((responseStatus || "").toUpperCase()) {
    case "A":
    case "CAPTURED":
    case "SUCCESS":
      return PaymentActions.SUCCESSFUL
    case "H":
    case "PENDING":
      return PaymentActions.PENDING
    case "C":
    case "CANCELLED":
      return PaymentActions.CANCELED
    case "E":
    case "FAILED":
      return PaymentActions.FAILED
    default:
      return undefined
  }
}

export default PaytabsProviderService
