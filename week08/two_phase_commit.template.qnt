// Week 8: Two-Phase Commit (2PC) 实战（上）—— 正常提交路径 (60 分钟)
//
// 验证命令:
//   make week08

module two_phase_commit {
  import basicSpells.* from "../week05/choreo_lib/spells/basicSpells"
  import choreo(processes = NODES) as choreo from "../week05/choreo_lib/choreo"

  type Node = str
  type Phase = Working | Prepared | Committed | Aborted

  type Message =
    | Prepare
    | VoteYes(Node)
    | Commit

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

  // Phase 1a: Coordinator 广播 Prepare
  pure def sendPrepare(ctx: LocalContext): Set[Transition] = {
    if (ctx.state.process_id == COORDINATOR and ctx.state.phase == Working and not(ctx.state.sentPrepare)) {
      Set({
        effects: PARTICIPANTS.map(p => choreo::Send({ to: p, message: Prepare })),
        post_state: { ...ctx.state, sentPrepare: true },
      })
    } else Set()
  }

  // ==================== 基础题 ====================

  // TODO [基础 8.1] Participant 处于 Working 且收到 Prepare 时，转为 Prepared 并向 COORDINATOR 发送 VoteYes(self)
  pure def participantVoteYes(ctx: LocalContext): Set[Transition] = {
    Set()
  }

  // TODO [基础 8.2] Coordinator 处于 Working 且收齐所有 PARTICIPANTS 的 VoteYes 时，转为 Committed 并向所有 Participant 发送 Commit
  pure def coordinatorCommit(ctx: LocalContext): Set[Transition] = {
    Set()
  }

  // TODO [基础 8.3] Participant 处于 Prepared 且收到 Commit 时，转为 Committed
  pure def participantCommit(ctx: LocalContext): Set[Transition] = {
    Set()
  }

  pure def main_listener(ctx: LocalContext): Set[Transition] = {
    Set(
      sendPrepare(ctx),
      participantVoteYes(ctx),
      coordinatorCommit(ctx),
      participantCommit(ctx),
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

  run basicHappyPathTest = {
    init
      .then(step) // coord -> Prepare
      .then(step) // p1 -> VoteYes
      .then(step) // p2 -> VoteYes
      .then(step) // coord -> Commit
      .then(step) // p1 -> Committed
      .then(step) // p2 -> Committed
      .expect(NODES.forall(n => s.system.get(n).phase == Committed))
  }

  // ==================== 挑战题 ====================
  // TODO [挑战 8.4] 编写不变量 `commitRequiresAllPreparedOrCommitted`：
  // 只要 Coordinator 处于 Committed，所有 Participant 都不可能还处于 Working 状态。
  val commitRequiresAllPreparedOrCommitted: bool = false

  // [挑战题测试] 使用 `make week08-challenge` 运行
  run challengeCommitGuardTest = {
    init
      .then(step)
      .then(step)
      .then(step)
      .then(step)
      .expect(s.system.get(COORDINATOR).phase == Committed and commitRequiresAllPreparedOrCommitted)
  }
}
