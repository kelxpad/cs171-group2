// Herein lies all common imports, functions, etc.
#import "@preview/codly:2.0.0"
#import "@preview/itemize:0.3.1"

#import "defs.typ": *

// common variables

#let hnf = "1."

// isms

#let ie = context { text("i.e.,", font: "New Computer Modern", style: "italic") }
#let eg = context { text("e.g.,", font: "New Computer Modern", style: "italic") }
#let aka = context { text("a.k.a.,", font: "New Computer Modern", style: "italic") }
#let fka = context { text("f.k.a.,", font: "New Computer Modern", style: "italic") }
#let etc = context { text("etc.", font: "New Computer Modern", style: "italic") }

// macros

#let bycases(..cases) = enum(
  numbering: (..nums) => strong[Case #numbering("1.1", ..nums):],
  ..cases.pos()//.map(enum.item),
)

#let missingfig(content) = {
  box(
    stroke: 1pt + black,
    fill: orange,
    width: 100%,
    inset: 1em
  )[
    #align(center)[missing fig]

    #content
  ]
}

#let llm(file, note, ref: none) = enum.item[
  #raw("LLM_Logs/" + file)
  \ \
  #note
  #if (ref != none) { itemize.elabel(ref) }
]

#let ol(..args) = itemize.default-enum[
  #enum(
    ..args.named(),
    ..args.pos(),
  )
]

#let ul(..args) = itemize.default-list[
  #list(
    ..args.named(),
    ..args.pos(),
  )
]

#let code = codly.new

#let highlightrange(s, e, color: blue.lighten(80%)) = range(s, e + 1).map((n) => (line: n, color: color))

#let file(..args, file: none) = {
  let f = if (file != none) { file } else { args.pos().at(0) }

  code(
    file: f,
    ..args.named(),
    path("/" + f),
  )
}

#let listing(content, caption: [], ref: none) = [
  #figure(content, caption: caption) #label(if (ref != none) { ref } else { "" })
]

#let file-subset(f, base: 1, bounds: none) = (ranges: none) => f(
    smart-skip: (
      first: false,
      rest: true,
    ),
    ranges: if (ranges == none) { 
      ((base + 1, if (bounds == none) { none } else { base + bounds }),)
    } else {
      ranges.map((p) => (p.at(0) + base, if (p.at(1) == none) or (bounds <= p.at(1)) { base + bounds } else { p.at(1) + base }))
    },
)

// files

#let proofs-main(..args) = {
  codly.new(
    raw(
      read("/proofs/main.v"),
      block: true,
      lang: "rocq",
    ),
    file: "main.v",
    ..args.named(),
  )
}

#let proofs-sys(..args) = {
  codly.new(
    raw(
      read("/proofs/proc.v"),
      block: true,
      lang: "rocq",
    ),
    file: "proc.v",
    ..args.named(),
  )
}

#let proofs-sys(..args) = {
  codly.new(
    raw(
      read("/proofs/sys.v"),
      block: true,
      lang: "rocq",
    ),
    file: "sys.v",
    ..args.named(),
  )
}

#let proofs-proc = file.with(file: "/proofs/proc.v")
