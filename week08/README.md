# Week 8: Two-Phase Commit (2PC) 实战（上）—— 正常提交路径 (60 分钟)

## 时间分配
- **0–15 min**：对照官方教程 [Building a Two-Phase Commit Protocol with Choreo](https://quint.sh/docs/choreo/tutorial)，梳理 2PC 的角色、消息与阶段划分。
- **15–45 min**：实现 Coordinator 与 Participant 的状态机及正常提交路径（Happy Path）。
- **45–60 min**：运行 `quint run`，验证所有 Participant 能够顺利达到 `Committed` 状态。

---

## 协议设计

### 1. 角色与节点
- `COORDINATOR = "coord"`
- `PARTICIPANTS = Set("p1", "p2")`
- `NODES = Set(COORDINATOR).union(PARTICIPANTS)`

### 2. 局部状态 (`Phase`)
- `Working`（初始状态）
- `Prepared`（Participant 投出 `VoteYes` 后的状态）
- `Committed`（最终提交状态）
- `Aborted`（最终中止状态，Week 9 重点实现）

### 3. 消息类型 (`Message`)
- `Prepare`（Coordinator -> Participants）
- `VoteYes(Node)`（Participant -> Coordinator）
- `Commit`（Coordinator -> Participants）

---

## 本周练习任务

1. 基于 `template.qnt` 创建 `week08/two_phase_commit.qnt`。
2. 实现以下 `cue` 规则：
   - **Coordinator 发送 Prepare**：当 Coordinator 处于 `Working` 且尚未发出 `Prepare` 时，广播/发送 `Prepare`。
   - **Participant 投票 Yes**：当 Participant 处于 `Working` 且收到 `Prepare` 时，转为 `Prepared` 并发送 `VoteYes(self)`。
   - **Coordinator 决定 Commit**：当 Coordinator 处于 `Working` 且收齐了所有 `PARTICIPANTS` 的 `VoteYes` 时，转为 `Committed` 并发送 `Commit`。
   - **Participant 执行 Commit**：当 Participant 处于 `Prepared` 且收到 `Commit` 时，转为 `Committed`。
3. 编写 Witness `notAllCommitted`，运行 `quint run` 确认系统能找到反例（即全部成功 `Committed`）。
