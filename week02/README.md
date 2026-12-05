# Week 2: 集合、映射与高阶算子 (60 分钟)

## 时间分配
- **0–15 min**：阅读下方集合与量词概念（参考 [Quint Sets & Lists](https://quint-lang.org/docs/lessons/sets-and-lists)）。
- **15–50 min**：在 `week02/ex02_collections.qnt` 中完成 TODO。
- **50–60 min**：运行 `make week02` 验证测试通过。

---

## 阅读材料

### 1. 为什么规格语言重度依赖集合与映射？
在建模分布式系统时，我们关心的是“节点集合中有哪些节点投了票”、“消息池中是否存在某类消息”，而不是底层数组下标或内存布局。Quint 原生提供不可变的 `Set[T]`、`List[T]` 与 `K -> V`（Map）。

### 2. 常用高阶算子速查
- **集合基本操作**：`s.union(t)`、`s.intersect(t)`、`s.size()`、`x.in(s)`
- **量词（Quantifiers）**：
  - `s.forall(x => pred(x))`：集合 `s` 中所有元素都满足 `pred`
  - `s.exists(x => pred(x))`：集合 `s` 中至少存在一个元素满足 `pred`
- **折叠（Fold）与模式匹配（Match）**：
  ```quint
  msgs.fold(Set(), (acc, m) => match m {
    | VoteYes(n) => acc.union(Set(n))
    | _ => acc
  })
  ```
- **映射（Map）遍历**：
  先用 `m.keys()` 取出键集合，再用 `.fold(...)` 或 `.forall(...)` 处理每个键对应的值 `m.get(k)`。

---

## 动手练习
1. 确保已运行 `make start` 生成 `week02/ex02_collections.qnt`。
2. 实现 `yesVoters`、`allVotedYes`、`hasAnyNoVote`、`totalScore`。
3. 运行 `make week02`，直到 `collectionOpsTest` 通过。
