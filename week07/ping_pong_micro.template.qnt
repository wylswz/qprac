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

  // TODO [基础 7.1] 实现 micro_listener，并在下方 step 中改用 choreo::micro_step(micro_listener, (c, _) => c)
  pure def micro_listener(ctx: LocalContext, input: choreo::Input[Message, Event]): Set[Transition] = {
    Set()
  }

  action step = choreo::step(main_listener, (c, _) => c)

  val s = choreo::s

  // TODO [基础 7.2] 将 notBothReached3 改为真正的 Witness：
  // 断言“并非所有节点都达到了 count == 3”
  val notBothReached3: bool = true

  // TODO [基础 7.3] 补全 basicReach3Test 的步骤（提示：需要连续执行 6 步），使其最终通过以下断言
  run basicReach3Test = {
    init
      .then(step)
      .expect(NODES.forall(n => s.system.get(n).count == 3))
  }

  // ==================== 挑战题 ====================
  // TODO [挑战 7.4] 使用 choreo::micro_step 逐消息步进，验证从双消息初始状态出发，每步仅消费一条消息
  action microStep = choreo::micro_step(micro_listener, (c, _) => c)

  // [挑战题测试] 使用 `make week07-challenge` 运行
  run challengeMicroStepTest = {
    init
      .then(microStep)
      .expect(s.system.get("bob").count == 1 and s.system.get("alice").count == 0)
      .then(microStep)
      .expect(s.system.get("alice").count == 1)
  }
}
