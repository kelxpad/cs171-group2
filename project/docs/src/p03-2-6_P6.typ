#import "common.typ": *

==== P6. Burst accounting correctness. <property-6>
In Rocq, we represent $s step_run s'$ by `run_step` #rocq-ref("run_step").
Applying the `run` constructor gives $s step s'$, as shown in the
`run_step_is_step` lemma #rocq-ref("run_step_is_step").

Suppose that $s step s'$ and $tick(s') != tick(s)$. Since `dispatch`, `exit`,
and `arrive` leave the system tick unchanged, we must have $s step_run s'$.
This proves the `step_tick_is_run_step` lemma #rocq-ref("step_tick_is_run_step").

#block(width: 100%, breakable: false)[
  We first show that a `run` transition deducts exactly one tick from the
  remaining burst of the running process $p$.

  $
    valid(s) and currproc(s, p) and (s step_run s') \
    ==> exists q in proctable(s'), \
    (q = (pid(p), procstate(p), creation(p), burst(p) - 1) and burst(q) + 1 = burst(p))
  $
]

Let $r$ be the process that runs for one tick. By `run_step`,
$currproc(s, r)$ and $burst(r) > 0$. Since $p$ and $r$ are both running
in the valid state $s$, the `running_process_unique` corollary
#rocq-ref("running_process_unique") gives $p = r$.

Let $q$ be the record obtained by setting the remaining burst of $p$ to
$burst(p) - 1$. Since $nodup(proctable(s))$ and $p in proctable(s)$, the
`update_proclist_target` lemma #rocq-ref("update_proclist_target") gives
$q in proctable(s')$. By definition, `set_burst` preserves the identifier,
state, and creation tick. Since $burst(p) > 0$, we have
$burst(q) + 1 = (burst(p) - 1) + 1 = burst(p)$. This proves the
`run_deducts_one_tick` theorem #rocq-ref("run_deducts_one_tick").

#block(width: 100%, breakable: false)[
  We next show that the clock advances by one tick while the current PID
  and all other process records remain unchanged.

  $
    valid(s) and currproc(s, p) and (s step_run s') \
    ==> (current(s') = current(s)) and (tick(s') = tick(s) + 1) \
    and (forall q in proctable(s), pid(q) != pid(p) ==> q in proctable(s'))
  $
]

Again, let $r$ be the process that runs for one tick. Since $currproc(s, p)$
and $currproc(s, r)$ hold, $pid(r) = current(s) = pid(p)$. By the definition
of `run_step`, $current(s') = pid(r) = current(s)$ and $tick(s') = tick(s) + 1$.

Let $q in proctable(s)$ with $pid(q) != pid(p)$. Since $nodup(proctable(s))$
holds, the `update_proclist_map` lemma #rocq-ref("update_proclist_map")
expresses the update as a map that applies `set_burst` only to records
with identifier $pid(r)$. Since $pid(q) != pid(r)$, the map sends $q$ to
itself. Thus, $q in proctable(s')$. This proves the `run_preserves_rest`
theorem #rocq-ref("run_preserves_rest").

With both these parts, we have proven #link(<property-6>)[*Property 6*].
