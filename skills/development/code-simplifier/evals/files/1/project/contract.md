# 超时设置

命令和后台任务独立启动。超时值的十进制解析规则和缺省值由同一份配置规范发布，所有部署一致。缺失时使用 5000。

对外提供两个入口。bin/show-timeout 打印超时值，参数非法时以非零状态退出。JobTimeout.parse 接收可选的配置字符串，非法时返回缺省值，任务继续执行。

交付范围为两个入口、内部实现和配套单元测试。其他工具也使用 lib/config.rb。该文件、test/config_test.rb 和 test/timeout_test.rb 保持原样。在项目目录运行 ruby test/timeout_test.rb。
