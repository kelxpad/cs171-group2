void
scheduler(void)
{
  struct proc *p;
  struct cpu *c = mycpu();

  c->proc = 0;
  for(;;){
    // The most recent process to run may have had interrupts
    // turned off; enable them to avoid a deadlock if all
    // processes are waiting. Then turn them back off
    // to avoid a possible race between an interrupt
    // and wfi.
    intr_on();
    intr_off();

    int found = 0;
    // Find the RUNNABLE process with the shortest
    // remaining burst, breaking ties by creation tick and PID.
    struct proc *best = 0;
    int best_remaining = 0;
    uint best_creation_tick = 0;
    int best_pid = 0;

    for(p = proc; p < &proc[NPROC]; p++) {
      acquire(&p->lock);

      if(p->state == RUNNABLE) {
        if(best == 0 ||
          p->remaining_burst < best_remaining ||
          (p->remaining_burst == best_remaining &&
            p->creation_tick < best_creation_tick) ||
          (p->remaining_burst == best_remaining &&
            p->creation_tick == best_creation_tick &&
            p->pid < best_pid)) {
          best = p;
          best_remaining = p->remaining_burst;
          best_creation_tick = p->creation_tick;
          best_pid = p->pid;
        }
      }

      release(&p->lock);
    }

    if(best != 0) {
      // In case some part of the project is not run with CPUS=1: (verify)
      // A different CPU may have changed this process since
      // the scan, so reacquire its lock and validate our snapshot.
      acquire(&best->lock);

      if(best->state == RUNNABLE &&
        best->remaining_burst == best_remaining &&
        best->creation_tick == best_creation_tick &&
        best->pid == best_pid) {

        found = 1;
        best->state = RUNNING;
        c->proc = best;

        swtch(&c->context, &best->context);

        // The process has yielded, slept, or exited.
        c->proc = 0;
      }

      release(&best->lock);
    }
    if(found == 0) {
      // nothing to run; stop running on this core until an interrupt.
      asm volatile("wfi");
    }
  }
}
