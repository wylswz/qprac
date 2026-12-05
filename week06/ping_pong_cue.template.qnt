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
    // TODO [挑战 6.4] 在 onPing / onPong 中记录最近一次交互的对端节点 ID（初始为 ""）
    lastPartner: str,
  }

  type CustomEffects = ()
  type Event = ()
  type Extensions = ()

  type LocalState = choreo::LocalState[Node, StateFields]
  type LocalContext = choreo::LocalContext[Node, StateFields, Message, Event, Extensions]
  type Transition = choreo::Transition[Node, StateFields, Message, Event, CustomEffects]

  pure val NODES = Set("alice", "bob")

  // ==================== 基础题 ====================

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

  // TODO [基础 6.1] 实现 onPing 动作：向 sender 发送 Pong(ctx.state.process_id) 并将 count + 1
  pure def onPing(ctx: LocalContext, sender: Node): Transition = {
    {
      effects: Set(),
      post_state: ctx.state,
    }
  }

  // TODO [基础 6.2] 实现 listenPong：Initiator 在 count < 3 时监听收到的 Pong(sender)
  pure def listenPong(ctx: LocalContext): Set[Node] = {
    Set()
  }

  // TODO [基础 6.3] 实现 onPong：向 sender 发送 Ping(ctx.state.process_id) 并将 count + 1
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
      lastPartner: "",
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

  run basicTwoRoundsTest = {
    init
      .then(step)
      .expect(s.system.get("bob").count == 1 and s.messages.get("alice").contains(Pong("bob")))
      .then(step)
      .expect(s.system.get("alice").count == 1 and s.messages.get("bob").contains(Ping("alice")))
  }

  // ==================== 挑战题 ====================
  // TODO [挑战 6.4] 实现 countDiffBounded（Initiator 与 Responder 的 count 差值绝对值 <= 1）
  // 并在 onPing / onPong 中更新 lastPartner
  val countDiffBounded: bool = false

  // [挑战题测试] 使用 `make week06-challenge` 运行
  run challengePartnerTest = {
    init
      .then(step)
      .expect(s.system.get("bob").lastPartner == "alice" and countDiffBounded)
      .then(step)
      .expect(s.system.get("alice").lastPartner == "bob" and countDiffBounded)
  }
}
