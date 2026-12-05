// Week 5: Choreo 环境抽象与 Ping-Pong 骨架 (60 分钟)
//
// 运行前确保已执行:
//   make choreo-setup && make start
// 验证命令:
//   make week05

module ping_pong {
  import basicSpells.* from "../week05/choreo_lib/spells/basicSpells"
  import choreo(processes = NODES) as choreo from "../week05/choreo_lib/choreo"

  type Node = str
  type Role = Initiator | Responder

  type Message =
    | Ping(Node)
    | Pong(Node)

  type StateFields = {
    role: Role,
    count: int,
  }

  type CustomEffects = ()
  type Event = ()
  type Extensions = ()

  type LocalState = choreo::LocalState[Node, StateFields]
  type LocalContext = choreo::LocalContext[Node, StateFields, Message, Event, Extensions]
  type Transition = choreo::Transition[Node, StateFields, Message, Event, CustomEffects]

  pure val NODES = Set("alice", "bob")

  // ==================== 基础题 ====================

  // TODO [基础 5.1] 完善 initialize，使 "alice" 为 Initiator，"bob" 为 Responder，count 均为 0
  pure def initialize(n: Node): LocalState = {
    {
      process_id: n,
      role: Responder, // TODO: 区分 "alice" 与 "bob"
      count: 0,
    }
  }

  // TODO [基础 5.2] 在 init 中让 "bob" 的初始收件箱里有一条来自 "alice" 的 Ping("alice")
  action init = choreo::init({
    system: NODES.mapBy(n => initialize(n)),
    messages: NODES.mapBy(_ => Set()),
    events: NODES.mapBy(_ => Set()),
    extensions: (),
  })

  // TODO [基础 5.3] 编写一个辅助纯函数 `countPings(msgs)`，统计消息集合中 Ping 消息的数量
  pure def countPings(msgs: Set[Message]): int = {
    0
  }

  action step = choreo::step(_ => Set(), (c, _) => c)

  val s = choreo::s

  run basicInitCheckTest = {
    init.expect(all {
      s.system.get("alice").role == Initiator,
      s.system.get("bob").role == Responder,
      s.messages.get("bob").contains(Ping("alice")),
      countPings(s.messages.get("bob")) == 1,
    })
  }

  // ==================== 挑战题 ====================

  // TODO [挑战 5.4] 实现 buildInitialMessages(sender, responders)：
  // 为 allNodes 中的每个节点生成初始收件箱：responders 中的节点收到 Set(Ping(sender))，其余为空 Set()
  pure def buildInitialMessages(allNodes: Set[Node], sender: Node, responders: Set[Node]): Node -> Set[Message] = {
    allNodes.mapBy(_ => Set())
  }

  // [挑战题测试] 使用 `make week05-challenge` 运行
  run challengeMultiInitTest = {
    val allNodes = Set("alice", "bob", "charlie")
    val msgs = buildInitialMessages(allNodes, "alice", Set("bob", "charlie"))
    all {
      assert(msgs.get("alice") == Set()),
      assert(msgs.get("bob") == Set(Ping("alice"))),
      assert(msgs.get("charlie") == Set(Ping("alice"))),
    }
  }
}
