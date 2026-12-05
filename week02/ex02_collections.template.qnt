// Week 2: 集合、映射与高阶算子 (60 分钟)
//
// 学习目标：
// 1. 熟练使用 Set、Map、List
// 2. 掌握量词 (forall, exists) 与高阶算子 (filter, map, fold)
// 3. 学会表达分布式系统中的“消息池”和“多数派 (Quorum)”概念
//
// 运行命令：
//   quint typecheck week02/ex02_collections.qnt
//   quint test week02/ex02_collections.qnt

module ex02_collections {
  type NodeId = str

  type Msg =
    | Prepare(NodeId)
    | VoteYes(NodeId)
    | VoteNo(NodeId)

  // 判断两个集合是否存在交集（分布式共识中 Quorum 的核心性质）
  pure def quorumsIntersect(q1: Set[NodeId], q2: Set[NodeId]): bool = {
    q1.intersect(q2).size() > 0
  }

  // TODO 练习 2.1：从消息集合中筛选出所有投了 Yes 的节点 ID
  // 提示：使用 msgs.fold(Set(), (acc, m) => match m { | VoteYes(n) => ... | _ => acc })
  pure def yesVoters(msgs: Set[Msg]): Set[NodeId] = {
    Set()
  }

  // TODO 练习 2.2：判断是否所有节点都已经投了 Yes
  // 提示：结合 yesVoters(msgs) 与 nodes.forall(...)
  pure def allVotedYes(nodes: Set[NodeId], msgs: Set[Msg]): bool = {
    false
  }

  // TODO 练习 2.3：判断是否存在至少一个节点投了 No
  // 提示：使用 msgs.exists(m => match m { ... })
  pure def hasAnyNoVote(msgs: Set[Msg]): bool = {
    false
  }

  // TODO 练习 2.4：统计 Map[NodeId, int] 中所有节点的总分
  // 提示：使用 scores.keys().fold(0, (acc, k) => ...)
  pure def totalScore(scores: NodeId -> int): int = {
    0
  }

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
}
