#import "common.typ": *

== Modelling

We now describe the models and definitions used for this paper.

=== Process Model

We model a process as the 4-tuple

$ p = (pid(p), procstate(p), creation(p), burst(p)) $

where $pid(p)$ is its process identifier, $procstate(p)$ its state,
$creation(p)$ its creation tick, and $burst(p)$ its remaining burst time. The
process identifier, creation tick, and remaining burst time are represented by
natural numbers, while the state takes from the `procstate` values enumerated by
`xv6`. That is,

$ procstate(p) in {UNUSED, USED, SLEEPING, RUNNABLE, RUNNING, ZOMBIE} $

For the purposes of this paper, we will only focus on the subset 
${RUNNABLE, RUNNING, ZOMBIE}$ as the other process states are not relevant or
used in our models and properties.

In Rocq, this tuple is represented using a record type `proc` (`proc.v`, Line
21). We also have some helper functions and lemmas, such as

- `make_proc` (`proc.v`, Line 28) and the corresponding `$( p ; s ; c ; b )`
  notation (`proc.v`, Line 35) for creating new processes
- `set_state` (`proc.v`, Line 37) and `set_burst` (`proc.v`, Line 40) helpers
  for "modifying" a process record
- `proclist` type alias (`proc.v`, Line 43) for a list of `proc`s

=== System Model <model-sys>

We model a single-processor SJF scheduler as a system of states and transitions.
A system state is a 3-tuple 

$ s = (proctable(s), current(s), tick(s)) $

where $proctable(s)$ is the process table, a finite list of processes;
$current(s)$ is the identifier of the currently executing process, or $bot$ if
the processor is idle; and $tick(s)$ is the current tick. The initial state is
$s_0 = ([], bot, 0)$. In Rocq, this tuple is represented using a record type
`system` (`sys.v`, Line 6), with $s_0$ as `empty_system` (`sys.v`, Line 12).

We define $procs_sigma.alt (P)$ as the set of processes in a given list of
processes $P$ with a process state of $sigma.alt$. That is,

$ procs_sigma.alt (P) = {p in P | procstate(p) = sigma.alt} $

Particularly relevant are the sets of `RUNNABLE` processes $procs_RUNNABLE (P)$
and `RUNNING` processes $procs_RUNNING (P)$. The former is represented in Rocq
using the `candidates` function (`proc.v`, Line 171).

We define the predicate $currproc(s, p)$ that holds when $p$ is in the set of
`RUNNING` processes in $s$. and the identifier of the current running process of
$s$ matches that of $p$. That is,

$ currproc(s, p) <== (p in procs_RUNNING (proctable(s)) and current(s) = pid(p)) $ 

An equivalent predicate `is_running` is defined in Rocq (`sys.v`, Line 26).

Write $s step_e s'$ for a transition labeled by event $e$, and $s step s'$ for a
transition of any type. The reflexive transitive closure of the latter relation
is denoted by $multistep$.

The transition system consists of four events, each updating only the specified
fields.

// TODO: come up with better formulation of post-conditions
+ *`arrive`* --- for $s step_arrive s'$, prepend a new process 
  $p = (|proctable(s)|, RUNNABLE, tick(s), b)$ for any burst budget $b in NN$ to the
  process table, such that $proctable(s') = p :: proctable(s)$;

+ *`dispatch`* --- for $s step_dispatch s'$, given $current(s) = bot$ and a
  successful selection of $p$, set $procstate(p) = RUNNING$ and assign
  $current(s') = pid(p)$, such that $currproc(s', p)$;

+ *`run`* --- for $s step_run s'$, given $currproc(s, p)$ and $burst(p) > 0$,
  decrement the remaining burst of $p$ and increment the system tick, such that
  the following hold: $currproc(s', p') and p' = (pid(p), procstate(p),
  creation(p), burst(p) - 1) and tick(s') = tick(s) + 1$; and

+ *`exit`* --- for $s step_exit s'$, given $currproc(s, p)$ and $burst(p) = 0$,
  set $procstate(p) = ZOMBIE$ and $current(s') = bot$, such that $procs_RUNNING
  (proctable(s')) = emptyset$.

Note that terminated processes remain in the process table.

These transitions are represented using the inductive proposition `step`
(`sys.v`, Line 47). We also have some helper functions and other propositions,
such as

- `spawn_proc` (`sys.v`, Line 18) and the corresponding `s <$ b` notation
  (`proc.v`, Line 24) for spawning a new process in a system with a given burst
- `has_burst` (`sys.v`, Line 31) proposition, which holds when a process has
  positive remaining burst
