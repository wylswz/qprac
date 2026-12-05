// Week 6: choreo::cue 模式 —— Listen-then-Act (60 分钟)
//
// 验证命令:
//   make week06

module ping_pong_cue {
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

  // 1) 收到 Ping 时：Responder 回复 Pong 并递增 count
  pure def listenPing(ctx: LocalContext): Set[Node] = {
    if (ctx.state.role == Responder and ctx.state.count < 3) {
      ctx.messages.filterMap(m => match m {
        | Ping(sender) => Some(sender)
        | _ => None
      })
    } else {
      Set()
    }
  }

  // TODO 练习 6.1：实现 onPing 动作，向 sender 发送 Pong(ctx.state.process_id) 并将 count + 1
  pure def onPing(ctx: LocalContext, sender: Node): Transition = {
    {
      effects: Set(), // TODO: choreo::Send({ to: sender, message: Pong(ctx.state.process_id) })
      post_state: ctx.state, // TODO: { ...ctx.state, count: ctx.state.count + 1 }
    }
  }

  // TODO 练习 6.2：实现 listenPong 与 onPong（Initiator 在 count < 3 时收到 Pong 后回复 Ping）
  pure def listenPong(ctx: LocalContext): Set[Node] = {
    Set()
  }

  pure def onPong(ctx: LocalContext, sender: Node): Transition = {
    {
      effects: Set(),
      post_state: ctx.state,
    }
  }

  pure def main_listener(ctx: LocalContext): Set[Transition] = {
    Set(
      choreo::cue(ctx, listenPing, onPing),
      choreo::cue(ctx, listenPong, onPong),
    ).flatten()
  }

  pure def initialize(n: Node): LocalState = {
    {
      process_id: n,
      role: if (n == "alice") Initiator else Responder,
      count: 0,
    }
  }

  action init = choreo::init({
    system: NODES.mapBy(n => initialize(n)),
    messages: NODES.mapBy(n => if (n == "bob") Set(Ping("alice")) else Set()),
    events: NODES.mapBy(_ => Set()),
    extensions: (),
  })

  action step = choreo::step(main_listener, (c, _) => c)

  val s = choreo::s

  // 安全不变量：任何节点 count 不超过 3
  val maxCountInvariant: bool = NODES.forall(n => s.system.get(n).count <= 3)

  // 单元测试：完成 TODO 6.1 与 6.2 后才能通过
  run twoRoundsTest = {
    init
      .then(step)
      .expect(s.system.get("bob").count == 1 and s.messages.get("alice").contains(Pong("bob")))
      .then(step)
      .expect(s.system.get("alice").count == 1 and s.messages.get("bob").contains(Ping("alice")))
  }
}
