#import "counter.typ": thm-counter-get, thm-counter-step, thm-counters

#let _numbering = numbering

#let thm-fmt-block(
  /// Theorem data.
  /// See @thm.fmt for details.
  /// -> dictionary
  thm,
  /// Named arguments for the block.
  /// -> dictionary
  block-args: (:),
  /// Formatting for the environment name.
  /// -> function
  name-fmt: x => [(#x)],
  /// Formatting for the environment title (head and number).
  /// -> function
  title-fmt: strong,
  /// Formatting for the environment body.
  /// -> function
  body-fmt: emph,
  /// Separator between title and body.
  /// -> content
  separator: [*.* ],
) = {
  let name = []
  if thm.name != none {
    name = [ #name-fmt(thm.name)]
  }

  // Swallow formatting arguments passed directly to the `thm`
  block-args = thm.args.remove("block-args", default: block-args)
  name-fmt = thm.args.remove("name-fmt", default: name-fmt)
  title-fmt = thm.args.remove("title-fmt", default: title-fmt)
  body-fmt = thm.args.remove("body-fmt", default: body-fmt)
  separator = thm.args.remove("separator", default: separator)

  let title = thm.supplement
  if not thm.number == none {
    title += [ #thm.number]
  }
  title = title-fmt(title)
  let body = body-fmt(thm.body)
  return block(
    width: 100%,
    ..block-args,
    ..thm.args,
    [#box[#title]#name#separator#body],
  )
}

#let thm(
  ..args,
  body,
  supplement: "Theorem",
  counter: auto,
  base: "heading",
  base-level: none,
  name: auto,
  number: auto,
  numbering: "1.1",
  restate: false,
  defer: false,
  fmt: thm-fmt-block,
  ref-fmt: thm => {
    // let supplement = thm.supplement
    // if thm.ref-supplement != none { supplement = thm.ref-supplement }
    // if thm.ref-supplement == [!] and thm.name != none {
    //   [#link(thm.loc, thm.name)]
    //   return
    // }
    // if supplement != none and supplement != [] { supplement = [#supplement~] }
    // [#supplement#link(thm.loc, thm.number)]
  },
) = {
  let counter = if counter == auto {
    supplement
  } else { counter }

  let number-update = if number == auto and numbering != none {
    context {
      thm-counter-step(
        counter,
        base: base,
        base-level: base-level,
      )
    }
  }

  let number = if number == auto {
    if numbering == none {
      none
    } else {
      context { _numbering(numbering, ..thm-counter-get(counter)) }
    }
  } else { number }

  let name = if name == auto {
      if args != none and args.pos().len() > 0 {
        args.pos().first()
      } else {
        none
      }
    } else { name }

  let thm = (
    args: args.named(),
    supplement: supplement,
    counter: counter,
    base: base,
    base-level: base-level,
    name: name,
    body: body,
    fmt: fmt,
    numbering: numbering,
    number: number,
    restate: restate,
    defer: defer,
    ref-fmt: ref-fmt,
  )

  // metadata((thm: thm))
  return figure(
    kind: "thm",
    supplement: supplement,
    number-update + [#metadata((thm: thm)) <thm>],
    outlined: false,
    numbering: _ => thm.number,
  )

  // figure(kind:"thm", supplement: supplement, metadata((thm: thm)))
}

#let qedhere = metadata("thm-qedhere")
#let qed-symbol = metadata("thm-qed-symbol")
#let _qed-symbol = qed-symbol

#let thm-rules(
  qed-symbol: $qed$,
  doc,
) = {
  show metadata: data => {
    if (
      type(data.value) == dictionary and data.value.keys().contains("thm")
    ) {
      let thm = data.value.thm
      (thm.fmt)(thm)
    } else { data }
  }
  show figure.where(kind: "thm"): it => {
    set block(breakable: true)
    set align(left)
    it.body
  }

  show metadata.where(value: "thm-qed-symbol"): qed-symbol

  show metadata.where(value: "thm-qedhere"): {
    h(1fr)
    _qed-symbol
  }

  doc
}
