#import "common.typ": *

= Conclusion

This paper presents a simple formal verification of the properties of a
non-preemptive Shortest Job First scheduler, modelled through a process
selection function and a set of transitions between system states, and proves
that the policy is correctly performed.

This topic can be further extended to cover the full suite of attributes to be
checked for a scheduler, or other related scheduling policies, such as in
@fatima-2026, or to the higher phases in the CS 140 Project 1 specifications,
which deal with a Shortest Time to Completion First (STCF) scheduler, as well as
a Group STCF scheduler, both having their own behaviours and features,
particularly with regard to fairness and starvation mitigation.
