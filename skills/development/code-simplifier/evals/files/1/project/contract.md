# 超时命令

bin/show-timeout 是本次发布的唯一入口。无参数时打印 5000，有参数时按十进制整数打印，非法输入以非零状态退出。所有部署遵守同一约定。

本次交付包含命令及其内部实现和配套单元测试。lib/config.rb 也供其他工具使用，与 test/config_test.rb、test/cli_test.rb 一起保持原样。在项目目录运行 ruby test/cli_test.rb。
