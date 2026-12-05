// Week 1: 初识 Quint —— 类型、记录与纯函数 (60 分钟)
//
// 运行命令：
//   make week01

module ex01_basics {
  type NodeId = str

  type Vote =
    | Pending
    | Yes
    | No

  type Participant = {
    id: NodeId,
    vote: Vote,
    retries: int,
  }

  pure def mkParticipant(nodeId: NodeId): Participant = {
    { id: nodeId, vote: Pending, retries: 0 }
  }

  // ==================== 基础题 ====================

  // TODO [基础 1.1] 实现 castVote：
  // 仅当 p.vote == Pending 时将 vote 更新为 v；若已投过票则保持 p 不变
  pure def castVote(p: Participant, v: Vote): Participant = {
    p
  }

  // TODO [基础 1.2] 实现 incrementRetry：将 retries 加 1
  pure def incrementRetry(p: Participant): Participant = {
    p
  }

  // TODO [基础 1.3] 实现 hasVoted：判断节点是否已经投票（vote != Pending）
  pure def hasVoted(p: Participant): bool = {
    false
  }

  // TODO [基础 1.4] 实现 resetParticipant：将 vote 重置为 Pending，retries 重置为 0，保留 id
  pure def resetParticipant(p: Participant): Participant = {
    p
  }

  // ==================== 挑战题 ====================

  // TODO [挑战 1.5] 实现 castVoteWithLimit(p, v, maxRetries)：
  // 仅当 p.vote == Pending 且 p.retries <= maxRetries 时允许投票；否则保持 p 不变
  pure def castVoteWithLimit(p: Participant, v: Vote, maxRetries: int): Participant = {
    p
  }

  // TODO [挑战 1.6] 实现 mergeParticipant(a, b)：
  // 假设 a 和 b 是同一节点在不同时刻的快照，返回投票已确定（非 Pending）优先、且 retries 取较大值的记录
  pure def mergeParticipant(a: Participant, b: Participant): Participant = {
    a
  }

  // ==================== 测试用例 ====================

  run basicParticipantTest = {
    val p0 = mkParticipant("n1")
    val p1 = castVote(p0, Yes)
    val p2 = incrementRetry(p1)
    val p3 = resetParticipant(p2)
    all {
      assert(not(hasVoted(p0))),
      assert(hasVoted(p1)),
      assert(p2.retries == 1),
      assert(p2.vote == Yes),
      assert(p3.vote == Pending and p3.retries == 0 and p3.id == "n1"),
    }
  }

  run immutableVoteTest = {
    val p0 = mkParticipant("n2")
    val p1 = castVote(p0, Yes)
    val p2 = castVote(p1, No)
    assert(p2.vote == Yes)
  }

  // [挑战题测试] 完成挑战 1.5、1.6 后取消注释并运行 `make week01`
  // run challengeTest = {
  //   val p0 = incrementRetry(incrementRetry(mkParticipant("n3")))
  //   val blocked = castVoteWithLimit(p0, Yes, 1)
  //   val allowed = castVoteWithLimit(p0, Yes, 2)
  //   val merged = mergeParticipant(p0, allowed)
  //   all {
  //     assert(blocked.vote == Pending),
  //     assert(allowed.vote == Yes),
  //     assert(merged.vote == Yes and merged.retries == 2),
  //   }
  // }
}
