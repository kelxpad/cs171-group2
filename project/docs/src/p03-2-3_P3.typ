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

Then, for any process table with distinct process identifiers and at least one
runnable process, there must exist a unique process $p$ with the minimum
priority key in the list. That is,

$ nodup(P) and procs_RUNNABLE (P) != emptyset ==> exists ! p, minimum(P, p) $

// TODO: check alignment with Rocq proof
Assume that the premises hold. By what we have shown in
#link(<property-1>)[*Property 1*], we know that
$select(P) = bot <==> procs_RUNNABLE (P) = emptyset$. Thus, by our
assumption, it must be the case that $select(P) = p$. We also know from
#link(<property-2>)[*Property 2*] that $p$ must have the minimum priority key in
$P$. Since we have that there are are no duplicate identifiers in $P$, $p$ is
unique. Therefore, the implication holds.

A similar proof is done in Rocq in the `minimum_priority_exists_unique` theorem
(`main.v`, Line 212).

We also say that if $Q$ is a permutation of $P$, denoted by the predicate
$perm(P, Q)$, then the scheduling result must remain identical.

$ nodup(P) and perm(P, Q) ==> select(P) = select(Q) $

// TODO: check alignment with Rocq proof
Assume that the premises hold. Suppose that we have $select(P) = p$ and
$select(Q) = q$, meaning both $procs_RUNNABLE (P)$ and $procs_RUNNABLE (Q)$ are
non-empty. By our assumption, $P$ and $Q$ are permutations of each other, and
thus contain the same elements. We have shown earlier that there must be a
unique minimum element in a process table with distinct process identifiers and
at least one runnable process. By #link(<property-2>)[*Property 2*], we know
that this minimum is what is chosen by `select`. Thus, it cannot be the case
that $p eq.not q$, since that would mean that $P$ and $Q$ have different minimum
processes when they have the same list of distinctly-identified elements.
Therefore, $select(P)$ must be equal to $select(Q)$.

A similar proof is done in Rocq in the `select_permutation` property (`main.v`,
Line 236).

With both these parts, we have proven #link(<property-3>)[*Property 3*].
