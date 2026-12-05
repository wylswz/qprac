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

  // ==================== 基础题 ====================

  // TODO [基础 10.1] 实现 apply_custom_effect，将 RecordDecision(pair) 追加到 ctx.extensions.decisions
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

  // TODO [基础 10.2] 完善 logMatchesLocalState：
  // 验证日志 decisions 中记录的每条 (node, ph)，当前 s.system.get(node).phase 都等于 ph
  val logMatchesLocalState: bool = true

  val logConsistency: bool = {
    val decs = s.extensions.decisions
    decs.indices().forall(i =>
      decs.indices().forall(j => decs[i]._2 == decs[j]._2)
    )
  }

  run basicAuditLogNonEmptyTest = {
    init
      .then(step)
      .then(step)
      .then(step)
      .then(step)
      .then(step)
      .expect(s.extensions.decisions.length() >= 1 and logConsistency and logMatchesLocalState)
  }

  // ==================== 挑战题 ====================
  // TODO [挑战 10.3] 实现 `hasDecisionFor(node, ph)` 纯函数，检查日志 decisions 中是否包含 (node, ph)
  pure def hasDecisionFor(decisions: List[(Node, Phase)], node: Node, ph: Phase): bool = {
    false
  }

  // [挑战题测试] 使用 `make week10-challenge` 运行，验证所有 3 个 Participant 最终都记录了 Committed 审计日志
  run challengeAllCommittedAuditTest = {
    init
      .then(step) // coord -> Prepare
      .then(step) // p1 -> VoteYes
      .then(step) // p2 -> VoteYes
      .then(step) // p3 -> VoteYes
      .then(step) // coord -> Commit
      .then(step) // p1 -> Committed
      .then(step) // p2 -> Committed
      .then(step) // p3 -> Committed
      .expect(all {
        logConsistency,
        logMatchesLocalState,
        hasDecisionFor(s.extensions.decisions, COORDINATOR, Committed),
        PARTICIPANTS.forall(p => hasDecisionFor(s.extensions.decisions, p, Committed)),
      })
  }
}
