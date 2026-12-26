#import "common.typ": *

==== P3. Selection determinism. <property-3>
For a nonempty candidate set and distinct process identifiers, the minimum
priority key identifies exactly one runnable process. Define the predicate
$minimum(P, p)$ that holds when $p$ has the minimum priority key in a given list
of processes $P$. That is,

$ minimum(P, p) <== p, q in procs_RUNNABLE (P), K(p) ltex K(q) $

We define the predicate $nodup(P)$ that holds when all process identifiers in a
given list of processes $P$ are distinct. That is,

// TODO: find better formulation
$ nodup(P) <== (forall i,j < |P|, i eq.not j ==> pid(P_i) eq.not pid(P_j)) $

Then, for any process table with at least one runnable process, there must exist
a unique process $p$ with the minimum priority key in the list. That is,

$ nodup(P) and procs_RUNNABLE (P) != emptyset ==> exists ! p, minimum(P, p) $

// TODO: explain proof
#missingfig[]

With this, we prove the implication. A similar proof is done in Rocq (see
@p3-a-proof).

#listing(
  proofs-main(
    ranges: (
      (212, 223),
    ),
  ),
  caption: [Rocq proof for the first part of *Property 3* in `main.v`.],
  ref: "p3-a-proof",
)

Furthermore, if $Q$ is a permutation of $P$, denoted by the predicate $perm(P, Q)$,
then the scheduling result must remain identical.

$ nodup(P) and perm(P, Q) ==> select(P) = select(Q) $

// TODO: explain proof
#missingfig[]

With this, we prove the implication. A similar proof is done in Rocq (see
@p3-b-proof).

#listing(
  proofs-main(
    ranges: (
      (236, 260),
    ),
  ),
  caption: [Rocq proof for the second part of *Property 3* in `main.v`.],
  ref: "p3-b-proof",
)

With both these parts, we have proven #link(<property-3>)[*Property 3*].
