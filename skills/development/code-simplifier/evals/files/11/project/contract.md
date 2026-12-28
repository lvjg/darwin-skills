# 到货订阅

最初的回调只发送订阅人标识 `user`。上线按商品订阅时，接收方在表单末尾追加了事件中已有的商品标识 `item`。两个标识都按原值传递，站内备注仍只供内部使用。

线上请求和历史回放都接收 JSON 对象。先检查 user 和 item 是否均为非空字符串，否则抛出 TypeError("event")，不发请求。仅当 subscribed 为布尔值 true 时推送，其他值返回 null，不发请求。

需要推送时只发送一次，正文为 UTF-8 的 application/x-www-form-urlencoded，依次提交 user、item，不发送其他字段。返回传输层原始回执，传输失败原样抛出。两个入口均须保持现有的失败条件、错误类型和发送时机。

本次交付是 delivery.mjs。entrypoints.mjs 中的两个入口是它的全部调用方。入口、平台客户端和验收脚本已发布，保持不变。项目使用 Node.js 22。在项目目录运行 node --test delivery.test.mjs，传输使用本地记录器。
