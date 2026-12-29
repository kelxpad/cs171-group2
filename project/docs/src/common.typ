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

// The paper and the optional appendix use the same Rocq sources.
// From project/docs, compile with --root .. so Typst can read project/proofs.
#let rocq-source(file) = read("../../proofs/" + file)

// Index declaration headers once. Notations use the quoted pattern as their name.
#let rocq-index = {
  let header = regex(
    "^\\s*(?:Theorem|Lemma|Corollary|Definition|Fixpoint|Inductive|Structure|Record|Notation)"
    + "\\s+(\"[^\"]+\"|[\\w']+)",
  )
  let delimiters = regex("\"[^\"]*\"|\\(\\*|\\*\\)")
  let locations = (:)
  for file in ("proc.v", "sys.v", "main.v") {
    let depth = 0
    for (i, line) in rocq-source(file).split("\n").enumerate() {
      let decl = if depth == 0 { line.match(header) }
      if decl != none {
        let name = decl.captures.first().trim("\"")
        let hits = locations.at(name, default: ())
        locations.insert(name, hits + ((file, i + 1),))
      }
      // Count lines inside nested comments, but ignore declarations in them.
      for token in line.matches(delimiters) {
        if token.text == "(*" { depth += 1 }
        if token.text == "*)" { depth -= 1 }
      }
    }
  }
  locations
}

#let rocq-ref(name) = {
  let hits = rocq-index.at(name, default: ())
  assert(hits.len() > 0, message: "Missing Rocq declaration: " + name)
  assert(hits.len() == 1, message: "Ambiguous Rocq declaration: " + name)
  let (file, line) = hits.first()
  [(#raw(file), Line #line)]
}

#let proof-listing(file, ..args) = codly.new(
  raw(rocq-source(file), block: true, lang: "rocq"),
  file: file,
  ..args.named(),
)

#let proofs-proc = proof-listing.with("proc.v")
#let proofs-sys = proof-listing.with("sys.v")
#let proofs-main = proof-listing.with("main.v")
