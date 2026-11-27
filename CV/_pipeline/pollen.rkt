#lang racket/base

;; Helpers available inside every ◊ expression of cv.qmd.pp.
;; Each one takes data from ../_data/*.yaml and returns a Markdown string.

(require racket/list
         racket/string
         racket/runtime-path
         yaml)

(provide (all-defined-out))

(define-runtime-path cv-file "../_data/cv.yaml")
(define-runtime-path orcid-file "../_data/orcid.yaml")

(define cv (file->yaml cv-file))
(define orcid (file->yaml orcid-file))

;; (ref h "person" "links" "github") -> value, or #f when any step is missing
(define (ref h . keys)
  (for/fold ([v h]) ([k (in-list keys)])
    (and (hash? v) (hash-ref v k #f))))

(define (section key) (or (ref cv key) '()))

;; Escape characters that Markdown, citeproc or Typst would otherwise interpret.
(define (md s)
  (regexp-replace* #rx"[][\\\\`*_#@$<>~^]" (format "~a" s) "\\\\&"))

(define months
  #("Jan" "Feb" "Mar" "Apr" "May" "Jun" "Jul" "Aug" "Sep" "Oct" "Nov" "Dec"))

(define (pretty-date d)
  (define m (regexp-match #px"^(\\d{4})-(\\d{2})$" d))
  (if m
      (format "~a ~a" (vector-ref months (sub1 (string->number (caddr m)))) (cadr m))
      d))

(define (date-range item)
  (define start (ref item "start"))
  (define end (ref item "end"))
  (cond [(and start end) (format "~a – ~a" (pretty-date start) (pretty-date end))]
        [start (pretty-date start)]
        [else ""]))

(define (join-present sep . parts)
  (string-join (filter (λ (p) (and p (not (equal? p "")))) parts) sep))

(define (bullets items)
  (string-join (for/list ([i (in-list items)]) (format "- ~a" i)) "\n"))

(define (blocks items f)
  (string-join (map f items) "\n\n"))

(define (name) (ref cv "person" "name"))

(define (contact)
  (define links (ref cv "person" "links"))
  (bullets
   (append
    (list (format "**Email:** ~a"
                  (string-join (for/list ([e (ref cv "person" "emails")]) (format "<~a>" e)) ", ")))
    (for/list ([pair '(("Website" "website") ("ORCID" "orcid")
                       ("GitHub" "github") ("LinkedIn" "linkedin"))])
      (format "**~a:** <~a>" (car pair) (ref links (cadr pair)))))))

(define (experience)
  (blocks (section "experience")
          (λ (j)
            (join-present
             "\n\n"
             (format "### ~a" (md (ref j "organisation")))
             (format "*~a* · ~a"
                     (md (car (ref j "roles")))
                     (date-range j))
             (bullets (map md (or (ref j "highlights") '())))))))

(define (education)
  (blocks (section "education")
          (λ (e)
            (join-present
             "  \n"
             (format "**~a** · ~a" (md (ref e "degree")) (date-range e))
             (md (join-present ", " (ref e "institution") (ref e "country")))
             (let ([s (ref e "supervisor")]) (and s (format "Supervisor: ~a" (md s))))
             (let ([t (ref e "thesis")]) (and t (format "Thesis: ~a" (md t))))))))

(define (publication p)
  (define doi (ref p "doi"))
  (join-present
   " "
   (let ([a (or (ref p "authors") (ref p "authors_short"))])
     (and a (format "~a." (md (string-trim a "." #:left? #f)))))
   (format "*~a*." (md (string-trim (ref p "title") "." #:left? #f)))
   (let ([v (or (ref p "venue")
                (let ([i (ref p "intended_venue")]) (and i (format "Intended journal: ~a" i))))])
     (and v (format "~a." (md v))))
   (let ([y (ref p "year")]) (and y (format "(~a)" y)))
   (and doi (format "<https://doi.org/~a>" doi))
   (and (ref p "equal_contribution") "(\\* equal contribution.)")
   (and (equal? (ref p "status") "accepted") "(Accepted.)")))

(define (publications . statuses)
  (define chosen
    (filter (λ (p) (member (ref p "status") statuses)) (section "publications")))
  (string-join (for/list ([p (in-list chosen)] [n (in-naturals 1)])
                 (format "~a. ~a" n (publication p)))
               "\n"))

(define (publication-section heading status)
  (define body (publications status))
  (if (equal? body "") "" (format "## ~a\n\n~a" heading body)))

(define (grants)
  (bullets (for/list ([g (section "grants_and_awards")])
             (md (join-present ", " (ref g "title") (ref g "funder") (date-range g))))))

(define (certifications)
  (bullets (for/list ([c (section "certifications")])
             (md (join-present ", " (ref c "title") (ref c "issuer"))))))

;; Entries carrying a note are partial or dated, so they stay out of the document.
(define (languages)
  (md (string-join (for/list ([l (section "languages")] #:unless (ref l "notes")) (ref l "name")) ", ")))

(define skill-labels
  '(("cloud" . "Cloud") ("programming" . "Programming") ("databases" . "Databases")
    ("project_management" . "Project management") ("domains" . "Domains")))

(define (skills)
  (bullets (for*/list ([pair (in-list skill-labels)]
                       [items (in-value (ref cv "skills" "current" (car pair)))]
                       #:when items)
             (format "**~a:** ~a" (cdr pair) (md (string-join items ", "))))))

(define (network)
  (bullets (for/list ([c (section "collaboration_network")])
             (format "**~a:** ~a" (md (ref c "country")) (md (string-join (ref c "partners") "; "))))))

;; ORCID works that are not already listed from cv.yaml: posters, talks,
;; software, protocols. Peer-review reports are not outputs.
(define (norm title)
  (list->string (for/list ([c (in-string (string-downcase title))]
                           #:when (or (char-alphabetic? c) (char-numeric? c)))
                  c)))

(define (listed-keys)
  (for*/list ([p (in-list (section "publications"))]
              [k (in-list '("doi" "preprint_doi" "correction_doi" "title"))]
              [v (in-value (ref p k))]
              #:when v)
    (if (equal? k "title") (norm v) (string-downcase v))))

(define (orcid-works)
  (define listed (listed-keys))
  (define works
    (filter (λ (w)
              (define d (ref w "doi"))
              (not (or (equal? (ref w "type") "review")
                       (and d (member d listed))
                       (member (norm (ref w "title")) listed))))
            (or (ref orcid "works") '())))
  (if (null? works)
      ""
      (string-append
       "## Other outputs listed on ORCID\n\n"
       (bullets (for/list ([w (in-list works)])
                  (join-present
                   " "
                   (format "*~a*." (md (string-trim (ref w "title") "." #:left? #f)))
                   (format "~a." (string-titlecase (string-replace (ref w "type") "-" " ")))
                   (let ([j (ref w "journal")]) (and j (format "~a." (md j))))
                   (let ([y (ref w "year")]) (and y (format "(~a)" y)))
                   (let ([d (ref w "doi")]) (and d (format "<https://doi.org/~a>" d)))))))))
