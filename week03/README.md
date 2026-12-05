# Week 3: 状态机、非确定性与不变量 (60 分钟)

## 时间分配
- **0–15 min**：阅读下方状态机与不变量概念（参考 [Anatomy of a Protocol](https://quint-lang.org/docs/lessons/anatomy-of-a-protocol)）。
- **15–40 min**：运行 `make week03`，故意触发 `noNegativeBalance` 违例，阅读反例轨迹。
- **40–60 min**：修复 `week03/ex03_ledger.qnt` 中的 Bug，再次运行 `make week03` 验证通过。

---

## 阅读材料

### 1. 状态机模型：`var`、`init`、`step`
Quint 用状态机描述系统演化：
- **`var`**：声明随时间变化的状态变量（如 `var balances: Account -> int`）。
- **`init`**：定义系统初始状态，必须给所有 `var` 赋值（使用 Prime 算子 `balances' = ...`）。
- **`step`**：定义系统单步转换关系。如果一个 `action` 中某个条件不成立（返回 `false`），则该分支在当前状态下**不可启用（disabled）**。

### 2. 非确定性（`nondet`）
真实分布式系统中，用户请求顺序、消息到达顺序都是不确定的。Quint 使用 `nondet x = oneOf(SET)` 让模拟器或模型检测器探索任意可能的选择。

### 3. 安全不变量（Safety Invariant）
不变量是一个类型为 `bool` 的 `val`，它声明**“系统在所有可达状态下都必须满足的性质”**（例如“任何账户余额不为负”）。一旦 `quint run` 找到一条违反不变量的轨迹，就会输出完整反例（Counterexample）。

---

## 动手练习
1. 运行 `make week03`，观察 `noNegativeBalance` 被攻破的 Trace。
2. 在 `week03/ex03_ledger.qnt` 的 `transfer` 动作中补全余额检查，使 `make week03` 顺利通过。
3. （选做）在 `step` 中尝试加入一个 `mint` 动作，观察 `totalSupplyConserved` 如何报错。
