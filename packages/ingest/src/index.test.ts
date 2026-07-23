import { describe, it, expect } from "vitest";
import { healthcheck, packageName } from "./index.js";

describe("ingest baseline", () => {
  it("reports healthy", () => {
    expect(healthcheck()).toEqual({ pkg: packageName, ok: true });
  });
});
