#import "common.typ": *

==== P5. Non-preemption. <property-5>
Within the transition system, any running process with a positive remaining
burst retains the processor across a system transition. In particular, the
arrival of a process with a shorter burst cannot displace the running process.

$ 
  valid(s) and currproc(s, p) \
  and (burst(p) > 0) and (s step s') \
  ==> exists q in proctable(s'), \
  (pid(q) = pid(p) and currproc(s', q))
$

Assume that $valid(s)$ holds and that $s step s'$. Applying the
`step_preserves_valid_system` theorem #rocq-ref("step_preserves_valid_system")
from #link(<property-4>)[*Property 4*] gives $valid(s')$.

To prove `is_preserved` #rocq-ref("is_preserved"), let $p$ be any process
such that $currproc(s, p)$ and $burst(p) > 0$. Thus, $current(s) = pid(p)$,
$p in proctable(s)$, and $procstate(p) = RUNNING$.

We first show that $current(s') = pid(p)$ by considering each transition.

#bycases(
  [
    $s step_dispatch s'$

    For $s step_dispatch s'$ to hold, we must have $current(s) = bot$.
    This contradicts $current(s) = pid(p)$.
  ],
  [
    $s step_run s'$

    Let $r$ be the process that runs for one tick. Since $currproc(s, r)$
    holds, $current(s) = pid(r)$. The `run` step sets $current(s') = pid(r)$.
    Thus, $current(s') = current(s) = pid(p)$.
  ],
  [
    $s step_exit s'$

    Let $r$ be the exiting process. Then $currproc(s, r)$ holds and
    $burst(r) = 0$. Thus, $p, r in proctable(s)$ and
    $pid(p) = current(s) = pid(r)$. Since $valid(s)$ implies
    $nodup(proctable(s))$, the `unique_pids_inj` lemma
    #rocq-ref("unique_pids_inj") gives $p = r$. Hence, $burst(p) = 0$,
    contradicting $burst(p) > 0$.
  ],
  [
    $s step_arrive s'$

    The `arrive` step leaves the current process identifier unchanged.
    Thus, $current(s') = current(s) = pid(p)$.
  ],
)

We have thus shown that $current(s') = pid(p)$. Since $valid(s')$ holds,
the second clause of `running_consistent` #rocq-ref("running_consistent")
gives a process $q in proctable(s')$ such that $pid(q) = pid(p)$ and
$procstate(q) = RUNNING$. Substituting $pid(q)$ for $pid(p)$ gives
$current(s') = pid(q)$. Thus, $currproc(s', q)$ holds. This proves the
`non_preemption` theorem #rocq-ref("non_preemption").

With this, we have proven #link(<property-5>)[*Property 5*].
