# 有限域契约验证

- 实现提交 `cb339ae8b8f90ce6df4108d1a5390e4505d4f957`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为WASM 实例状态快照器，在实例未陷阱且快照字节预算充足时序列化页数、全局变量数与剩余燃料。
- [独立判据及枚举](model.k) 生成 54 个观察值，期望为真的有 18 个，为假的有 36 个。
- 输入边界为实例陷阱状态、页数 0..4、全局数与快照预算共 48 组快照生成校验。
- 契约文件 SHA-256 为 `52bdd55d83000d343b0393283162edd2169c5e670920b2c176e0d9850925f835`。

## 结果

```text
states: 107 generated, 54 distinct, 0 left on queue, depth 2
actions (times enabled): Done=53 Evaluate=53
VERDICT: PASS
states: 109 generated, 55 distinct, 0 left on queue, depth 2
actions (times enabled): Done=54 Evaluate=54
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if total_bytes > max_snapshot_bytes {` 改为 `    if total_bytes >= max_snapshot_bytes {` 后，第 16 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
