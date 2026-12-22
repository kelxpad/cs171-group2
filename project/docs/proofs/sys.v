From Stdlib Require Import List.
Import ListNotations.

From SJF Require Export proc.

Structure system: Type :=
  { proctable: proclist
  ; current_process: option nat
  ; tick: nat
  }.

Definition empty_system: system :=
 {| proctable := []
  ; current_process := none
  ; tick := 0
  |}.

Definition spawn_proc (burst: nat) (s: system) : system :=
 {| proctable := (make_proc (length (proctable s)) RUNNABLE (tick s) burst) :: (proctable s)
  ; current_process := current_process s
  ; tick := tick s
  |}.

Notation "x <$ y" := (spawn_proc y x) (at level 50, left associativity).

Definition is_running (s: system) (p: proc): Prop :=
  current_process s = some (pid p)
  /\ In p (proctable s)
  /\ state p = RUNNING.

Definition has_burst (p: proc): Prop :=
  remaining_burst p > 0.

(* The current process agrees with every RUNNING entry and, when present,
   identifies an actual RUNNING process in the table. *)
Definition running_consistent (s: system): Prop :=
  (forall p: proc, In p (proctable s) -> state p = RUNNING ->
    current_process s = some (pid p))
  /\ (forall id: nat, current_process s = some id ->
    exists p: proc, In p (proctable s) /\ pid p = id /\ state p = RUNNING).

Definition valid_system (s: system): Prop :=
  unique_pids (proctable s)
  /\ bounded_pids (proctable s)
  /\ running_consistent s.

Inductive step: system -> system -> Prop :=
  | dispatch:
      forall (s: system) (p: proc),
        current_process s = none
        -> select (proctable s) = some p
        -> In p (proctable s)
        -> step s
         {| proctable := update_proclist (proctable s) (pid p) (set_state RUNNING)
          ; current_process := some (pid p)
          ; tick := tick s
          |}
  | run:
      forall (s: system) (p: proc),
        is_running s p
        -> has_burst p
        -> step s
         {| proctable := update_proclist (proctable s) (pid p) (set_burst ((remaining_burst p) - 1))
          ; current_process := some (pid p)
          ; tick := ((tick s) + 1)
          |}
  | exit:
      forall (s: system) (p: proc),
        is_running s p
        -> ~(has_burst p)
        -> step s
         {| proctable := update_proclist (proctable s) (pid p) (set_state ZOMBIE)
          ; current_process := none
          ; tick := tick s
          |}(*
  | sleep:
      forall (s: system) (p: proc),
        is_running s p
        -> step s
         {| proctable := update_proclist (proctable s) (pid p) (set_state SLEEPING)
          ; current_process := none
          ; tick := tick s
          |}
  | wakeup:
      forall (s: system) (p: proc),
        In p (proctable s)
        -> state p = SLEEPING
        -> step s
         {| proctable := update_proclist (proctable s) (pid p) (set_state RUNNABLE)
          ; current_process := current_process s
          ; tick := tick s
          |}*)
  | arrive:
      forall (s: system) (p: proc),
        step s (spawn_proc (remaining_burst p) s).

Inductive reachable: system -> Prop :=
  | reachable_empty: reachable empty_system
  | reachable_step:
      forall s s': system,
        reachable s -> step s s' -> reachable s'.

Definition is_preserved (s s': system): Prop :=
  forall p: proc,
    is_running s p
    -> has_burst p
    -> exists q: proc, pid q = pid p /\ is_running s' q.
