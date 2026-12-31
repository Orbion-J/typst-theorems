#import "@preview/tidy:0.4.2"
#import "../lib.typ": *
#import thm-counter: *
#import thm-themes.ams: *

#let project(title: "", author: "", url: "", body) = {
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: center)
  set document(author: author, title: title)
  set text(font: "Libertinus Serif", lang: "en")
  set heading(numbering: "1.1")
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 5): set heading(numbering: none)
  show heading.where(level: 6): set heading(numbering: none)
  show heading.where(level: 7): set heading(numbering: none)
  set par(justify: true)
  set list(marker: ([•], [--]), indent: 1em)
  show heading.where(level: 1): it => pad(bottom: 0.5em, it)
  show heading.where(level: 2): it => pad(bottom: 0.5em, it)
  show link: it => text(blue, it)

  block(below: 1.5em, text(weight: 500, 2.7em, title))

  block(below: 2.5em)[
    #set text(1.1em, style: "italic")
    #author \
    #link(url)
  ]

  v(2em)

  body
}

#let LATEX = box({
  set text(font: "New Computer Modern")
  [L]
  box(move(
    dx: -5.2pt,
    dy: -1.2pt,
    box(scale(65%)[A]),
  ))
  box(move(
    dx: -7.8pt,
    dy: 0pt,
    [T],
  ))
  box(move(
    dx: -9.6pt,
    dy: 2.7pt,
    box(scale(100%)[E]),
  ))
  box(move(
    dx: -11.2pt,
    dy: 0pt,
    [X],
  ))
  h(-10.6pt)
})


#let layout-example(
  code,
  preview,
  dir: ltr,
  ratio: 1,
  scale-preview: auto,
  code-block: block,
  preview-block: block,
  col-spacing: 5pt,
) = {
  grid(
    columns: (1fr, 1fr),
    gutter: 0.5em,
    inset: 0.5em,
    grid.cell(fill: silver, code), grid.cell(stroke: 1pt + silver, preview),
  )
}

#let scope = (
  thm-themes: thm-themes,
  thm-counter: thm-counter,
  thm-rules: thm-rules,
  thm: thm,
  proof: proof,
  proof-body-fmt: proof-body-fmt,
  qedhere: qedhere,
  restate: restate,
  thm-fmt-block: thm-fmt-block,
  qedhere-noflush: qedhere-noflush,
)

#let show-example = tidy.show-example.show-example.with(
  scale-preview: 100%,
  layout: layout-example,
  preview-block: block.with(
    radius: 3pt,
    fill: rgb("#e4e5ea"),
  ),
  code-block: block.with(
    radius: 3pt,
    stroke: .5pt + luma(200),
    // breakable: false
  ),
)

#let example = show-example.with(scope: scope)
#let example-code(code) = block(
  width: 100%,
  inset: 5pt,
  radius: 3pt,
  stroke: .5pt + luma(200),
  breakable: false,
  code,
)

#let mk-module(path) = tidy.parse-module(
  read(path),
  name: "dtheorems",
  enable-curried-functions: false,
  preamble: "#set heading(outlined: false);",
  scope: scope,
)
#let show-module(module) = tidy.show-module(
  module,
  style: (
    show-outline: tidy.styles.default.show-outline,
    show-type: tidy.styles.default.show-type,
    show-function: tidy.styles.default.show-function,
    show-parameter-list: tidy.styles.default.show-parameter-list,
    show-parameter-block: tidy.styles.default.show-parameter-block,
    show-reference: tidy.styles.default.show-reference,
    show-variable: tidy.styles.default.show-variable,
    show-example: show-example,
  ),
  sort-functions: none,
  show-outline: true,
  first-heading-level: 2,
  show-module-name: false,
  break-param-descriptions: true,
)



#let fn(fn, post: "()", module: "dtheorems") = {
  link(label(module + "-" + fn + post), raw(lang: "typ", fn))
}
#let var = fn.with(post: "")
