// Week 5: Choreo 环境抽象与 Ping-Pong 骨架 (60 分钟)
//
// 运行前确保已执行:
//   make choreo-setup
//   make start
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

  // TODO 练习 5.1：完善 initialize，使 "alice" 为 Initiator，"bob" 为 Responder，count 均为 0
  pure def initialize(n: Node): LocalState = {
    {
      process_id: n,
      role: Responder, // TODO: 区分 "alice" 与 "bob"
      count: 0,
    }
  }

  // TODO 练习 5.2：在 init 中让 "bob" 的初始收件箱里有一条来自 "alice" 的 Ping("alice")
  action init = choreo::init({
    system: NODES.mapBy(n => initialize(n)),
    messages: NODES.mapBy(_ => Set()),
    events: NODES.mapBy(_ => Set()),
    extensions: (),
  })

  action step = choreo::step(_ => Set(), (c, _) => c)

  val s = choreo::s

  // 单元测试：完成 TODO 5.1 与 5.2 后才能通过
  run initCheckTest = {
    init.expect(all {
      s.system.get("alice").role == Initiator,
      s.system.get("bob").role == Responder,
      s.messages.get("bob").contains(Ping("alice")),
    })
  }
}
