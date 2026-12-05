// Week 10: 自定义 Effect、全局证据与扩展挑战 (60 分钟)
//
// 验证命令:
//   make week10

module two_phase_commit_ext {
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

  // 自定义 Effect：记录节点做出的最终决策到全局 Extensions
  type CustomEffects =
    | RecordDecision((Node, Phase))

  type Event = ()
  type Extensions = {
    decisions: List[(Node, Phase)],
  }

  type LocalState = choreo::LocalState[Node, StateFields]
  type LocalContext = choreo::LocalContext[Node, StateFields, Message, Event, Extensions]
  type Transition = choreo::Transition[Node, StateFields, Message, Event, CustomEffects]
  type GlobalContext = choreo::GlobalContext[Node, StateFields, Message, Event, Extensions]

  pure val COORDINATOR = "coord"
  pure val PARTICIPANTS = Set("p1", "p2", "p3")
  pure val NODES = Set(COORDINATOR).union(PARTICIPANTS)

  // TODO 练习 10.1：实现 apply_custom_effect，将 RecordDecision(pair) 追加到 ctx.extensions.decisions
  pure def apply_custom_effect(ctx: GlobalContext, effect: CustomEffects): GlobalContext =
    match effect {
      | RecordDecision(pair) => ctx // TODO: { ...ctx, extensions: { decisions: ctx.extensions.decisions.append(pair) } }
    }

  pure def sendPrepare(ctx: LocalContext): Set[Transition] = {
    if (ctx.state.process_id == COORDINATOR and ctx.state.phase == Working and not(ctx.state.sentPrepare)) {
      Set({
        effects: PARTICIPANTS.map(p => choreo::Send({ to: p, message: Prepare })),
        post_state: { ...ctx.state, sentPrepare: true },
      })
    } else Set()
  }

  pure def participantVote(ctx: LocalContext): Set[Transition] = {
    val self = ctx.state.process_id
    if (self.in(PARTICIPANTS) and ctx.state.phase == Working and ctx.messages.contains(Prepare)) {
      Set(
        {
          effects: Set(choreo::Send({ to: COORDINATOR, message: VoteYes(self) })),
          post_state: { ...ctx.state, phase: Prepared },
        },
        {
          effects: Set(
            choreo::Send({ to: COORDINATOR, message: VoteNo(self) }),
            choreo::CustomEffect(RecordDecision((self, Aborted)))
          ),
          post_state: { ...ctx.state, phase: Aborted },
        }
      )
    } else Set()
  }

  pure def coordinatorDecide(ctx: LocalContext): Set[Transition] = {
    val yesVotes = ctx.messages.filterMap(m => match m { | VoteYes(p) => Some(p) | _ => None })
    val hasNo = ctx.messages.exists(m => match m { | VoteNo(_) => true | _ => false })
    if (ctx.state.process_id == COORDINATOR and ctx.state.phase == Working) {
      if (PARTICIPANTS.forall(p => p.in(yesVotes))) {
        Set({
          effects: PARTICIPANTS.map(p => choreo::Send({ to: p, message: Commit }))
            .union(Set(choreo::CustomEffect(RecordDecision((COORDINATOR, Committed))))),
          post_state: { ...ctx.state, phase: Committed },
        })
      } else if (hasNo) {
        Set({
          effects: PARTICIPANTS.map(p => choreo::Send({ to: p, message: Abort }))
            .union(Set(choreo::CustomEffect(RecordDecision((COORDINATOR, Aborted))))),
          post_state: { ...ctx.state, phase: Aborted },
        })
      } else Set()
    } else Set()
  }

  pure def participantDecide(ctx: LocalContext): Set[Transition] = {
    val self = ctx.state.process_id
    if (self.in(PARTICIPANTS) and ctx.state.phase == Prepared) {
      val onCommit = if (ctx.messages.contains(Commit)) {
        Set({
          effects: Set(choreo::CustomEffect(RecordDecision((self, Committed)))),
          post_state: { ...ctx.state, phase: Committed },
        })
      } else Set()
      val onAbort = if (ctx.messages.contains(Abort)) {
        Set({
          effects: Set(choreo::CustomEffect(RecordDecision((self, Aborted)))),
          post_state: { ...ctx.state, phase: Aborted },
        })
      } else Set()
      onCommit.union(onAbort)
    } else Set()
  }

  pure def main_listener(ctx: LocalContext): Set[Transition] = {
    Set(
      sendPrepare(ctx),
      participantVote(ctx),
      coordinatorDecide(ctx),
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
    extensions: { decisions: List() },
  })

  action step = choreo::step(main_listener, apply_custom_effect)

  val s = choreo::s

  // 审计不变量：全局决策日志非空且所有记录一致（完成 TODO 10.1 后可用于跟踪全局决策）
  val logConsistency: bool = {
    val decs = s.extensions.decisions
    decs.indices().forall(i =>
      decs.indices().forall(j => decs[i]._2 == decs[j]._2)
    )
  }

  // 单元测试：完成 TODO 10.1 后，决策日志应记录决策事件
  run auditLogNonEmptyTest = {
    init
      .then(step)
      .then(step)
      .then(step)
      .then(step)
      .then(step)
      .expect(s.extensions.decisions.length() >= 1 and logConsistency)
  }
}
