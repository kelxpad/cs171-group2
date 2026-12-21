#import "common.typ": *

= Property Specification

== System Model

We model a single-processor SJF scheduler as a transition system. Each process is represented by the tuple

$ p = (i(p), sigma(p), a(p), b(p)), $

where $i(p)$ is its process identifier, $sigma(p)$ its state, $a(p)$ its creation tick, and $b(p)$ its remaining burst time. The process identifier, creation tick, and remaining burst time are natural numbers. The state is drawn from the xv6 enumeration `UNUSED`, `USED`, `SLEEPING`, `RUNNABLE`, `RUNNING`, and `ZOMBIE`.

A system state is a tuple $s = (P, c, t)$, where $P$ is a finite list of processes, $c$ is the identifier of the currently executing process or $bot$ if the processor is idle, and $t$ is the current tick. The successor state is denoted by $s' = (P', c', t')$. The initial state is $s_0 = ([], bot, 0)$. Define the sets of runnable and running processes by

$ C(P) = {p in P | sigma(p) = "RUNNABLE"}, $
$ R(P) = {p in P | sigma(p) = "RUNNING"}. $

Let $I(P)$ denote the list of process identifiers in $P$, with $op("NoDup")(I(P))$ asserting its elements are distinct. Let $A(s, p)$ be the predicate that $p in R(P)$ and $c = i(p)$. Write $s arrow.r_e s'$ for a transition labeled by event $e$, and $s -> s'$ for a transition of any type. The reflexive transitive closure of the latter relation is denoted by $arrow.r^ast$.

The transition system consists of four events, each updating only the specified fields.

- `arrive` prepends a new process $(|P|, "RUNNABLE", t, b)$ for any burst budget $b in NN$.
- `dispatch` requires an idle processor and a successful selection of $p$. It sets the state of $p$ to `RUNNING` and assigns $c' = i(p)$.
- `run` requires $A(s, p)$ and $b(p) > 0$. It decrements the remaining burst of $p$ and increments the system clock.
- `exit` requires $A(s, p)$ and $b(p) = 0$. It sets the state of $p$ to `ZOMBIE` and makes the processor idle.

Terminated processes remain in the process table. The properties below are universally quantified over their free variables.

== Scheduling Properties

Let $S(P)$ denote the result of the Rocq function `select`, where $S(P) = p$ represents `some p` and $S(P) = bot$ represents `none`. Let $B(p, q)$ denote the Boolean priority comparison `better`.

*P1. Selection soundness and completeness.* The scheduler selects a process precisely when there is at least one runnable process, and any selected process is runnable.

$ S(P) = bot <=> C(P) = emptyset. $
$ S(P) = p => p in C(P). $

*P2. Scheduling priority correctness.* The priority key of a process is

$ K(p) = (b(p), a(p), i(p)). $

Keys are ordered lexicographically in increasing order of remaining burst time, creation tick, and process identifier. The comparison function must agree with this ordering, and the selection must minimize the priority key among runnable processes.

$ B(p, q) = "true" <=> K(p) <_"lex" K(q). $
$ S(P) = p => forall q in C(P), K(p) <=_"lex" K(q). $

*P3. Selection determinism.* For a nonempty candidate set and distinct process identifiers, the minimum priority key identifies exactly one runnable process. Define the minimum predicate as

$ M(P, p) <=> p in C(P) and forall q in C(P), K(p) <=_"lex" K(q). $

Then, for any process table with at least one runnable process,

$ op("NoDup")(I(P)) and C(P) != emptyset => exists ! p, M(P, p). $

Furthermore, if $Q$ is a permutation of $P$, denoted by $op("Perm")(P, Q)$, then the scheduling result must remain identical.

$ op("NoDup")(I(P)) and op("Perm")(P, Q) => S(P) = S(Q). $

== System Properties

*P4. System invariant preservation.* Define $V(s)$ to hold when the following conditions are satisfied.

- Process identifiers are distinct and bounded by the table length.
  $ op("NoDup")(I(P)) and forall p in P, i(p) < |P|. $
- The processor is either idle with an empty set of running processes, or occupied by exactly one running process whose identifier matches $c$.
  $ (c = bot and R(P) = emptyset) or (exists p in P, c = i(p) and R(P) = {p}). $

The initial state must satisfy $V$, and every transition must preserve it. Therefore, every reachable state must satisfy the system invariant.

$ V(s_0). $
$ V(s) and s -> s' => V(s'). $
$ s_0 arrow.r^ast s => V(s). $

*P5. Non-preemption.* Within the transition system, any running process with a positive remaining burst retains the processor across a system transition. In particular, the arrival of a process with a shorter burst cannot displace the running process.

$ V(s) and A(s, p) and b(p) > 0 and s -> s'
  => exists q in P', i(q) = i(p) and A(s', q). $

*P6. Burst accounting correctness.* For a valid state with a running process $p$ and a transition $s arrow.r_"run" s'$, the updated process record must exist in the resulting table with exactly one tick deducted from its remaining burst.

$ exists q in P', q = (i(p), sigma(p), a(p), b(p) - 1). $

The current process remains the same, the system clock advances by one tick, and all other processes retain their original records.

$ c' = c and t' = t + 1 and I(P') = I(P). $
$ forall q in P, i(q) != i(p) => q in P'. $

*P7. Process completion and dispatch.* When a running process exhausts its burst budget in a valid system state, an exit transition must be enabled.

$ V(s) and A(s, p) and b(p) = 0 => exists s', s arrow.r_"exit" s'. $

The resulting state of such an exit transition must satisfy

$ c' = bot and exists q in P', i(q) = i(p) and sigma(q) = "ZOMBIE". $

Whenever the processor is idle and runnable processes exist, a dispatch transition must be enabled.

$ V(s) and c = bot and C(P) != emptyset => exists s', s arrow.r_"dispatch" s'. $

For any such dispatch with $S(P) = p$, the resulting system must execute the selected process.

$ exists q in P', i(q) = i(p) and A(s', q). $

These progress conditions concern the availability of exit and dispatch transitions under their respective preconditions.
