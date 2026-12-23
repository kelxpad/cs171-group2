// process members
#let pid = math.op(sym.iota)
#let procstate = math.op(sym.sigma)
#let creation = math.op(sym.alpha)
#let burst = math.op(sym.beta)

// procstates
#let UNUSED = math.mono("UNUSED")
#let USED = math.mono("USED")
#let SLEEPING = math.mono("SLEEPING")
#let RUNNABLE = math.mono("RUNNABLE")
#let RUNNING = math.mono("RUNNING")
#let ZOMBIE = math.mono("ZOMBIE")

// state members
#let proctable = math.op(sym.Pi)
#let current = math.op(sym.pi)
#let tick = math.op(sym.tau)

// utility functions
// NOTE: procs is used as a filter for proclist
//       e.g., $procs_RUNNABLE (P)$ for set of runnable processes
#let procs = math.op("P")

// state transitions
#let step = math.class("relation", sym.arrow.r)
#let multistep = math.class("relation", math.attach(sym.arrow.r, tr: sym.ast))

// transition types
// NOTE: step with event is written $step_arrive$, etc.
#let arrive = math.mono("arrive")
#let dispatch = math.mono("dispatch")
#let run = math.mono("run")
#let exit = math.mono("exit")

// rocq functions
#let select = math.op(math.mono("select"))
#let better = math.op(math.mono("better"))

// lexicographic comparators
#let ltx = math.class("relation", math.attach(sym.lt, b: math.text("lex")))
#let ltex = math.class("relation", math.attach(sym.lt.eq, b: math.text("lex")))

// predicates
// NOTE: regarding usage,
//       - $currproc(s, p)$ from $A(s, p)$
//       - $minimum(P, p)$ from $M(P, p)$
//       - $nodup(P)$ from $op("NoDup")(P)$, although definition was changed
//         to refer to process identifiers on its own
//       - $perm(P, Q)$ from $op("Perm")(P, Q)$
//       - $valid(s)$ from $V(s)$
#let currproc = math.op("IsCurrentRunningProcess")
#let minimum = math.op("IsMinimum")
#let nodup = math.op("HasNoDuplicates")
#let perm = math.op("IsPerm")
#let valid = math.op("IsValidState")
