// Worker-side constants and helpers
export function defaultState() {
  return {
    sorry_db: { stats: { total: 0, done: 0, ready: 0, blocked: 0, stuck: 0, in_progress: 0 }, sorrys: [] },
    build_status: "no data",
    synced_at: null,
  };
}
