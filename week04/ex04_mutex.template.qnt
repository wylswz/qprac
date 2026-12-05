// Week 4: 模型检测与调试工作流 (60 分钟)
//
// 学习目标：
// 1. 理解随机模拟 (`quint run`) 与符号模型检测 (`quint verify`) 的区别
// 2. 编写 Witness（可达性测试），确保协议不会“死锁在原地”
// 3. 练习使用 `q::debug` 打印状态轨迹排查问题
//
// 运行命令：
//   quint typecheck week04/ex04_mutex.qnt
//   quint test week04/ex04_mutex.qnt
//   quint run --main=ex04_mutex --invariant=mutualExclusion week04/ex04_mutex.qnt
//   quint run --main=ex04_mutex --invariant=canEnterCSWitness week04/ex04_mutex.qnt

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

  action enterCS(p: Proc): bool = all {
    state.get(p) == Waiting,
    // TODO 练习 4.1：下面缺少对“锁当前空闲”的检查！
    // 先运行 `make week04` 观察 mutualExclusion 如何被攻破并输出反例，
    // 然后补充锁空闲条件（lockHolder == ""）使不变量通过。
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

  // Witness（反向不变量）：验证至少有一个进程能进入 Critical（若失败则说明确实能到达！）
  val canEnterCSWitness: bool = {
    not(PROCS.exists(p => state.get(p) == Critical))
  }

  // 练习 4.1：使用 `run` 块编写确定性执行轨迹测试，验证 p1 -> enter -> exit -> p2 -> enter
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
}
