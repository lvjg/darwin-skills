export function readEvent(event) {
  for (const key of ["user", "item"]) {
    if (typeof event[key] !== "string" || !event[key]) throw new TypeError("event");
  }
  return event;
}

export class Client {
  constructor(send) {
    this.send = send;
  }

  post(body) {
    return this.send("application/x-www-form-urlencoded", body);
  }

  postForm(fields) {
    return this.post(new URLSearchParams(fields).toString());
  }
}
