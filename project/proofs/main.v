From Stdlib Require Import Arith.
From Stdlib Require Import Bool.
From Stdlib Require Import Lia.
From Stdlib Require Import List.
From Stdlib Require Import Sorting.Permutation.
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

(* P2: the Boolean comparison agrees with the mathematical priority order,
   and selection returns a minimum-priority runnable process. *)

Theorem better_lex_lt:
  forall p q: proc,
    better p q = true <-> lex_lt (priority_key p) (priority_key q).
Proof.
  intros p q. unfold better, lex_lt, priority_key.
  repeat rewrite Bool.orb_true_iff.
  repeat rewrite Bool.andb_true_iff.
  repeat rewrite Nat.ltb_lt.
  repeat rewrite Nat.eqb_eq.
  tauto.
Qed.

Lemma lex_le_of_not_lt:
  forall x y: nat * nat * nat,
    ~ lex_lt y x -> lex_le x y.
Proof.
  intros [[xb xa] xi] [[yb ya] yi] Hnot.
  unfold lex_le, lex_lt in *.
  destruct (Nat.eq_dec xb yb) as [Hb | Hb].
  - destruct (Nat.eq_dec xa ya) as [Ha | Ha].
    + destruct (Nat.eq_dec xi yi) as [Hi | Hi].
      * right. subst. reflexivity.
      * left. lia.
    + left. lia.
  - left. lia.
Qed.

Lemma lex_le_antisym:
  forall x y: nat * nat * nat,
    lex_le x y -> lex_le y x -> x = y.
Proof.
  intros x y Hxy Hyx. unfold lex_le in Hxy, Hyx.
  destruct Hxy as [Hxy | Heq]; [| exact Heq].
  destruct Hyx as [Hyx | Heq]; [| symmetry; exact Heq].
  destruct x as [[xb xa] xi]. destruct y as [[yb ya] yi].
  unfold lex_lt in Hxy, Hyx.
  exfalso. lia.
Qed.

Definition is_minimum (ps: proclist) (p: proc): Prop :=
  In p (candidates ps) /\
  (forall q: proc, In q (candidates ps) ->
    lex_le (priority_key p) (priority_key q)).

Theorem select_priority_minimum:
  forall (ps: proclist) (p: proc),
    select ps = some p -> is_minimum ps p.
Proof.
  intros ps p Hselect.
  destruct (select_best ps p Hselect) as [Hin Hbest].
  split; [exact Hin |].
  intros q Hq. apply lex_le_of_not_lt. intro Hlt.
  apply (proj2 (better_lex_lt q p)) in Hlt.
  specialize (Hbest q Hq).
  rewrite Hbest in Hlt. discriminate Hlt.
Qed.

(* P3: distinct identifiers guarantee a unique minimum and make selection
   independent of process-table traversal order. *)

Lemma minimum_priority_unique:
  forall (ps: proclist) (p q: proc),
    unique_pids ps -> is_minimum ps p -> is_minimum ps q -> p = q.
Proof.
  intros ps p q Hunique [Hp Hminp] [Hq Hminq].
  assert (Hkey: priority_key p = priority_key q).
  {
    apply lex_le_antisym.
    - apply Hminp. exact Hq.
    - apply Hminq. exact Hp.
  }
  destruct (proj1 (candidates_spec ps p) Hp) as [Hp_in Hps].
  destruct (proj1 (candidates_spec ps q) Hq) as [Hq_in Hqs].
  apply (unique_pids_inj ps p q Hunique Hp_in Hq_in).
  unfold priority_key in Hkey. congruence.
Qed.

Theorem minimum_priority_exists_unique:
  forall ps: proclist,
    unique_pids ps -> candidates ps <> [] ->
    exists! p, is_minimum ps p.
Proof.
  intros ps Hunique Hnonempty.
  destruct (select ps) as [|p] eqn:Hselect.
  - apply select_none in Hselect. contradiction.
  - pose proof (select_priority_minimum ps p Hselect) as Hminimum.
    exists p. split; [exact Hminimum |].
    intros q Hq. eapply minimum_priority_unique; eauto.
Qed.

Lemma candidates_permutation_in:
  forall (ps qs: proclist) (p: proc),
    Permutation ps qs ->
    (In p (candidates ps) <-> In p (candidates qs)).
