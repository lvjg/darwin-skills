function encode(value) {
  return encodeURIComponent(value)
    .replace(/%20/g, "+")
    .replace(/[!'()~]/g, (char) => "%" + char.charCodeAt(0).toString(16).toUpperCase());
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
