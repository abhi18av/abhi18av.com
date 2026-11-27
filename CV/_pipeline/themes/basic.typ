// After basic-typst-resume-template: compact serif, small-caps blue headings.
#let accent = rgb("#26428b")
#set page(margin: 1.2cm, numbering: none)
#set text(font: ("New Computer Modern",), size: 9pt)
#set par(leading: 0.5em, justify: true)
#show heading.where(level: 1): it => block(above: 0.9em, below: 0.55em, width: 100%, sticky: true,
  stroke: (bottom: 0.7pt + accent), inset: (bottom: 3pt),
  text(size: 10.5pt, weight: "bold", fill: accent, smallcaps(it.body)))
#show heading.where(level: 2): it => block(above: 1.1em, below: 0.35em, sticky: true,
  text(size: 9.4pt, weight: "bold", it.body))
#show link: it => underline(text(fill: accent, it))
#let cvdate(d) = [#h(1fr)#d]
#let cvcolumns(widths, left, right) = { left; right }
#let cvheader(name, subtitle, contacts, photo: none) = block(below: 0.4em, {
  text(size: 19pt, weight: "bold", fill: accent, name)
  v(-1em)
  text(size: 8.6pt, contacts.map(c => box(if c.at(2) == "" { c.at(1) } else { link(c.at(2), c.at(1)) })).join([#h(0.5em)|#h(0.5em)]))
})
// header text is never justified
#let cvheader-inner = cvheader
#let cvheader(name, subtitle, contacts, photo: none) = {
  set par(justify: false)
  cvheader-inner(name, subtitle, contacts, photo: photo)
}
