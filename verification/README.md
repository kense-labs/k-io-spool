# 有限域契约验证

- 实现提交 `6bed1efcaba8bd77d27e75a44d53fa30e82619bf`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为最多 1 MiB 内存阈值、1 GiB 总量。超过阈值后写入随机命名的临时文件。追加异常后封存并只回读已提交前缀，调用者负责显式关闭清理。输入和快照输出由调用者持有，不计入缓存预算。依赖可信临时目录，不保证崩溃清理、恶意篡改或并发写入。
- [独立判据及枚举](model.k) 生成 981 个观察值，期望为真的有 463 个，为假的有 518 个。
- 输入边界为总预算 0–6，各自阈值和原有长度 0–预算，追加长度 0–6。检查真实内存及文件路径、回读内容、拒绝后保留、内存长度和关闭结果。端到端覆盖 64 种分片、磁盘外加字节后的封存与删除。
- 契约文件 SHA-256 为 `86c98d817367db76d7d9b8f307cf3d8b7f6dc314bb856dba321ea03203a22d45`。

## 结果

```text
states: 1961 generated, 981 distinct, 0 left on queue, depth 2
actions (times enabled): Done=980 Evaluate=980
VERDICT: PASS
states: 1963 generated, 982 distinct, 0 left on queue, depth 2
actions (times enabled): Done=981 Evaluate=981
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `data.len > s.limit - s.size` 改为 `data.len > s.limit` 后，第 15 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
