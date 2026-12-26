#import "common.typ": *

==== P2. Scheduling priority correctness. <property-2>
The priority key of a process is

$ K(p) = (burst(p), creation(p), pid(p)) $

Keys are ordered lexicographically in increasing order of remaining burst time,
creation tick, and process identifier. The comparison function must agree with
this ordering, and the selection must minimize the priority key among runnable
processes.

$
  (better(p, q) = "true" <==> K(p) ltx K(q)) 
  and (select(P) = p ==> forall q in procs_RUNNABLE (P), K(p) ltex K(q)) \
$

First, we prove the left side of the property.

// TODO: explain proof
#missingfig[]

With this, we prove the biconditional. A similar proof is done in Rocq (see
@p2-l-proof).

#listing(
  proofs-main(
    ranges: (
      (135, 145),
    ),
  ),
  caption: [Rocq proof for the first part of *Property 2* in `main.v`.],
  ref: "p2-l-proof",
)

Next, we prove the right side of the property.

// TODO: explain proof
#missingfig[]

With this, we prove the implication. A similar proof is done in Rocq (see
@p2-r-proof).

#listing(
  proofs-main(
    ranges: (
      (179, 190),
    ),
  ),
  caption: [Rocq proof for the second part of *Property 2* in `main.v`.],
  ref: "p2-r-proof",
)

With both these parts, we have proven #link(<property-2>)[*Property 2*].
