// Grey header band and section bars, ruled columns (October 2024 academic CVs).
#let band = rgb("#7f7f7f")
#set page(margin: (x: 1.1cm, y: 1.1cm), number-align: right,
  numbering: (current, total) => [*Page #current/#total*])
#set text(font: ("Calibri", "Helvetica Neue"), size: 9.5pt)
#set par(justify: true, leading: 0.52em)
#set list(marker: ([✓], [–]), indent: 0.5em)
#show heading.where(level: 1): it => block(above: 1em, below: 0.7em, width: 100%,
  fill: band, inset: (y: 3.5pt), stroke: 0.7pt + black, sticky: true,
  align(center, text(size: 11pt, weight: "bold", fill: white, upper(it.body))))
#show heading.where(level: 2): it => block(above: 0.9em, below: 0.45em, sticky: true,
  text(size: 9.8pt, weight: "bold", [▪ #it.body]))
#let cvdate(d) = [(#d)]
#let cvcolumns(widths, left, right) = grid(columns: widths, inset: (x: 5pt),
  stroke: (x, y) => if x == 1 { (left: 1.4pt + black) }, left, right)
#let cvheader(name, subtitle, contacts, photo: none) = block(
  width: 100%, fill: band, inset: 9pt, stroke: 0.7pt + black, below: 0.4em,
  {
    set text(fill: white)
    set par(justify: false)
    show link: set text(fill: white)
    grid(columns: if photo == none { (1fr, 1fr) } else { (1fr, auto, 1fr) },
      column-gutter: 12pt, align: horizon,
      align(center, {
        text(font: ("Georgia",), size: 21pt, weight: "bold", name)
        v(-0.9em)
        box(width: 95%, inset: 5pt, stroke: (paint: white, thickness: 0.7pt, dash: "dashed"),
          text(size: 10.5pt, subtitle))
      }),
      ..if photo == none { () } else { (image(photo, height: 2.8cm),) },
      text(size: 8.8pt, for c in contacts {
        [*#c.at(0):* #if c.at(2) == "" { c.at(1) } else { link(c.at(2), c.at(1)) } \ ]
      }))
  })
