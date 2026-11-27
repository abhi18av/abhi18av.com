// Two columns, serif body, blue small-caps headings (2020-2024 resumes).
#let accent = rgb("#1c75bc")
#let serif = ("Georgia",)
#let sans = ("Helvetica Neue", "Calibri")
#set page(margin: (x: 1.4cm, y: 1.2cm), numbering: none)
#set text(font: serif, size: 8.2pt, fill: rgb("#444444"))
#set par(leading: 0.6em, justify: false)
#show heading.where(level: 1): it => block(above: 1.4em, below: 0.8em,
  text(font: sans, size: 9pt, weight: "bold", fill: accent, upper(it.body)))
#show heading.where(level: 2): it => block(above: 1.1em, below: 0.5em, sticky: true,
  text(font: serif, size: 9pt, weight: "bold", fill: black, it.body))
#show link: set text(fill: accent)
#let cvdate(d) = [#h(0.4em)#text(font: sans, size: 7.2pt, fill: rgb("#888888"), upper(d))]
#let cvcolumns(widths, left, right) = grid(columns: widths, column-gutter: 0.8cm,
  left, { set text(size: 7.8pt); set enum(indent: 0pt); right })
#let cvheader(name, subtitle, contacts, photo: none) = grid(
  columns: (68fr, 32fr), column-gutter: 0.8cm,
  {
    text(font: serif, size: 25pt, weight: "bold", fill: black, name)
    v(-1.4em)
    text(font: sans, size: 9.5pt, fill: accent, subtitle)
  },
  {
    set text(font: sans, size: 7.8pt, fill: black)
    for c in contacts {
      if c.at(2) == "" [#c.at(1) \ ] else [#link(c.at(2), c.at(1)) \ ]
    }
  })
