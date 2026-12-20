#import "@preview/rubber-article:0.5.2": *
#import "@preview/codly:2.0.0"
#import "@preview/itemize:0.3.1"

#import "/src/common.typ": hnf

// redundancy for formatting footnotes
// TODO: find better solution
#show footnote.entry: it => {
  show ref: it => {
    let el = it.element
    if el != none and el.func() == heading {
      let num = numbering("1.1", ..counter(heading).at(el.location()))
      link(el.location())[Item #num]
    } else {
      it
    }
  }
  
  show: codly.ref-set_(sep: [, Line ])

  it
}

#show: article.with(
  lang: "en",
  page-margins: 0.5in,
  par-first-line-indent: 0em,
  par-spacing: 1em,
  heading-numbering: hnf,
)

#maketitle(
  title: [CS 171 --- Verification of a Shortest-Job-First Scheduler],
  authors: ("D.S. Flores", "K.F. Padilla", "H.J. Vicencio"),
  date: datetime(year: 2026, month: 12, day: 25).display("[day] [month repr:long] [year]"),
)

// experiment on floating figures
/*
#show figure: it =>  place(
  bottom + center,
  scope: "parent",
  float: true,
  it,
)
// */

// reference formatting
#show ref: it => {
  let el = it.element
  if el != none and el.func() == heading {
    let num = numbering("1.1", ..counter(heading).at(el.location()))
    link(el.location())[Item #num]
  } else {
    it
  }
}

// code block formatting
#show: codly.theme("one-light", accent: blue)
#show: codly.set_(lang-position: none, smart-skip: true)
#show: codly.ref-set_(sep: [, Line ])

// itemized list item references
#show: itemize.config.ref

// experiment on breakable figures
#show figure: set block(breakable: true)

// block quote formatting
#show quote.where(block: true): it => {
  align(center, block(
    width: 80%,
    above: 1.5em,
    below: 1.5em,
    stroke: (left: 2pt + gray.lighten(40%), rest: none),
    align(left, it),
  ))
}

#include "src/p01_abstract.typ"
#include "src/p02_introduction.typ"
#include "src/p03_property_specification.typ"
#include "src/p04_results_and_discussion.typ"
#include "src/p05_conclusion.typ"
#include "src/p06_references.typ"