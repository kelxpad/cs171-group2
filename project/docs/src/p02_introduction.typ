#import "common.typ": *

= Introduction

CS 140, the operating systems course at the University of the Philippines Diliman, uses xv6, a Unix-like teaching operating system, in its laboratory exercises. One of the fundamental responsibilities of an operating system is CPU scheduling, which determines how processor time is allocated among runnable processes. The default scheduler in xv6 follows the Round Robin (RR) policy, which allocates CPU time cyclically among runnable processes.

Project 1 of CS 140 requires students to extend xv6 with a modified Shortest Time to Completion First (STCF) scheduler, progressively introducing preemption, starvation mitigation, and two-tier group scheduling. This study focuses on Phase 1 of the project, which implements a non-preemptive form of STCF, effectively Shortest Job First (SJF). At each scheduling decision, the scheduler selects the runnable process with the shortest remaining burst time, breaking ties by earlier creation time and then by lower process identifier (PID).#footnote[Department of Computer Science, University of the Philippines Diliman, _CS 140 Project 1: Two-Tier Grouped STCF Scheduler_, secs. 2.3 and 4.1.1.]

Establishing the correctness of the scheduler requires reasoning about process selection as well as changes to the process table during execution. We formalize the behavior of the Phase 1 scheduler in Rocq (Coq) using a simplified model of a single-processor system. We examine whether the model selects a process exactly when a runnable process exists, selects the minimum under the specified ordering, and preserves ongoing execution when new processes arrive while the current process has a positive remaining burst time.
