// After the imprecv look: plain black serif, ruled capital headings; the safest
// choice for applicant tracking systems.
#set page(margin: (x: 1.4cm, y: 1.3cm), numbering: "1 / 1", number-align: center)
#set text(font: ("Libertinus Serif",), size: 9.8pt, fill: black)
#set par(leading: 0.52em)
#show heading.where(level: 1): it => block(above: 1.1em, below: 0.65em, width: 100%, sticky: true,
  stroke: (bottom: 0.8pt + black), inset: (bottom: 3pt),
  text(size: 10.5pt, weight: "bold", upper(it.body)))
#show heading.where(level: 2): it => block(above: 0.8em, below: 0.4em, sticky: true,
  text(size: 10pt, weight: "bold", it.body))
#let cvdate(d) = [#h(1fr)#d]
#let cvcolumns(widths, left, right) = { left; right }
#let cvheader(name, subtitle, contacts, photo: none) = align(center, {
  text(size: 19pt, weight: "bold", upper(name))
  v(-1em)
  text(weight: "bold", subtitle)
  v(-0.5em)
  text(size: 9pt, contacts.map(c => box(if c.at(2) == "" { c.at(1) } else { link(c.at(2), c.at(1)) })).join([#h(0.5em)·#h(0.5em)]))
})
// header text is never justified
#let cvheader-inner = cvheader
#let cvheader(name, subtitle, contacts, photo: none) = {
  set par(justify: false)
  cvheader-inner(name, subtitle, contacts, photo: photo)
}
