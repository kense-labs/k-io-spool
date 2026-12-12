# 有限域契约验证

- 实现提交 `7614c4be6c6440b9c2b73bd316b0f762f59b25e2`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为最多 1 MiB 内存阈值、1 GiB 总量。超过阈值后写入随机命名的临时文件。追加异常后封存并只回读已提交前缀，调用者负责显式关闭清理。输入和快照输出由调用者持有，不计入缓存预算。依赖可信临时目录，不保证崩溃清理、恶意篡改或并发写入。
- [独立判据及枚举](model.k) 生成 980 个观察值，期望为真的有 462 个，为假的有 518 个。
- 输入边界为总预算 0–6，各自阈值和原有长度 0–预算，追加长度 0–6。检查真实内存及文件路径、回读内容、拒绝后保留、内存长度和关闭结果。端到端覆盖 64 种分片、磁盘外加字节后的封存与删除。
- 契约文件 SHA-256 为 `1ddfe04a7c123969ded7312e0cc363d0e4bd897673e159827bc810c5b60b43c4`。

## 结果

```text
states: 1959 generated, 980 distinct, 0 left on queue, depth 2
actions (times enabled): Done=979 Evaluate=979
VERDICT: PASS
states: 1961 generated, 981 distinct, 0 left on queue, depth 2
actions (times enabled): Done=980 Evaluate=980
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `data.len > s.limit - s.size` 改为 `data.len > s.limit` 后，第 15 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
