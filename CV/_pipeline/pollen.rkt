#lang racket/base

;; Builds the body of cv.qmd from ../_data/*.yaml, as selected by a profile.
;; The profile (profiles/<name>.yaml) comes from CV_PROFILE; CV_THEME overrides
;; its theme. Content is Markdown; layout is raw Typst, which DOCX ignores.

(require json
         racket/file
         racket/list
         racket/path
         racket/string
         racket/runtime-path
         yaml)

(provide (all-defined-out))

(define-runtime-path here ".")
(define-runtime-path cv-file "../_data/cv.yaml")
(define-runtime-path orcid-file "../_data/orcid.yaml")
(define-runtime-path private-file "../_data/private.yaml")

(define cv (file->yaml cv-file))
(define orcid (file->yaml orcid-file))
;; optional and git-ignored: phone, address and similar
(define private (if (file-exists? private-file) (file->yaml private-file) (hash)))

(define profile-name (or (getenv "CV_PROFILE") "academia"))
(define profile (file->yaml (build-path here "profiles" (string-append profile-name ".yaml"))))
(define theme-name
  (let ([env (getenv "CV_THEME")])
    (if (and env (not (equal? env ""))) env (hash-ref profile "theme"))))

;; (ref h "person" "links" "github") -> value, or #f when any step is missing
(define (ref h . keys)
  (for/fold ([v h]) ([k (in-list keys)])
    (and (hash? v) (hash-ref v k #f))))


;; ------------------------------------------------------------- conditions
;; Active tags: the profile name, its `tags` list, and the theme.
(define web? (and (ref profile "web") #t))

(define active-tags
  (append (list profile-name theme-name) (or (ref profile "tags") '())))

(define (active? tags) (for/or ([t (in-list tags)]) (and (member t active-tags) #t)))

;; YAML entries, highlights and layout entries may carry only: / except: lists.
(define (visible? x)
  (or (not (hash? x))
      (and (let ([o (ref x "only")]) (or (not o) (active? o)))
           (not (active? (or (ref x "except") '()))))))

;; Pollen tags for statements.pm
(define (only tags . elements)
  (if (active? (string-split tags)) (string-append* elements) ""))
(define (except tags . elements)
  (if (active? (string-split tags)) "" (string-append* elements)))
(define (statement name . elements)
  (list 'statement (list (list 'name name)) (string-append* elements)))

;; filled from statements.pm by (document ...)
(define statements (make-parameter (hash)))

(define (listing key) (filter visible? (or (ref cv key) '())))
(define (all-entries key) (or (ref cv key) '()))

;; Escape characters that Markdown, citeproc or Typst would otherwise interpret.
(define (md s)
  (regexp-replace* #rx"[][\\\\`*_#@$<>~^]" (format "~a" s) "\\\\&"))

(define (typ-str s) (jsexpr->string (format "~a" s)))
(define (typst . lines) (format "```{=typst}\n~a\n```" (string-join lines "\n")))
(define (docx-only text) (format "::: {.content-visible when-format=\"docx\"}\n~a\n:::" text))

(define months
  #("Jan" "Feb" "Mar" "Apr" "May" "Jun" "Jul" "Aug" "Sep" "Oct" "Nov" "Dec"))

(define (pretty-date d)
  (define m (regexp-match #px"^(\\d{4})-(\\d{2})$" (format "~a" d)))
  (if m
      (format "~a ~a" (vector-ref months (sub1 (string->number (caddr m)))) (cadr m))
      (format "~a" d)))

(define (date-range item)
  (define start (ref item "start"))
  (define end (ref item "end"))
  (cond [(and start end) (format "~a – ~a" (pretty-date start) (pretty-date end))]
        [start (pretty-date start)]
        [else ""]))

;; A date the theme can style (Typst) and plain text elsewhere (DOCX).
(define (dated item)
  (define d (date-range item))
  (cond [(equal? d "") ""]
        [web? (format "(~a)" d)]
        [else (format "`#cvdate(~a)`{=typst}[~a]{.content-visible when-format=\"docx\"}" (typ-str d) d)]))

(define (subline text)
  (if web?
      (format "*~a*" (md text))
      (format "`#cvsub(~a)`{=typst}[*~a*]{.content-visible when-format=\"docx\"}" (typ-str text) (md text))))

(define (join-present sep . parts)
  (string-join (filter (λ (p) (and p (not (equal? p "")))) parts) sep))

(define (bullets items)
  (string-join (for/list ([i (in-list items)]) (format "- ~a" i)) "\n"))

(define (blocks items) (string-join (filter (λ (s) (not (equal? s ""))) items) "\n\n"))

;; Apply a section's include / exclude (lists of ids) and limit options.
(define (select items opts)
  (define include (ref opts "include"))
  (define exclude (or (ref opts "exclude") '()))
  (define known (for/list ([i items]) (ref i "id")))
  ;; callers pass every entry, so ids hidden by a condition stay valid
  (for ([id (in-list (append (or include '()) exclude))])
    (unless (member id known)
      (error 'profile "~a: no entry with id ~s" profile-name id)))
  (define chosen
    (filter (λ (i) (and (visible? i)
                        (or (not include) (member (ref i "id") include))
                        (not (member (ref i "id") exclude))))
            items))
  (define limit (ref opts "limit"))
  (if limit (take chosen (min limit (length chosen))) chosen))

;; ---------------------------------------------------------------- sections

(define (summary opts)
  (define key (or (ref opts "statement") "summary"))
  (md (string-normalize-spaces
       (or (ref opts "text")
           (hash-ref (statements) key
                     (λ () (error 'profile "~a: no statement ~s in statements.pm" profile-name key)))))))

;; detailed: how many of the newest roles keep their highlights; the rest stay
;; as organisation, role and date. The classic theme leads with the role.
(define (experience-entry j opts detail?)
  (define max-highlights (ref opts "max_highlights"))
  (define full? (ref opts "full"))
  (define hs (if detail?
                 (for/list ([h (in-list (filter visible? (or (ref j "highlights") '())))])
                   (if (hash? h) (ref h "text") h))
                 '()))
  (define org (md (ref j "organisation")))
  (define role (car (ref j "roles")))
  (define tech (and (ref opts "tech") (ref j "tech")))
  (join-present
   "\n\n"
   (if (member theme-name '("classic" "altacv"))
       (format "### ~a\n\n~a" (join-present " " (md role) (dated j)) (subline (ref j "organisation")))
       (format "### ~a\n\n~a" org (join-present " " (subline role) (dated j))))
   (bullets (map md (if max-highlights (take hs (min max-highlights (length hs))) hs)))
   (and tech (format "**Tech:** ~a" (md (string-join tech ", "))))
   (and full?
        (let ([line (join-present
                     " · "
                     (let ([r (cdr (ref j "roles"))])
                       (and (pair? r) (format "Also titled: ~a" (md (string-join r "; ")))))
                     (let ([p (ref j "programmes")])
                       (and p (format "Programmes: ~a" (md (string-join p ", ")))))
                     (let ([l (ref j "location")]) (and l (md l)))
                     (let ([u (ref j "url")]) (and u (format "<~a>" u))))])
          (and (not (equal? line "")) line)))))

(define (experience opts)
  (define detailed (ref opts "detailed"))
  (blocks
   (for/list ([j (select (all-entries "experience") opts)] [n (in-naturals)])
     (define entry (experience-entry j opts (or (not detailed) (< n detailed))))
     ;; classic runs long, so keep each entry on one page
     (if (equal? theme-name "classic")
         (blocks (list (typst "#block(breakable: false, width: 100%, [") entry (typst "])")))
         entry))))

(define (education opts)
  (blocks
   (for/list ([e (select (all-entries "education") opts)])
     (join-present
      "  \n"
      (join-present " " (format "**~a**" (md (ref e "degree"))) (dated e))
      (md (join-present ", " (and (ref opts "full") (ref e "unit")) (ref e "institution") (ref e "country")))
      (let ([h (and (ref opts "full") (ref e "honours"))]) (and h (format "Awarded ~a" (md h))))
      (let ([g (and (ref opts "full") (ref e "goal"))]) (and g (format "Research goal: ~a" (md g))))
      (let ([n (and (ref opts "full") (ref e "notes"))]) (and n (md n)))
      (let ([s (and (not (ref opts "brief")) (ref e "supervisor"))])
        (and s (format "Supervisor: ~a" (md s))))
      (let ([t (and (not (ref opts "brief")) (ref e "thesis"))])
        (and t (format "Thesis: ~a" (md t))))))))

;; "A, B, C, …, Sharma A, et al." with the profile owner in bold.
(define (authors p opts)
  (define raw (or (ref p "authors") (ref p "authors_short")))
  (cond
    [(not raw) #f]
    [else
     (define me (ref cv "person" "citation_name"))
     (define names (string-split (string-trim raw "." #:left? #f) ", "))
     (define (mine? n) (and me (string-prefix? n me)))
     (define (show n) (if (mine? n) (format "**~a**" (md n)) (md n)))
     (define max-authors (ref opts "max_authors"))
     (define shown
       (if (or (not max-authors) (<= (length names) max-authors))
           (map show names)
           (let* ([head (take names (min 3 max-authors))]
                  [at (index-where names mine?)])
             (append (map show head)
                     (if (and at (>= at (length head)))
                         (append (if (> at (length head)) '("…") '()) (list (show (list-ref names at))))
                         '())
                     (list "et al")))))
     (format "~a." (string-join shown ", "))]))

(define (publication p opts)
  (define doi (ref p "doi"))
  (join-present
   " "
   (authors p opts)
   (format "*~a*." (md (string-trim (ref p "title") "." #:left? #f)))
   (let ([v (or (ref p "venue")
                (let ([i (ref p "intended_venue")]) (and i (format "Intended journal: ~a" i))))])
     (and v (format "~a." (md v))))
   (let ([y (ref p "year")]) (and y (format "(~a)" y)))
   (and doi (if (ref opts "short_links")
                (format "[DOI](https://doi.org/~a)" doi)
                (format "<https://doi.org/~a>" doi)))
   (and (ref p "equal_contribution") "(\\* equal contribution.)")
   (and (equal? (ref p "status") "accepted") "(Accepted.)")))

(define (publications opts)
  (define statuses (or (ref opts "statuses") '("published" "accepted")))
  (define chosen
    (select (all-entries "publications")
            ;; limit applies after the status filter
            (for/hash ([(k v) (in-hash opts)] #:unless (member k '("limit" "statuses")))
              (values k v))))
  (define by-status (filter (λ (p) (member (ref p "status") statuses)) chosen))
  (define limit (ref opts "limit"))
  (string-join
   (for/list ([p (in-list (if limit (take by-status (min limit (length by-status))) by-status))]
              [n (in-naturals 1)])
     (format "~a. ~a" n (publication p opts)))
   "\n"))

(define (first-n items opts)
  (define limit (ref opts "limit"))
  (if limit (take items (min limit (length items))) items))

(define (grants opts)
  (bullets (for/list ([g (first-n (listing "grants_and_awards") opts)])
             (join-present " " (md (join-present ", " (ref g "title") (ref g "funder"))) (dated g)))))

(define (certifications opts)
  (define all (listing "certifications"))
  (define limit (ref opts "limit"))
  (bullets (for/list ([c (if limit (take all (min limit (length all))) all)])
             (join-present " " (md (join-present ", " (ref c "title") (ref c "issuer")))
                           (and (ref opts "full") (dated c))))))

;; Entries carrying a note are partial or dated, so they stay out of the document.
(define (languages opts)
  (md (string-join (for/list ([l (listing "languages")] #:when (or (ref opts "full") (not (ref l "notes"))))
                      (ref l "name")) ", ")))

(define skill-labels
  '(("cloud" . "Cloud") ("programming" . "Programming") ("databases" . "Databases")
    ("data_science" . "Data science") ("infrastructure" . "Infrastructure") ("web" . "Web")
    ("project_management" . "Project management") ("domains" . "Domains")))

(define (skills opts)
  (define groups (or (ref opts "groups") '("current")))
  (blocks
   (for*/list ([pair (in-list skill-labels)]
               [items (in-value (remove-duplicates
                                 (append* (for/list ([g groups])
                                            (or (ref cv "skills" g (car pair)) '())))))]
               #:unless (null? items))
     (format "**~a:** ~a" (cdr pair) (md (string-join items ", "))))))

(define (service opts)
  (bullets (for/list ([s (first-n (listing "service_and_mentoring") opts)])
             (md (join-present ", " (ref s "role") (ref s "organisation") (date-range s))))))

(define (presentations opts)
  (bullets (for/list ([p (listing "presentations")])
             (md (join-present ", " (ref p "title") (ref p "event") (ref p "year"))))))

(define (collaborations opts)
  (bullets (for/list ([c (listing "research_collaborations")])
             (join-present " " (md (join-present ", " (ref c "role") (ref c "organisation") (ref c "notes")))
                           (dated c)))))

(define (network opts)
  (bullets (for/list ([c (listing "collaboration_network")])
             (format "**~a:** ~a" (md (ref c "country")) (md (string-join (ref c "partners") "; "))))))

(define (norm title)
  (list->string (for/list ([c (in-string (string-downcase title))]
                           #:when (or (char-alphabetic? c) (char-numeric? c)))
                  c)))

(define (listed-keys)
  (for*/list ([p (in-list (listing "publications"))]
              [k (in-list '("doi" "preprint_doi" "correction_doi" "title"))]
              [v (in-value (ref p k))]
              #:when v)
    (if (equal? k "title") (norm v) (string-downcase v))))

(define (output-line w)
  (join-present
   " "
   (format "*~a*." (md (string-trim (ref w "title") "." #:left? #f)))
   (format "~a." (string-titlecase (string-replace (ref w "type") "-" " ")))
   (let ([j (ref w "journal")]) (and j (format "~a." (md j))))
   (let ([y (ref w "year")]) (and y (format "(~a)" y)))
   (let ([d (ref w "doi")]) (and d (format "<https://doi.org/~a>" d)))))

;; ORCID works not already listed under publications (peer reviews excluded).
(define (orcid-extras)
  (define listed (append (listed-keys)
                         (for/list ([w (listing "works")]) (string-downcase (ref w "doi")))))
  (filter (λ (w)
            (define d (ref w "doi"))
            (not (or (equal? (ref w "type") "review")
                     (and d (member d listed))
                     (member (norm (ref w "title")) listed))))
          (or (ref orcid "works") '())))

(define (other-outputs opts)
  (define works (append (listing "works") (orcid-extras)))
  (bullets (map output-line (first-n works opts))))

;; ------------------------------------------------------- research contexts

(define kinds
  '(("published" . "Peer-reviewed") ("accepted" . "Accepted") ("book" . "Books")
    ("preprint" . "Preprints") ("under_review" . "Under review")
    ("in_preparation" . "In preparation") ("outputs" . "Software, data, posters and talks")))

(define groups
  '(("degree" . "Degree research") ("consortium" . "Consortium and institutional research")
    ("independent" . "Independent research")))

(define (context-body c opts)
  (define wanted (or (ref opts "kinds") (map car kinds)))
  (define ids (or (ref c "outputs") '()))
  (define put-codes (or (ref c "orcid") '()))
  (define selected (ref opts "selected"))
  (define pubs (filter (λ (p) (and (member (ref p "id") ids)
                                   (or (not selected) (member (ref p "id") selected))))
                       (listing "publications")))
  (define extras
    (append (filter (λ (w) (member (ref w "id") ids)) (listing "works"))
            (filter (λ (w) (member (ref w "put_code") put-codes)) (orcid-extras))))
  (blocks
   (for/list ([kind (in-list kinds)] #:when (member (car kind) wanted))
     (define lines
       (if (equal? (car kind) "outputs")
           (map output-line extras)
           (for/list ([p (in-list pubs)] #:when (equal? (ref p "status") (car kind)))
             (publication p opts))))
     (if (null? lines)
         ""
         (format "#### ~a\n\n~a" (cdr kind)
                 (string-join (for/list ([l lines] [n (in-naturals 1)]) (format "~a. ~a" n l)) "\n"))))))

;; Every output must belong to exactly one context, so none silently drops out.
(define (check-contexts)
  (define assigned (append* (for/list ([c (all-entries "research_contexts")]) (or (ref c "outputs") '()))))
  (define known (for/list ([e (append (all-entries "publications") (all-entries "works"))]
                           #:unless (equal? (ref e "status") "mentored"))
                  (ref e "id")))
  (define missing (remove* assigned known))
  (define unknown (remove* (cons "delhi-smog-2018" known) assigned))
  (define twice (check-duplicates assigned))
  (unless (and (null? missing) (null? unknown) (not twice))
    (error 'research_contexts "unassigned: ~a; unknown ids: ~a; listed twice: ~a" missing unknown twice)))

(define (research opts)
  (check-contexts)
  (blocks
   (for/list ([g (in-list groups)])
     (define entries
       (for*/list ([c (in-list (listing "research_contexts"))]
                   #:when (equal? (ref c "group") (car g))
                   [body (in-value (context-body c opts))]
                   #:unless (equal? body ""))
         (join-present
          "\n\n"
          (join-present " " (format "### ~a" (md (ref c "title"))) (dated c))
          (and (ref c "summary") (not (ref opts "brief")) (md (ref c "summary")))
          body)))
     (if (null? entries) "" (format "## ~a\n\n~a" (cdr g) (blocks entries))))))

;; ---------------------------------------------------------------- layout

;; section name -> (default heading . renderer)
(define sections
  (hash "summary" (cons "Profile" summary)
        "experience" (cons "Experience" experience)
        "education" (cons "Education" education)
        "publications" (cons "Publications" publications)
        "grants" (cons "Grants and awards" grants)
        "skills" (cons "Skills" skills)
        "languages" (cons "Languages" languages)
        "certifications" (cons "Certifications" certifications)
        "service" (cons "Service and mentoring" service)
        "presentations" (cons "Presentations" presentations)
        "network" (cons "Collaboration network" network)
        "collaborations" (cons "Research collaborations" collaborations)
        "other_outputs" (cons "Other outputs" other-outputs)))

;; A layout entry is a section name, or {section: name, ...options}.
;; Sections that come out empty are dropped together with their heading.
(define (render-section entry)
  (define opts (if (hash? entry) entry (hash "section" entry)))
  (define key (ref opts "section"))
  (define found (or (hash-ref sections key #f)
                    (error 'profile "~a: unknown section ~s" profile-name key)))
  (define body (if (visible? opts) ((cdr found) opts) ""))
  (if (equal? body "")
      ""
      (format "## ~a\n\n~a" (md (or (ref opts "title") (car found))) body)))

(define (render-block entry)
  (cond
    [(ref entry "columns")
     => (λ (cols)
          (define widths (or (ref cols "widths") '(1 1)))
          (blocks
           (list (typst (format "#cvcolumns((~afr, ~afr), [" (car widths) (cadr widths)))
                 (blocks (map render-section (ref cols "left")))
                 (typst "], [")
                 (blocks (map render-section (ref cols "right")))
                 (typst "])"))))]
    [(ref entry "pagebreak") (typst "#pagebreak(weak: true)")]
    ;; several headed groups, so it does not go through render-section
    [(equal? (ref entry "section") "research") (if (visible? entry) (research entry) "")]
    [else (render-section entry)]))

(define (contacts)
  (define link-keys (or (ref profile "links") '("website" "orcid" "github" "linkedin")))
  (define (pair label text url) (list label text url))
  (define emails (or (ref profile "emails") (ref cv "person" "emails")))
  (append
   (list (pair "Email" (string-join emails ", ")
               (if (= (length emails) 1) (string-append "mailto:" (car emails)) "")))
   (for/list ([k '("phone" "address")] #:when (and (not web?) (ref private k)))
     (pair (string-titlecase k) (format "~a" (ref private k)) ""))
   (for/list ([k link-keys])
     (define url (ref cv "person" "links" k))
     (pair (case k [("orcid") "ORCID"] [("github") "GitHub"] [("linkedin") "LinkedIn"]
             [else (string-titlecase k)])
           (regexp-replace* #rx"^https?://(www[.])?|/$" url "")
           url))))

(define (local-photo path)
  (and path
       (let* ([source (build-path here path)]
              [target (string-append "assets/photo"
                                     (bytes->string/utf-8 (or (path-get-extension source) #"")))])
         (make-directory* (build-path here "assets"))
         (copy-file source (build-path here target) #t)
         target)))

(define (header)
  (define name (ref cv "person" "name"))
  (define subtitle (or (ref profile "subtitle") "Curriculum vitae"))
  (define photo (local-photo (ref profile "photo")))
  (blocks
   (list
    (typst (format "#cvheader(~a, ~a, (~a), photo: ~a)"
                   (typ-str name)
                   (typ-str subtitle)
                   (string-append*
                    (for/list ([c (contacts)])
                      (format "(~a, ~a, ~a), " (typ-str (first c)) (typ-str (second c)) (typ-str (third c)))))
                   (if photo (typ-str photo) "none")))
    (docx-only
     (blocks (list (format "::: {custom-style=\"Title\"}\n~a\n:::" (md name))
                   (format "::: {custom-style=\"Subtitle\"}\n~a\n:::" (md subtitle))
                   (bullets (for/list ([c (contacts)])
                              (format "**~a:** ~a" (first c) (md (second c)))))))))))

(define (front-matter)
  (if web?
      (format "---\ntitle: ~a\n---\n\n<!-- Generated by CV/_pipeline (`just web`) from CV/_data. Do not edit. -->" (typ-str (ref profile "title")))
      (pdf-front-matter)))

(define (pdf-front-matter)
  (string-join
   (list "---"
         (format "pagetitle: ~a" (typ-str (format "~a - CV" (ref cv "person" "name"))))
         "format:"
         "  typst:"
         (format "    papersize: ~a" (or (ref profile "papersize") "a4"))
         "  docx:"
         "    reference-doc: assets/reference.docx"
         "---")
   "\n"))

(define (document doc)
  (define named
    (for/hash ([x (in-list (cdr doc))]
               #:when (and (pair? x) (eq? (car x) 'statement)))
      (values (cadr (assq 'name (cadr x))) (caddr x))))
  (parameterize ([statements named]) (build-blocks)))

(define (build-blocks)
  (if web?
      (blocks (cons (bullets (for/list ([c (contacts)])
                               (format "**~a:** ~a" (first c)
                                       (if (equal? (third c) "") (md (second c))
                                           (format "[~a](~a)" (md (second c)) (third c))))))
                    (map render-block (ref profile "layout"))))
      (pdf-blocks)))

(define (pdf-blocks)
  (blocks
   (append
    (list (typst "#let cvsub(t) = emph(t)"
                 "#show heading.where(level: 3): it => block(above: 0.8em, below: 0.5em, sticky: true, text(size: 1em, weight: \"bold\", it.body))"
                 (file->string (build-path here "themes" (string-append theme-name ".typ"))))
          (header))
    (map render-block (ref profile "layout")))))
