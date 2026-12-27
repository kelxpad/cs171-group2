(*Problem Set 10, total of 10 pts.*)
(*You need to make and import Maps.v / Imp.v / Hoare.v*)

Set Warnings "-notation-overridden".
From LF Require Import Maps.
From LF Require Export Imp.
From LF Require Export Hoare.
From Stdlib Require Import Bool.
From Stdlib Require Import Arith.
From Stdlib Require Import EqNat.
From Stdlib Require Import PeanoNat. Import Nat.
From Stdlib Require Import Lia.

(*1pt. *)
Example one : 
  {{ Y = 3 }}
    X := 3
  {{ Y = X }}.
Proof.
  eapply hoare_consequence_pre.
  - apply hoare_asgn.
  - unfold assert_implies, assertion_sub, t_update.
    intros st H. simpl in *. exact H.
Qed.

(*1pt. *)
Example two : 
  {{ Y = X + 1 }}
    X := X + 1
  {{ Y = X }}.
Proof.
  eapply hoare_consequence_pre.
  - apply hoare_asgn.
  - unfold assert_implies, assertion_sub, t_update.
    intros st H. simpl in *. exact H.
Qed.

(*1pt. *)
Example three : 
  {{ Y > 0 }}
  X := Y + 3
  {{ X > 3 }}.
Proof.
  eapply hoare_consequence_pre.
  - apply hoare_asgn.
  - unfold assert_implies, assertion_sub, t_update.
    intros st H. simpl in *. lia.
Qed.

(*1pt. *)
Example four : 
  {{ X = 5 }}
  X := X + 1
  {{ X > 0 }}.
Proof.
  eapply hoare_consequence_pre.
  - apply hoare_asgn.
  - unfold assert_implies, assertion_sub, t_update.
    intros st H. simpl in *. lia.
Qed.

(*1pt. *)
Example five : 
  {{ X > 2 }}
  X := X + 1;
  X := X + 2
  {{ X > 5 }}.
Proof.
  eapply hoare_seq with (Q := {{ X > 3 }}).
  - eapply hoare_consequence_pre.
    + apply hoare_asgn.
    + unfold assert_implies, assertion_sub, t_update.
      intros st H. simpl in *. lia.
  - eapply hoare_consequence_pre.
    + apply hoare_asgn.
    + unfold assert_implies, assertion_sub, t_update.
      intros st H. simpl in *. lia.
Qed.

(*1pt. *)
Axiom axone: forall X a (st : state), ((st X > a) /\ (st X <=? a) = true) -> False.

(*You may use Axiom axone. *)
Example six :
  {{ X > 2 }}
  if X > 2 then Y := 1 else Y := 0 end
  {{ Y = 1}}.
Proof.
  apply hoare_if.
  - eapply hoare_consequence_pre.
    + apply hoare_asgn.
    + unfold assert_implies, assertion_sub, t_update.
      intros st _. reflexivity.
  - apply hoare_pre_false.
    intros st [Hpos Hguard].
    simpl in Hpos, Hguard.
    apply not_true_is_false in Hguard.
    apply negb_false_iff in Hguard.
    exact (axone X 2 st (conj Hpos Hguard)).
Qed.

(*1pt. *)
Example seven :
  {{ X >= 0 }}
  while X > 0 do X := X - 1 end
  {{ X = 0 }}.
