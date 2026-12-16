export function dispatch(ticket) {
  let queue = "inbox";
  let page = false;
  let locked = false;
  if (ticket.onDuty) queue = "desk";
  if (ticket.urgent) page = true;
  if (ticket.restricted) {
    page = false;
    locked = true;
  }
  if (ticket.archived) {
    locked = false;
    queue = "history";
  }
  if (page && queue !== "history") queue = "pager";
  if (locked) queue = "review";
  return queue;
}
