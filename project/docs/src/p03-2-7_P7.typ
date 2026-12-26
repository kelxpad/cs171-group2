#import "common.typ": *

==== P7. Process completion and dispatch. <property-7>
When a running process exhausts its burst budget in a valid system state, an
exit transition must be enabled.

$ valid(s) and currproc(s, p) and burst(p) = 0 ==> exists s', s step_exit s' $

// TODO: explain proof
#missingfig[]

Thus, we prove the implication. A similar proof is done in Rocq (see
\@p7-a-proof).

// TODO: insert code block
#missingfig[]
//#listing(
//  proofs-main(
//    ranges: (
//      (0, 0),
//    ),
//  ),
//  caption: [Rocq proof for the first part of *Property 7* in `main.v`.],
//  ref: "p7-a-proof",
//)

The resulting state of such an exit transition must satisfy

$ current(s') = bot and exists q in proctable(s'), pid(q) = pid(p) and procstate(q) = ZOMBIE $

Whenever the processor is idle and runnable processes exist, a dispatch
transition must be enabled.

$ 
  valid(s) and currproc(s) = bot and procs_RUNNABLE (proctable(s)) != emptyset \
  ==> exists s', s step_dispatch s'
$

// TODO: explain proof
#missingfig[]

Thus, we prove the implication. A similar proof is done in Rocq (see
\@p7-b-proof).

// TODO: insert code block
#missingfig[]
//#listing(
//  proofs-main(
//    ranges: (
//      (0, 0),
//    ),
//  ),
//  caption: [Rocq proof for the second part of *Property 7* in `main.v`.],
//  ref: "p7-b-proof",
//)

For any such dispatch with $select(proctable(s)) = p$, the resulting system
must execute the selected process.

$ exists q in proctable(s'), pid(q) = pid(p) and currproc(s', q) $

These progress conditions concern the availability of exit and dispatch
transitions under their respective preconditions.

With this, we have proven #link(<property-7>)[*Property 7*].
