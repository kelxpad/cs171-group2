From Stdlib Require Import List.
Import ListNotations.

From SJF Require Export proc.
From SJF Require Export sys.

(*
a process is selected if and only if
the list of RUNNABLE processes is non-empty
*)

Lemma candidates_nonempty:
  forall (ps: proclist),
    (candidates ps <> []) <-> (exists p, In p ps /\ state p = RUNNABLE).
Proof.
Abort.

Theorem select_none:
  forall (ps: proclist),
    (select ps = none) <-> (candidates ps = []).
Proof.
  intros ps. unfold select. destruct (candidates ps).
  - split; reflexivity.
  - split; intros; discriminate.
Qed.

(*
the selected process belongs to the list of RUNNABLE processes
and has the smallest remaining burst time of all available processes
*)

Definition is_better (p q: proc): Prop :=
  (remaining_burst p < remaining_burst q)
  \/ ((remaining_burst p = remaining_burst q)
      /\ (creation_tick p < creation_tick q))
  \/ ((remaining_burst p = remaining_burst q)
      /\ (creation_tick p = creation_tick q)
      /\ (pid p < pid q)).

Definition is_best (ps: proclist) (p: proc): Prop :=
  forall (q: proc), In q (candidates ps) -> ~(is_better q p).

Lemma best_in_list:
  forall (ps: proclist) (b: proc) ,
    In (best b ps) (b :: ps).
Proof.
  induction ps.
  - left. reflexivity.
  - intros. simpl. destruct (better a b).
    + specialize (IHps a). simpl in IHps. destruct IHps.
      * right. left. exact H.
      * right. right. exact H.
    + specialize (IHps b). simpl in IHps. destruct IHps.
      * left. exact H.
      * right. right. exact H.
Qed.

Lemma best_minimum:
  forall (b q: proc) (ps: proclist),
    In q (b :: ps) -> ~(is_better q (best b ps)).
Proof.
Abort.

Lemma select_in_candidates:
  forall (ps: proclist) (p: proc),
    (select ps = some p) -> (In p (candidates ps)).
Proof.
  intros. unfold select in H. destruct (candidates ps).
  - discriminate.
  - inversion H; subst. apply best_in_list.
Qed.

Theorem select_best:
  forall (ps: proclist) (p: proc),
    (select ps = some p) -> (In p (candidates ps)) /\ (is_best ps p).
Proof.
Abort.
