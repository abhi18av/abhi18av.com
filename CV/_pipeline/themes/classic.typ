// LaTeX-style: right-aligned name, ruled uppercase headings, black date boxes.
#set page(margin: (x: 2.6cm, y: 2.4cm), numbering: "1")
#set text(font: ("New Computer Modern",), size: 9.8pt)
#set par(justify: true, leading: 0.55em)
#let head = ("Helvetica",)
#show heading.where(level: 1): it => block(above: 1.8em, below: 1em, width: 100%,
  stroke: (bottom: 2.2pt + black), inset: (bottom: 5pt), sticky: true,
  text(font: head, size: 12.5pt, weight: "bold", upper(it.body)))
#show heading.where(level: 2): it => block(above: 1.2em, below: 0.5em, sticky: true,
  text(size: 10pt, weight: "bold", it.body))
#show heading.where(level: 2): set par(justify: false)
#let cvdate(d) = [#h(1fr)#box(fill: black, inset: (x: 4pt), outset: (y: 2.5pt),
  text(size: 8.8pt, fill: white, d))]
// single column by design: columns collapse into sequence
#let cvcolumns(widths, left, right) = { left; right }
#let cvheader(name, subtitle, contacts, photo: none) = {
  align(right, {
    text(font: head, size: 17pt, weight: "bold", name)
    linebreak()
    text(font: head, size: 10pt, style: "italic", subtitle)
  })
  v(0.6em)
  grid(columns: (auto, 1fr), column-gutter: 1.5em, row-gutter: 0.55em, inset: (left: 1em),
    ..for c in contacts {
      (emph(c.at(0)), if c.at(2) == "" { c.at(1) } else { link(c.at(2), c.at(1)) })
    })
}
