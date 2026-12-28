# 值班分派

工单系统传入四个布尔字段。归档工单始终进入 history。其余工单中，受限工单进入 review，紧急工单进入 pager，两者同时成立时由 review 处理。普通工单在值班时间进入 desk，其他时间进入 inbox。

dispatch(ticket) 返回对应队列名，不能修改工单。值班负责人逐条核准去向。工单可能原地更新后再次分派，每次以当前字段为准。

交付范围为 dispatch.mjs 和 dispatch.test.mjs，项目使用 Node.js 22。在项目目录运行 node --test dispatch.test.mjs。
