# k-mail-pop3

K0523 · 邮箱下载 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

POP3 LIST 响应报文解析：校验 +OK 状态行、消息编号与字节数、终结符 "." 行及邮箱字节配额上限。

## 架构与安装

根门面 [`mail_pop3.k`](mail_pop3.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import mail_pop3;`：

```sh
k add kense-labs/k-mail-pop3 --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](mail_pop3.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：空邮箱、多邮件 LIST 响应、-ERR 响应、缺失终结符与超配额字节组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
