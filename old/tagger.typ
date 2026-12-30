#import "utils.typ": *

/// Add content which floats to the right in an equation.
/// #example(```
/// >>> #show: thm-rules
/// $
///   (a + b)^2
///     &= a^2 + 2 a b + b^2 \
///     &<= 2a^2 + 2b^2 #tag[(AM-GM)] \
///     &<= 2 thin max{a, b}^2.
/// $
/// ```,
/// mode: "markup",
/// scope: (thm-rules: thm-rules-2)
/// )
///
/// -> content
#let tag(
  /// Content to use as tag
  /// -> any
  t,
  /// If ```typc false```, tags occupy no horizontal space in the equation layout.
  /// Set this to ```typc true``` if equation content overlaps the tag.
  /// This will have the minor disadvantage of moving the equation off-center
  /// to accommodate the tag.
  /// #example(```
  /// >>> #show: thm-rules
  /// Bad:
  /// $
  ///   a^2 + 2 a b + b^2
  ///     <= 2a^2 + 2b^2 #tag[(AM-GM)]
  /// $
  /// Moved:
  /// $
  ///   a^2 + 2 a b + b^2
  ///     <= 2a^2 + 2b^2 #tag(move: true)[(AM-GM)]
  /// $
  /// ```,
  /// mode: "markup",
  /// scope: (thm-rules: thm-rules-2)
  /// )
  ///
  /// *Note:* Trying to determine this option automatically currently causes
  /// layout convergence issues in some cases.
  ///
  /// -> bool
  move: false,
) = box(metadata((kind: "tag", tag: t, move: move)))


/// Show rule function that resolves tags.
/// Write ```typc #show: tagger``` at the beginning of your document.
#let tagger(body) = {
  show math.equation: eq => {
    show metadata: filter-metadata.with(kind: "tag", f: value => {
      context {
        let pos-numbering = {
          let q = query(
            metadata
              .where(value: "thm-equation-numbering")
              .after(eq.location()),
          )
          if q.len() == 0 {
            panic(
              "Error trying to compute tag's position. Numbered equations cannot have tags.",
            )
          } else {
            q.first().location().position()
          }
        }
        let pos-here = here().position()
        let height = measure(value.tag).height
        let width = measure(value.tag).width
        let dx = -pos-here.x + pos-numbering.x - width
        if value.move {
          move(dx: dx, value.tag)
        } else {
          place(bottom, dx: dx, value.tag)
        }
      }
    })

    if eq.numbering == none {
      math.equation(
        block: eq.block,
        numbering: x => metadata("thm-equation-numbering"),
        number-align: eq.number-align,
        supplement: eq.supplement,
        eq.body,
      )
    } else {
      eq
    }
  }

  body
}

