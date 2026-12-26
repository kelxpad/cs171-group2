#import "common.typ": *

==== P6. Burst accounting correctness. <property-6>
For a valid state with a running process $p$ and a transition $s step_run s'$,
the updated process record must exist in the resulting table with exactly
one tick deducted from its remaining burst.

$ 
  valid(s) and currproc(s, p) and s step_run s' \
  ==> exists q in proctable(s'), q = (pid(p), procstate(p), creation(p), burst(p) - 1)
$

// TODO: explain proof
#missingfig[]

Thus, we prove the implication. A similar proof is done in Rocq (see
\@p6-a-proof).

// TODO: insert code block
#missingfig[]
//#listing(
//  proofs-main(
//    ranges: (
//      (0, 0),
//    ),
//  ),
//  caption: [Rocq proof for the first part of *Property 6* in `main.v`.],
//  ref: "p6-a-proof",
//)

Furthermore, the current process remains the same, the system clock advances by
one tick, and all other processes retain their original records.

$
  current(s') = current(s) and tick(s') = tick(s) + 1 \
  and forall q in proctable(s), pid(q) != pid(p) ==> q in proctable(s') \
$

// TODO: explain proof
#missingfig[]

Thus, we prove the implication. A similar proof is done in Rocq (see
\@p6-b-proof).

// TODO: insert code block
#missingfig[]
//#listing(
//  proofs-main(
//    ranges: (
//      (0, 0),
//    ),
//  ),
//  caption: [Rocq proof for the second part of *Property 6* in `main.v`.],
//  ref: "p6-b-proof",
//)

With this, we have proven #link(<property-6>)[*Property 6*].
