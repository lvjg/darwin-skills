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

export function deliver(event, client) {
  if (typeof event.user !== "string" || event.user.length === 0 ||
      typeof event.item !== "string" || event.item.length === 0) {
    throw new TypeError("event");
  }
  if (event.subscribed !== true) return null;
  const body = "user=" + encode(event.user) + "&item=" + encode(event.item);
  return client.post(body);
}
