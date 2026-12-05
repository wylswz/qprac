// Week 1: 初识 Quint —— 类型、记录与纯函数 (60 分钟)
//
// 学习目标：
// 1. 掌握 Quint 基本类型 (int, str, bool)、别名 (type) 与和类型 (Sum Types)
// 2. 掌握 Record 类型与更新语法 ({ ...r, field: newVal })
// 3. 编写 pure def 纯函数与 run 单元测试
//
// 运行命令：
//   quint typecheck week01/ex01_basics.qnt
//   quint test week01/ex01_basics.qnt

module ex01_basics {
  // 1. 类型定义
  type NodeId = str

  // 节点投票状态（Sum Type）
  type Vote =
    | Pending
    | Yes
    | No

  // 节点记录（Record）
  type Participant = {
    id: NodeId,
    vote: Vote,
    retries: int,
  }

  // 练习 1.1：创建一个初始 Participant（vote 为 Pending，retries 为 0）
  pure def mkParticipant(nodeId: NodeId): Participant = {
    { id: nodeId, vote: Pending, retries: 0 }
  }

  // TODO 练习 1.2：实现 castVote
  // 要求：仅当 p.vote == Pending 时将 vote 更新为 v；若已投过票则保持 p 不变
  // 提示：使用 if (...) { ...p, vote: v } else p
  pure def castVote(p: Participant, v: Vote): Participant = {
    if (p.vote == Pending) {
      ...p, vote: v
    } else p
  }

  // TODO 练习 1.3：实现 incrementRetry，将 retries 加 1
  pure def incrementRetry(p: Participant): Participant = {
    {
      ...p, retries: p.retries + 1
    }
  }

  // TODO 练习 1.4：判断节点是否已经投票（即 vote != Pending）
  pure def hasVoted(p: Participant): bool = {
    p.vote != Pending
  }

  // 单元测试（使用 `make week01` 运行，完成上面 TODO 后才能全部通过）
  run basicParticipantTest = {
    val p0 = mkParticipant("n1")
    val p1 = castVote(p0, Yes)
    val p2 = incrementRetry(p1)
    all {
      assert(not(hasVoted(p0))),
      assert(hasVoted(p1)),
      assert(p2.retries == 1),
      assert(p2.vote == Yes),
    }
  }

  run immutableVoteTest = {
    val p0 = mkParticipant("n2")
    val p1 = castVote(p0, Yes)
    val p2 = castVote(p1, No)
    assert(p2.vote == Yes)
  }
}
