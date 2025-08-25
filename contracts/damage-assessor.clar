;; Damage Assessor Contract
;; Handles damage documentation, assessment, and repair cost estimation

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-EQUIPMENT-NOT-FOUND (err u101))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-INVALID-STATUS (err u106))

;; Damage severity constants
(define-constant SEVERITY-MINOR u1)
(define-constant SEVERITY-MODERATE u2)
(define-constant SEVERITY-MAJOR u3)
(define-constant SEVERITY-TOTAL-LOSS u4)

;; Assessment status constants
(define-constant ASSESSMENT-PENDING u1)
(define-constant ASSESSMENT-IN-PROGRESS u2)
(define-constant ASSESSMENT-COMPLETED u3)
(define-constant ASSESSMENT-DISPUTED u4)

;; Data structures
(define-map damage-reports
  { report-id: uint }
  {
    equipment-id: uint,
    rental-id: uint,
    reporter: principal,
    report-date: uint,
    damage-description: (string-ascii 500),
    damage-severity: uint,
    estimated-repair-cost: uint,
    assessment-status: uint,
    assessor: (optional principal),
    assessment-date: (optional uint),
    final-repair-cost: (optional uint),
    photos-hash: (optional (string-ascii 64))
  }
)

(define-map repair-estimates
  { report-id: uint, estimate-id: uint }
  {
    contractor: principal,
    estimated-cost: uint,
    estimated-duration: uint,
    parts-cost: uint,
    labor-cost: uint,
    estimate-date: uint,
    notes: (string-ascii 300)
  }
)

;; Counters
(define-data-var report-counter uint u0)
(define-data-var estimate-counter uint u0)

;; Contract owner and authorized assessors
(define-data-var contract-owner principal tx-sender)
(define-map authorized-assessors { assessor: principal } { authorized: bool })

;; Authorization checks
(define-private (is-authorized-assessor (caller principal))
  (or
    (is-eq caller (var-get contract-owner))
    (default-to false (get authorized (map-get? authorized-assessors { assessor: caller })))
  )
)

;; Add authorized assessor
(define-public (add-assessor (assessor principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
    (map-set authorized-assessors { assessor: assessor } { authorized: true })
    (ok true)
  )
)

;; Create damage report
(define-public (create-damage-report
  (equipment-id uint)
  (rental-id uint)
  (damage-description (string-ascii 500))
  (initial-severity uint)
  (estimated-cost uint)
)
  (let ((report-id (+ (var-get report-counter) u1)))
    (asserts! (> (len damage-description) u0) ERR-INVALID-INPUT)
    (asserts! (and (>= initial-severity u1) (<= initial-severity u4)) ERR-INVALID-INPUT)
    (asserts! (> estimated-cost u0) ERR-INVALID-INPUT)

    (map-set damage-reports
      { report-id: report-id }
      {
        equipment-id: equipment-id,
        rental-id: rental-id,
        reporter: tx-sender,
        report-date: block-height,
        damage-description: damage-description,
        damage-severity: initial-severity,
        estimated-repair-cost: estimated-cost,
        assessment-status: ASSESSMENT-PENDING,
        assessor: none,
        assessment-date: none,
        final-repair-cost: none,
        photos-hash: none
      }
    )

    (var-set report-counter report-id)
    (ok report-id)
  )
)

;; Assign assessor to damage report
(define-public (assign-assessor (report-id uint) (assessor principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (is-authorized-assessor assessor) ERR-NOT-AUTHORIZED)

    (match (map-get? damage-reports { report-id: report-id })
      report (begin
        (asserts! (is-eq (get assessment-status report) ASSESSMENT-PENDING) ERR-INVALID-STATUS)

        (map-set damage-reports
          { report-id: report-id }
          (merge report {
            assessor: (some assessor),
            assessment-status: ASSESSMENT-IN-PROGRESS
          })
        )
        (ok true)
      )
      ERR-EQUIPMENT-NOT-FOUND
    )
  )
)

;; Complete damage assessment
(define-public (complete-assessment
  (report-id uint)
  (final-severity uint)
  (final-repair-cost uint)
  (photos-hash (string-ascii 64))
)
  (begin
    (asserts! (is-authorized-assessor tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= final-severity u1) (<= final-severity u4)) ERR-INVALID-INPUT)
    (asserts! (> final-repair-cost u0) ERR-INVALID-INPUT)

    (match (map-get? damage-reports { report-id: report-id })
      report (begin
        (asserts! (is-eq (get assessment-status report) ASSESSMENT-IN-PROGRESS) ERR-INVALID-STATUS)
        (asserts! (is-eq (some tx-sender) (get assessor report)) ERR-NOT-AUTHORIZED)

        (map-set damage-reports
          { report-id: report-id }
          (merge report {
            damage-severity: final-severity,
            final-repair-cost: (some final-repair-cost),
            assessment-status: ASSESSMENT-COMPLETED,
            assessment-date: (some block-height),
            photos-hash: (some photos-hash)
          })
        )
        (ok true)
      )
      ERR-EQUIPMENT-NOT-FOUND
    )
  )
)

