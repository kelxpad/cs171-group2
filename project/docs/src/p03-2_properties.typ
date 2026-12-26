#import "common.typ": *

== Properties

We now describe the properties of our system. All properties are universally
quantified over their free variables.

=== Scheduling Properties

Let $better(p, q)$ denote the Boolean priority comparison `better` (see
@select-better-def:203). Let $select(P)$ denote the result of the Rocq function
`select` (see @select-better-def:220) for a list of processes $P$, where
$select(P) = p$ represents `some p` and $select(P) = bot$ represents `none`. 

#listing(
  proofs-proc(
    ranges: (
      (203, 224),
    ),
  ),
  caption: [Rocq definitions for `select` and `better` functions in `proc.v`.],
  ref: "select-better-def",
)

#include "p03-2-1_P1.typ"
#include "p03-2-2_P2.typ"
#include "p03-2-3_P3.typ"

=== System Properties

#include "p03-2-4_P4.typ"
#include "p03-2-5_P5.typ"
#include "p03-2-6_P6.typ"
#include "p03-2-7_P7.typ"
