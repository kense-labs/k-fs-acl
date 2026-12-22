# 有限域契约验证

- 实现提交 `80ff8ca709dd5de9e7ba3cb91863aae9e4a2508e`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为访问控制列表(ACL)求值器，支持 Allow/Deny 规则与 RWX 位掩码(0..7)，严格贯彻显式 Deny 优先于 Allow。
- [独立判据及枚举](model.k) 生成 37 个观察值，期望为真的有 9 个，为假的有 28 个。
- 输入边界为枚举主体的 Allow 掩码 0..7 与 Deny 掩码 0..7 组合，校验有效权限等于 allow & (~deny) & 7 且非法主体被拒。
- 契约文件 SHA-256 为 `895cd75949e2fd29b6ef85c14667bcdcf83b3e3612440431ba6ec8750fec0b7b`。

## 结果

```text
states: 73 generated, 37 distinct, 0 left on queue, depth 2
actions (times enabled): Done=36 Evaluate=36
VERDICT: PASS
states: 75 generated, 38 distinct, 0 left on queue, depth 2
actions (times enabled): Done=37 Evaluate=37
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `effective_mask = allow_bits & (~deny_bits) & 7;` 改为 `effective_mask = (allow_bits | deny_bits) & 7;` 后，第 1 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
