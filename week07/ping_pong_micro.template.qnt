// Week 7: step_micro 逐消息处理与可达性测试 (60 分钟)
//
// 验证命令:
//   make week07

module ping_pong_micro {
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

  pure def listenPing(ctx: LocalContext): Set[Node] = {
    if (ctx.state.role == Responder and ctx.state.count < 3) {
      ctx.messages.filterMap(m => match m { | Ping(sender) => Some(sender) | _ => None })
    } else Set()
  }

  pure def onPing(ctx: LocalContext, sender: Node): Transition = {
    {
      effects: Set(choreo::Send({ to: sender, message: Pong(ctx.state.process_id) })),
      post_state: { ...ctx.state, count: ctx.state.count + 1 },
    }
  }

  pure def listenPong(ctx: LocalContext): Set[Node] = {
    if (ctx.state.role == Initiator and ctx.state.count < 3) {
      ctx.messages.filterMap(m => match m { | Pong(sender) => Some(sender) | _ => None })
    } else Set()
  }

  pure def onPong(ctx: LocalContext, sender: Node): Transition = {
    {
      effects: Set(choreo::Send({ to: sender, message: Ping(ctx.state.process_id) })),
      post_state: { ...ctx.state, count: ctx.state.count + 1 },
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

  // TODO 练习 7.1：将 choreo::step 替换为 choreo::step_micro（参考 choreo.qnt 中 step_micro 签名）
  // 提示：可以先用 `choreo::step_micro(main_listener, (c, _) => c)` 对比执行轨迹差异
  action step = choreo::step(main_listener, (c, _) => c)

  val s = choreo::s

  // TODO 练习 7.2：将 notBothReached3 设为 Witness：断言并非所有节点都达到 count == 3
  // 运行 `quint run --backend=typescript --main=ping_pong_micro --invariant=notBothReached3 week07/ping_pong_micro.qnt`
  // 观察工具是否能找到反例（证明可达性）
  val notBothReached3: bool = true

  run reach3Test = {
    init
      .then(step)
      .then(step)
      .then(step)
      .then(step)
      .then(step)
      .then(step)
      .expect(NODES.forall(n => s.system.get(n).count == 3))
  }
}
