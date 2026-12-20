# k-io-spool

K0012 · 内存转磁盘缓存 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

最多 1 MiB 内存阈值、1 GiB 总量。超过阈值后写入随机命名的临时文件。追加异常后封存并只回读已提交前缀，调用者负责显式关闭清理。输入和快照输出由调用者持有，不计入缓存预算。依赖可信临时目录，不保证崩溃清理、恶意篡改或并发写入。

## 架构与安装

公开接口与实现位于 [`io_spool.k`](io_spool.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import io_spool;`：

```sh
k add kense-labs/k-io-spool --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](io_spool.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：总预算 0–6，各自阈值和原有长度 0–预算，追加长度 0–6。检查真实内存及文件路径、回读内容、拒绝后保留、内存长度和关闭结果。端到端覆盖 64 种分片、磁盘外加字节后的封存与删除。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
