#import "common.typ": *

==== P5. Non-preemption. <property-5>
Within the transition system, any running process with a positive remaining
burst retains the processor across a system transition. In particular, the
arrival of a process with a shorter burst cannot displace the running process.

$ 
  valid(s) and currproc(s, p) \
  and (burst(p) > 0) and (s step s') \
  ==> (exists q in proctable(s'), pid(q) = pid(p)) \
  and currproc(s', q)
$

We look at each transition:

#bycases(
  [
    $s step_dispatch s'$

    // TODO: check alignment with Rocq proof
    Assume that the premises hold. For $s step_dispatch s'$ to exist, 
    it must be the case that $current(s) = bot$. This contradicts the assumption
    that $s$ has a currently running process $p$. Therefore, the antecedent is
    false, which makes the implication true.
  ],
  [
    $s step_run s'$

    // TODO: check alignment with Rocq proof
    Assume that the premises hold. When we decrement the remaining burst of $p$
    in $proctable(s')$ and increment the system tick $tick(s')$, no changes are
    made to the current process, nor the process states and the identifiers in
    the process table. Therefore, by the post-condition of the `dispatch` step,
    there must be some process $q = (pid(p), procstate(p), creation(p), burst(p) - 1)$
    in $proctable(s')$, and that $currproc(s', q)$ must hold, thus proving the
    implication.
  ],
  [
    $s step_exit s'$

    // TODO: check alignment with Rocq proof
    Assume that the premises hold. For $s step_exit s'$ to exist, it
    must be the case that $burst(p) = 0$. This contradicts the assumption
    that $p$ must have a positive remaining burst. Therefore, the antecedent is
    false, which makes the implication true.
  ],
  [
    $s step_arrive s'$

    // TODO: check alignment with Rocq proof
    Assume that the premises hold. When we prepend
    $p' = (|proctable(s)|, RUNNABLE, tick(s), b)$ to the process table, no change
    is made to the process states nor the current running process. By the
    post-condition of the `arrive` step, $proctable(s') = p' :: proctable(s)$.
    By our assumption, since $s$ had a currently running process $p$, then
    it should still exist in $proctable(s')$, thus proving the implication.
  ],
)

A similar proof is done in Rocq in the `non_preemption` theorem
#rocq-ref("non_preemption").

With this, we have proven #link(<property-5>)[*Property 5*].
