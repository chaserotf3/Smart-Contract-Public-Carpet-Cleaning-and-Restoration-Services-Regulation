;; Chemical Safety Compliance Contract
;; Ensures proper use and storage of cleaning chemicals and solvents

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-ALREADY-REGISTERED (err u401))
(define-constant ERR-NOT-FOUND (err u402))
(define-constant ERR-INVALID-INPUT (err u403))
(define-constant ERR-EXPIRED-COMPLIANCE (err u404))
(define-constant ERR-UNSAFE-CHEMICAL (err u405))

;; Data Variables
(define-data-var next-compliance-id uint u1)
(define-data-var total-compliance-records uint u0)
(define-data-var next-chemical-id uint u1)
(define-data-var next-audit-id uint u1)

;; Data Maps
(define-map compliance-records
  { compliance-id: uint }
  {
    company-name: (string-ascii 100),
    registration-date: uint,
    expiry-date: uint,
    status: (string-ascii 20),
    safety-officer: (string-ascii 100),
    storage-certified: bool,
    handling-certified: bool,
    disposal-certified: bool,
    total-chemicals: uint,
    violations: uint
  }
)

(define-map company-compliance
  { company-name: (string-ascii 100) }
  { compliance-id: uint }
)

(define-map approved-chemicals
  { chemical-id: uint }
  {
    chemical-name: (string-ascii 100),
    cas-number: (string-ascii 20),
    hazard-class: (string-ascii 30),
    storage-requirements: (string-ascii 200),
    disposal-method: (string-ascii 100),
    safety-rating: uint,
    approved: bool
  }
)

(define-map company-chemical-inventory
  { compliance-id: uint, chemical-id: uint }
  {
    quantity: uint,
    storage-location: (string-ascii 100),
    last-inspection: uint,
    sds-updated: bool
  }
)

(define-map safety-audits
  { audit-id: uint }
  {
    compliance-id: uint,
    auditor-name: (string-ascii 100),
    audit-date: uint,
    storage-score: uint,
    handling-score: uint,
    disposal-score: uint,
    overall-score: uint,
    violations-found: uint,
    corrective-actions: (string-ascii 300)
  }
)

;; Public Functions

;; Register for chemical safety compliance
(define-public (register-compliance (company-name (string-ascii 100)) (safety-officer (string-ascii 100)))
  (let
    (
      (compliance-id (var-get next-compliance-id))
      (current-block block-height)
      (expiry-block (+ current-block u52560)) ;; Approximately 1 year
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len company-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len safety-officer) u0) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? company-compliance { company-name: company-name })) ERR-ALREADY-REGISTERED)

    ;; Create compliance record
    (map-set compliance-records
      { compliance-id: compliance-id }
      {
        company-name: company-name,
        registration-date: current-block,
        expiry-date: expiry-block,
        status: "PENDING",
        safety-officer: safety-officer,
        storage-certified: false,
        handling-certified: false,
        disposal-certified: false,
        total-chemicals: u0,
        violations: u0
      }
    )

    ;; Map company to compliance
    (map-set company-compliance
      { company-name: company-name }
      { compliance-id: compliance-id }
    )

    ;; Update counters
    (var-set next-compliance-id (+ compliance-id u1))
    (var-set total-compliance-records (+ (var-get total-compliance-records) u1))

    (ok compliance-id)
  )
)

;; Add approved chemical to registry
(define-public (add-approved-chemical (chemical-name (string-ascii 100)) (cas-number (string-ascii 20)) (hazard-class (string-ascii 30)) (storage-requirements (string-ascii 200)) (disposal-method (string-ascii 100)) (safety-rating uint))
  (let
    (
      (chemical-id (var-get next-chemical-id))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len chemical-name) u0) ERR-INVALID-INPUT)
    (asserts! (and (>= safety-rating u1) (<= safety-rating u5)) ERR-INVALID-INPUT)

    (map-set approved-chemicals
      { chemical-id: chemical-id }
      {
        chemical-name: chemical-name,
        cas-number: cas-number,
        hazard-class: hazard-class,
        storage-requirements: storage-requirements,
        disposal-method: disposal-method,
        safety-rating: safety-rating,
        approved: true
      }
    )

    (var-set next-chemical-id (+ chemical-id u1))
    (ok chemical-id)
  )
)

