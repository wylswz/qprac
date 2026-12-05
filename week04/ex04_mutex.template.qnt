// Week 4: 模型检测与调试工作流 (60 分钟)
//
// 运行命令：
//   make week04
//   make week04-witness

module ex04_mutex {
  type Proc = str
  type ProcState = Idle | Waiting | Critical

  val PROCS = Set("p1", "p2", "p3")

  var state: Proc -> ProcState
  var lockHolder: str // "" 表示空闲
  var waitQueue: List[Proc]

  action init = all {
    state' = PROCS.mapBy(_ => Idle),
    lockHolder' = "",
    waitQueue' = List(),
  }

  action requestLock(p: Proc): bool = all {
    state.get(p) == Idle,
    state' = state.set(p, Waiting),
    lockHolder' = lockHolder,
    // TODO [挑战 4.3] 将 p 追加到 waitQueue 队尾：waitQueue.append(p)
    waitQueue' = waitQueue,
  }

  // ==================== 基础题 ====================

  // TODO [基础 4.1] 下面缺少对“锁当前空闲”的检查！
  // 先运行 `make week04` 观察 mutualExclusion 如何被攻破，然后补充 `lockHolder == ""`。
  action enterCS(p: Proc): bool = all {
    state.get(p) == Waiting,
    // lockHolder == "",
    // TODO [挑战 4.3] 要求 p 处于 waitQueue 队首，进入后移除队首 (waitQueue.tail())
    state' = state.set(p, Critical),
    lockHolder' = p,
    waitQueue' = waitQueue,
  }

  action exitCS(p: Proc): bool = all {
    state.get(p) == Critical,
    lockHolder == p,
    state' = state.set(p, Idle),
    lockHolder' = "",
    waitQueue' = waitQueue,
  }

  action step = {
    nondet p = oneOf(PROCS)
    any {
      requestLock(p),
      enterCS(p),
      exitCS(p),
    }
  }

  // 核心安全不变量：任何时刻最多只有一个进程处于 Critical 状态
  val mutualExclusion: bool = {
    val inCS = PROCS.filter(p => state.get(p) == Critical)
    inCS.size() <= 1
  }

  // TODO [基础 4.2] 编写更强的锁一致性不变量 `lockConsistency`：
  // 如果 lockHolder != ""，则 lockHolder 必须处于 Critical 状态，且所有其他进程都不在 Critical
  val lockConsistency: bool = {
    false
  }

  // Witness（反向不变量）：验证至少有一个进程能进入 Critical
  val canEnterCSWitness: bool = {
    not(PROCS.exists(p => state.get(p) == Critical))
  }

  run basicMutexTraceTest = {
    init
      .then(requestLock("p1"))
      .then(enterCS("p1"))
      .expect(state.get("p1") == Critical and mutualExclusion)
      .then(exitCS("p1"))
      .then(requestLock("p2"))
      .then(enterCS("p2"))
      .expect(state.get("p2") == Critical and mutualExclusion)
  }

  // [挑战题测试] 使用 `make week04-challenge` 运行，验证 FIFO 队列顺序与 lockConsistency
  run challengeFifoOrderTest = {
    init
      .then(requestLock("p1"))
      .then(requestLock("p2"))
      .expect(waitQueue == List("p1", "p2"))
      .then(enterCS("p1"))
      .expect(state.get("p1") == Critical and waitQueue == List("p2") and lockConsistency)
  }
}
