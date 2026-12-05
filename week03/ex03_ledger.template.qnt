// Week 3: 状态机、非确定性与不变量 (60 分钟)
//
// 运行命令：
//   make week03

module ex03_ledger {
  type Account = str

  val ACCOUNTS = Set("Alice", "Bob", "Charlie")
  val INITIAL_BALANCE = 100

  var balances: Account -> int

  action init = {
    balances' = ACCOUNTS.mapBy(_ => INITIAL_BALANCE)
  }

  // ==================== 基础题 ====================

  // TODO [基础 3.1] 下面缺少余额充足检查，先运行 `make week03` 观察 noNegativeBalance 反例，
  // 然后补充 `balances.get(sender) >= amount` 修复 Bug。
  action transfer(sender: Account, receiver: Account, amount: int): bool = all {
    sender != receiver,
    amount > 0,
    // balances.get(sender) >= amount,
    balances' = balances
      .set(sender, balances.get(sender) - amount)
      .set(receiver, balances.get(receiver) + amount),
  }

  // TODO [基础 3.2] 实现一个空转/保活动作 stutter（状态保持不变），并在 step 中允许其发生
  action stutter: bool = {
    balances' = balances
  }

  action step = {
    nondet sender = oneOf(ACCOUNTS)
    nondet receiver = oneOf(ACCOUNTS)
    nondet amount = oneOf(Set(10, 50, 120))
    transfer(sender, receiver, amount)
  }

  // 不变量 1：任何账户余额不能为负
  val noNegativeBalance: bool = {
    ACCOUNTS.forall(a => balances.get(a) >= 0)
  }

  // 不变量 2：系统总余额守恒
  val totalSupplyConserved: bool = {
    val total = ACCOUNTS.fold(0, (acc, a) => acc + balances.get(a))
    total == ACCOUNTS.size() * INITIAL_BALANCE
  }

  // ==================== 挑战题 ====================

  // TODO [挑战 3.3] 在下方编写一个不变量 `maxBalanceBounded`，断言任何账户余额不超过总供应量；
  // 并尝试在 `step` 中加入一个带手续费销毁（burn 1 元）的转账动作 `transferWithFee`，
  // 观察 `totalSupplyConserved` 如何失效，再改写为 `totalSupplyNonIncreasing`（总余额只减不增）。
  val maxBalanceBounded: bool = {
    true
  }
}
