From Stdlib Require Import Arith.
From Stdlib Require Import Bool.
From Stdlib Require Import Lia.
From Stdlib Require Import List.
Import ListNotations.

From SJF Require Export proc.
From SJF Require Export sys.

(*
a process is selected if and only if
the list of `RUNNABLE` processes is non-empty
*)

Theorem select_none:
  forall (ps: proclist),
    (select ps = none) <-> (candidates ps = []).
Proof.
  intros ps. unfold select. destruct (candidates ps).
  - split; reflexivity.
  - split; intros; discriminate.
Qed.

(*
the selected process belongs to the list of `RUNNABLE` processes
and has the smallest remaining burst time of all available processes
*)

Definition is_best (ps: proclist) (p: proc): Prop :=
  forall (q: proc), In q (candidates ps) -> better q p = false.

Lemma best_in_list:
  forall (ps: proclist) (b: proc) ,
    In (best b ps) (b :: ps).
Proof.
  induction ps.
  - simpl. left. reflexivity.
  - intros. simpl. destruct (better a b).
    + specialize (IHps a). simpl in IHps. destruct IHps.
      * right. left. exact H.
      * right. right. exact H.
    + specialize (IHps b). simpl in IHps. destruct IHps.
      * left. exact H.
      * right. right. exact H.
Qed.

Lemma better_transitivity:
  forall (x y z: proc),
    better x y = true -> better y z = true -> better x z = true.
Proof.
  intros. unfold better in *.
  repeat rewrite Bool.orb_true_iff in *.
  repeat rewrite Bool.andb_true_iff in *.
  repeat rewrite Nat.ltb_lt in *.
  repeat rewrite Nat.eqb_eq in *.
  lia.
Qed.

Lemma not_better_transitivity:
  forall (x y z: proc),
    better x y = false -> better y z = false -> better x z = false.
Proof.
  intros. unfold better in *.
  repeat rewrite Bool.orb_false_iff in *.
  repeat rewrite Bool.andb_false_iff in *.
  repeat rewrite Nat.ltb_ge in *.
  repeat rewrite Nat.eqb_neq in *.
  lia.
Qed.

Lemma better_irreflexivity:
  forall (p: proc),
    better p p = false.
Proof.
  intros p.
  unfold better.
  repeat rewrite Bool.orb_false_iff.
  repeat rewrite Bool.andb_false_iff.
  repeat rewrite Nat.ltb_ge.
  repeat rewrite Nat.eqb_neq.
  split; [split |].
  - reflexivity.
  - right. reflexivity.
  - right. reflexivity.
Qed.

Lemma best_minimum:
  forall (b q: proc) (ps: proclist),
    In q (b :: ps) -> better q (best b ps) = false.
Proof.
  intros b q ps. revert b q. induction ps as [|a ps IH].
  - intros. simpl in H. destruct H as [H | H].
    + subst q. simpl.
      apply better_irreflexivity.
    + contradiction.
  - intros. simpl in H. destruct H as [H | [H | H]].
    + subst q. destruct (better a b) eqn:Hab.
      * simpl. destruct (better b (best a ps)) eqn:Hb.
        -- pose proof (better_transitivity a b (best a ps) Hab Hb) as Htrans.
           specialize (IH a a (or_introl eq_refl)).
           rewrite Htrans in IH.
           discriminate.
        -- rewrite -> Hab. exact Hb.
      * simpl. rewrite -> Hab.
        apply IH. simpl. left.
        reflexivity.
    + subst q. destruct (better a b) eqn:Hab.
      * simpl. destruct (better b (best a ps)) eqn:Hb.
        -- rewrite -> Hab. apply IH. simpl. left. reflexivity.
        -- rewrite -> Hab. apply IH. simpl. left. reflexivity.
      * simpl.
        apply not_better_transitivity with (y := b).
        -- exact Hab.
        -- rewrite -> Hab. apply IH. simpl. left. reflexivity.
    + destruct (better a b) eqn:Hab.
      * simpl. rewrite -> Hab. apply IH. simpl. right. exact H.
      * simpl. rewrite -> Hab. apply IH. simpl. right. exact H.
Qed.

Theorem select_best:
  forall (ps: proclist) (p: proc),
    (select ps = some p) -> (In p (candidates ps)) /\ (is_best ps p).
Proof.
  intros. unfold select in H. destruct (candidates ps) as [|b rest] eqn:Hc.
  - discriminate H.
  - inversion H; subst. split.
    + apply best_in_list.
    + unfold is_best. intros. apply best_minimum. rewrite <- Hc. exact H0.
Qed.

(*
a newly `RUNNABLE` process does not replace the current process while it
remains able to run with a positive burst budget (i.e., process run to completion)
*)

Theorem non_preemption:
  forall (s s': system),
    step s s' -> is_preserved s s'.
Proof.
  intros. inversion H; subst.
  - unfold is_preserved. intros. unfold is_running in H3.
    destruct H3. rewrite -> H3 in H0. discriminate H0.
  - unfold is_preserved. intros. unfold is_running in *.
    destruct H0. destruct H2. simpl. rewrite <- H0.
    rewrite <- H2. reflexivity.
  - unfold is_preserved. intros. exfalso. unfold is_running in *.
    destruct H0 as [Hpc [Hpi Hps]]. destruct H2 as [Hp0c [Hp0i Hp0s]].
    assert (Hpid: pid p = pid p0).
    {
      rewrite -> Hpc in Hp0c. injection Hp0c as Hpid. exact Hpid.
    }
Abort.