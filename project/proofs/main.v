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

(* The selected process is runnable (P1), and no runnable process
   has higher priority according to better (P2). *)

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

(* P3: with distinct PIDs, there is at most one best runnable process
   and selection is independent of process-table traversal order. *)

Lemma better_tie_pid:
  forall p q: proc,
    better p q = false -> better q p = false -> pid p = pid q.
Proof.
  intros p q Hpq Hqp.
  unfold better in Hpq, Hqp.
  repeat rewrite Bool.orb_false_iff in *.
  repeat rewrite Bool.andb_false_iff in *.
  repeat rewrite Nat.ltb_ge in *.
  repeat rewrite Nat.eqb_neq in *.
  lia.
Qed.

Lemma minimum_priority_unique:
  forall (ps: proclist) (p q: proc),
    unique_pids ps ->
    (In p (candidates ps) /\ is_best ps p) ->
    (In q (candidates ps) /\ is_best ps q) ->
    p = q.
Proof.
  intros ps p q Hunique [Hp Hbestp] [Hq Hbestq].
  pose proof (better_tie_pid p q (Hbestq p Hp) (Hbestp q Hq)) as Hpid.
  apply candidates_spec in Hp, Hq.
  exact (unique_pids_inj ps p q Hunique (proj1 Hp) (proj1 Hq) Hpid).
Qed.

Theorem minimum_priority_exists_unique:
  forall ps: proclist,
    unique_pids ps -> candidates ps <> [] ->
    exists! p, In p (candidates ps) /\ is_best ps p.
Proof.
  intros ps Hunique Hnonempty.
  destruct (select ps) as [|p] eqn:Hselect.
  - apply select_none in Hselect. contradiction.
  - pose proof (select_best ps p Hselect) as Hbest.
    exists p. split; [exact Hbest |].
    intros q Hq.
    exact (minimum_priority_unique ps p q Hunique Hbest Hq).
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
    destruct (select_best qs q Hq) as [Hin _].
    apply (proj2 (candidates_permutation_in ps qs q Hperm)) in Hin.
    rewrite Hp in Hin. contradiction.
  - apply select_none in Hq.
    destruct (select_best ps p Hp) as [Hin _].
    apply (proj1 (candidates_permutation_in ps qs p Hperm)) in Hin.
    rewrite Hq in Hin. contradiction.
  - f_equal.
    apply (minimum_priority_unique ps p q Hunique).
    + exact (select_best ps p Hp).
    + destruct (select_best qs q Hq) as [Hin Hbest].
      split.
      * exact (proj2 (candidates_permutation_in ps qs q Hperm) Hin).
      * intros r Hr. apply Hbest.
        exact (proj1 (candidates_permutation_in ps qs r Hperm) Hr).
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

(* P6: a run step deducts exactly one tick from the running process's
   remaining burst, advances the clock by one tick, and changes nothing else. *)

Definition run_step (s s': system): Prop :=
  exists p: proc,
    is_running s p
    /\ has_burst p
    /\ s' =
       {| proctable := update_proclist (proctable s) (pid p) (set_burst ((remaining_burst p) - 1))
        ; current_process := some (pid p)
        ; tick := ((tick s) + 1)
        |}.

Lemma run_step_is_step:
  forall (s s': system),
    run_step s s' -> step s s'.
Proof.
  intros s s' [p [Hrun [Hburst Hs']]].
  subst s'. apply run; assumption.
Qed.

Lemma step_tick_is_run_step:
  forall (s s': system),
    step s s' -> tick s' <> tick s -> run_step s s'.
Proof.
  intros s s' Hstep Htick.
  destruct Hstep as [st p Hidle Hselect Hin
    | st p Hrun Hburst
    | st p Hrun Hburst
    | st p].
  - exfalso. apply Htick. reflexivity.
  - exists p. split; [exact Hrun |]. split; [exact Hburst | reflexivity].
  - exfalso. apply Htick. reflexivity.
  - exfalso. apply Htick. reflexivity.
Qed.

(* The second conjunct rules out truncated subtraction: a tick was
   really deducted, since the burst before the step was positive. *)
Theorem run_deducts_one_tick:
  forall (s s': system) (p: proc),
    valid_system s -> is_running s p -> run_step s s' ->
    exists q: proc,
      In q (proctable s')
      /\ q = make_proc (pid p) (state p) (creation_tick p) (remaining_burst p - 1)
      /\ remaining_burst q + 1 = remaining_burst p.
Proof.
  intros s s' p Hvalid [_ [Hin Hstate]] [r [[_ [Hrin Hrstate]] [Hburst Hs']]].
  assert (Hsame: p = r) by
    exact (running_process_unique s p r Hvalid Hin Hstate Hrin Hrstate).
  subst r s'. destruct Hvalid as [Hunique _].
  exists (set_burst (remaining_burst p - 1) p). split; [| split].
  - apply update_proclist_target; assumption.
  - reflexivity.
  - unfold has_burst in Hburst. simpl. lia.
Qed.

