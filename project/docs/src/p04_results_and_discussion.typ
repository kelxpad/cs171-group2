#import "common.typ": *

= Results and Discussion

In our single-processor model, we have proven seven properties of the SJF
scheduler.

+ The scheduler selects a process precisely when a runnable process exists.
+ It selects the runnable process with the shortest remaining burst time,
  breaking ties by earlier creation time and then by lower PID.
+ If PIDs are distinct, the choice of process is unique and independent
  of the order of entries in the process table.
+ The initial state satisfies the system invariant, and every transition
  preserves it.
+ A running process retains the processor while its remaining burst is positive.
+ Each `run` transition advances the clock and reduces the remaining burst
  of the running process by one tick.
+ A running process may exit when its burst reaches zero, leaving the
  processor idle. When the processor is idle and a runnable process exists,
  the scheduler may dispatch the selected process, setting its state to
  `RUNNING`.

By #link(<property-4>)[*Property~4*], the PIDs are distinct in every state
reachable from $s_0$, as required by #link(<property-3>)[*Property~3*].
Suppose, for instance, that two processes, each with a burst of two ticks,
arrive in succession in an initially empty system. Both have creation tick $0$
since `arrive` does not advance the clock. The second arrival places the process
with PID $1$ at the head of the table. In either traversal order, the
scheduler selects the process with PID $0$.

Suppose further that a third process with a burst of one tick arrives
immediately after dispatch. By #link(<property-1>)[*Property~1*] and
#link(<property-2>)[*Property~2*], applying `select` to the resulting table
gives the third process. By #link(<property-5>)[*Property~5*], however, the
process with PID $0$ retains the processor. It takes exactly two `run`
transitions to exhaust its burst (#link(<property-6>)[*Property~6*]).
Only then can it exit and leave the processor idle for another dispatch
(#link(<property-7>)[*Property~7*]).

These results do not guarantee eventual exit or dispatch, fairness, or
freedom from starvation. The model excludes pre-emption and does
not allow processes to sleep or yield early. The proofs apply only to this
model. Verifying a C implementation of the Phase 1 scheduler in `xv6` for
CS 140 Project 1 is beyond the scope of this paper.
