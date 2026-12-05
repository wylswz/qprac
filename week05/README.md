# Week 5: 为什么需要 Choreo？环境抽象与进程模型 (60 分钟)

## 时间分配
- **0–15 min**：阅读 Choreo 概览，理解原生 Quint 建模分布式协议的痛点（手动管理全局消息集合、进程映射与广播 boilerplate）以及 Choreo 的 `Env`、`Context`、`Processes`、`Messages` 抽象。
- **15–45 min**：初始化 Choreo 依赖文件，基于 `template.qnt` 搭建第一个协议骨架（Ping-Pong）。
- **45–60 min**：运行 `quint typecheck`，理解 Choreo 的核心类型参数。

---

## 步骤 1：获取 Choreo 库文件

在工作区根目录或 `choreo_lib/` 目录执行以下命令（来自官方教程 <https://quint.sh/docs/choreo/tutorial>）：

```bash
mkdir -p week05/choreo_lib/spells
curl -o week05/choreo_lib/choreo.qnt https://raw.githubusercontent.com/informalsystems/choreo/main/choreo.qnt
curl -o week05/choreo_lib/template.qnt https://raw.githubusercontent.com/informalsystems/choreo/main/template.qnt
curl -o week05/choreo_lib/spells/basicSpells.qnt https://raw.githubusercontent.com/informalsystems/choreo/main/spells/basicSpells.qnt
curl -o week05/choreo_lib/spells/rareSpells.qnt https://raw.githubusercontent.com/informalsystems/choreo/main/spells/rareSpells.qnt
```

---

## 步骤 2：本周练习任务（Ping-Pong 骨架）

1. 复制 `template.qnt` 为 `week05/ping_pong.qnt`。
2. 定义以下核心类型：
   - `Node`：例如 `type Node = str`（节点集合 `NODES = Set("alice", "bob")`）。
   - `Message`：
     ```quint
     type Message =
       | Ping(Node)
       | Pong(Node)
     ```
   - `StateFields`：每个节点的局部状态，例如 `{ count: int, role: Role }`（其中 `Role = Initiator | Responder`）。
3. 实现 `init` 动作：
   - `"alice"` 初始为 `Initiator`，`"bob"` 初始为 `Responder`，`count` 均为 `0`。
   - 初始消息池为空（或由 `"alice"` 发出第一条 `Ping("alice")`）。
4. 使用 `quint typecheck week05/ping_pong.qnt` 验证类型完全正确。

---

## 思考题
1. 在第 3–4 周的原生 Quint 练习中，所有状态都是全局 `var`；在 Choreo 中，为什么要求把状态拆分为“每个节点的局部状态 (`StateFields`)”和“环境消息 (`Messages`)”？
2. `Context` 在 Choreo 中扮演什么角色？
