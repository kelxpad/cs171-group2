#import "common.typ": *

= Introduction

One of the fundamental responsibilities of an operating system is CPU
scheduling, which determines how processor time is allocated among runnable
processes. In a small teaching operating system such as `xv6`, a simple
scheduling policy is employed: a Round Robin (RR) policy which allocates CPU
time cyclically among runnable processes.

Project 1 of the CS 140 course requires students to extend `xv6`'s scheduler,
progressively introducing more functionality. This study focuses on Phase 1 of
the project @project-specs[Sec. 4.1.1], which implements what is essentially a
Shortest Job First (SJF) scheduler. At each scheduling decision, the scheduler
selects the runnable process with the shortest remaining burst time, breaking
ties by earlier creation time and then by lower process identifier (PID) @project-specs[Sec. 2.3].

Establishing the correctness of the scheduler requires reasoning about process
selection as well as changes to the process table during execution. We formalize
the behavior of the Phase 1 scheduler in Rocq (Coq) using a simplified model of
a single-processor system. We examine whether the model selects a process
exactly when a runnable process exists, selects the minimum under the specified
ordering, and preserves ongoing execution when new processes arrive while the
current process has a positive remaining burst time.
