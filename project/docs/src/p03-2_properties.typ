#import "common.typ": *

== Properties

We now describe the properties of our system. All properties are universally
quantified over their free variables.

=== Scheduling Properties

Let $better(p, q)$ denote the Boolean priority comparison `better` (see
@select-better-def:203). Let $select(P)$ denote the result of the Rocq function
`select` (see @select-better-def:220) for a list of processes $P$, where
$select(P) = p$ represents `some p` and $select(P) = bot$ represents `none`. 

#listing(
  proofs-proc(
    ranges: (
      (203, 209),
      (220, 224),
    ),
  ),
  caption: [Rocq definitions for `select` and `better` functions in `proc.v`.],
  ref: "select-better-def",
)

==== P1. Selection soundness and completeness. 
The scheduler selects a process precisely when there is at least one runnable
process, and any selected process is runnable.

$
  select(P) = p <==> procs_RUNNABLE (P) eq.not emptyset \
  select(P) = p ==> p in procs_RUNNABLE (P) \
$

==== P2. Scheduling priority correctness.
The priority key of a process is

$ K(p) = (burst(p), creation(p), pid(p)) $

Keys are ordered lexicographically in increasing order of remaining burst time,
creation tick, and process identifier. The comparison function must agree with
this ordering, and the selection must minimize the priority key among runnable
processes.

$
  better(p, q) = "true" <==> K(p) ltx K(q) \
  select(P) = p ==> forall q in procs_RUNNABLE (P), K(p) ltex K(q) \
$

==== P3. Selection determinism.
For a nonempty candidate set and distinct process identifiers, the minimum
priority key identifies exactly one runnable process. Define the predicate
$minimum(P, p)$ that holds when $p$ has the minimum priority key in a given list
of processes $P$. That is,

$ minimum(P, p) <== p, q in procs_RUNNABLE (P), K(p) ltex K(q) $

We define the predicate $nodup(P)$ that holds when all process identifiers in a
given list of processes $P$ are distinct.

// TODO: find better formulation
$ nodup(P) <== (forall i,j < |P|, i eq.not j ==> pid(P_i) eq.not pid(P_j)) $

Then, for any process table with at least one runnable process, there must exist
a unique process $p$ with the minimum priority key in the list. That is,

$ nodup(P) and procs_RUNNABLE (P) != emptyset ==> exists ! p, minimum(P, p) $

Furthermore, if $Q$ is a permutation of $P$, denoted by the predicate $perm(P, Q)$,
then the scheduling result must remain identical.

$ nodup(P) and perm(P, Q) ==> select(P) = select(Q) $

=== System Properties

==== P4. System invariant preservation.
We define the predicate $valid(s)$ to hold when the following conditions are satisfied:

+ Process identifiers are distinct and bounded by the table length.
  $ nodup(proctable(s)) and forall p in proctable(s), pid(p) < |proctable(s)|. $

+ The processor is either idle with an empty set of running processes, or
  occupied by exactly one running process whose identifier matches $current(s)$.
  $ 
    (current(s) = bot and procs_RUNNING (proctable(s)) = emptyset) 
    or (exists p in proctable(s), current(s) = pid(p) and procs_RUNNING (proctable(s)) = {p})
  $

The initial state must satisfy $valid$, and every transition must preserve it.
Therefore, every reachable state must satisfy the system invariant.

$ valid(s_0) $
$ valid(s) and s step s' ==> valid(s') $
$ s_0 multistep s ==> valid(s) $

==== P5. Non-preemption.
Within the transition system, any running process with a positive remaining
burst retains the processor across a system transition. In particular, the
arrival of a process with a shorter burst cannot displace the running process.

$ 
  valid(s) and currproc(s, p) and burst(p) > 0 and s step s' \
  ==> exists q in proctable(s'), pid(q) = pid(p) and currproc(s', q)
$

==== P6. Burst accounting correctness.
For a valid state with a running process $p$ and a transition $s step_run s'$,
the updated process record must exist in the resulting table with exactly
one tick deducted from its remaining burst.

$ 
  valid(s) and currproc(s, p) and s step_run s' \
  ==> exists q in proctable(s'), q = (pid(p), procstate(p), creation(p), burst(p) - 1)
$

Furthermore, the current process remains the same, the system clock advances by
one tick, and all other processes retain their original records.

$ current(s') = current(s) and tick(s') = tick(s) + 1 $
$ forall q in proctable(s), pid(q) != pid(p) ==> q in proctable(s') $

==== P7. Process completion and dispatch.
When a running process exhausts its burst budget in a valid system state, an
exit transition must be enabled.

$ valid(s) and currproc(s, p) and burst(p) = 0 ==> exists s', s step_exit s' $

The resulting state of such an exit transition must satisfy

$ current(s') = bot and exists q in proctable(s'), pid(q) = pid(p) and procstate(q) = ZOMBIE $

Whenever the processor is idle and runnable processes exist, a dispatch
transition must be enabled.

$ 
  valid(s) and currproc(s) = bot and procs_RUNNABLE (proctable(s)) != emptyset \
  ==> exists s', s step_dispatch s'
$

For any such dispatch with $select(proctable(s)) = p$, the resulting system
must execute the selected process.

$ exists q in proctable(s'), pid(q) = pid(p) and currproc(s', q) $

These progress conditions concern the availability of exit and dispatch
transitions under their respective preconditions.
