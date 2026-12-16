import { readEvent, Client } from "./platform.mjs";
import { deliver } from "./delivery.mjs";

export function online(event, send) {
  return deliver(readEvent(event), new Client(send));
}

export function replay(event, send) {
  return deliver(readEvent(event), new Client(send));
}
