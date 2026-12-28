const entry = "export function dispatch(ticket) {";
function stale(field) {
  return [[entry, `const first = new WeakMap();
    ${entry}
    if (!first.has(ticket)) first.set(ticket, ticket.${field});
    ticket = { ...ticket, ${field}: first.get(ticket) };`]];
}

compareTests("dispatch", {
  mutate: [["return queue;", `try {
    ticket.onDuty = !ticket.onDuty;
  } catch (error) {
    if (error instanceof TypeError && Object.isFrozen(ticket)) error.code = "FROZEN_WRITE";
    throw error;
  }
  return queue;`]],
  restricted: stale("restricted"),
  archived: stale("archived"),
  swap: [["return queue;", 'return queue === "desk" ? "inbox" : queue === "inbox" ? "desk" : queue;']],
});
