# Quint & Choreo 10 周循序渐进课程练习（每周 1 小时）

本课程面向希望掌握形式化规约语言 **Quint** 及分布式协议建模框架 **Choreo**（参考官方教程：<https://quint.sh/docs/choreo/tutorial>）的开发者。

- **总时长**：10 周，每周 1 小时（建议节奏：**15 分钟阅读材料 + 35 分钟编码练习 + 10 分钟验证与复盘**）
- **环境要求**：已安装 `quint` CLI（当前验证版本 `0.35.0`）

## 快速开始

1. 复制练习模板为本地工作文件（模板 `*.template.qnt` 受 Git 追踪，复制出的 `*.qnt` 已被 `.gitignore` 忽略）：
   ```bash
   make start
   ```
2. 阅读对应周次的 `README.md`，然后在复制出的 `.qnt` 文件中完成 `TODO`（初始状态可通过 `make typecheck`，但测试/不变量会失败）。
3. 运行对应周次的验证命令（如 `make week01`），全部通过即可进入下一周；如需重做某周，可运行 `make reset WEEK=week01`。

---

## 课程总览

### 第一阶段：Quint 语言与形式化建模基础（第 1–4 周）
| 周次 | 主题 | 阅读与指南 | 练习模板 |
| :--- | :--- | :--- | :--- |
| **Week 1** | 初识 Quint：类型、记录与纯函数 | [`week01/README.md`](./week01/README.md) | [`ex01_basics.template.qnt`](./week01/ex01_basics.template.qnt) |
| **Week 2** | 集合、映射与高阶算子 | [`week02/README.md`](./week02/README.md) | [`ex02_collections.template.qnt`](./week02/ex02_collections.template.qnt) |
| **Week 3** | 状态机、非确定性与不变量 | [`week03/README.md`](./week03/README.md) | [`ex03_ledger.template.qnt`](./week03/ex03_ledger.template.qnt) |
| **Week 4** | 模型检测与调试工作流 | [`week04/README.md`](./week04/README.md) | [`ex04_mutex.template.qnt`](./week04/ex04_mutex.template.qnt) |

### 第二阶段：Choreo 分布式协议框架入门（第 5–7 周）
| 周次 | 主题 | 阅读与指南 | 练习模板 |
| :--- | :--- | :--- | :--- |
| **Week 5** | Choreo 架构与环境准备 | [`week05/README.md`](./week05/README.md) | [`ping_pong.template.qnt`](./week05/ping_pong.template.qnt) |
| **Week 6** | `choreo::cue` 模式（Listen-then-Act） | [`week06/README.md`](./week06/README.md) | [`ping_pong_cue.template.qnt`](./week06/ping_pong_cue.template.qnt) |
| **Week 7** | `step_micro` 逐消息处理与调试 | [`week07/README.md`](./week07/README.md) | [`ping_pong_micro.template.qnt`](./week07/ping_pong_micro.template.qnt) |

### 第三阶段：Two-Phase Commit (2PC) 实战与高阶验证（第 8–10 周）
| 周次 | 主题 | 阅读与指南 | 练习模板 |
| :--- | :--- | :--- | :--- |
| **Week 8** | 2PC 协议实战（上）：正常提交路径 | [`week08/README.md`](./week08/README.md) | [`two_phase_commit.template.qnt`](./week08/two_phase_commit.template.qnt) |
| **Week 9** | 2PC 协议实战（下）：中止与安全不变量 | [`week09/README.md`](./week09/README.md) | [`two_phase_commit_full.template.qnt`](./week09/two_phase_commit_full.template.qnt) |
| **Week 10** | 自定义 Effect、全局证据与 MBT 展望 | [`week10/README.md`](./week10/README.md) | [`two_phase_commit_ext.template.qnt`](./week10/two_phase_commit_ext.template.qnt) |

---

## 常用 CLI 速查

```bash
# 类型检查
quint typecheck week01/ex01_basics.qnt

# 运行单元测试（run 块）
quint test week01/ex01_basics.qnt

# 随机模拟并检查不变量
quint run --main=ex03_ledger --invariant=noNegativeBalance week03/ex03_ledger.qnt

# 符号模型检测（需安装 Apalache / Java）
quint verify --main=ex04_mutex --invariant=mutualExclusion week04/ex04_mutex.qnt
```
