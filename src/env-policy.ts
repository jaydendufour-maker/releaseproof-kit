const PUBLIC_PREFIXES = ["NEXT_PUBLIC_", "VITE_", "PUBLIC_", "REACT_APP_"];
const SECRET_MARKERS = [
  "SERVICE_ROLE",
  "SECRET_KEY",
  "PRIVATE_KEY",
  "DATABASE_URL",
  "JWT_SECRET",
  "WEBHOOK_SECRET",
];

export type EnvViolation = {
  key: string;
  reason: string;
};

export function inspectEnvironmentKeys(keys: Iterable<string>): EnvViolation[] {
  const violations: EnvViolation[] = [];

  for (const rawKey of keys) {
    const key = rawKey.trim().toUpperCase();
    const publicPrefix = PUBLIC_PREFIXES.find((prefix) => key.startsWith(prefix));
    const secretMarker = SECRET_MARKERS.find((marker) => key.includes(marker));

    if (publicPrefix && secretMarker) {
      violations.push({
        key: rawKey,
        reason: `${secretMarker} must never use the browser-exposed ${publicPrefix} prefix`,
      });
    }
  }

  return violations;
}

export function parseEnvKeys(contents: string): string[] {
  return contents
    .split(/\r?\n/u)
    .map((line) => line.trim())
    .filter((line) => line.length > 0 && !line.startsWith("#") && line.includes("="))
    .map((line) => line.slice(0, line.indexOf("=")).trim())
    .filter(Boolean);
}
