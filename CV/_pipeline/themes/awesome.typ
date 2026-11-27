// After the Awesome-CV look: centred light/bold name, red accents, ruled headings.
#let accent = rgb("#dc3522")
#let muted = rgb("#6b6b6b")
#set page(margin: (x: 1.5cm, y: 1.4cm), numbering: "1")
#set text(font: ("Helvetica Neue",), size: 9pt, fill: rgb("#333333"))
#set par(leading: 0.58em)
#let plain(c) = if c.has("text") { c.text } else if c.has("children") { c.children.map(plain).join("") } else if c.has("body") { plain(c.body) } else { " " }
#show heading.where(level: 1): it => {
  let t = plain(it.body)
  let n = calc.min(3, t.clusters().len())
  block(above: 1.4em, below: 0.9em, sticky: true, grid(columns: (auto, 1fr), column-gutter: 0.5em, align: bottom,
    text(size: 15pt, weight: "bold", { text(fill: accent, t.clusters().slice(0, n).join()); t.clusters().slice(n).join() }),
    line(length: 100%, stroke: 0.8pt + muted)))
}
#show heading.where(level: 2): it => block(above: 1em, below: 0.5em, sticky: true,
  text(size: 10pt, weight: "bold", it.body))
#show link: set text(fill: rgb("#8c2318"))
#let cvdate(d) = [#h(1fr)#text(size: 8pt, style: "italic", fill: muted, d)]
#let cvcolumns(widths, left, right) = { left; right }
#let cvheader(name, subtitle, contacts, photo: none) = align(center, {
  let parts = name.split(" ")
  text(size: 28pt, { text(weight: "light", fill: muted, parts.first()); " "; text(weight: "bold", parts.slice(1).join(" ")) })
  v(-1.2em)
  text(size: 8.5pt, fill: accent, upper(subtitle))
  v(-0.4em)
  text(size: 8pt, contacts.map(c => box(if c.at(2) == "" { c.at(1) } else { link(c.at(2), c.at(1)) })).join([#h(0.5em)|#h(0.5em)]))
})
// header text is never justified
#let cvheader-inner = cvheader
#let cvheader(name, subtitle, contacts, photo: none) = {
  set par(justify: false)
  cvheader-inner(name, subtitle, contacts, photo: photo)
}
