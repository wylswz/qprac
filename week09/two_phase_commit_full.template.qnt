// Week 9: Two-Phase Commit (2PC) 实战（下）—— 中止与安全不变量 (60 分钟)
//
// 验证命令:
//   make week09

module two_phase_commit_full {
  import basicSpells.* from "../week05/choreo_lib/spells/basicSpells"
  import choreo(processes = NODES) as choreo from "../week05/choreo_lib/choreo"

  type Node = str
  type Phase = Working | Prepared | Committed | Aborted

  type Message =
    | Prepare
    | VoteYes(Node)
    | VoteNo(Node)
    | Commit
    | Abort

  type StateFields = {
    phase: Phase,
    sentPrepare: bool,
  }

  type CustomEffects = ()
  type Event = ()
  type Extensions = ()

  type LocalState = choreo::LocalState[Node, StateFields]
  type LocalContext = choreo::LocalContext[Node, StateFields, Message, Event, Extensions]
  type Transition = choreo::Transition[Node, StateFields, Message, Event, CustomEffects]

  pure val COORDINATOR = "coord"
  pure val PARTICIPANTS = Set("p1", "p2")
  pure val NODES = Set(COORDINATOR).union(PARTICIPANTS)

  pure def sendPrepare(ctx: LocalContext): Set[Transition] = {
    if (ctx.state.process_id == COORDINATOR and ctx.state.phase == Working and not(ctx.state.sentPrepare)) {
      Set({
        effects: PARTICIPANTS.map(p => choreo::Send({ to: p, message: Prepare })),
        post_state: { ...ctx.state, sentPrepare: true },
      })
    } else Set()
  }

  // Participant 收到 Prepare 时，可投 Yes 或 No
  pure def participantVote(ctx: LocalContext): Set[Transition] = {
    val self = ctx.state.process_id
    if (self.in(PARTICIPANTS) and ctx.state.phase == Working and ctx.messages.contains(Prepare)) {
      Set(
        {
          effects: Set(choreo::Send({ to: COORDINATOR, message: VoteYes(self) })),
          post_state: { ...ctx.state, phase: Prepared },
        },
        {
          effects: Set(choreo::Send({ to: COORDINATOR, message: VoteNo(self) })),
          post_state: { ...ctx.state, phase: Aborted },
        }
      )
    } else Set()
  }

  // Bug 注入演示：这里故意只检查“至少一个 Participant 投了 Yes”就 Commit！
  // TODO 练习 9.1：运行 `make week09` 观察 consistency 如何被攻破，然后将其修复为“所有 PARTICIPANTS 都投了 Yes”
  pure def coordinatorCommit(ctx: LocalContext): Set[Transition] = {
    val yesVotes = ctx.messages.filterMap(m => match m { | VoteYes(p) => Some(p) | _ => None })
    if (ctx.state.process_id == COORDINATOR and ctx.state.phase == Working and yesVotes.size() >= 1) {
      Set({
        effects: PARTICIPANTS.map(p => choreo::Send({ to: p, message: Commit })),
        post_state: { ...ctx.state, phase: Committed },
      })
    } else Set()
  }

  // Coordinator 收到任意 VoteNo 时决定 Abort
  pure def coordinatorAbort(ctx: LocalContext): Set[Transition] = {
    val hasNo = ctx.messages.exists(m => match m { | VoteNo(_) => true | _ => false })
    if (ctx.state.process_id == COORDINATOR and ctx.state.phase == Working and hasNo) {
      Set({
        effects: PARTICIPANTS.map(p => choreo::Send({ to: p, message: Abort })),
        post_state: { ...ctx.state, phase: Aborted },
      })
    } else Set()
  }

  pure def participantDecide(ctx: LocalContext): Set[Transition] = {
    val self = ctx.state.process_id
    if (self.in(PARTICIPANTS) and ctx.state.phase == Prepared) {
      val onCommit = if (ctx.messages.contains(Commit)) {
        Set({ effects: Set(), post_state: { ...ctx.state, phase: Committed } })
      } else Set()
      val onAbort = if (ctx.messages.contains(Abort)) {
        Set({ effects: Set(), post_state: { ...ctx.state, phase: Aborted } })
      } else Set()
      onCommit.union(onAbort)
    } else Set()
  }

  pure def main_listener(ctx: LocalContext): Set[Transition] = {
    Set(
      sendPrepare(ctx),
      participantVote(ctx),
      coordinatorCommit(ctx),
      coordinatorAbort(ctx),
      participantDecide(ctx),
    ).flatten()
  }

  pure def initialize(n: Node): LocalState = {
    { process_id: n, phase: Working, sentPrepare: false }
  }

  action init = choreo::init({
    system: NODES.mapBy(n => initialize(n)),
    messages: NODES.mapBy(_ => Set()),
    events: NODES.mapBy(_ => Set()),
    extensions: (),
  })

  action step = choreo::step(main_listener, (c, _) => c)

  val s = choreo::s

  // 核心安全不变量：不能同时存在 Committed 和 Aborted 的节点
  val consistency: bool = {
    not(
      NODES.exists(n1 => s.system.get(n1).phase == Committed)
      and NODES.exists(n2 => s.system.get(n2).phase == Aborted)
    )
  }
}
