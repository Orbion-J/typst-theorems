#import "counter.typ": thm-counter-get, thm-counter-step, thm-counters
#import "fmt.typ": *
#import "utils.typ": *

/// Numbered theorem environment.
/// #example(
/// ```
/// >>>#show: thm-rules
/// #thm(base: none)[Name][
///   #lorem(10)
/// ]
///
/// #thm(supplement: "Corollary", base: "Theorem")[
///   #lorem(7)
/// ]
/// ```,
/// mode: "markup",
/// scope: (thm-rules: thm-rules-1)
/// )
/// -> figure
#let thm(
  /// Extra arguments.
  /// Unnamed argument: see @thm.name.
  /// Named argument: arguments passed to @thm.fmt.
  /// -> arguments
  ..args,
  /// Theorem body.
  /// -> content
  body,
  /// Theorem supplement.
  /// -> str | content
  supplement: "Theorem",
  /// Environment counter name.
  /// Default is `"Theorem"`
  /// If ```typc auto```, defaults to @thm.supplement.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #thm(
  ///   supplement: "Proposition",
  ///   counter: "Theorem",
  ///   base: none
  /// )[
  ///   #lorem(7)
  /// ]
  /// ```,
  /// mode: "markup",
  /// scope: (thm-rules: thm-rules-2)
  /// )
  /// -> str | auto
  counter: auto,
  /// Base counter name, whose numbering prefixes the theorem environment
  /// numbering.
  /// If ```typc "heading"```, use the heading counter. (Default)
  /// If ```typc none```, the theorem environment maintains a global count with no
  /// prefix.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #thm(supplement: "Example", base: "Theorem")[
  ///   #lorem(4)
  /// ]
  /// ```,
  /// mode: "markup",
  /// scope: (thm-rules: thm-rules-2)
  /// )
  /// -> str | none
  base: "heading",
  /// Base level, determining the number of levels of the `base` numbering to
  /// use for the theorem environment numbering.
  /// If ```typc none```, all levels from the `base` numbering are used.
  /// Setting a base level higher than what the `base` provides will introduce zeros for padding.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #thm(
  ///   supplement: "Sub-Sub-Theorem",
  ///   base: "Theorem",
  ///   base-level: 2
  /// )[
  ///   #lorem(12)
  /// ]
  /// ```,
  /// mode: "markup",
  /// scope: (thm-rules: thm-rules-2)
  /// )
  /// -> int | none
  base-level: none,
  /// Theorem name.
  /// If ```typc auto```, the first positional argument from
  /// @thm.args (if present) is chosen as the theorem environment's name.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #thm(name: "Named", base: none)[
  ///   #lorem(4)
  /// ]
  /// #thm(base: none)[Also Named][
  ///   #lorem(8)
  /// ]
  /// ```,
  /// mode: "markup",
  /// scope: (thm-rules: thm-rules-2)
  /// )
  /// -> content
  name: auto,
  /// Theorem number.
  /// If ```typc auto``` (and @thm.numbering is not ```typc none```), the
  /// number is computed based on @thm.counter, @thm.base, @thm.base-level.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #thm(number: $dagger dagger$)[
  ///   #lorem(5)
  /// ] <d-dag>
  ///
  /// Recall @d-dag.
  /// ```,
  /// mode: "markup",
  /// scope: (thm-rules: thm-rules-2)
  /// )
  /// -> content | auto | none
  number: auto,
  /// Theorem numbering style.
  /// Default is `"1.1"`.
  /// If ```typc none```, numbering is suppressed.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #thm(supplement: "Remark", numbering: none)[
  ///   #lorem(5)
  /// ]
  /// ```,
  /// mode: "markup",
  /// scope: (thm-rules: thm-rules-2)
  /// )
  /// -> str | function | none
  numbering: "1.1",
  /// Label for being deferred to later, without appearing in the current position.
  /// If ```typc none```, the theorem is not deferred. (Default)
  /// If a label, the theorem is deferred and can be restated using this label.
  /// See @restate.
  /// -> label | none
  defer: none,
  /// Formatting function controlling the appearance of the theorem
  /// environment, of type ```typc ..args -> content```.
  /// Recognised arguments are:
  /// - General information about the theorem, retrieved from the argements of @thm:
  ///   `name`, `numbering`, `supplement`
  ///   `counter`, `base`, `base-level` and `ref-fmt`
  /// - The body of the theorem: `body`
  /// - The number of the theorem: `number`
  ///   Should appear once and only once for the numbering to work well.
  /// - Formatting functions:
  ///   `name-fmt`, `title-fmt` and `body-fmt`
  /// - A separator between title and body: `separator`
  /// - The extra named arguments passed to @thm.
  ///   For the default function, should be block arguments.
  /// Default is @thm-fmt-block.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #let thm-color = thm.with(
  ///   base: none,
  ///   fmt: (..args) => {
  ///     let color = args.at("color", default: black)
  ///     [*#args.supplement~#args.number.* #text(color, thm.body)]
  ///   }
  /// )
  ///
  /// #thm-color[#lorem(15)]
  /// #thm-color(color: blue)[#lorem(7)]
  /// ```,
  /// mode: "markup",
  /// scope: (thm-rules: thm-rules-2)
  /// )
  /// -> function
  fmt: thm-fmt-block,
  /// Formatting function for references, with the same form as @thm.fmt.
  /// The `thm` dictionary carries an additional `ref-supplement` key containing
  /// the supplement used in the ```typ @cite[ref-supplement]``` call.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #let thm-ref-name = thm.with(
  ///   base: none,
  ///   ref-fmt: (info, number) => {
  ///     [#info.name~(#info.supplement~#number)]
  ///   },
  /// )
  ///
  /// #thm-ref-name[Gauss][#lorem(17)] <gauss>
  ///
  /// By @gauss, ...
  /// ```,
  /// mode: "markup",
  /// scope: (thm-rules: thm-rules-2)
  /// )
  /// -> function
  ref-fmt: default-ref-fmt,
) = {
  let counter = if counter == auto {
    supplement
  } else { counter }

  let name = if name == auto {
    if args != none and args.pos().len() > 0 {
      args.pos().first()
    } else {
      none
    }
  } else { name }

  // Bundled general information
  // Passed to the different metadata and to the fmt function
  let thm-info = (
    name: name,
    numbering: numbering,
    supplement: supplement,
    ref-fmt: ref-fmt,
    counter: counter,
    base: base,
    base-level: base-level,
  )

  // metadata to compute the number
  let number = if number == auto {
    if numbering == none {
      none
    } else {
      metadata((
        kind: "thm-number-new",
        info: thm-info,
      ))
    }
  } else { number }

  let numbering = if numbering == none {
    none
  } else {
    id => metadata((
      kind: "thm-number-ref",
      id: id,
      info: thm-info,
    ))
  }

  let body = fmt(body: body, number: number, ..thm-info, ..args.named())

  let fig = figure(
    kind: "thm",
    supplement: supplement,
    outlined: false,
    numbering: numbering,
    caption: name,
    body,
  )

  if defer != none { place(hide[#fig#defer]) } else { fig }
}

/// Restating function.
/// Restate the theorem referenced by a label (the theorem may be a deferred one).
/// A restate call should always be done *later* in the document
/// than the restated theorem.
/// -> context
#let restate(
  /// Label pointing to the theorem to restate.
  /// -> label
  label
) = {
  show metadata: filter-metadata.with(kind: "thm-number-new", f: v => {
    metadata((kind: "thm-number-restate", info: v.info, label: label))
  })

  context query(label).first()
}
