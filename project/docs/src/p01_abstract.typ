#import "common.typ": *

This study uses Rocq to verify seven properties of a non-preemptive Shortest
Job First (SJF) scheduler. In the single-processor model, a process is selected
if and only if one is runnable. Among runnable processes, the scheduler
favors the shortest remaining burst time, then the earliest creation time,
and finally the lowest process identifier. Distinct process identifiers make
this choice independent of table order. A running process retains the
processor while its remaining burst is positive, even if a shorter job
arrives. The proofs also cover burst accounting and the conditions for
dispatch and exit.
