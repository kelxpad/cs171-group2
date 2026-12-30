#import "common.typ": *

==== P7. Process completion and dispatch. <property-7>
In Rocq, `exit_step` #rocq-ref("exit_step") and `dispatch_step`
#rocq-ref("dispatch_step") represent $s step_exit s'$ and $s step_dispatch s'$,
respectively. In either case, applying the corresponding constructor gives
$s step s'$, as shown in the `exit_step_is_step` #rocq-ref("exit_step_is_step") and
`dispatch_step_is_step` #rocq-ref("dispatch_step_is_step") lemmas.

Only `exit` can make an occupied processor idle. Both `dispatch` and `run`
set $current(s')$ to a PID, while `arrive` leaves it unchanged. This proves
the `step_to_idle_is_exit_step` lemma #rocq-ref("step_to_idle_is_exit_step").

If the processor goes from idle to occupied, the transition must be a
`dispatch`. A `run` step requires a running process, `exit` sets
$current(s') = bot$, and `arrive` leaves $current(s') = current(s) = bot$.
This proves the `step_from_idle_is_dispatch_step` lemma
#rocq-ref("step_from_idle_is_dispatch_step").

#block(width: 100%, breakable: false)[
  When a running process exhausts its burst budget, an exit transition is
  enabled. That is,

  $
    currproc(s, p) and (burst(p) = 0) ==> exists s', s step_exit s'
  $
]

Since $burst(p) = 0$, `has_burst` does not hold for $p$. Together with
$currproc(s, p)$, this gives the premises of `exit_step`. To construct $s'$,
we use `update_proclist` #rocq-ref("update_proclist") to set the state of
the first record with identifier $pid(p)$ to `ZOMBIE`. We set
$current(s') = bot$ and leave the system tick unchanged. This proves the
`exit_enabled` theorem #rocq-ref("exit_enabled").

#block(width: 100%, breakable: false)[
  An exit from a valid state leaves the processor idle and the exiting
  process in the table as a `ZOMBIE`.

  $
    valid(s) and currproc(s, p) and (s step_exit s') \
    ==> (current(s') = bot) and (exists q in proctable(s'), pid(q) = pid(p) and procstate(q) = ZOMBIE)
  $
]

Let $r$ be the exiting process. Since $currproc(s, p)$ and $currproc(s, r)$
hold, $pid(r) = current(s) = pid(p)$. By `exit_step`, $current(s') = bot$.
Let $q$ be the record obtained by setting the state of $r$ to `ZOMBIE`.
Since $nodup(proctable(s))$ and $r in proctable(s)$, `update_proclist_target`
#rocq-ref("update_proclist_target") gives $q in proctable(s')$. By `set_state`,
$pid(q) = pid(r) = pid(p)$ and $procstate(q) = ZOMBIE$. This proves the
`exit_makes_zombie` theorem #rocq-ref("exit_makes_zombie").

#block(width: 100%, breakable: false)[
  Whenever the processor is idle and a runnable process exists, a dispatch
  transition is enabled. That is,

  $
    (current(s) = bot) and (procs_RUNNABLE (proctable(s)) != emptyset) \
    ==> exists s', s step_dispatch s'
  $
]

If $select(proctable(s)) = bot$, then `select_none` #rocq-ref("select_none")
gives $procs_RUNNABLE (proctable(s)) = emptyset$, a contradiction.
Thus, $select(proctable(s)) = p$ for some $p$. By
`select_best` #rocq-ref("select_best"), $p$ belongs to the candidate list,
so `candidates_spec` #rocq-ref("candidates_spec") gives $p in proctable(s)$.

Since $current(s) = bot$, the premises of `dispatch_step` hold. To construct
$s'$, we use `update_proclist` to set the state of the first record with
identifier $pid(p)$ to `RUNNING`. We set $current(s') = pid(p)$ and leave
the system tick unchanged. This proves the `dispatch_enabled` theorem
#rocq-ref("dispatch_enabled").

#block(width: 100%, breakable: false)[
  Finally, we show that after a dispatch from a valid state, the selected
  process is running.

  $
    valid(s) and (select(proctable(s)) = p) and (s step_dispatch s') \
    ==> exists q in proctable(s'), (pid(q) = pid(p) and currproc(s', q))
  $

  Let $r$ be the process dispatched in this transition. By the definition
  of `dispatch_step`, $select(proctable(s)) = r$ and $r in proctable(s)$.
  Since $select(proctable(s)) = p$, we have $r = p$.

  Let $q$ be the record obtained by setting the state of $p$ to `RUNNING`.
  Then $pid(q) = pid(p)$, $current(s') = pid(q)$, and $procstate(q) = RUNNING$.
  Since $nodup(proctable(s))$ and $p in proctable(s)$, `update_proclist_target`
  gives $q in proctable(s')$. Thus, $currproc(s', q)$ holds. This proves the
  `dispatch_runs_selected` theorem #rocq-ref("dispatch_runs_selected").
]

An enabled transition need not be taken. Thus, these results alone do not
guarantee eventual exit or dispatch.

With this, we have proven #link(<property-7>)[*Property 7*].
