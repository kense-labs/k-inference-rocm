# 有限域契约验证

- 实现提交 `9e8cdfe8e27b41267441e91da3ba2fd7ca5edb52`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为ROCm 64 线程波前（Wavefront）计算核提交校验器与纯 K 向量缩放内核，计算波前数与 LDS 占用。
- [独立判据及枚举](model.k) 生成 10 个观察值，期望为真的有 2 个，为假的有 8 个。
- 输入边界为工作组大小（64 对齐）、波前数与 LDS 字节上限共 24 组状态。
- 契约文件 SHA-256 为 `d89c774101fd680a5840d16b231dcabd588d3ff557225246ddd6d734c90bd7bc`。

## 结果

```text
states: 19 generated, 10 distinct, 0 left on queue, depth 2
actions (times enabled): Done=9 Evaluate=9
VERDICT: PASS
states: 21 generated, 11 distinct, 0 left on queue, depth 2
actions (times enabled): Done=10 Evaluate=10
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if wg_size < 64 || wg_size > 1024 || (wg_size % 64) != 0 {` 改为 `    if wg_size < 64 || wg_size >= 1024 || (wg_size % 64) != 0 {` 后，第 7 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