;; Add repair estimate
(define-public (add-repair-estimate
  (report-id uint)
  (estimated-cost uint)
  (estimated-duration uint)
  (parts-cost uint)
  (labor-cost uint)
  (notes (string-ascii 300))
)
  (let ((estimate-id (+ (var-get estimate-counter) u1)))
    (asserts! (> estimated-cost u0) ERR-INVALID-INPUT)
    (asserts! (> estimated-duration u0) ERR-INVALID-INPUT)
    (asserts! (is-eq (+ parts-cost labor-cost) estimated-cost) ERR-INVALID-INPUT)

    (match (map-get? damage-reports { report-id: report-id })
      report (begin
        (map-set repair-estimates
          { report-id: report-id, estimate-id: estimate-id }
          {
            contractor: tx-sender,
            estimated-cost: estimated-cost,
            estimated-duration: estimated-duration,
            parts-cost: parts-cost,
            labor-cost: labor-cost,
            estimate-date: block-height,
            notes: notes
          }
        )

        (var-set estimate-counter estimate-id)
        (ok estimate-id)
      )
      ERR-EQUIPMENT-NOT-FOUND
    )
  )
)

;; Dispute assessment
(define-public (dispute-assessment (report-id uint))
  (begin
    (match (map-get? damage-reports { report-id: report-id })
      report (begin
        (asserts! (or
          (is-eq tx-sender (get reporter report))
          (is-eq tx-sender (var-get contract-owner))
        ) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get assessment-status report) ASSESSMENT-COMPLETED) ERR-INVALID-STATUS)

        (map-set damage-reports
          { report-id: report-id }
          (merge report { assessment-status: ASSESSMENT-DISPUTED })
        )
        (ok true)
      )
      ERR-EQUIPMENT-NOT-FOUND
    )
  )
)

;; Get damage report
(define-read-only (get-damage-report (report-id uint))
  (map-get? damage-reports { report-id: report-id })
)

;; Get repair estimate
(define-read-only (get-repair-estimate (report-id uint) (estimate-id uint))
  (map-get? repair-estimates { report-id: report-id, estimate-id: estimate-id })
)

;; Calculate damage impact on equipment value
(define-read-only (calculate-damage-impact (original-value uint) (severity uint))
  (let (
    (impact-percentage (if (is-eq severity SEVERITY-MINOR) u10
                       (if (is-eq severity SEVERITY-MODERATE) u25
                       (if (is-eq severity SEVERITY-MAJOR) u50 u100))))
  )
    (/ (* original-value impact-percentage) u100)
  )
)

;; Get report counter
(define-read-only (get-report-counter)
  (var-get report-counter)
)

;; Check if assessor is authorized
(define-read-only (is-assessor-authorized (assessor principal))
  (is-authorized-assessor assessor)
)