;; Update certification status
(define-public (update-certification (compliance-id uint) (cert-type (string-ascii 20)) (certified bool))
  (let
    (
      (compliance-data (unwrap! (map-get? compliance-records { compliance-id: compliance-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (let
      (
        (updated-data
          (if (is-eq cert-type "STORAGE")
            (merge compliance-data { storage-certified: certified })
            (if (is-eq cert-type "HANDLING")
              (merge compliance-data { handling-certified: certified })
              (if (is-eq cert-type "DISPOSAL")
                (merge compliance-data { disposal-certified: certified })
                compliance-data
              )
            )
          )
        )
      )
      ;; Check if all certifications are complete
      (let
        (
          (all-certified (and
                          (get storage-certified updated-data)
                          (get handling-certified updated-data)
                          (get disposal-certified updated-data)))
          (final-data (merge updated-data
                        { status: (if all-certified "COMPLIANT" "PENDING") }))
        )
        (map-set compliance-records
          { compliance-id: compliance-id }
          final-data
        )

        (ok all-certified)
      )
    )
  )
)

;; Add chemical to company inventory
(define-public (add-chemical-inventory (compliance-id uint) (chemical-id uint) (quantity uint) (storage-location (string-ascii 100)))
  (let
    (
      (compliance-data (unwrap! (map-get? compliance-records { compliance-id: compliance-id }) ERR-NOT-FOUND))
      (chemical-data (unwrap! (map-get? approved-chemicals { chemical-id: chemical-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (get approved chemical-data) ERR-UNSAFE-CHEMICAL)
    (asserts! (> quantity u0) ERR-INVALID-INPUT)

    ;; Add to inventory
    (map-set company-chemical-inventory
      { compliance-id: compliance-id, chemical-id: chemical-id }
      {
        quantity: quantity,
        storage-location: storage-location,
        last-inspection: block-height,
        sds-updated: true
      }
    )

    ;; Update total chemicals count
    (map-set compliance-records
      { compliance-id: compliance-id }
      (merge compliance-data { total-chemicals: (+ (get total-chemicals compliance-data) u1) })
    )

    (ok true)
  )
)

;; Conduct safety audit
(define-public (conduct-safety-audit (compliance-id uint) (auditor-name (string-ascii 100)) (storage-score uint) (handling-score uint) (disposal-score uint) (violations-found uint) (corrective-actions (string-ascii 300)))
  (let
    (
      (compliance-data (unwrap! (map-get? compliance-records { compliance-id: compliance-id }) ERR-NOT-FOUND))
      (audit-id (var-get next-audit-id))
      (overall-score (/ (+ storage-score handling-score disposal-score) u3))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (and (<= storage-score u100) (<= handling-score u100) (<= disposal-score u100)) ERR-INVALID-INPUT)

    ;; Record audit
    (map-set safety-audits
      { audit-id: audit-id }
      {
        compliance-id: compliance-id,
        auditor-name: auditor-name,
        audit-date: block-height,
        storage-score: storage-score,
        handling-score: handling-score,
        disposal-score: disposal-score,
        overall-score: overall-score,
        violations-found: violations-found,
        corrective-actions: corrective-actions
      }
    )

    ;; Update compliance status based on audit results
    (let
      (
        (new-violations (+ (get violations compliance-data) violations-found))
        (new-status (if (< overall-score u70) "WARNING"
                      (if (>= new-violations u5) "SUSPENDED" "COMPLIANT")))
      )
      (map-set compliance-records
        { compliance-id: compliance-id }
        (merge compliance-data
          {
            violations: new-violations,
            status: new-status
          }
        )
      )
    )

    (var-set next-audit-id (+ audit-id u1))
    (ok audit-id)
  )
)

;; Update SDS (Safety Data Sheet) status
(define-public (update-sds-status (compliance-id uint) (chemical-id uint) (updated bool))
  (let
    (
      (inventory-data (unwrap! (map-get? company-chemical-inventory { compliance-id: compliance-id, chemical-id: chemical-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set company-chemical-inventory
      { compliance-id: compliance-id, chemical-id: chemical-id }
      (merge inventory-data { sds-updated: updated })
    )

    (ok true)
  )
)

;; Read-only Functions

;; Get compliance record
(define-read-only (get-compliance-record (compliance-id uint))
  (map-get? compliance-records { compliance-id: compliance-id })
)

;; Get compliance by company name
(define-read-only (get-compliance-by-company (company-name (string-ascii 100)))
  (match (map-get? company-compliance { company-name: company-name })
    compliance-ref (map-get? compliance-records { compliance-id: (get compliance-id compliance-ref) })
    none
  )
)

;; Check if company is compliant
(define-read-only (is-compliant (compliance-id uint))
  (match (map-get? compliance-records { compliance-id: compliance-id })
    compliance-data
      (and
        (is-eq (get status compliance-data) "COMPLIANT")
        (> (get expiry-date compliance-data) block-height)
      )
    false
  )
)

;; Get approved chemical details
(define-read-only (get-approved-chemical (chemical-id uint))
  (map-get? approved-chemicals { chemical-id: chemical-id })
)

;; Get company chemical inventory
(define-read-only (get-chemical-inventory (compliance-id uint) (chemical-id uint))
  (map-get? company-chemical-inventory { compliance-id: compliance-id, chemical-id: chemical-id })
)

;; Get safety audit details
(define-read-only (get-safety-audit (audit-id uint))
  (map-get? safety-audits { audit-id: audit-id })
)

;; Get total compliance records
(define-read-only (get-total-compliance-records)
  (var-get total-compliance-records)
)

;; Check chemical approval status
(define-read-only (is-chemical-approved (chemical-id uint))
  (match (map-get? approved-chemicals { chemical-id: chemical-id })
    chemical-data (get approved chemical-data)
    false
  )
)