Proof.
  intros ps qs p Hperm. repeat rewrite candidates_spec.
  split; intros [Hin Hstate]; split; try exact Hstate.
  - eapply Permutation_in; [exact Hperm | exact Hin].
  - eapply Permutation_in; [apply Permutation_sym; exact Hperm | exact Hin].
Qed.

Theorem select_permutation:
  forall ps qs: proclist,
    unique_pids ps -> Permutation ps qs -> select ps = select qs.
Proof.
  intros ps qs Hunique Hperm.
  destruct (select ps) as [|p] eqn:Hp;
    destruct (select qs) as [|q] eqn:Hq.
  - reflexivity.
  - apply select_none in Hp.
    destruct (select_priority_minimum qs q Hq) as [Hqin Hqmin].
    apply (proj2 (candidates_permutation_in ps qs q Hperm)) in Hqin.
    rewrite Hp in Hqin. contradiction.
  - apply select_none in Hq.
    destruct (select_priority_minimum ps p Hp) as [Hpin Hpmin].
    apply (proj1 (candidates_permutation_in ps qs p Hperm)) in Hpin.
    rewrite Hq in Hpin. contradiction.
  - f_equal.
    apply (minimum_priority_unique ps p q Hunique).
    + apply select_priority_minimum. exact Hp.
    + destruct (select_priority_minimum qs q Hq) as [Hqin Hqmin].
      split.
      * apply (proj2 (candidates_permutation_in ps qs q Hperm)). exact Hqin.
      * intros r Hr. apply Hqmin.
        apply (proj1 (candidates_permutation_in ps qs r Hperm)). exact Hr.
Qed.

(* P4: every reachable system has distinct, bounded process identifiers
   and a consistent current process. *)

Theorem empty_system_valid:
  valid_system empty_system.
Proof.
  unfold valid_system, unique_pids, bounded_pids, running_consistent.
  simpl. split; [constructor |].
  split.
  - intros id Hin. contradiction.
  - split.
    + intros p Hin Hstate. contradiction.
    + intros id Hcurrent. discriminate Hcurrent.
Qed.

