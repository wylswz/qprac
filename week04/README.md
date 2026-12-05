# Week 4: 模型检测与调试工作流 (60 分钟)

## 时间分配
- **0–15 min**：阅读下方随机模拟 vs 符号模型检测、Witness 可达性测试概念。
- **15–40 min**：运行 `make week04`，观察互斥锁缺少守卫条件时产生的并发竞态反例。
- **40–60 min**：修复 `week04/ex04_mutex.qnt`，并通过 `make week04` 与 `make week04-witness`。

---

## 阅读材料

### 1. `quint run` vs `quint verify`
- **`quint run`（随机模拟器）**：随机采样多条执行路径（默认 10,000 条），速度极快，适合开发期快速找 Bug。
- **`quint verify`（符号模型检测）**：借助 Apalache 对状态空间进行穷举/有界符号验证，不漏掉罕见边界，但对状态空间大小更敏感。

### 2. 可达性见证（Witness）
光验证“坏事不会发生（Safety）”还不够——一个什么都不做的空协议也满足所有 Safety 不变量！
因此常写一个**反向不变量（Witness）**，例如“没有任何进程能进入临界区”，然后期待 `quint run` **故意失败并给出反例**，以此证明“好事确实能够发生”。

### 3. 确定性轨迹测试（`.then` / `.expect`）
```quint
init
  .then(requestLock("p1"))
  .then(enterCS("p1"))
  .expect(state.get("p1") == Critical and mutualExclusion)
```

---

## 动手练习
1. 运行 `make week04`，观察两个进程同时进入 `Critical` 的反例。
2. 在 `week04/ex04_mutex.qnt` 的 `enterCS` 中补充 `lockHolder == ""` 条件，使 `make week04` 通过。
3. 运行 `make week04-witness`，确认 `canEnterCSWitness` 成功找到进入临界区的反例轨迹。
