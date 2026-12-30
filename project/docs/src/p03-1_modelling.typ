#import "common.typ": *

== Modelling

We now describe the models and definitions used for this paper.

=== Process Model

We model a process as the 4-tuple

$ p = (pid(p), procstate(p), creation(p), burst(p)) $

where $pid(p)$ is its process identifier, $procstate(p)$ its state,
$creation(p)$ its creation tick, and $burst(p)$ its remaining burst time. The
process identifier, creation tick, and remaining burst time are represented by
natural numbers, while the state takes one of the `procstate` values enumerated by
`xv6`. That is,

$ {UNUSED, USED, SLEEPING, RUNNABLE, RUNNING, ZOMBIE} $

For the purposes of this paper, we will only focus on the subset 
${RUNNABLE, RUNNING, ZOMBIE}$ as the other process states are not relevant or
used in our models and properties.

In Rocq, this tuple is represented using a record type `proc` #rocq-ref("proc").
We also have some helper functions and a type alias, such as

- `make_proc` #rocq-ref("make_proc") and the corresponding `$( p ; s ; c ; b )`
  notation #rocq-ref("$( w ; x ; y ; z )") for creating new processes
- `set_state` #rocq-ref("set_state") and `set_burst` #rocq-ref("set_burst")
  helpers for "modifying" a process record
- `proclist` type alias #rocq-ref("proclist") for a list of `proc`s

=== System Model <model-sys>

We model a single-processor SJF scheduler as a system of states and transitions.
A system state is a 3-tuple 

$ s = (proctable(s), current(s), tick(s)) $

where $proctable(s)$ is the process table, a finite list of processes;
$current(s)$ is the identifier of the currently executing process, or $bot$ if
the processor is idle; and $tick(s)$ is the current tick. The initial state is
$s_0 = ([], bot, 0)$. In Rocq, this tuple is represented using a record type
`system` #rocq-ref("system"), with $s_0$ as `empty_system` #rocq-ref("empty_system").

We define $procs_sigma.alt (P)$ as the set of processes in a given list of
processes $P$ with a process state of $sigma.alt$. That is,

$ procs_sigma.alt (P) = {p in P | procstate(p) = sigma.alt} $

In Rocq, `candidates` #rocq-ref("candidates") returns the list of `RUNNABLE`
processes in $P$, preserving their order and multiplicity. The corresponding
set is $procs_RUNNABLE (P)$.

We define the predicate $currproc(s, p)$ that holds when $p$ is in the set of
`RUNNING` processes in $s$ and the identifier of the current running process of
$s$ matches that of $p$. That is,

$ 
  currproc(s, p)  \
  <==> (p in procs_RUNNING (proctable(s)) and current(s) = pid(p))
$ 

An equivalent predicate `is_running` is defined in Rocq #rocq-ref("is_running").

Write $s step_e s'$ for a transition labeled by event $e$, and $s step s'$ for a
transition of any type. The reflexive transitive closure of the latter relation
is denoted by $multistep$.

The transition system consists of four events, each updating only the specified
fields. For `dispatch`, `run`, and `exit`, let $r$ be the first record in
$proctable(s)$ with the same identifier as the process $p$ in the premises.
We use `update_proclist` #rocq-ref("update_proclist") to replace $r$ with
the record $r'$ specified by the event. If the identifiers are distinct,
then $r = p$.

+ *`arrive`* --- for $s step_arrive s'$, prepend a new process 
  $p = (|proctable(s)|, RUNNABLE, tick(s), b)$ for any burst budget $b in NN$ to the
  process table, such that $proctable(s') = p :: proctable(s)$;

+ *`dispatch`* --- for $s step_dispatch s'$, given $current(s) = bot$,
  $select(proctable(s)) = p$, and $p in proctable(s)$, set
  $r' = (pid(r), RUNNING, creation(r), burst(r))$ and $current(s') = pid(p)$.

+ *`run`* --- for $s step_run s'$, given $currproc(s, p)$ and $burst(p) > 0$,
  set $r' = (pid(r), procstate(r), creation(r), burst(p) - 1)$,
  $current(s') = pid(p)$, and $tick(s') = tick(s) + 1$.

+ *`exit`* --- for $s step_exit s'$, given $currproc(s, p)$ and $burst(p) = 0$,
  set $r' = (pid(r), ZOMBIE, creation(r), burst(r))$ and $current(s') = bot$.

Note that terminated processes remain in the process table.

These transitions are represented using the inductive proposition `step`
#rocq-ref("step"). We also have some helper functions and other propositions,
such as

- `spawn_proc` #rocq-ref("spawn_proc") and the corresponding `s <$ b` notation
  #rocq-ref("x <$ y") for spawning a new process in a system with a given burst
- `has_burst` #rocq-ref("has_burst") proposition, which holds when a process has
  positive remaining burst
