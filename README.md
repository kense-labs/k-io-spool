# k-io-spool

K0012 · 内存转磁盘缓存 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

最多 1 MiB 内存阈值、1 GiB 总量。超过阈值后写入随机命名的临时文件。追加异常后封存并只回读已提交前缀，调用者负责显式关闭清理。输入和快照输出由调用者持有，不计入缓存预算。依赖可信临时目录，不保证崩溃清理、恶意篡改或并发写入。

## 使用与验证

在消费项目运行 `k add kense-labs/k-io-spool` 和 `k lock`，然后在源码中使用 `import io_spool;`。

[实现](io_spool.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

总预算 0–6，各自阈值和原有长度 0–预算，追加长度 0–6。检查真实内存及文件路径、回读内容、拒绝后保留、内存长度和关闭结果。端到端覆盖 64 种分片、磁盘外加字节后的封存与删除。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
