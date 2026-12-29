#import "common.typ": *

==== P4. System invariant preservation. <property-4>
We define the predicate $valid(s)$ to hold when the following conditions are satisfied:

+ Process identifiers are distinct and bounded by the table length.
  $ nodup(proctable(s)) and (forall p in proctable(s), pid(p) < |proctable(s)|). $

+ The processor is either idle with an empty set of running processes, or
  occupied by exactly one running process whose identifier matches $current(s)$.
  $ 
    (current(s) = bot and procs_RUNNING (proctable(s)) = emptyset) \
    or (exists p in proctable(s), current(s) = pid(p) and procs_RUNNING (proctable(s)) = {p})
  $

The initial state must satisfy $valid$, and every transition must preserve it.
Therefore, every reachable state must satisfy the system invariant.

$ valid(s_0) $
$ valid(s) and s step s' ==> valid(s') $
$ s_0 multistep s ==> valid(s) $

First, we prove the base case. By definition, $s_0 = ([], bot, 0)$.

+ Since the process table is emtpy, the first condition is vacuously true.
+ Again, since the process table is empty, there are no runnable processes.
  There is also no process currently being run. Thus, $s_0$ matches the left
  part of the second condition, where $current(s) = bot$ and
  $procs_RUNNING (proctable(s)) = emptyset$.

Therefore, $valid(s_0)$ holds. A similar proof is done in Rocq in the
`empty_system_valid` theorem #rocq-ref("empty_system_valid").

Next, we prove that every system transition preserves state validity. We look at
each transition:

#bycases(
  [
    $s step_dispatch s'$

    // TODO: check alignment with Rocq proof
    Assume that the premises hold. For $s step_dispatch s'$ to exist, 
    it must be the case that $current(s) = bot$ and $select(proctable(s)) = p$.
    Thus, by the definition of $valid$, we have that there are no duplicates in
    $proctable(s)$, that each process identifier is bounded by the length of
    $proctable(s)$, and that $procs_RUNNING (proctable(s)) = emptyset$. 

    When we set $procstate(p) = RUNNING$ in $proctable(s')$, only one process is
    modified to have the `RUNNING` state. Thus, we can be certain that
    $procs_RUNNING (proctable(s')) = {p}$. When we assign $current(s') = pid(p)$,
    $s'$ now fulfills the right part of the second condition. No changes have
    been made to the identifiers in the process table so the first condition is
    still fulfilled. Therefore, $valid(s')$ holds.
  ],
  [
    $s step_run s'$

    // TODO: check alignment with Rocq proof
    Assume that the premises hold. For $s step_run s'$ to exist, it
    must be the case that $currproc(s, p)$ and $burst(p) > 0$. Thus, by the
    definition of $valid$, we have that there are no duplicates in
    $proctable(s)$, that each process identifier is bounded by the length of
    $proctable(s)$, and that $procs_RUNNING (proctable(s)) = {p}$. 

    When we decrement the remaining burst of $p$ in $proctable(s')$ and
    increment the system tick $tick(s')$, no changes are made to the current
    process, nor the process states and the identifiers in the process table,
    meaning the first and second conditions are still fulfilled. Therefore,
    $valid(s')$ holds.
  ],
  [
    $s step_exit s'$

    // TODO: check alignment with Rocq proof
    Assume that the premises hold. For $s step_exit s'$ to exist, it
    must be the case that $currproc(s, p)$ and $burst(p) = 0$. Thus, by the
    definition of $valid$, we have that there are no duplicates in
    $proctable(s)$, that each process identifier is bounded by the length of
    $proctable(s)$, and that $procs_RUNNING (proctable(s)) = {p}$. 

    When we set $procstate(p) = ZOMBIE$ and $current(s') = bot$, we make it so
    that $procs_RUNNING (proctable(s')) = emptyset$, which fulfills the left
    part of the second condition. No changes have been made to the identifiers
    in the process table so the first condition is still fulfilled. Therefore,
    $valid(s')$ holds.
  ],
  [
    $s step_arrive s'$

    // TODO: check alignment with Rocq proof
    Assume that the premises hold. No conditions need to be met for 
    $s step_arrive s'$ to exist. By the definition of $valid$, we have that
    there are no duplicates in $proctable(s)$, that each process identifier is
    bounded by the length of $proctable(s)$. 

    Thus, when we prepend $p = (|proctable(s)|, RUNNABLE, tick(s), b)$ to the
    process table, we increment the length of the process table by one.
    Therefore, the boundedness condition is maintained. Furthermore, because of
    the boundedness condition, it is guaranteed that there is no other process
    with the same identifier as the newly added $p$, therefore maintaining the
    distinctness condition. Lastly, since no change is made to the process
    states nor the current running process, then the second condition for $valid$
    remains unaffected by the state transition, and is thus maintained.
    Therefore, $valid(s')$ holds.
  ],
)

Therefore, every system transition preserves state validity. A similar proof is
done in Rocq in the `step_preserves_valid_system` theorem
#rocq-ref("step_preserves_valid_system").
Thus, we can conclude by structural induction that any state reachable from the
initial state through a series of state transitions is valid. A similar proof is
done in Rocq in the `reachable_valid` theorem #rocq-ref("reachable_valid").

With this, we have proven #link(<property-4>)[*Property 4*].
