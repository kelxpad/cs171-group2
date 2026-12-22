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
  NoDup (map pid ps).

Definition bounded_pids (ps: proclist): Prop :=
  forall id: nat, In id (map pid ps) -> id < length ps.

Fixpoint update_proclist (ps: proclist) (id: nat) (f: proc -> proc): proclist :=
  match ps with
  | [] => []
  | p :: rest =>
      if (pid p =? id)
      then ((f p) :: rest)
      else (p :: (update_proclist rest id f))
  end.

Lemma unique_pids_inj:
  forall (ps: proclist) (p q: proc),
    unique_pids ps -> In p ps -> In q ps -> pid p = pid q -> p = q.
Proof.
  intros ps.
  induction ps as [|a rest IH]; intros p q Hunique Hp Hq Hpid.
  - contradiction.
  - unfold unique_pids in Hunique. simpl in Hunique.
    inversion Hunique as [|id ids Hfresh Hrest]; subst.
    simpl in Hp, Hq.
    destruct Hp as [Hp | Hp]; destruct Hq as [Hq | Hq].
    + congruence.
    + subst p. exfalso. apply Hfresh.
      rewrite Hpid. apply in_map. exact Hq.
    + subst q. exfalso. apply Hfresh.
      rewrite <- Hpid. apply in_map. exact Hp.
    + apply IH; assumption.
Qed.

(* With distinct identifiers, updating the first matching process is
   equivalent to applying the update to every matching identifier. *)
Lemma update_proclist_map:
  forall (ps: proclist) (id: nat) (f: proc -> proc),
    unique_pids ps ->
    update_proclist ps id f =
      map (fun p => if pid p =? id then f p else p) ps.
Proof.
  intros ps.
  induction ps as [|p rest IH]; intros id f Hunique.
  - reflexivity.
  - unfold unique_pids in Hunique. simpl in Hunique.
    inversion Hunique as [|head ids Hfresh Hrest]; subst.
    simpl. destruct (pid p =? id) eqn:Hmatch.
    + f_equal.
      assert (Hmap:
        map (fun q => if pid q =? id then f q else q) rest =
        map (fun q => q) rest).
      {
        apply map_ext_in. intros q Hq.
        destruct (pid q =? id) eqn:Hqmatch.
        - apply Nat.eqb_eq in Hmatch, Hqmatch.
          exfalso. apply Hfresh.
          rewrite Hmatch, <- Hqmatch. apply in_map. exact Hq.
        - reflexivity.
      }
      rewrite Hmap, map_id. reflexivity.
    + f_equal. apply IH. exact Hrest.
Qed.

Lemma update_proclist_cases:
  forall (ps: proclist) (id: nat) (f: proc -> proc) (q: proc),
    unique_pids ps -> In q (update_proclist ps id f) ->
    (exists p, In p ps /\ pid p = id /\ q = f p) \/
    (In q ps /\ pid q <> id).
Proof.
  intros ps id f q Hunique Hq.
  rewrite update_proclist_map in Hq by exact Hunique.
  apply in_map_iff in Hq.
  destruct Hq as [p [Hq Hp]].
  destruct (pid p =? id) eqn:Hmatch.
  - left. exists p. split; [exact Hp |].
    split.
    + apply Nat.eqb_eq. exact Hmatch.
    + symmetry. exact Hq.
  - right. subst q. split; [exact Hp |].
    apply Nat.eqb_neq. exact Hmatch.
Qed.

Lemma update_proclist_target:
  forall (ps: proclist) (p: proc) (f: proc -> proc),
    unique_pids ps -> In p ps ->
    In (f p) (update_proclist ps (pid p) f).
Proof.
  intros ps p f Hunique Hp.
  rewrite update_proclist_map by exact Hunique.
  apply in_map_iff. exists p. split.
  - rewrite Nat.eqb_refl. reflexivity.
  - exact Hp.
Qed.

Lemma update_proclist_pids:
  forall (ps: proclist) (id: nat) (f: proc -> proc),
    (forall p, pid (f p) = pid p) ->
    map pid (update_proclist ps id f) = map pid ps.
Proof.
  intros ps.
  induction ps as [|p rest IH]; intros id f Hpid.
  - reflexivity.
  - simpl. destruct (pid p =? id); simpl.
    + rewrite Hpid. reflexivity.
    + rewrite IH by exact Hpid. reflexivity.
Qed.

Lemma update_preserves_pid_invariants:
  forall (ps: proclist) (id: nat) (f: proc -> proc),
    (forall p, pid (f p) = pid p) ->
    unique_pids ps -> bounded_pids ps ->
    unique_pids (update_proclist ps id f) /\
    bounded_pids (update_proclist ps id f).
Proof.
  intros ps id f Hpid Hunique Hbounded.
  pose proof (update_proclist_pids ps id f Hpid) as Hids.
  split.
  - unfold unique_pids in *. rewrite Hids. exact Hunique.
  - unfold bounded_pids in *.
    intros i Hin. rewrite Hids in Hin.
    pose proof (f_equal (@length nat) Hids) as Hlength.
    repeat rewrite map_length in Hlength.
    rewrite Hlength. apply Hbounded. exact Hin.
Qed.

Definition candidates (ps: proclist): proclist :=
  filter
    (fun (p: proc) =>
      match (state p) with
      | RUNNABLE => true
      | _ => false
      end)
    ps.

Lemma candidates_spec:
  forall (ps: proclist) (p: proc),
    In p (candidates ps) <-> In p ps /\ state p = RUNNABLE.
Proof.
  intros ps p. unfold candidates. rewrite filter_In.
  destruct (state p); split; intros [Hin Hstate]; split;
    try exact Hin; try discriminate; reflexivity.
Qed.

(* Scheduling keys are ordered by burst, creation tick, and PID. *)
Definition priority_key (p: proc): nat * nat * nat :=
  (remaining_burst p, creation_tick p, pid p).

Definition lex_lt (x y: nat * nat * nat): Prop :=
  let '(xb, xa, xi) := x in
  let '(yb, ya, yi) := y in
  xb < yb
  \/ (xb = yb /\ xa < ya)
  \/ (xb = yb /\ xa = ya /\ xi < yi).

Definition lex_le (x y: nat * nat * nat): Prop :=
  lex_lt x y \/ x = y.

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