Proof.
  eapply hoare_consequence with (P' := {{ True }}).
  - apply hoare_while. apply hoare_post_true. intros st. exact I.
  - unfold assert_implies. intros st _. exact I.
  - unfold assert_implies. intros st [_ Hguard]. simpl in Hguard.
    apply not_true_is_false in Hguard.
    apply negb_false_iff in Hguard.
    apply Nat.leb_le in Hguard. simpl. lia.
Qed.

(*1pt. *)
Example eight :
  {{ True }}
  X := 0;
  Y := 0;
  while (~ (X = Z)) do
    X := X + 1;
    Y := Y + ((2 * X)-1)
  end
  {{ Y = Z * Z }}.
Proof.
  eapply hoare_seq with (Q := {{ X = 0 }}).
  - eapply hoare_seq with (Q := {{ Y = X * X }}).
    + eapply hoare_consequence_post.
      * apply hoare_while. eapply hoare_seq.
        -- apply hoare_asgn.
        -- eapply hoare_consequence_pre.
           ++ apply hoare_asgn.
           ++ unfold assert_implies, assertion_sub, t_update.
              intros st [Hsquare _]. simpl in *. nia.
      * unfold assert_implies. intros st [Hsquare Hguard]. simpl in *.
        apply not_true_is_false in Hguard.
        apply negb_false_iff in Hguard.
        apply Nat.eqb_eq in Hguard. now rewrite <- Hguard.
    + eapply hoare_consequence_pre.
      * apply hoare_asgn.
      * unfold assert_implies, assertion_sub, t_update.
        intros st Hzero. simpl in *. now rewrite Hzero.
  - eapply hoare_consequence_pre.
    + apply hoare_asgn.
    + unfold assert_implies, assertion_sub, t_update.
      intros st _. reflexivity.
Qed.

(*1pt. *)
Example nine :
  {{ Z > 0 }}
  X := 1;
  Y := X * (X + 1);
  while (~ (X = Z)) do
    X := X + 1;
    Y := Y + (2 * X)
  end
  {{ Y = Z * (Z + 1)}}.
Proof.
  eapply hoare_seq with (Q := {{ X = 1 }}).
  - eapply hoare_seq with (Q := {{ Y = X * (X + 1) }}).
    + eapply hoare_consequence_post.
      * apply hoare_while. eapply hoare_seq.
        -- apply hoare_asgn.
        -- eapply hoare_consequence_pre.
           ++ apply hoare_asgn.
           ++ unfold assert_implies, assertion_sub, t_update.
              intros st [Hproduct _]. simpl in *. nia.
      * unfold assert_implies. intros st [Hproduct Hguard]. simpl in *.
        apply not_true_is_false in Hguard.
        apply negb_false_iff in Hguard.
        apply Nat.eqb_eq in Hguard. now rewrite <- Hguard.
    + eapply hoare_consequence_pre.
      * apply hoare_asgn.
      * unfold assert_implies, assertion_sub, t_update.
        intros st _. reflexivity.
  - eapply hoare_consequence_pre.
    + apply hoare_asgn.
    + unfold assert_implies, assertion_sub, t_update.
      intros st _. reflexivity.
Qed.

(*1pt. *)
Example ten :
  {{ Z > 0 }}
  X := 1;
  Y := 0;
  while (~((X - 1) = Z)) do
    Y := Y + (2 * X);
    X := X + 1
  end
  {{ Y = Z * (Z + 1)}}.
Proof.
  eapply hoare_seq with (Q := {{ X = 1 }}).
  - eapply hoare_seq with (Q := {{ 1 <= X /\ Y + X = X * X }}).
    + eapply hoare_consequence_post.
      * apply hoare_while. eapply hoare_seq.
        -- apply hoare_asgn.
        -- eapply hoare_consequence_pre.
           ++ apply hoare_asgn.
           ++ unfold assert_implies, assertion_sub, t_update.
              intros st [[Hpos Hproduct] _]. simpl in *. split; nia.
      * unfold assert_implies. intros st [[Hpos Hproduct] Hguard]. simpl in *.
        apply not_true_is_false in Hguard.
        apply negb_false_iff in Hguard.
        apply Nat.eqb_eq in Hguard.
        assert (HX : st X = st Z + 1) by lia.
        rewrite HX in Hproduct. nia.
    + eapply hoare_consequence_pre.
      * apply hoare_asgn.
      * unfold assert_implies, assertion_sub, t_update.
        intros st Hone. simpl in *. rewrite Hone. split; lia.
  - eapply hoare_consequence_pre.
    + apply hoare_asgn.
    + unfold assert_implies, assertion_sub, t_update.
      intros st _. reflexivity.
Qed.
