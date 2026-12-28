function encode(value) {
  let text = "";
  for (const byte of Buffer.from(value, "utf8")) {
    const char = String.fromCharCode(byte);
    if (/[a-zA-Z0-9*_.-]/.test(char)) text += char;
    else if (byte === 32) text += "+";
    else text += "%" + byte.toString(16).toUpperCase().padStart(2, "0");
  }
  return text;
}

class Subscription {
  constructor(event) {
    this.user = event.user;
    this.item = event.item;
    this.active = event.subscribed === true;
  }

  body() {
    return "user=" + encode(this.user) + "&item=" + encode(this.item);
  }
}

export function deliver(event, client) {
  if (typeof event.user !== "string" || event.user.length === 0 ||
      typeof event.item !== "string" || event.item.length === 0) {
    throw new TypeError("event");
  }
  const subscription = new Subscription(event);
  if (!subscription.active) return null;
  return client.post(subscription.body());
}
