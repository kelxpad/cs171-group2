#import "common.typ": *

== Properties

We now describe the properties of our system. All properties are universally
quantified over their free variables.

=== Scheduling Properties

Let $better(p, q)$ denote the Boolean priority comparison `better` (`proc.v`,
Line 203). Let $select(P)$ denote the result of the Rocq function `select`
(`proc.v`, Line 220) for a list of processes $P$, where $select(P) = p$
represents `some p` and $select(P) = bot$ represents `none`. 

#include "p03-2-1_P1.typ"
#include "p03-2-2_P2.typ"
#include "p03-2-3_P3.typ"

=== System Properties

#include "p03-2-4_P4.typ"
#include "p03-2-5_P5.typ"
#include "p03-2-6_P6.typ"
#include "p03-2-7_P7.typ"
