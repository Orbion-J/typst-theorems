#import "fmt.typ": *
#import "thm.typ": *

/// Various metadata objects that are resolved to the qed symbol given to @thm-rules.
/// - the bare qed symbol
#let qed-symbol = metadata("thm-qed-symbol")
/// - the qed symbol, at the end of a proof
#let qed-end = metadata("thm-qed-end")
/// - the qed symbol, flushed to the right
#let qed-flushed = [#h(1fr) #metadata("thm-qed-symbol")]
/// - displays the qed symbol here and removes the one at the end (`qed-end`)
#let qed-here-noflush = [#metadata("thm-qed-here") #metadata("thm-qed-symbol")]
#let qed-here = [#h(1fr) #qed-here-noflush]


/// Used as @thm-fmt-block.body-fmt by @proof, for properly styling proofs
/// with a `qed` symbol inserted at the end of the body.
/// Also see @qedhere.
/// #example(```
/// #show: thm-rules.with(qed-symbol: $"QED"$)
///
/// #proof-body-fmt[#lorem(3)]
///
/// #proof-body-fmt[
///   $
///     phi.alt(x) = 1/sqrt(2 pi) e^(-x^2\/2) #qedhere
///   $
/// ]
/// ```,
/// mode: "markup",
/// scope: (thm-rules: thm-rules-2)
/// )
///
/// -> content
#let proof-body-fmt(
  /// Proof body.
  /// -> content
  body,
  /// How to display qed symbols.
  /// If `auto` displays one at the end only if there is no `qed-here`.
  /// If `true` always displays one at the end.
  /// If `false` never displays one at the end.
  /// If `content` displays the argument instead of the qed symbol.
  /// -> auto | bool | content
  qed: auto,
) = {
  body
  if qed == auto {
    qed-end
  } else if qed == true {
    qed-flushed
  } else if qed == false {
    none
  } else {
    h(1fr)
    qed
  }
}

/// Proof environment.
/// Identical to @thm, with different defaults.
/// Uses the @thm-fmt-block formatting function (for @thm.fmt), with
/// @proof-body-fmt (for @thm-fmt-block.body-fmt).
/// #example(```
/// >>> #show: thm-rules
/// #thm(base: none)[
///   #lorem(6)
/// ]
/// #proof[
///   #lorem(3)
/// ]
/// ```,
/// mode: "markup",
/// scope: (thm-rules: thm-rules-2)
/// )
///
/// -> function
#let proof(..args, qed: auto) = thm(
  supplement: "Proof",
  numbering: none,
  name-fmt: emph,
  title-fmt: emph,
  body-fmt: proof-body-fmt.with(qed: qed),
  separator: [. ],
  ..args,
)


// Show rule that checks if there is a qedhere in the proof
// to know wether or not to display the qed-end.
#let show-hasqed(fig: none, it) = {
  show metadata.where(value: "thm-qed-end"): context {
    let has-qedhere = (
      query(
        metadata.where(value: "thm-qed-here").within(fig.location()),
      ).len()
        != 0
    )
    if has-qedhere { none } else {
      qed-flushed
    }
  }
  it
}

// Show rule for the other qed metadata objects
#let show-qed(qed-symbol: $qed$, it) = {
  show metadata.where(value: "thm-qed-symbol"): qed-symbol

  // show metadata.where(value: "thm-qed-here"): none

  it
}
