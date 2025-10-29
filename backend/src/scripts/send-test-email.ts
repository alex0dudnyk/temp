import type { ExecArgs } from "@medusajs/framework/types";
import { ContainerRegistrationKeys, Modules } from "@medusajs/framework/utils";

export default async function sendTestEmail({ container, args }: ExecArgs) {
  const logger = container.resolve(ContainerRegistrationKeys.LOGGER)

  const toEmail = args[0];

  if (!toEmail) {
    logger.error("To email is required");
    return;
  }

  const notification = container.resolve(Modules.NOTIFICATION);

  try {
    await notification.createNotifications({
      to: toEmail,
      channel: "email",
      // The Notification module requires a template identifier even if provider supports raw content.
      // Use a placeholder value for validation; SendGrid provider will use `content` since it's provided.
      template: "raw-content",
      // Option A: send raw HTML without a SendGrid dynamic template
      content: {
        subject: "YourGoldik SendGrid Test",
        html: `<p>Hello, this is a SendGrid test from YourGoldik at ${new Date().toISOString()}.</p>`
      },
    });

    logger.info(`Sent test email to ${toEmail}`);
  } catch (e) {
    logger.error(`Failed to send test email: ${e}`);
    throw e;
  }
}
