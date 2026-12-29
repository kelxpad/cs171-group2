#import "common.typ": *

==== P1. Selection soundness and completeness. <property-1>
The scheduler selects a process precisely when there is at least one runnable
process, and any selected process is runnable. That is,

$ select(P) = bot <==> procs_RUNNABLE (P) = emptyset $
$ select(P) = p ==> p in procs_RUNNABLE (P) $

First, we prove the biconditional. We look at the two cases for the list
returned by `candidates`.

#bycases(
  [
    $procs_RUNNABLE (P)$ is empty.

    The candidate list is empty, so `select` returns `none`. Both sides of the
    biconditional hold.
  ],
  [
    $procs_RUNNABLE (P)$ is nonempty.

    Let $b :: L$ be the candidate list. Then $select(P) = best(b, L)$, so the
    scheduler selects a process. Both sides of the biconditional are false.
  ],
)

This proves the biconditional, as shown in the `select_none` theorem
#rocq-ref("select_none").

Next, suppose that $select(P) = p$. If the candidate list were empty, `select`
would return `none`, a contradiction. Thus, the list is of the form $b :: L$
and $p = best(b, L)$.

We show by structural induction on $L$ that $best(b, L) in (b :: L)$ for any
initial candidate $b$. If $L$ is empty, $best(b, L) = b$, which belongs to
the list. Otherwise, let $L = a :: T$. Depending on the result of $better(a, b)$,
the recursive call returns either $best(a, T)$ or $best(b, T)$. By the
induction hypothesis, the former belongs to $a :: T$ and the latter to
$b :: T$. In either case, the result belongs to $b :: a :: T$. This proves
the `best_in_list` lemma #rocq-ref("best_in_list").

Applying this lemma to the candidate list gives $p in procs_RUNNABLE (P)$.
This is the first conjunct of the `select_best` theorem #rocq-ref("select_best").

With both these parts, we have proven #link(<property-1>)[*Property 1*].
