import assert from "node:assert/strict";
import test from "node:test";
import Stripe from "stripe";
import { processStripeWebhook, type EventClaimStore } from "../src/stripe-webhook.ts";

const endpointSecret = "whsec_releaseproof_demo_secret";
const stripe = new Stripe("sk_test_releaseproof_placeholder");

function eventPayload(id = "evt_releaseproof_001"): string {
  return JSON.stringify({
    id,
    object: "event",
    api_version: "2025-04-30.basil",
    created: 1_750_000_000,
    data: { object: { id: "cs_demo", object: "checkout.session" } },
    livemode: false,
    pending_webhooks: 1,
    request: { id: null, idempotency_key: null },
    type: "checkout.session.completed",
  });
}

function signatureFor(payload: string): string {
  return stripe.webhooks.generateTestHeaderString({ payload, secret: endpointSecret });
}

class MemoryClaimStore implements EventClaimStore {
  states = new Map<string, "processing" | "complete">();

  async claim(eventId: string): Promise<"new" | "processing" | "complete"> {
    const state = this.states.get(eventId);
    if (state) return state;
    this.states.set(eventId, "processing");
    return "new";
  }

  async complete(eventId: string): Promise<void> {
    this.states.set(eventId, "complete");
  }

  async release(eventId: string): Promise<void> {
    this.states.delete(eventId);
  }
}

test("rejects a forged webhook before business logic runs", async () => {
  const store = new MemoryClaimStore();
  let calls = 0;
  const result = await processStripeWebhook(eventPayload(), "forged", endpointSecret, store, async () => {
    calls += 1;
  });

  assert.equal(result.status, 400);
  assert.equal(result.error, "invalid_signature");
  assert.equal(calls, 0);
});

test("handles a valid event exactly once", async () => {
  const store = new MemoryClaimStore();
  const payload = eventPayload();
  const signature = signatureFor(payload);
  let calls = 0;

  const first = await processStripeWebhook(payload, signature, endpointSecret, store, async () => {
    calls += 1;
  });
  const duplicate = await processStripeWebhook(payload, signature, endpointSecret, store, async () => {
    calls += 1;
  });

  assert.equal(first.status, 200);
  assert.equal(first.duplicate, false);
  assert.equal(duplicate.status, 200);
  assert.equal(duplicate.duplicate, true);
  assert.equal(calls, 1);
});

test("releases a failed claim so Stripe can retry", async () => {
  const store = new MemoryClaimStore();
  const payload = eventPayload("evt_releaseproof_retry");
  const signature = signatureFor(payload);

  const failed = await processStripeWebhook(payload, signature, endpointSecret, store, async () => {
    throw new Error("temporary database outage");
  });
  const retried = await processStripeWebhook(payload, signature, endpointSecret, store, async () => undefined);

  assert.equal(failed.status, 500);
  assert.equal(retried.status, 200);
  assert.equal(retried.duplicate, false);
});
