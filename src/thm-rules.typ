#import "ref.typ": *
#import "thm.typ": *
#import "proof.typ": *
#import "tagger.typ" as tg

/// Wrapper around `proofs.qed-here` so it can be used properly in equations.
/// Uses `tagger`.
/// #example(```
/// >>> #show: thm-rules
/// #proof[
///   #lorem(3)
///   $ x^2 + y^2 = z^2. #qedhere $
/// ]
///
/// #proof[
///   + #lorem(4)
///   + #lorem(5) #qedhere
/// ]
///
/// #proof[
///   $
///     (a + b)^2 &= (a + b)(a + b) \
///               &= a^2 + 2 a b + b^2. #qedhere
///   $
/// ]
/// ```,
/// mode: "markup",
/// scope: (thm-rules: thm-rules-2)
/// )
/// -> metadata
#let qedhere = metadata("qedhere")

#let resolve-qedhere(body, tagger: true) = {
  show math.equation: it => {
    show metadata.where(value: "qedhere"): if tagger {
      tg.tag(qed-here-noflush)
    } else { qed-here }
    it
  }

  show metadata.where(value: "qedhere"): qed-here

  body
}

#let resolve-numbers(body) = {
  show metadata: filter-metadata.with(kind: "thm-number-new", f: v => {
    context thm-counter-step(
      v.info.counter,
      base: v.info.base,
      base-level: v.info.base-level,
    )
    context _numbering(v.info.numbering, ..thm-counter-get(v.info.counter))
  })

  show metadata: filter-metadata.with(kind: "thm-number-restate", f: v => {
    context _numbering(
      v.info.numbering,
      ..thm-counters
        .final()
        .at("all")
        .at(
          int(
            counter(figure.where(kind: "thm")).at(v.label).first(),
          )
            - 1,
        ),
    )
  })

  body
}

/// Rules for styling theorem environments, references, proofs, etc.
/// _Must appear at the beginning of the document._
///
/// -> content
#let thm-rules(
  body,
  /// Symbol displayed at the end of proofs.
  /// See @proofs, @qedhere
  /// Use as
  /// #example(```
  /// #show: thm-rules.with(
  ///   qed-symbol: $square$
  /// )
  ///
  /// #proof[
  ///   #lorem(5)
  ///   $ integral_0^oo sin(x)/x thin d x = pi/2. #qedhere $
  /// ]
  ///
  /// ```,
  /// mode: "markup",
  /// scope: (thm-rules: thm-rules-2)
  /// )
  /// -> content
  qed-symbol: $qed$,
  tagger: true,
) = {
  show: resolve-numbers

  show: if tagger { tg.tagger } else { it => it }

  show figure.where(kind: "thm"): it => {
    set block(breakable: true)
    set align(left)
    show: show-hasqed.with(fig: it)
    it.body
  }

  show ref: show-ref

  show: show-qed.with(qed-symbol: qed-symbol)

  show: resolve-qedhere.with(tagger:tagger)

  body
}
