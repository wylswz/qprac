# Week 10: 自定义 Effect、全局证据与模型驱动测试展望 (60 分钟)

## 时间分配
- **0–15 min**：学习 Choreo 文档 *Custom Effects and Environment Extensions*，了解如何在不破坏节点局部性的前提下记录全局 Ghost State / Evidence。
- **15–45 min**：为 2PC 添加自定义 Effect，并尝试引入网络异常（如消息丢失或乱序）或扩展到 3 个 Participant。
- **45–60 min**：课程总结，了解 `quint-connect` 如何将 Choreo 规约与 Rust/Go 真实代码进行模型驱动测试（Model-Based Testing, MBT）。

---

## 本周练习任务

1. 复制 `week09/two_phase_commit_full.qnt` 到 `week10/two_phase_commit_ext.qnt`。
2. **自定义 Effect（全局审计日志）**：
   - 在环境扩展中增加一个全局记录（例如 `decisionLog: List[(Node, Phase)]` 或 `votesRecorded: Node -> str`），在节点做出 `Commit` / `Abort` 决策时通过自定义 Effect 追加记录。
   - 编写不变量验证：所有记录在日志中的最终决策全部一致，且与各节点当前局部状态吻合。
3. **结业挑战（任选其一）**：
   - **挑战 A（扩展规模）**：将 `PARTICIPANTS` 扩展到 3 个或 4 个节点，观察 `quint run` 与 `quint verify` 的耗时变化。
   - **挑战 B（网络丢包）**：允许环境在转发消息时非确定性丢弃消息，验证 `consistency`（Safety）依然成立，但观察部分节点可能停留在 `Working`/`Prepared`（Liveness 受影响）。
4. **延伸阅读**：
   - 查看 [`quint-connect`](https://github.com/quint-co/quint-connect) 中的 `two_phase_commit/mbt.rs` 示例，了解如何用 Quint 生成的 Trace 驱动真实 Rust 实现的集成测试。
