#import "common.typ": *

= Results and Discussion

We have proven the following properties of the SJF scheduling policy:

+ the scheduler will select a runnable process from the process table if there
  is one available;
+ the selected process is the most preferred under the criteria of the
  scheduler (#ie the one with the least burst time, with ties broken by earliest
  creation time, then lowest process identifier);
+ there is at most one most preferred process, and that the scheduler will
  select this process no matter the traversal order of the process table;
+ every transition that a system state can undergo---#ie the arrival
  of a new process, the dispatch of the selected process in an idle system, the
  running of a process for one system tick, and the exiting of a finished
  process---preserves the system invariant through the transition;
+ no transition ever replaces the currently running process so long as that
  process has not yet finished running (#ie reached zero burst);
+ the running of a process properly updates the process record with the
  decremented burst time; and
+ the dispatch and exiting of processes follows the stated pre- and
  post-conditions.

Thus, the scheduler performs the scheduling policy according to the
specified behaviour.

It is to be stated that this paper does not cover the full extent of attributes
that are usually associated with scheduler correctness, such as fairness and
starvation mitigation. There are also features within the usual implementation
of `xv6` process scheduling that are not represented in the model due to
limitations in scope; chiefly, pre-emption and processes going to sleep or
yielding early. Finally, the model used in this paper is not made to correspond
with an actual C code scheduler, such as one actually submitted for Phase 1 of
CS 140 Project 1.
