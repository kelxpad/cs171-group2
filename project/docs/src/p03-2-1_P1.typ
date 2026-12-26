#import "common.typ": *

==== P1. Selection soundness and completeness. <property-1>
The scheduler selects a process precisely when there is at least one runnable
process, and any selected process is runnable.

$
  (select(P) = p <==> procs_RUNNABLE (P) eq.not emptyset) 
  and (select(P) = p ==> p in procs_RUNNABLE (P)) \
$

First, we prove the left side of this property. Specifically, we prove the
equivalent proposition: the scheduler selects nothing if and only if there are
no runnable processes.#footnote[We leave the derivation of this equivalence as an
exercise to the reader.] That is,

$ select(P) = bot <==> procs_RUNNABLE (P) = emptyset $

We look at the two cases for $procs_RUNNABLE (P)$:

#bycases(
  [
    $procs_RUNNABLE (P)$ is empty

    By the Rocq implementation, `select` takes from `candidates`, which is stated
    in @model-sys as being equivalent to $procs_RUNNABLE (P)$. As such, $select(P) = bot$
    since $procs_RUNNABLE (P) = emptyset$, thus proving the $<==$ direction.

    Next, we again consider the Rocq implementation. Of the two branches in the
    match, `select` only returns `none` when `candidates` is empty. As such, if
    $select(P) = bot$, then `candidates` must be empty---that is, 
    $procs_RUNNABLE (P) = emptyset$---thus proving the $==>$ direction.

    Therefore, the biconditional holds.
  ],
  [
    $procs_RUNNABLE (P)$ is non-empty

    For the $<==$ direction, our assumption for this case makes the antecedent
    false, which makes the implication true.

    Next, we again consider the Rocq implementation. `select` only returns `some p`
    when `candidates` has at least one element. As such, $select(P) = bot$ cannot
    be true when $procs_RUNNABLE (P)$ is non-empty. Thus, for the $==>$ direction,
    the antecedent is also false, which makes the implication true.

    Therefore, the biconditional holds.
  ],
)

With this, we prove the biconditional. A similar proof is done in Rocq (see
@p1-l-proof).

#listing(
  proofs-main(
    ranges: (
      (16, 23),
    ),
  ),
  caption: [Rocq proof for the first part of *Property 1* in `main.v`.],
  ref: "p1-l-proof",
)

Next, we prove the right side of the property.

// TODO: explain proof
#missingfig[]

With this, we prove the implication. A similar proof is done in Rocq (see
@p1-r-proof).

#listing(
  proofs-main(
    ranges: (
      (121, 130),
    ),
  ),
  caption: [Rocq proof for the second part of *Property 1* in `main.v`.],
  ref: "p1-r-proof",
)

With both these parts, we have proven #link(<property-1>)[*Property 1*].
