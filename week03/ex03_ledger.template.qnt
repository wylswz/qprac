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

  // TODO [挑战 3.3] 实现 maxBalanceBounded：断言任何账户余额不超过总供应量
  val maxBalanceBounded: bool = {
    false
  }

  // TODO [挑战 3.4] 实现 transferWithFee：转账时额外扣除 sender 1 元手续费并销毁（需余额 >= amount + 1）
  action transferWithFee(sender: Account, receiver: Account, amount: int): bool = all {
    sender != receiver,
    amount > 0,
    false, // TODO: 替换为余额检查与扣除 1 元手续费的 balances' 更新
    balances' = balances,
  }

  // TODO [挑战 3.5] 实现 totalSupplyNonIncreasing：总余额 <= 初始总供应量
  val totalSupplyNonIncreasing: bool = {
    false
  }

  // [挑战题测试] 使用 `make week03-challenge` 运行
  run challengeFeeTest = {
    init
      .then(transferWithFee("Alice", "Bob", 10))
      .expect(all {
        balances.get("Alice") == 89,
        balances.get("Bob") == 110,
        totalSupplyNonIncreasing,
        maxBalanceBounded,
      })
  }
}
