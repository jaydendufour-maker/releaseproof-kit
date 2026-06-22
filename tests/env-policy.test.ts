import assert from "node:assert/strict";
import test from "node:test";
import { inspectEnvironmentKeys, parseEnvKeys } from "../src/env-policy.ts";

test("allows public publishable keys and server-only secrets", () => {
  const violations = inspectEnvironmentKeys([
    "VITE_SUPABASE_URL",
    "VITE_SUPABASE_ANON_KEY",
    "SUPABASE_SERVICE_ROLE_KEY",
    "STRIPE_SECRET_KEY",
  ]);

  assert.deepEqual(violations, []);
});

test("blocks server secrets exposed through frontend prefixes", () => {
  const violations = inspectEnvironmentKeys([
    "VITE_SUPABASE_SERVICE_ROLE_KEY",
    "NEXT_PUBLIC_STRIPE_SECRET_KEY",
    "REACT_APP_DATABASE_URL",
  ]);

  assert.equal(violations.length, 3);
  assert.match(violations[0].reason, /must never use/u);
});

test("parses env files without retaining secret values", () => {
  const keys = parseEnvKeys("# comment\nVITE_SUPABASE_URL=https://example.test\nSECRET=value=with=equals\n");
  assert.deepEqual(keys, ["VITE_SUPABASE_URL", "SECRET"]);
});
