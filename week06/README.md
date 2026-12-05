# Week 6: `choreo::cue` 模式 —— Listen-then-Act (60 分钟)

## 时间分配
- **0–15 min**：学习 Choreo 文档 *Using the choreo::cue Pattern*，理解如何将 **监听条件（Listen）** 与 **状态转换及发消息动作（Act）** 解耦。
- **15–45 min**：使用 `choreo::cue` 补全 Week 5 的 Ping-Pong 协议。
- **45–60 min**：运行 `quint run` 观察消息在 `"alice"` 和 `"bob"` 之间的流转轨迹。

---

## 核心概念：`choreo::cue`

在分布式协议中，节点通常遵循 **“收到某种消息 / 满足某种局部条件 -> 更新局部状态并发送新消息”** 的模式。`choreo::cue` 将其清晰地拆分为两步：
1. **Listen**：从当前上下文 `ctx` 中提取触发条件（例如：消息池中存在发给自己的 `Ping` 或 `Pong`，且局部状态满足条件）。
2. **Act**：基于监听到的结果，计算新的局部状态（`StateFields`）和要广播/发送的 `CueContext` 变更（如 `send`、`broadcast`）。

---

## 本周练习任务

1. 复制 `week05/ping_pong.qnt` 到 `week06/ping_pong_cue.qnt`。
2. 编写两个 `cue` 规则：
   - `onPing`：当节点收到 `Ping(from)` 且自身为 `Responder`（或 `count < 3`）时，回复 `Pong(self)`，并将自身 `count + 1`。
   - `onPong`：当节点收到 `Pong(from)` 且自身为 `Initiator` 且 `count < 3` 时，继续发送 `Ping(self)`，并将自身 `count + 1`。
3. 编写一个终止条件与安全不变量：
   - `maxCountInvariant`：所有节点的 `count <= 3`。
4. 运行模拟并检查不变量：
   ```bash
   quint run --main=ping_pong_cue --invariant=maxCountInvariant week06/ping_pong_cue.qnt
   ```

---

## 思考题
- 如果不加 `count < 3` 限制，消息池会如何增长？`quint run` 的步数限制（`--max-steps`）会如何表现？
