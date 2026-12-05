// Week 3: 状态机、非确定性与不变量 (60 分钟)
//
// 学习目标：
// 1. 理解状态变量 (var)、init、step 与 Prime 算子 (balances')
// 2. 使用 nondet 模拟并发执行与非确定性输入
// 3. 编写 Safety Invariant（安全不变量）并用 `quint run` 查找反例
//
// 运行命令：
//   quint typecheck week03/ex03_ledger.qnt
//   quint run --main=ex03_ledger --invariant=noNegativeBalance week03/ex03_ledger.qnt
//   quint run --main=ex03_ledger --invariant=totalSupplyConserved week03/ex03_ledger.qnt

module ex03_ledger {
  type Account = str

  val ACCOUNTS = Set("Alice", "Bob", "Charlie")
  val INITIAL_BALANCE = 100

  var balances: Account -> int

  action init = {
    balances' = ACCOUNTS.mapBy(_ => INITIAL_BALANCE)
  }

  // 转账动作：从 sender 转 amount 给 receiver
  action transfer(sender: Account, receiver: Account, amount: int): bool = all {
    sender != receiver,
    amount > 0,
    // 练习 3.1：下面这行故意缺少余额充足检查 (balances.get(sender) >= amount)
    // 先运行 `quint run --main=ex03_ledger --invariant=noNegativeBalance week03/ex03_ledger.qnt`
    // 观察 Quint 如何抓出反例！然后取消下方注释修复 Bug 再运行一次。
    // balances.get(sender) >= amount,
    balances' = balances
      .set(sender, balances.get(sender) - amount)
      .set(receiver, balances.get(receiver) + amount),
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

  // 练习 3.2：尝试在 step 中增加一个“铸币 (mint)”或“空转”分支，观察 totalSupplyConserved 的变化
}
