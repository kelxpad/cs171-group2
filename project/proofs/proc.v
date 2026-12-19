From Stdlib Require Import Arith.
From Stdlib Require Import Bool.
From Stdlib Require Import List.
Import ListNotations.

Inductive option (T : Type): Type :=
  | none
  | some (t: T).

Arguments none {T}.
Arguments some {T}.

Inductive procstate: Type :=
  | UNUSED
  | USED
  | SLEEPING
  | RUNNABLE
  | RUNNING
  | ZOMBIE.

Structure proc: Type :=
  { pid: nat
  ; state: procstate
  ; creation_tick: nat
  ; remaining_burst: nat
  }.

Definition make_proc (pid: nat) (state: procstate) (tick: nat) (burst: nat): proc :=
 {| pid := pid
  ; state := state
  ; creation_tick := tick
  ; remaining_burst := burst
  |}.

Notation "$( w ; x ; y ; z )" := (make_proc w x y z).

Definition set_state (st: procstate) (p: proc): proc :=
  make_proc (pid p) st (creation_tick p) (remaining_burst p).

Definition set_burst (b: nat) (p: proc): proc :=
  make_proc (pid p) (state p) (creation_tick p) b.

Definition proclist: Type := list proc.

Definition unique_pids (ps: proclist): Prop :=
  forall (p q: proc),
    In p ps -> In q ps -> pid p = pid q -> p = q.

Fixpoint update_proclist (ps: proclist) (id: nat) (f: proc -> proc): proclist :=
  match ps with
  | [] => []
  | p :: rest =>
      if (pid p =? id)
      then ((f p) :: rest)
      else (p :: (update_proclist rest id f))
  end.

Definition candidates (ps: proclist): proclist :=
  filter
    (fun (p: proc) =>
      match (state p) with
      | RUNNABLE => true
      | _ => false
      end)
    ps.

Definition better (p q: proc): bool :=
  (remaining_burst p <? remaining_burst q)
  || ((remaining_burst p =? remaining_burst q)
     && (creation_tick p <? creation_tick q))
  || ((remaining_burst p =? remaining_burst q)
     && (creation_tick p =? creation_tick q)
     && (pid p <? pid q)).

Fixpoint best (b: proc) (ps: proclist): proc :=
  match ps with
  | [] => b
  | p :: rest =>
      if (better p b)
      then (best p rest)
      else (best b rest)
  end.

Definition select (ps: proclist): option proc :=
  match (candidates ps) with
  | [] => none
  | p :: rest => some (best p rest)
  end.