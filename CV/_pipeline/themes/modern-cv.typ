// After the modern-cv (Typst) look: centred name, navy headings with a rule.
#let accent = rgb("#262f99")
#let muted = rgb("#5d5d5d")
#set page(margin: (x: 1.5cm, y: 1.3cm), numbering: "1")
#set text(font: ("Helvetica Neue",), size: 9pt, fill: rgb("#222222"))
#set par(leading: 0.58em, justify: true)
#show heading.where(level: 1): it => block(above: 1.3em, below: 0.8em, sticky: true,
  grid(columns: (auto, 1fr), column-gutter: 0.5em, align: bottom,
    text(size: 13.5pt, weight: "bold", fill: accent, it.body),
    line(length: 100%, stroke: 0.9pt + accent)))
#show heading.where(level: 2): it => block(above: 1em, below: 0.45em, sticky: true,
  text(size: 9.8pt, weight: "bold", it.body))
#let cvsub(t) = text(size: 8.2pt, fill: muted, upper(t))
#show link: set text(fill: accent)
#let cvdate(d) = [#h(1fr)#text(size: 8pt, style: "italic", fill: muted, d)]
#let cvcolumns(widths, left, right) = { left; right }
#let cvheader(name, subtitle, contacts, photo: none) = grid(
  columns: if photo == none { (1fr,) } else { (1fr, auto) }, column-gutter: 1em, align: horizon,
  align(center, {
    let parts = name.split(" ")
    text(size: 26pt, { text(fill: accent.lighten(25%), parts.first()); " "; text(weight: "bold", parts.slice(1).join(" ")) })
    v(-1.3em)
    text(size: 8.2pt, weight: "bold", fill: accent, upper(subtitle))
    v(-0.4em)
    text(size: 8pt, contacts.map(c => box(if c.at(2) == "" { c.at(1) } else { link(c.at(2), c.at(1)) })).join([#h(0.6em)|#h(0.6em)]))
  }),
  ..if photo == none { () } else { (box(clip: true, radius: 50%, image(photo, width: 2.5cm, height: 2.5cm, fit: "cover")),) })
// header text is never justified
#let cvheader-inner = cvheader
#let cvheader(name, subtitle, contacts, photo: none) = {
  set par(justify: false)
  cvheader-inner(name, subtitle, contacts, photo: photo)
}
