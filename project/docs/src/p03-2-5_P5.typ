#import "common.typ": *

==== P5. Non-preemption. <property-5>
Within the transition system, any running process with a positive remaining
burst retains the processor across a system transition. In particular, the
arrival of a process with a shorter burst cannot displace the running process.

$ 
  valid(s) and currproc(s, p) and burst(p) > 0 and s step s' \
  ==> exists q in proctable(s'), pid(q) = pid(p) and currproc(s', q)
$

// TODO: explain proof
#missingfig[]

Thus, we prove the implication. A similar proof is done in Rocq (see
@p5-proof).

#listing(
  proofs-main(
    ranges: (
      (390, 422),
    ),
  ),
  caption: [Rocq proof for *Property 5* in `main.v`.],
  ref: "p5-proof",
)

With this, we have proven #link(<property-5>)[*Property 5*].
