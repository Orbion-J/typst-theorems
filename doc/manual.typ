#import "@preview/tidy:0.4.3"
#import "manual-template.typ": *

#show: thm-rules
#show: project.with(
  title: "dTheorems",
  author: "Orbion",
  url: "https://github.com/Orbion-J/typst-theorems",
)

This package provides functions that help create numbered theorem
environments, taking heavy inspiration from the #LATEX packages `amsthm`,
`thmtools`, `apxproof`.

This package is a fork from sahasatvik's #link("https://github.com/sahasatvik/typst-theorems")[cTheorems]. It is designed to be more reliable and performant while keeping he API almost the same. See @comparison-ct for more details on how they compare.

A _theorem environment_ combines content with automatically updated
_numbering_ information.
Theorem environments can
- share the same counter (_Theorems_ and _Lemmas_ often do so)
- have their counters attached to headings or other environments
  (_Corollaries_ are often numbered based upon the parent _Theorem_)
- be ```typ <label>```-ed and ```typ @reference```-d
- be restated or deferred to appear later in the document.

This package also introduces a few miscellaneous features related to
mathematical writing.
- Proof environments, with _QED_ symbols.
- Predefined sets of commonly used theorem environments, and a few themes.

#outline(indent: 2em, depth: 3, target: heading.where(numbering: "1.1"))

#pagebreak()
= Setup

#example-code(
  ```typst
  #import "@preview/dtheorems:0.1.0": *
  #show: thm-rules    // Must include!
  ```,
)
_Applying the #fn("thm-rules") show rule --- in the same `.typ` file where
`dtheorems` functions have been used --- is *essential* for displaying theorem
environments, references, and equations correctly!_

A standard set of theorem environments in the AMS style is available using
#example-code(
  ```typst
  #import thm-themes.ams: *
  ```,
)
This lets you immediately use `theorem`, `proof`, `proposition`, `lemma`,
`corollary`, `definition`, `example`, `remark`, `claim`.
See @thm-themes-ams for more details.

Other basic themes are also available, they are described in @themes. The user can also define their own custom theorem environments using the #fn("thm") function with some specific defaults.
#example(
  ```
  #let mytheorem = thm.with(
    base:none,
    numbering: "α.",
    title-fmt: smallcaps
  )
  #let myexample = thm.with(
    counter:"Theorem",
    base:none,
    numbering: "i)",
    supplement: "Example",
    body-fmt: text.with(fill:green)
  )

  #mytheorem[Fundamental theorem of algebra][Every polynomial with real coefficients admits at least one complex root.]
  #myexample[The imaginary unit $i$ is a root of the polynomial $X²+1$.]
  ```
)



#pagebreak()

= Demonstration

#example(
  dir: ltr,
  ```
  <<<#import "@preview/dtheorems:0.1.0": *
  #import thm-themes.ams: *
  #show: thm-rules.with(
    qed-symbol: $square$
  )

  #definition[Expectation][
    The expectation of a random variable $X$ on a probability space $(Omega, cal(E), PP)$ is $
      EE[X] = integral X dif PP,
    $ whenever well-defined.
  ] <expectation>

  #remark[
    We require at least one of $EE[X^+], EE[X^-]$ to be finite.
  ]

  #proposition[
    For any $A in cal(B)(RR)$, $
      PP(X in A) = EE[bold(1)_A (X)].
    $
  ] <prob-exp>

  #theorem[Markov][
    Let $X >= 0$. For all $a > 0$, $
      PP(X > a) <= EE[X] / a.
    $
  ] <markov>

  #corollary[Chebyshev][
    Let $EE[X] = mu$, $"var"[X] = sigma^2$. Then, $
      PP(|X - mu| >= k sigma) <= 1 / k^2.
    $
  ] <chebyshev>

  #proof[of @markov][
    $
      PP(X thin&> a) \
        &= EE[bold(1)_((a, oo))(X)]
          &(#[@prob-exp[Prop.]]) \
        &<= EE[(X / a) bold(1)_((a, oo))(X)] \
        &<= EE[X] / a. #qedhere
    $
  ]
  ```,
)


#pagebreak()

= Features

== Numbered theorems

#example(
  ```
  #let theorem = thm.with(
    supplement: "Theorem",
    base-level: 1
  )

  #theorem[Euclid][
    There are infinitely many primes.
  ] <euclid>
  ```,
)

