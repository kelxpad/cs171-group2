#import "common.typ": *

==== P4. System invariant preservation. <property-4>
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

First, we prove the base case. By definition, $s_0 = ([], bot, 0)$.

+ Since the process table is emtpy, the first condition is vacuously true.
+ Again, since the process table is empty, there are no runnable processes.
  There is also no process currently being run. Thus, $s_0$ matches the left
  part of the second condition, where $current(s) = bot$ and
  $procs_RUNNING (proctable(s)) = emptyset$.

Therefore, $valid(s_0)$ holds. A similar proof is done in Rocq (see
@p4-a-proof).

#listing(
  proofs-main(
    ranges: (
      (265, 275),
    ),
  ),
  caption: [Rocq proof for the first part of *Property 4* in `main.v`.],
  ref: "p4-a-proof",
)

Next, we prove that every system transition preserves state validity. We look at
each transition:

#bycases(
  [
    $s step_dispatch s'$

    // TODO: explain proof
    #missingfig[]
  ],
  [
    $s step_run s'$

    // TODO: explain proof
    #missingfig[]
  ],
  [
    $s step_exit s'$

    // TODO: explain proof
    #missingfig[]
  ],
  [
    $s step_arrive s'$

    // TODO: explain proof
    #missingfig[]
  ],
)

Therefore, every system transition preserves state validity. A similar proof is
done in Rocq (see @p4-b-proof).

// TODO: partition proof into readable code block sections

#listing(
  proofs-main(
    ranges: (
      (277, 279),
    ),
  ),
  caption: [Rocq proof for the second part of *Property 4* in `main.v`.],
  ref: "p4-b-proof",
)

Lastly, we prove that any state reachable from the initial state is a valid
state.

// TODO: explain proof
#missingfig[]

// TODO: come up with "Therefore, ..." phrasing
//       is this the inductive step?
A similar proof is done in Rocq (see @p4-c-proof).

// TODO: partition proof into readable code block sections

#listing(
  proofs-main(
    ranges: (
      (363, 370),
    ),
  ),
  caption: [Rocq proof for the third part of *Property 4* in `main.v`.],
  ref: "p4-c-proof",
)

With this, we have proven #link(<property-4>)[*Property 4*].
