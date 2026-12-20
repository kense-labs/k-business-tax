# 有限域契约验证

- 实现提交 `d8b29213d17357010697bdb0b837b545af5531f4`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为多版本地区税率表生效日解析器，按地区与查询日期选择不超过查询日的最新生效税率版本，拒绝无生效版本或未知地区。
- [独立判据及枚举](model.k) 生成 16 个观察值，期望为真的有 5 个，为假的有 11 个。
- 输入边界为不同地区码与多生效日跨越边界共 16 组税率版本映射验证。
- 契约文件 SHA-256 为 `6c4a3ac0ead8f514fce37f601f26f0b7696bc7e3f3ea5153a79d92293904d200`。

## 结果

```text
states: 31 generated, 16 distinct, 0 left on queue, depth 2
actions (times enabled): Done=15 Evaluate=15
VERDICT: PASS
states: 33 generated, 17 distinct, 0 left on queue, depth 2
actions (times enabled): Done=16 Evaluate=16
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        if tbl.regions[i] == region && tbl.eff_days[i] <= day && tbl.eff_days[i] >= best_day {` 改为 `        if tbl.regions[i] == region && tbl.eff_days[i] <= day && best_day < 0 {` 后，第 5 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
