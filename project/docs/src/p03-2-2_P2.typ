#import "common.typ": *

==== P2. Scheduling priority correctness. <property-2>
We now show that no runnable process is preferred to the process selected by
the scheduler. We define the predicate $isbest(P, p)$, represented in Rocq by
`is_best` #rocq-ref("is_best"), as follows.

$ isbest(P, p) <==> (forall q in procs_RUNNABLE (P), better(q, p) = "false") $

Thus, we wish to prove that

$ select(P) = p ==> isbest(P, p) $

#block(width: 100%, breakable: false)[
  We first prove the `best_minimum` lemma #rocq-ref("best_minimum"). For any
  $b$ and $L$,

  $ q in (b :: L) ==> better(q, best(b, L)) = "false" $
]

We proceed by structural induction on $L$. If $L$ is empty, then $q = b$ and
$best(b, L) = b$. Since no process is preferred to itself, $better(b, b) =
"false"$ by the `better_irreflexivity` lemma #rocq-ref("better_irreflexivity").

For the inductive step, let $L = a :: T$ and $r = best(b, a :: T)$. Assume
that the lemma holds for $T$ with any initial candidate $b$ and any process
$q$. Since $q in (b :: a :: T)$, we consider the following cases.

#bycases(
  [
    $q = b$.

    If $better(a, b) = "true"$, then $r = best(a, T)$. Suppose that $b$ is
    preferred to $r$. By the `better_transitivity` lemma
    #rocq-ref("better_transitivity"),
    $a$ would also be preferred to $r$. This contradicts the induction
    hypothesis applied to $a in (a :: T)$. Thus, $better(b, r) = "false"$.

    Otherwise, $r = best(b, T)$, and the induction hypothesis applied to
    $b in (b :: T)$ gives $better(b, r) = "false"$.
  ],
  [
    $q = a$.

    If $better(a, b) = "true"$, then $r = best(a, T)$, so the result follows
    from the induction hypothesis applied to $a in (a :: T)$.

    Otherwise, $r = best(b, T)$. We have $better(a, b) = "false"$ and, by the
    induction hypothesis, $better(b, r) = "false"$. Thus, $better(a, r) =
    "false"$ by the `not_better_transitivity` lemma
    #rocq-ref("not_better_transitivity").
  ],
  [
    $q in T$.

    Since $q$ belongs to both $a :: T$ and $b :: T$, the induction hypothesis
    gives $better(q, r) = "false"$ in either recursive call.
  ],
)

This proves the lemma. In Rocq, the three comparison lemmas used above follow
by expanding `better` and rewriting the Boolean tests as comparisons of natural
numbers.

Now, suppose that $select(P) = p$. As in #link(<property-1>)[*Property 1*],
the candidate list is of the form $b :: L$ and $p = best(b, L)$. Applying
`best_minimum` to each runnable process $q$ gives $better(q, p) = "false"$.
Thus, $isbest(P, p)$ holds. This is the second conjunct of the `select_best`
theorem #rocq-ref("select_best").

With this, we have proven #link(<property-2>)[*Property 2*].