Note that `theorem` inherits its numbering from the current heading (the
default #var("thm.base")).
By setting #var("thm.base-level") to ```typc 1```, this theorem only uses the
first level count from its base.


== References

Since our theorem has been labeled ```typ <euclid>```, we can reference it
elsewhere in the document via ```typ @euclid```.


#example(
  ```
  We will supply a proof of @euclid later.
  ```,
)


References can be fully customized through #var("thm.ref-fmt").
The special supplements `[!]` and `[!!]` expose respectively the `name` and the `supplement` of the theorem environment.

#example(
  ```
  Item @euclid[] is named '@euclid[!]', it's a @euclid[!!].
  ```,
)

== Chained numbering <chained-numbering>

Theorem environments can be attached together by setting the child's
#var("thm.base") to the parent's #var("thm.counter").

#example(
  ```
  >>>#let theorem = thm.with(supplement: "Theorem", base-level: 1)
  #let corollary = thm.with(
    supplement: "Corollary",
    base: "Theorem"
  )

  #corollary[
    There is no largest prime number.
  ] <largest-prime>

  #proof([of @largest-prime], defer: <proof-lp>)[
    The existence of a largest prime would imply the finitude of the set of primes.
  ]
  ```,
)

We have set #var("thm.defer") --- go to @defer-restate
to find out more!

Setting #var("thm.base") to ```typc none``` produces an unattached, global
numbering.

== Shared numbering

Theorem environments can share the same numbering by setting a common
#var("thm.counter").
#example(
  ```
  >>>#let theorem = thm.with(supplement: "Theorem", base-level: 1)
  #let proposition = thm.with(
    supplement: "Proposition",
    counter: "Theorem",
    base-level: 1
  )

  #proposition[
    If a natural number divides $a$ and $b$, it also divides $a - b$.
  ]
  ```,
)

For directly  manipulating theorem counters, see #fn("thm-counter-get"),
#fn("thm-counter-step"), #fn("thm-counter-update").

== Proofs

Theorems go hand in hand with proofs, which are available using #fn("proof").
#example(
  ```
  >>>#let theorem = thm.with(supplement: "Theorem", base-level: 1)
  #proof[of @euclid][
    Suppose to the contrary that $p_1, p_2,
    dots, p_n$ is a finite enumeration of
    all primes. Set $P = p_1 p_2 dots p_n$.
    Since $P + 1$ is not in our list, it cannot
    be prime. Thus, some prime factor $p_j$
    divides $P + 1$. Since $p_j$ also divides
    $P$, it must divide the difference $(P + 1)
    - P = 1$, a contradiction.
  ]
  ```,
)

Proof environments will float a _QED_ symbol ($qed$) at the bottom right by
default.
The symbol can be customized by setting #var("thm-rules.qed-symbol").
If your proof ends in a block equation, or a list/enum, you can place
#var("qedhere") to correctly position the _QED_ symbol.
#example(
  ```
  >>>#let theorem = thm.with(supplement: "Theorem", base-level: 1)
  #show: thm-rules.with(qed-symbol: $square$)

  #theorem[Prime gaps][
    There are arbitrarily long stretches of composite numbers.
  ]
  #proof[
    For any $n > 2$, consider $
      n! + 2, quad
      n! + 3, quad ..., quad
      n! + n. #qedhere
    $
  ]
  ```,
)

== Defer, restate, and display <defer-restate>

Theorem environments can be restated, or deferred to later in the document by
setting #var("thm.defer") as in the example in
@chained-numbering, then calling #fn("restate").

This is often useful for pushing content to the appendix.
#example(
  ```
  Euclid's Theorem states:
  #restate(<euclid>)
  ```,
)

Deferred theorems are not displayed where they are written but can also be restated.
#example(
  ```
  #restate(<largest-prime>)
  #restate(<proof-lp>)
  ```,
)

== Formatting

The default theorem formatting function, #fn("thm-fmt-block") helps with basic
customization of the theorem title and body, along with the surrounding block.

#example(
  ```
  >>>#let theorem = thm.with(supplement: "Theorem", base-level: 1)
  #let theorem-standout = theorem.with(
    stroke: 1pt + green,
    fill: green.lighten(95%),
    outset: 0.2em,
    inset: 0.3em,
    spacing: 1.5em
  ) // All four arguments are passed to `block`

  #theorem-standout(
    title-fmt: x => smallcaps(strong(x))
  )[
    There are infinitely many composite numbers.
  ]
  ```,
)

