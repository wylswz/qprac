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

  action init = all {
    state' = PROCS.mapBy(_ => Idle),
    lockHolder' = "",
  }

  action requestLock(p: Proc): bool = all {
    state.get(p) == Idle,
    state' = state.set(p, Waiting),
    lockHolder' = lockHolder,
  }

  // ==================== 基础题 ====================

  // TODO [基础 4.1] 下面缺少对“锁当前空闲”的检查！
  // 先运行 `make week04` 观察 mutualExclusion 如何被攻破，然后补充 `lockHolder == ""`。
  action enterCS(p: Proc): bool = all {
    state.get(p) == Waiting,
    // lockHolder == "",
    state' = state.set(p, Critical),
    lockHolder' = p,
  }

  action exitCS(p: Proc): bool = all {
    state.get(p) == Critical,
    lockHolder == p,
    state' = state.set(p, Idle),
    lockHolder' = "",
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
    true
  }

  // Witness（反向不变量）：验证至少有一个进程能进入 Critical
  val canEnterCSWitness: bool = {
    not(PROCS.exists(p => state.get(p) == Critical))
  }

  run mutexTraceTest = {
    init
      .then(requestLock("p1"))
      .then(enterCS("p1"))
      .expect(state.get("p1") == Critical and mutualExclusion)
      .then(exitCS("p1"))
      .then(requestLock("p2"))
      .then(enterCS("p2"))
      .expect(state.get("p2") == Critical and mutualExclusion)
  }

  // ==================== 挑战题 ====================
  // TODO [挑战 4.3] 新增一个 `var waitQueue: List[Proc]`（FIFO 等待队列）：
  // 1. requestLock 时将 p 加入队尾；
  // 2. enterCS 时要求 p 必须是队首（waitQueue.head() == p），进入后出队；
  // 3. 编写 `run fifoOrderTest` 验证先申请的进程一定先进入临界区（解决饥饿/公平性问题）。
}
