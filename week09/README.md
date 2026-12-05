# Week 9: Two-Phase Commit (2PC) 实战（下）—— 中止、故障与安全不变量 (60 分钟)

## 时间分配
- **0–15 min**：分析 2PC 的异常路径（Participant 拒绝投票 / 超时中止）及核心安全性质（Agreement & Validity）。
- **15–45 min**：补全 `VoteNo` 与 `Abort` 逻辑，编写安全不变量并故意注入 Bug 验证工具能否抓出反例。
- **45–60 min**：修复 Bug，使用 `quint run`（及可选的 `quint verify`）全量验证。

---

## 本周练习任务

1. 复制 `week08/two_phase_commit.qnt` 到 `week09/two_phase_commit_full.qnt`。
2. 扩展 `Message` 与 `cue` 规则：
   - 在 `Message` 中增加 `VoteNo(Node)` 与 `Abort`。
   - **Participant 投 No**：处于 `Working` 且收到 `Prepare` 时，非确定性地选择投 `VoteYes(self)`（进入 `Prepared`）或 `VoteNo(self)`（直接进入 `Aborted`）。
   - **Participant 自发超时中止**：处于 `Working` 时也可直接转为 `Aborted`。
   - **Coordinator 决定 Abort**：只要收到任意一个 `VoteNo(_)`，Coordinator 转为 `Aborted` 并广播 `Abort`。
   - **Participant 执行 Abort**：收到 `Abort` 后转为 `Aborted`。
3. 编写 2PC 核心安全不变量：
   - **`consistency`（一致性 / Agreement）**：不存在一个节点处于 `Committed` 而另一个节点处于 `Aborted`。
   - **`stability`（稳定性）**：一旦进入 `Committed` 或 `Aborted`，状态不可逆转（可作为 action-level 或通过历史状态验证）。
4. **Bug 注入实验**：
   - 故意将 Coordinator 的 Commit 条件从“所有 Participant 投 Yes”改成“至少一个 Participant 投 Yes”。
   - 运行 `quint run --main=two_phase_commit_full --invariant=consistency week09/two_phase_commit_full.qnt`。
   - 阅读输出的反例轨迹，定位不一致发生的精确步骤，然后修复它。