See #var("thm.fmt") for more information on how to write your own custom
formatting function.

#pagebreak()

= Comparison with cTheorems <comparison-ct>

== API

The API of dTheorems is designed to be as compatible with cTheorems as possible. There is still a few discrepancies. Here are the main ones.

- There is no tag in dTheorems.
- Deferring and restating works somewhat differently. See #fn("restate"), #var("thm.defer").
  - Theorems are restated one by one, using labels.
  - All theorems can be restated.
  - The restates should always happen _after_ the actual theorem in the document.
  - To defer a theorem, one should provide a label in order to restate it later.
- The qed symbol management is more powerful and qedhere works with numbered equations. See #var("qedhere").
- In formatting functions, instead of the `thm` argument, dTheorems uses a dictionary named `info` which contains less data. `block-args` are not packaged in a dictionary. See #var("thm.fmt"), #fn("thm-fmt-block"), #var("thm.ref-fmt"), #fn("ref-fmt").

This list doesn't pretend to be exhaustive. Please be careful if you migrate and report any issue.

== Design philosophy

dTheorems started as because of some issues of cTheorems, in particular related to usage with Touying. Those issues came from design choices: theorem environments in cTheorems are packaged into some data, which is collected into a global state. This is very useful to do powerful stating, deferring and restating but is very heavy and can make interraction with other packages complicated.

dTheorems has a less stateful approach and uses `context`-dependant code only where actually needed: for numbering, restating and QED symbol manipulation. 

= Dependencies

- #link("https://typst.app/universe/package/pinit")[`pinit` v0.2.2]
- #link("https://typst.app/universe/package/tidy")[`tidy` v0.4.3]

= Acknowledgements

Thanks to #link("https://github.com/sahasatvik")[sahasatvik] for creating cTheorems.

Thanks to the following people for their contribution to cTheorems.
- #link("https://github.com/MJHutchinson")[MJHutchinson] for suggesting and
  implementing the `base-level` and `base: none` features,
- #link("https://github.com/rmolinari")[rmolinari] for suggesting and
  implementing the `separator: ...` feature,
- #link("https://github.com/DVDTSB")[DVDTSB] for contributing
  - the idea of passing named arguments from the theorem directly to the `fmt`
    function.
  - the `number: ...` override feature.
  - the `title: ...` override feature in `thm-plain`.
- #link("https://github.com/PgBiel")[PgBiel] for fixing breaking changes in
  version updates.
- The authors of the  #LATEX packages `amsthm`, `thmtools`, `apxproof`.


#pagebreak()

#set page(margin: 0.7in)


= Function documentation

#let thm = mk-module("../src/thm.typ")
#let proof = mk-module("../src/proof.typ")
#let fmt = mk-module("../src/fmt.typ")
#let ref = mk-module("../src/ref.typ")
#let thm-counter = mk-module("../src/counter.typ")
#let thm-rules = mk-module("../src/thm-rules.typ")

== Show rule

#show-module(thm-rules)

== Writing theorems

#show-module(thm)

== Writing proofs

#show-module(proof)

== Default formatting

#show-module(fmt)

== References

#show-module(ref)

== Counters: `thm-counter`

Exposes methods for manipulating counters used by theorem environments.
Import all functions using
#example-code(
  ```typ
  #import thm-counter: *
  ```,
)

#show-module(thm-counter)


#pagebreak()

= Themes <themes>

== thm-themes.ams <thm-themes-ams>

This theme defines the following versions of #fn("thm") in the AMS style.
- `thm` in the `plain` style, intended for theorems, lemmas, corollaries,
  propositions, conjectures.
- `thm-def` in the `definition` style, intended for definitions, conditions,
  problems, examples.
- `thm-rem` in the `remark` style, intended for remarks, notes, annotations,
  claims, cases, acknowledgments, conclusions.

These styles have been used to provide the following environments.
- `theorem`, `proposition`, `lemma`, `conjecture`, `definition` sharing the
  counter ```typc "Theorem"```, with the default `base` ```typc "heading"```.
- `corollary`, `example` sharing the counter ```typc "Sub-Theorem"```, with
  `base` ```typc "Thoerem"```.
- `problem` with its own counter ```typc "Problem"```, with the default
  `base`.
