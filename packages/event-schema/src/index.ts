/**
 * @hoa/event-schema — placeholder package (M0 baseline).
 * Empty-but-buildable per TASK-M0-001. Real logic arrives with its own task packet.
 */
export const packageName = "@hoa/event-schema" as const;

/** Trivial smoke function proving the package builds and is importable. */
export function healthcheck(): { pkg: string; ok: true } {
  return { pkg: packageName, ok: true };
}
