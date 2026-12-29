#import "common.typ": *

== Properties

We now describe the properties of our system. All properties are universally
quantified over their free variables.

=== Scheduling Properties

Let $better(p, q)$ denote the Boolean priority comparison `better` (`proc.v`,
Line 190). We say that $p$ is preferred to $q$ if $better(p, q) = "true"$.
The scheduler prefers the process with the shorter remaining burst time,
breaking ties by earlier creation tick and then by lower PID.

We write $a :: T$ for the list with first element $a$ followed by the list $T$.
Let $best(b, L)$ denote the result of the Rocq function `best` (`proc.v`,
Line 198) with initial candidate $b$ and remaining list $L$. If $L$ is empty,
the function returns $b$. If $L = a :: T$, it returns $best(a, T)$ when
$better(a, b) = "true"$ and $best(b, T)$ otherwise.

Let $select(P)$ denote the result of the Rocq function `select` (`proc.v`,
Line 207) for a list of processes $P$, where $select(P) = p$ represents
`some p` and $select(P) = bot$ represents `none`. As described in @model-sys,
`candidates` lists the processes in $procs_RUNNABLE (P)$.

#include "p03-2-1_P1.typ"
#include "p03-2-2_P2.typ"
#include "p03-2-3_P3.typ"

=== System Properties

#include "p03-2-4_P4.typ"
#include "p03-2-5_P5.typ"
#include "p03-2-6_P6.typ"
#include "p03-2-7_P7.typ"
