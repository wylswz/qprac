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

  // ==================== 基础题 ====================

  // TODO [基础 7.1] 将下方 step 替换为使用 choreo::step_micro（参考 choreo.qnt 中的 step_micro 定义）
  action step = choreo::step(main_listener, (c, _) => c)

  val s = choreo::s

  // TODO [基础 7.2] 将 notBothReached3 改为真正的 Witness：
  // 断言“并非所有节点都达到了 count == 3”，然后运行：
  //   quint run --backend=typescript --main=ping_pong_micro --invariant=notBothReached3 week07/ping_pong_micro.qnt
  // 观察工具输出反例，证明系统确实能到达双方 count == 3 的终点。
  val notBothReached3: bool = true

  // TODO [基础 7.3] 补全 reach3Test 的步骤（提示：需要连续执行 6 步），使其最终通过以下断言
  run reach3Test = {
    init
      .then(step)
      .expect(NODES.forall(n => s.system.get(n).count == 3))
  }

  // ==================== 挑战题 ====================
  // TODO [挑战 7.4] 在 init 中同时放入 2 个并发消息（或引入第 3 个节点 "charlie"），
  // 对比 `choreo::step` 与 `choreo::step_micro` 在 `--verbosity=3` 下单步 Trace 的粒度差异，
  // 并验证在任意并发交错调度下，最终不会发生死锁（至少在达到 count == 3 前总有可启用转换）。
}
