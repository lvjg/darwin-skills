# 超时设置

WebTimeout.parse 接收请求中的十进制整数字符串，格式不合法时抛出 ArgumentError 给请求方。JobTimeout.parse 接收可选的运维配置，缺失或格式不合法时以 5000 继续执行。

交付范围为两个入口的实现及配套测试。在项目目录运行 ruby test/timeout_policy_test.rb。
