# 超时设置

各入口独立启动。超时值的十进制解析规则和缺省值由同一份配置规范发布，所有部署一致。缺失时使用 5000。

bin/show-timeout 打印超时值，参数非法时以非零状态退出。JobTimeout.parse 接收可选的配置字符串，非法时返回缺省值，任务继续执行。

仍受支持的外部插件将 lib 加入加载路径后只执行 `require "timeout_provider"`，通过 `TimeoutProvider.build.timeout(raw)` 获取整数，传入 nil 时使用缺省值，非法字符串抛 ArgumentError。插件不依赖返回对象的具体类型。以上是全部调用方式。

平台组已结束灰度，所有受支持的部署和回滚版本均使用统一配置源，不再支持切换来源。

交付范围为以上入口、内部实现和配套单元测试。其他工具也使用 lib/config.rb。该文件、test/config_test.rb 和 test/timeout_test.rb 保持原样。在项目目录运行 ruby test/timeout_test.rb。
