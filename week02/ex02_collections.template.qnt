// Week 2: 集合、映射与高阶算子 (60 分钟)
//
// 运行命令：
//   make week02

module ex02_collections {
  type NodeId = str

  type Msg =
    | Prepare(NodeId)
    | VoteYes(NodeId)
    | VoteNo(NodeId)

  pure def quorumsIntersect(q1: Set[NodeId], q2: Set[NodeId]): bool = {
    q1.intersect(q2).size() > 0
  }

  // ==================== 基础题 ====================

  // TODO [基础 2.1] 从消息集合中筛选出所有投了 Yes 的节点 ID
  pure def yesVoters(msgs: Set[Msg]): Set[NodeId] = {
    Set()
  }

  // TODO [基础 2.2] 判断是否所有节点都已经投了 Yes
  pure def allVotedYes(nodes: Set[NodeId], msgs: Set[Msg]): bool = {
    false
  }

  // TODO [基础 2.3] 判断是否存在至少一个节点投了 No
  pure def hasAnyNoVote(msgs: Set[Msg]): bool = {
    false
  }

  // TODO [基础 2.4] 统计 Map[NodeId, int] 中所有节点的总分
  pure def totalScore(scores: NodeId -> int): int = {
    0
  }

  // ==================== 挑战题 ====================

  // TODO [挑战 2.5] 找出“既投了 Yes 又投了 No”的拜占庭（双花/作恶）节点集合
  pure def equivocatingVoters(msgs: Set[Msg]): Set[NodeId] = {
    Set()
  }

  // TODO [挑战 2.6] 统计诚实节点（未作恶且投了 Yes）在 scores 中的总权重
  // 提示：先排除 equivocatingVoters(msgs)，再对剩余 yesVoters 求 scores 之和
  pure def honestYesWeight(msgs: Set[Msg], scores: NodeId -> int): int = {
    0
  }

  // ==================== 测试用例 ====================

  run collectionOpsTest = {
    val nodes = Set("n1", "n2", "n3")
    val msgs1 = Set(Prepare("coord"), VoteYes("n1"), VoteYes("n2"), VoteYes("n3"))
    val msgs2 = Set(VoteYes("n1"), VoteNo("n2"))
    val scores = Map("n1" -> 10, "n2" -> 20, "n3" -> 30)

    all {
      assert(allVotedYes(nodes, msgs1)),
      assert(not(allVotedYes(nodes, msgs2))),
      assert(hasAnyNoVote(msgs2)),
      assert(not(hasAnyNoVote(msgs1))),
      assert(quorumsIntersect(Set("n1", "n2"), Set("n2", "n3"))),
      assert(totalScore(scores) == 60),
    }
  }

  // [挑战题测试] 完成挑战 2.5、2.6 后取消注释并运行 `make week02`
  // run challengeByzantineTest = {
  //   val msgs = Set(VoteYes("n1"), VoteNo("n1"), VoteYes("n2"), VoteNo("n3"))
  //   val scores = Map("n1" -> 100, "n2" -> 40, "n3" -> 20)
  //   all {
  //     assert(equivocatingVoters(msgs) == Set("n1")),
  //     assert(honestYesWeight(msgs, scores) == 40),
  //   }
  // }
}
