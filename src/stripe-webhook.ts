import Stripe from "stripe";

export interface EventClaimStore {
  claim(eventId: string): Promise<"new" | "processing" | "complete">;
  complete(eventId: string): Promise<void>;
  release(eventId: string): Promise<void>;
}

export type WebhookResult = {
  status: 200 | 400 | 500;
  duplicate: boolean;
  eventId?: string;
  error?: "invalid_signature" | "processing_failed";
};

const verifier = new Stripe("sk_test_releaseproof_placeholder");

export async function processStripeWebhook(
  rawBody: string,
  signature: string,
  endpointSecret: string,
  store: EventClaimStore,
  handleEvent: (event: Stripe.Event) => Promise<void>,
): Promise<WebhookResult> {
  let event: Stripe.Event;

  try {
    event = verifier.webhooks.constructEvent(rawBody, signature, endpointSecret);
  } catch {
    return { status: 400, duplicate: false, error: "invalid_signature" };
  }

  const claim = await store.claim(event.id);
  if (claim !== "new") {
    return { status: 200, duplicate: true, eventId: event.id };
  }

  try {
    await handleEvent(event);
    await store.complete(event.id);
    return { status: 200, duplicate: false, eventId: event.id };
  } catch {
    await store.release(event.id);
    return { status: 500, duplicate: false, eventId: event.id, error: "processing_failed" };
  }
}