Theorem run_preserves_rest:
  forall (s s': system) (p: proc),
    valid_system s -> is_running s p -> run_step s s' ->
    current_process s' = current_process s
    /\ tick s' = tick s + 1
    /\ (forall q: proc,
          In q (proctable s) -> pid q <> pid p -> In q (proctable s')).
Proof.
  intros s s' p [Hunique _] [Hcurrent _] [r [[Hrcurrent _] [_ Hs']]].
  assert (Hpid: pid r = pid p) by congruence.
  subst s'. cbn [proctable current_process tick].
  split; [| split].
  - symmetry. exact Hrcurrent.
  - reflexivity.
  - intros q Hq Hother.
    rewrite update_proclist_map by exact Hunique.
    apply in_map_iff. exists q. split; [| exact Hq].
    rewrite Hpid. apply Nat.eqb_neq in Hother.
    rewrite Hother. reflexivity.
Qed.

(* P7: a running process with no burst left can exit, and an idle processor
   can dispatch whenever a runnable process exists. *)

Definition exit_step (s s': system): Prop :=
  exists p: proc,
    is_running s p
    /\ ~(has_burst p)
    /\ s' =
       {| proctable := update_proclist (proctable s) (pid p) (set_state ZOMBIE)
        ; current_process := none
        ; tick := tick s
        |}.

Definition dispatch_step (s s': system): Prop :=
  exists p: proc,
    current_process s = none
    /\ select (proctable s) = some p
    /\ In p (proctable s)
    /\ s' =
       {| proctable := update_proclist (proctable s) (pid p) (set_state RUNNING)
        ; current_process := some (pid p)
        ; tick := tick s
        |}.

Lemma exit_step_is_step:
  forall (s s': system),
    exit_step s s' -> step s s'.
Proof.
  intros s s' [p [Hrun [Hburst Hs']]].
  subst s'. apply exit; assumption.
Qed.

Lemma dispatch_step_is_step:
  forall (s s': system),
    dispatch_step s s' -> step s s'.
Proof.
  intros s s' [p [Hidle [Hselect [Hin Hs']]]].
  subst s'. apply dispatch; assumption.
Qed.

Lemma step_to_idle_is_exit_step:
  forall (s s': system),
    step s s' -> current_process s <> none -> current_process s' = none ->
    exit_step s s'.
Proof.
  intros s s' Hstep Hbusy Hidle'.
  destruct Hstep as [st p Hidle Hselect Hin
    | st p Hrun Hburst
    | st p Hrun Hburst
    | st p].
  - discriminate Hidle'.
  - discriminate Hidle'.
  - exists p. split; [exact Hrun |]. split; [exact Hburst | reflexivity].
  - simpl in Hidle'. contradiction.
Qed.

Lemma step_from_idle_is_dispatch_step:
  forall (s s': system),
    step s s' -> current_process s = none -> current_process s' <> none ->
    dispatch_step s s'.
Proof.
  intros s s' Hstep Hidle Hbusy'.
  destruct Hstep as [st p Hnone Hselect Hin
    | st p Hrun Hburst
    | st p Hrun Hburst
    | st p].
  - exists p. repeat split; assumption.
  - destruct Hrun as [Hcurrent _]. congruence.
  - exfalso. apply Hbusy'. reflexivity.
  - simpl in Hbusy'. contradiction.
Qed.

Theorem exit_enabled:
  forall (s: system) (p: proc),
    is_running s p -> remaining_burst p = 0 ->
    exists s': system, exit_step s s'.
Proof.
  intros s p Hrun Hzero.
  eexists. exists p. split; [exact Hrun |]. split.
  - unfold has_burst. lia.
  - reflexivity.
Qed.

Theorem exit_makes_zombie:
  forall (s s': system) (p: proc),
    valid_system s -> is_running s p -> exit_step s s' ->
    current_process s' = none
    /\ exists q: proc,
         In q (proctable s') /\ pid q = pid p /\ state q = ZOMBIE.
Proof.
  intros s s' p [Hunique _] [Hcurrent _] [r [[Hrcurrent [Hrin _]] [_ Hs']]].
  assert (Hpid: pid r = pid p) by congruence.
  subst s'. cbn [proctable current_process].
  split; [reflexivity |].
  exists (set_state ZOMBIE r). split; [| split].
  - apply update_proclist_target; assumption.
  - exact Hpid.
  - reflexivity.
Qed.

Theorem dispatch_enabled:
  forall s: system,
    current_process s = none -> candidates (proctable s) <> [] ->
    exists s': system, dispatch_step s s'.
Proof.
  intros s Hidle Hnonempty.
  destruct (select (proctable s)) as [|p] eqn:Hselect.
  - apply select_none in Hselect. contradiction.
  - destruct (select_best (proctable s) p Hselect) as [Hcandidate _].
    apply candidates_spec in Hcandidate. destruct Hcandidate as [Hin _].
    eexists. exists p. split; [exact Hidle |].
    split; [exact Hselect |]. split; [exact Hin | reflexivity].
Qed.

Theorem dispatch_runs_selected:
  forall (s s': system) (p: proc),
    valid_system s -> select (proctable s) = some p -> dispatch_step s s' ->
    exists q: proc, pid q = pid p /\ is_running s' q.
Proof.
  intros s s' p [Hunique _] Hselect [r [_ [Hrselect [Hrin Hs']]]].
  assert (Hsame: r = p) by congruence.
  subst r s'. exists (set_state RUNNING p).
  split; [reflexivity |].
  unfold is_running. cbn [proctable current_process].
  split; [reflexivity |]. split; [| reflexivity].
  apply update_proclist_target; assumption.
Qed.
