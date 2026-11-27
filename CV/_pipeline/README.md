# CV pipeline

`../_data/cv.yaml` and `../_data/orcid.yaml` feed `cv.qmd.pp` (Pollen, helpers in
`pollen.rkt`), which writes `cv.qmd`; Quarto renders that to `out/cv.pdf` (Typst)
and `out/cv.docx`.

Needs Racket (`brew install minimal-racket`), Quarto and just.

```bash
just setup
```

```bash
just orcid
```

```bash
just all
```

```bash
just build academia classic
```

```bash
just lengths
```

Profiles `industry-{1,2,3}p` and `academia-{1,2,3}p` are length variants;
`academia` is the full academic record and `extended`
renders everything in `cv.yaml`.

Research contexts: `research_contexts` in `cv.yaml` maps every publication and
work to degree, consortium or independent research. The `research` section
renders that grouping (options `kinds`, `selected`, `brief`, `max_authors`, `short_links`);
the build fails if an output is unassigned.

Conditions: prose lives in `statements.pm` (Pollen markup) with `◊only["tag"]{}`
and `◊except["tag"]{}`; any `cv.yaml` entry, highlight (`{text, only, except}`)
or layout entry accepts `only:` / `except:` lists. Tags are the profile name, its
`tags` and the theme. Page counts depend on the theme, so check them
with `just lengths <theme>` after editing content.

## Profiles and themes

`profiles/<name>.yaml` picks the theme, header fields and `layout`: sections in
order, optionally in two `columns`. Section options: `title`, `include` /
`exclude` (entry ids), `limit`, `max_highlights`, `tech`, `brief`, `statuses`,
`max_authors`, `groups`, `detailed` (newest N roles keep highlights),
`short_links`. A profile `photo:` path is shown by `boxed`, `brilliant` and `modern-cv`.

Sections: summary, experience, education, publications, grants, skills,
languages, certifications, service, presentations, network, other_outputs.

Themes are `themes/<name>.typ`: `modern` (two columns), `boxed` (grey bars),
`classic` (single column, date boxes). Also `awesome`, `altacv`
(two columns), `brilliant`, `modern-cv`, `imprecv` and `basic`: our own Typst
rewrites of the looks of Awesome-CV, AltaCV, brilliant-CV, modern-cv, imprecv and
basic-typst-resume-template. No code was copied from those projects.
Compare them all with `just gallery`. DOCX is single-column; `docxref.py` gives it the theme's
fonts, accent colour, spacing and margins.

`just web` regenerates the website CV page, `CV/cv-eng/index.qmd`, from
`profiles/web.yaml`; do not edit that page by hand.

Phone and address go in `../_data/private.yaml` (`phone:`, `address:`), which is
git-ignored. A build that reads it must not be published.

Edit content in the YAML, selection in `profiles/`, styling in `themes/`,
formatting logic in `pollen.rkt`.
`cv.qmd` is generated, so do not edit it. This folder starts with `_`, so the
website build ignores it.
