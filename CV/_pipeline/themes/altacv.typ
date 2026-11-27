// After the AltaCV look: slab-style headings over gold rules, accent colour,
// wide main column and sidebar.
#let accent = rgb("#8f0d0d")
#let rule = rgb("#e7d192")
#let slab = ("PT Serif", "Georgia")
#set page(margin: (x: 1.3cm, y: 1.2cm), numbering: none)
#set text(font: ("PT Sans", "Helvetica Neue"), size: 8.8pt, fill: rgb("#444444"))
#set par(leading: 0.55em)
#set list(marker: text(fill: accent, [•]))
#show heading.where(level: 1): it => block(above: 1.3em, below: 0.9em, width: 100%, sticky: true,
  stroke: (bottom: 2pt + rule), inset: (bottom: 4pt),
  text(font: slab, size: 12.5pt, weight: "bold", fill: black, upper(it.body)))
#show heading.where(level: 2): it => block(above: 1em, below: 0.45em, sticky: true,
  text(size: 10.5pt, weight: "regular", fill: black, it.body))
#let cvsub(t) = text(fill: accent, weight: "bold", t)
#show link: set text(fill: accent)
#let cvdate(d) = [#h(1fr)#text(size: 7.8pt, fill: rgb("#777777"), d)]
#let cvcolumns(widths, left, right) = grid(columns: widths, column-gutter: 0.7cm, left, right)
#let cvheader(name, subtitle, contacts, photo: none) = block(below: 1.4em, {
  text(font: slab, size: 24pt, weight: "bold", fill: black, upper(name))
  v(-1.4em)
  text(size: 11pt, weight: "bold", fill: accent, subtitle)
  v(-0.3em)
  text(size: 8.3pt, contacts.map(c => box[#text(fill: accent, weight: "bold", c.at(0)) #if c.at(2) == "" { c.at(1) } else { link(c.at(2), c.at(1)) }]).join(h(1.1em)))
})
// header text is never justified
#let cvheader-inner = cvheader
#let cvheader(name, subtitle, contacts, photo: none) = {
  set par(justify: false)
  cvheader-inner(name, subtitle, contacts, photo: photo)
}
