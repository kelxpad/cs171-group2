#import "common.typ": *

==== P3. Selection determinism. <property-3>
We define the predicate $nodup(P)$ to hold when the process identifiers in
$P$ are distinct. That is, numbering the entries of $P$ from zero,

$
  nodup(P)  \
  <==> (forall i, j in NN, i < j < |P| ==> pid(P_i) eq.not pid(P_j))
$

In Rocq, this is expressed by `unique_pids` #rocq-ref("unique_pids"). We first show
that if $nodup(P)$ holds, a nonempty candidate list has exactly one best
process. That is,

$
  nodup(P) and procs_RUNNABLE (P) eq.not emptyset \
  ==> exists ! p, (p in procs_RUNNABLE (P) and isbest(P, p))
$

Assume that the premises hold. If $select(P) = bot$, then by
#link(<property-1>)[*Property 1*], $procs_RUNNABLE (P) = emptyset$, a
contradiction. Thus, $select(P) = p$ for some $p$. By `select_best`
#rocq-ref("select_best"), $p$ is runnable and satisfies $isbest(P, p)$. This
proves existence.

For uniqueness, suppose that $q in procs_RUNNABLE (P)$ also satisfies
$isbest(P, q)$. Applying $isbest(P, p)$ to $q$ and $isbest(P, q)$ to $p$ gives

$ better(q, p) = "false" and better(p, q) = "false" $

If their remaining burst times differed, the process with the shorter burst
would be preferred. With equal bursts, a difference in creation ticks would
favor the process created earlier. Hence, their creation ticks are also equal.
If their PIDs differed, the process with the lower PID would then be preferred.
Thus, $pid(p) = pid(q)$, as shown in the `better_tie_pid` lemma
#rocq-ref("better_tie_pid").

By `candidates_spec` #rocq-ref("candidates_spec"), $p, q in P$. Since
$nodup(P)$ holds,
`unique_pids_inj` #rocq-ref("unique_pids_inj") gives $p = q$. This proves the
`minimum_priority_unique` lemma #rocq-ref("minimum_priority_unique").

Combining these results gives the `minimum_priority_exists_unique` theorem
#rocq-ref("minimum_priority_exists_unique").

#block(width: 100%, breakable: false)[
  We write $perm(P, Q)$ when $Q$ is a permutation of $P$. We now show that
  permuting the process table preserves the scheduling result.

  $
    nodup(P) and perm(P, Q) \
    ==> select(P) = select(Q)
  $
]

Assume that the premises hold. By `candidates_spec`, a process belongs to the
candidate list precisely when it belongs to the process table and its state
is `RUNNABLE`. Since permuting the table preserves membership and the state of
each process, we have, for any $r$,

$ r in procs_RUNNABLE (P) <==> r in procs_RUNNABLE (Q) $

This is the `candidates_permutation_in` lemma
#rocq-ref("candidates_permutation_in"). We now consider the four possible
outcomes of the two selections.

#bycases(
  [
    $select(P) = bot$ and $select(Q) = bot$.

    The two results are equal.
  ],
  [
    $select(P) = bot$ and $select(Q) = q$.

    By #link(<property-1>)[*Property 1*], $procs_RUNNABLE (P) = emptyset$
    and $q in procs_RUNNABLE (Q)$. Thus, $q in procs_RUNNABLE (P)$, a
    contradiction.
  ],
  [
    $select(P) = p$ and $select(Q) = bot$.

    Similarly, $p in procs_RUNNABLE (P)$ implies $p in procs_RUNNABLE (Q)$,
    contradicting $procs_RUNNABLE (Q) = emptyset$.
  ],
  [
    $select(P) = p$ and $select(Q) = q$.

    By `select_best`, $p in procs_RUNNABLE (P)$ and $isbest(P, p)$ hold.
    Likewise, $q in procs_RUNNABLE (Q)$ and $isbest(Q, q)$ hold.

    By `candidates_permutation_in`, $q in procs_RUNNABLE (P)$. Furthermore,
    any $r in procs_RUNNABLE (P)$ also belongs to $procs_RUNNABLE (Q)$.
    Thus, $isbest(Q, q)$ gives $better(r, q) = "false"$ for every such $r$,
    so $isbest(P, q)$ holds. Applying `minimum_priority_unique` to $P$ gives
    $p = q$.
  ],
)

Therefore, $select(P) = select(Q)$, as shown in the `select_permutation`
theorem #rocq-ref("select_permutation").

With both these parts, we have proven #link(<property-3>)[*Property 3*].
