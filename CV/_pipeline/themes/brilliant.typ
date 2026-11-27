// After the brilliant-CV look: large two-weight name, blue contacts and heading
// initials, optional round photo.
#let accent = rgb("#0395de")
#let muted = rgb("#8a8a8a")
#set page(margin: (x: 1.4cm, y: 1.3cm), numbering: "1")
#set text(font: ("Avenir Next", "Helvetica Neue"), size: 8.8pt, fill: rgb("#333333"))
#set par(leading: 0.6em)
#let plain(c) = if c.has("text") { c.text } else if c.has("children") { c.children.map(plain).join("") } else if c.has("body") { plain(c.body) } else { " " }
#show heading.where(level: 1): it => {
  let t = plain(it.body).clusters()
  let n = calc.min(3, t.len())
  block(above: 1.3em, below: 0.8em, sticky: true, grid(columns: (auto, 1fr), column-gutter: 0.5em, align: horizon,
    text(size: 13pt, weight: "bold", { text(fill: accent, t.slice(0, n).join()); t.slice(n).join() }),
    line(length: 100%, stroke: 0.7pt + muted)))
}
#show heading.where(level: 2): it => block(above: 1em, below: 0.45em, sticky: true,
  text(size: 9.8pt, weight: "bold", it.body))
#let cvsub(t) = text(fill: accent, t)
#show link: set text(fill: accent)
#let cvdate(d) = [#h(1fr)#text(size: 7.8pt, style: "italic", fill: muted, d)]
#let cvcolumns(widths, left, right) = { left; right }
#let cvheader(name, subtitle, contacts, photo: none) = grid(
  columns: if photo == none { (1fr,) } else { (1fr, auto) }, column-gutter: 1em, align: horizon,
  {
    let parts = name.split(" ")
    text(size: 27pt, { text(weight: "light", parts.first()); " "; text(weight: "bold", parts.slice(1).join(" ")) })
    v(-1.3em)
    text(size: 8.2pt, fill: accent, contacts.map(c => box(if c.at(2) == "" { c.at(1) } else { link(c.at(2), c.at(1)) })).join([#h(0.6em)·#h(0.6em)]))
    v(-0.3em)
    text(size: 9pt, style: "italic", fill: accent, subtitle)
  },
  ..if photo == none { () } else { (box(clip: true, radius: 50%, image(photo, width: 2.4cm, height: 2.4cm, fit: "cover")),) })
// header text is never justified
#let cvheader-inner = cvheader
#let cvheader(name, subtitle, contacts, photo: none) = {
  set par(justify: false)
  cvheader-inner(name, subtitle, contacts, photo: photo)
}
