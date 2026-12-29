#import "@preview/rubber-article:0.5.2": *
#import "@preview/codly:2.0.0"
#import "@preview/itemize:0.3.1"

#import "src/common.typ": hnf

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
  cols: 1,
)

#place(
  top + center,
  scope: "parent",
  float: true,
)[
  #maketitle(
    title: [CS 171 --- Verification of a Shortest-Job-First Scheduler],
    authors: ("D.S. Flores", "K.F. Padilla", "H.J. Vicencio"),
    date: datetime(year: 2026, month: 12, day: 25).display("[day] [month repr:long] [year]"),
  )
]

// inline headings for property titles
#show heading.where(level: 4): it => context {
  strong(it.body) + [ ]
}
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

// math block spacing
#show math.equation.where(block: true): set block(above: 1.5em, below: 1.5em)

// code block formatting
#show: codly.theme(codly.define-theme(
  base: "one-light",
  accent: blue,
))
#show: codly.set_(lang-position: none, smart-skip: true)
#show: codly.ref-set_(sep: [, Line ])
#set raw(syntaxes: "Rocq.sublime-syntax", theme: "Rocq.tmTheme")

// itemized list item references
#show: itemize.config.ref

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

// ordered and unordered list spacing
#set enum(spacing: 1em)
#set list(spacing: 1em)

#abstract[
  #include "src/p01_abstract.typ"
]

#include "src/p02_introduction.typ"
#include "src/p03_property_specification.typ"
#include "src/p04_results_and_discussion.typ"
#include "src/p05_conclusion.typ"
#include "src/p06_references.typ"

// appendices of file dumps
/*
#pagebreak()

#show: appendix.with(title: "Appendices")

// experiment on breakable figures
#show figure: set block(breakable: true)

#include "src/p07_appendix.typ"
// */
