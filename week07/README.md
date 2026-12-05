# Week 7: `step_micro` 逐消息处理与调试 (60 分钟)

## 时间分配
- **0–15 min**：学习 Choreo 文档 *Using step_micro for Message-by-Message Processing*，理解宏步（Macro step）与微步（Micro step）的差异。
- **15–45 min**：将 Week 6 的协议切换为 `step_micro` 驱动，并编写 Witness 可达性测试。
- **45–60 min**：对比 `step` 与 `step_micro` 的执行轨迹长度与可读性。

---

## 核心概念：为什么用 `step_micro`？

- 传统的同步/大步步进可能会在单步内组合多个状态变化，导致反例轨迹难以阅读，且状态空间膨胀。
- `step_micro` 每次仅从网络中挑选**单条消息**并交由对应节点处理，更贴近异步分布式系统的真实物理执行，也让 `quint run` 打印的 Trace 一步一事件，极易调试。

---

## 本周练习任务

1. 复制 `week06/ping_pong_cue.qnt` 到 `week07/ping_pong_micro.qnt`。
2. 将协议的 `step` 动作替换为基于 `choreo::step_micro` 的单消息步进。
3. 编写一个 **Reachability Witness（可达性见证）** 不变量：
   - 例如 `notBothReached3`，断言“并非所有节点都达到了 `count == 3`”。
   - 运行 `quint run --main=ping_pong_micro --invariant=notBothReached3 week07/ping_pong_micro.qnt`。
   - **预期结果**：`quint run` 应该**找到反例**（即证明系统确实能顺利推进到双方 `count == 3` 的终点，没有在半路死锁）。
4. 尝试使用 `--verbosity=3` 或输出 trace 观察每一步具体处理了哪条消息。

---

## 思考题
- 在什么情况下，`step_micro` 会让模型检测（`quint verify`）的状态搜索效率显著高于普通 `step`？
