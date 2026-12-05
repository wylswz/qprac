# Week 1: 初识 Quint —— 类型、记录与纯函数 (60 分钟)

## 时间分配
- **0–15 min**：阅读下方核心概念与官方入门资料（[Quint Language Basics](https://quint-lang.org/docs/lang)）。
- **15–50 min**：运行 `make start` 生成工作文件，在 `week01/ex01_basics.qnt` 中完成 TODO。
- **50–60 min**：运行 `make week01` 验证所有单元测试通过，并复盘思考题。

---

## 阅读材料

### 1. Quint 是什么？
Quint 是一门面向分布式系统与协议设计的形式化规约（Specification）语言，底层编译/对接到 TLA+ 生态（如 Apalache 模型检测器），但采用类似 TypeScript/Rust 的现代语法和静态类型检查。

### 2. 核心语法速查
- **类型别名与和类型（Sum Types）**：
  ```quint
  type NodeId = str
  type Vote = Pending | Yes | No
  ```
- **不可变记录（Record）与局部更新**：
  Quint 中所有数据都是不可变的。更新字段时使用展开语法：
  ```quint
  { ...p, vote: v }
  ```
- **纯函数（`pure def`）**：
  不读取也不修改任何状态变量 `var`，只依赖输入参数：
  ```quint
  pure def hasVoted(p: Participant): bool = p.vote != Pending
  ```
- **单元测试（`run` 块）**：
  使用 `all { assert(...), assert(...) }` 组织多个断言，通过 `quint test` 运行。

---

## 动手练习
1. 运行 `make start`（将 `ex01_basics.template.qnt` 复制为不受 git 追踪的 `ex01_basics.qnt`）。
2. 打开 `week01/ex01_basics.qnt`，完成 `castVote`、`incrementRetry`、`hasVoted` 的 `TODO`。
3. 运行 `make week01`，直到 `basicParticipantTest` 与 `immutableVoteTest` 全部通过。