- `remark`, `claim`, `proof` (un-numbered).


#example(
  // dir: btt,
  ```
  <<<#import "@preview/dtheorems:0.1.0": *
  #import thm-themes.ams: *
  #show: thm-rules

  #set heading(numbering: none)

  = Convergence in Probability

  #definition[
    We say that $\{X_n\}$ converges to $X$ in probability if for every $epsilon > 0$, $
      PP(|X_n - X| > epsilon) -> 0
    $ as $n -> oo$.
  ]
  #remark[
    This is denoted $X_n ->^p X$.
  ]

  #example[
    Let $EE[X_n] = 0$ and $EE[X_n^2] -> 0$.
    Then, $X_n ->^p 0$.
  ]

  #theorem[Weak Law of Large Numbers][
    Let $\{X_n\}$ be i.i.d. with $EE[X_1] = mu$, $EE[X_1^2] < oo$. Then $
      1/n sum_(i = 1)^n X_i ->^p mu.
    $
  ]

  #proof[
    #lorem(14)
  ]
  ```,
)

#let ams = mk-module("../themes/ams.typ")
#show-module(ams)

#pagebreak()
== thm-themes.stripe <thm-themes-stripe>


This theme creates theorem styles and environments just like `thm-themes.ams`,
but with a formatting function #fn("thm-fmt-stripe") which produces colorful
stripes on the left sides of theorems.

#example(
  // dir: btt,
  ```
  <<<#import "@preview/dtheorems:0.1.0": *
  #import thm-themes.stripe: *
  #show: thm-rules

  #set heading(numbering: none)

  = Convergence in Probability

  #definition[
    We say that $\{X_n\}$ converges to $X$ in probability if for every $epsilon > 0$, $
      PP(|X_n - X| > epsilon) -> 0
    $ as $n -> oo$.
  ]
  #remark[
    This is denoted $X_n ->^p X$.
  ]

  #example[
    Let $EE[X_n] = 0$ and $EE[X_n^2] -> 0$.
    Then, $X_n ->^p 0$.
  ]

  #theorem[Weak Law of Large Numbers][
    Let $\{X_n\}$ be i.i.d. with $EE[X_1] = mu$, $EE[X_1^2] < oo$. Then $
      1/n sum_(i = 1)^n X_i ->^p mu.
    $
  ]

  #proof[
    #lorem(14)
  ]

  // Customize stripe
  #theorem(stripe: 2pt + red)[Strong Law of Large Numbers][
    Let $\{X_n\}$ be i.i.d. with finite $EE[X_1] = mu$. Then $
      1/n sum_(i = 1)^n X_i -->^"a.s." mu.
    $
  ]
  ```,
)

#let stripe = mk-module("../themes/stripe.typ")
#show-module(stripe)


#pagebreak()
== thm-themes.simple-boxes <thm-themes-simple-boxes>

This theme creates theorem styles and environments with no numbering and in colored boxes,
suitable for presentations, e.g. together with Touying.

#example(
  // dir: btt,
  ```
  <<<#import "@preview/dtheorems:0.1.0": *
  #import thm-themes.simple-boxes: *
  #show: thm-rules

  #set heading(numbering: none)

  = Convergence in Probability

  #definition[
    We say that $\{X_n\}$ converges to $X$ in probability if for every $epsilon > 0$, $
      PP(|X_n - X| > epsilon) -> 0
    $ as $n -> oo$.
  ]
  #remark[
    This is denoted $X_n ->^p X$.
  ]

  #example[
    Let $EE[X_n] = 0$ and $EE[X_n^2] -> 0$.
    Then, $X_n ->^p 0$.
  ]

  #theorem[Weak Law of Large Numbers][
    Let $\{X_n\}$ be i.i.d. with $EE[X_1] = mu$, $EE[X_1^2] < oo$. Then $
      1/n sum_(i = 1)^n X_i ->^p mu.
    $
  ]

  #proof[
    #lorem(14)
  ]

  // Customize color
  #theorem(fill: red)[Strong Law of Large Numbers][
    Let $\{X_n\}$ be i.i.d. with finite $EE[X_1] = mu$. Then $
      1/n sum_(i = 1)^n X_i -->^"a.s." mu.
    $
  ]
  ```,
)

#let simple-boxes = mk-module("../themes/simple-boxes.typ")
#show-module(simple-boxes)