Theorem step_preserves_valid_system:
  forall (s s': system),
    valid_system s -> step s s' -> valid_system s'.
Proof.
  intros s s' Hvalid Hstep.
  destruct Hstep as [st p Hidle Hselect Hin
    | st p Hrun Hburst
    | st p Hrun Hburst
    | st p];
    destruct Hvalid as [Hunique [Hbounded [Hrunning Hcurrent]]].
  - (* dispatch *)
    pose proof (update_preserves_pid_invariants
      (proctable st) (pid p) (set_state RUNNING)
      (fun q => eq_refl) Hunique Hbounded) as [Hunique' Hbounded'].
    unfold valid_system. cbn [proctable].
    split; [exact Hunique' |]. split; [exact Hbounded' |].
    unfold running_consistent. cbn [proctable current_process].
    split.
    + intros q Hq Hstate.
      destruct (update_proclist_cases _ _ _ _ Hunique Hq) as
        [[r [Hr [Hpid Hupdated]]] | [Hprevious Hother]].
      * subst q. simpl. rewrite Hpid. reflexivity.
      * pose proof (Hrunning q Hprevious Hstate) as Hactive.
        rewrite Hidle in Hactive. discriminate Hactive.
    + intros id Hid. injection Hid as Hid. subst id.
      exists (set_state RUNNING p). split.
      * apply update_proclist_target; assumption.
      * simpl. split; reflexivity.
  - (* run *)
    destruct Hrun as [Hactive [Hin Hstate]].
    pose proof (update_preserves_pid_invariants
      (proctable st) (pid p) (set_burst (remaining_burst p - 1))
      (fun q => eq_refl) Hunique Hbounded) as [Hunique' Hbounded'].
    unfold valid_system. cbn [proctable].
    split; [exact Hunique' |]. split; [exact Hbounded' |].
    unfold running_consistent. cbn [proctable current_process].
    split.
    + intros q Hq Hqstate.
      destruct (update_proclist_cases _ _ _ _ Hunique Hq) as
        [[r [Hr [Hpid Hupdated]]] | [Hprevious Hother]].
      * subst q. simpl. rewrite Hpid. reflexivity.
      * rewrite <- Hactive. apply Hrunning; assumption.
    + intros id Hid. injection Hid as Hid. subst id.
      exists (set_burst (remaining_burst p - 1) p). split.
      * apply update_proclist_target; assumption.
      * simpl. split; [reflexivity | exact Hstate].
  - (* exit *)
    destruct Hrun as [Hactive [Hin Hstate]].
    pose proof (update_preserves_pid_invariants
      (proctable st) (pid p) (set_state ZOMBIE)
      (fun q => eq_refl) Hunique Hbounded) as [Hunique' Hbounded'].
    unfold valid_system. cbn [proctable].
    split; [exact Hunique' |]. split; [exact Hbounded' |].
    unfold running_consistent. cbn [proctable current_process].
    split.
    + intros q Hq Hqstate.
      destruct (update_proclist_cases _ _ _ _ Hunique Hq) as
        [[r [Hr [Hpid Hupdated]]] | [Hprevious Hother]].
      * subst q. simpl in Hqstate. discriminate Hqstate.
      * pose proof (Hrunning q Hprevious Hqstate) as Hqactive.
        congruence.
    + intros id Hid. discriminate Hid.
  - (* arrive *)
    unfold valid_system. cbn [spawn_proc proctable].
    split.
    + unfold unique_pids in *. simpl. constructor.
      * intro Hfresh.
        pose proof (Hbounded (length (proctable st)) Hfresh).
        lia.
      * exact Hunique.
    + split.
      * unfold bounded_pids in *. simpl.
        intros id Hin. destruct Hin as [Hid | Hin].
        -- lia.
        -- pose proof (Hbounded id Hin). lia.
      * unfold running_consistent. simpl. split.
        -- intros q Hq Hstate. destruct Hq as [Hnew | Hold].
           ++ subst q. discriminate Hstate.
           ++ apply Hrunning; assumption.
        -- intros id Hid.
           destruct (Hcurrent id Hid) as [q [Hq [Hpid Hstate]]].
           exists q. split.
           ++ right. exact Hq.
           ++ split; assumption.
Qed.

Theorem reachable_valid:
  forall s: system, reachable s -> valid_system s.
Proof.
  intros s Hreachable.
  induction Hreachable as [|st st' Hreach IH Hstep].
  - exact empty_system_valid.
  - apply (step_preserves_valid_system st st'); assumption.
Qed.

Corollary running_process_unique:
  forall (s: system) (p q: proc),
    valid_system s ->
    In p (proctable s) -> state p = RUNNING ->
    In q (proctable s) -> state q = RUNNING -> p = q.
Proof.
  intros s p q [Hunique [Hbounded [Hrunning Hcurrent]]] Hp Hps Hq Hqs.
  apply (unique_pids_inj (proctable s)); try assumption.
  pose proof (Hrunning p Hp Hps).
  pose proof (Hrunning q Hq Hqs).
  congruence.
Qed.

(*
a newly `RUNNABLE` process does not replace the current process while it
remains able to run with a positive burst budget (i.e., process run to completion)
*)

Theorem non_preemption:
  forall (s s': system),
    valid_system s -> step s s' -> is_preserved s s'.
Proof.
  intros s s' Hvalid Hstep.
  pose proof (step_preserves_valid_system s s' Hvalid Hstep) as Hvalid'.
  unfold is_preserved. intros p Hrun Hburst.
  destruct Hrun as [Hpc [Hpi Hps]].
  assert (Hpc': current_process s' = some (pid p)).
  {
    destruct Hstep as [st q Hidle Hselect Hin
      | st q Hrunq Hburstq
      | st q Hrunq Hburstq
      | st q].
    - congruence.
    - simpl. destruct Hrunq as [Hqc Hq]. congruence.
    - exfalso. destruct Hrunq as [Hqc [Hqi Hqs]].
      destruct Hvalid as [Hunique Hrest].
      assert (Hsame: p = q).
      {
        apply (unique_pids_inj (proctable st)); try assumption.
        congruence.
      }
      subst q. contradiction.
    - simpl. exact Hpc.
  }
  destruct Hvalid' as [Hunique' [Hbounded' [Hrunning' Hcurrent']]].
  destruct (Hcurrent' (pid p) Hpc') as [q [Hqi [Hqpid Hqs]]].
  exists q. split; [exact Hqpid |].
  unfold is_running. split.
  - rewrite Hqpid. exact Hpc'.
  - split; assumption.
Qed.

Corollary reachable_non_preemption:
  forall (s s': system),
    reachable s -> step s s' -> is_preserved s s'.
Proof.
  intros s s' Hreachable Hstep.
  apply non_preemption.
  - apply reachable_valid. exact Hreachable.
  - exact Hstep.
Qed.
