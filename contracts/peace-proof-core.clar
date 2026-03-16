;; PeaceProof - Immutable Conflict & Human Rights Reporting System
;; A decentralized platform for documenting and preserving evidence of human rights violations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-unauthorized (err u101))
(define-constant err-report-not-found (err u102))
(define-constant err-invalid-severity (err u103))
(define-constant err-invalid-coordinates (err u104))
(define-constant err-already-verified (err u105))
(define-constant err-not-verifier (err u106))
(define-constant err-invalid-category (err u107))
(define-constant err-empty-description (err u108))
(define-constant err-invalid-status (err u109))

;; Report status constants
(define-constant status-pending u0)
(define-constant status-verified u1)
(define-constant status-disputed u2)
(define-constant status-archived u3)

;; Category constants
(define-constant category-violence u1)
(define-constant category-displacement u2)
(define-constant category-censorship u3)
(define-constant category-detention u4)
(define-constant category-other u5)

;; Data Variables
(define-data-var report-counter uint u0)
(define-data-var total-verified-reports uint u0)

;; Data Maps

;; Main report storage
(define-map reports
  uint
  {
    reporter: principal,
    timestamp: uint,
    latitude: int,
    longitude: int,
    category: uint,
    severity: uint,
    description: (string-ascii 500),
    evidence-hash: (string-ascii 100),
    status: uint,
    verified-by: (optional principal),
    verification-timestamp: (optional uint),
    evidence-count: uint
  }
)

;; Authorized verifiers
(define-map verifiers
  principal
  {
    authorized: bool,
    reports-verified: uint,
    added-at: uint
  }
)

;; Reporter statistics
(define-map reporter-stats
  principal
  {
    total-reports: uint,
    verified-reports: uint,
    first-report: uint
  }
)

;; Category tracking
(define-map category-counts
  uint
  uint
)

;; Geographic index for location-based queries
(define-map location-index
  { lat-region: int, lon-region: int }
  (list 100 uint)
)

;; Private Functions

(define-private (is-valid-severity (severity uint))
  (and (>= severity u1) (<= severity u5))
)

(define-private (is-valid-category (category uint))
  (and (>= category u1) (<= category u5))
)

(define-private (is-valid-status (status uint))
  (and (>= status u0) (<= status u3))
)

(define-private (is-valid-coordinate (coord int))
  (and (>= coord -180000000) (<= coord 180000000))
)

(define-private (get-region (coord int))
  (/ coord 10000000)
)

(define-private (increment-category-count (category uint))
  (let
    (
      (current-count (default-to u0 (map-get? category-counts category)))
    )
    (map-set category-counts category (+ current-count u1))
  )
)

;; Read-Only Functions

(define-read-only (get-report (report-id uint))
  (map-get? reports report-id)
)

(define-read-only (get-report-count)
  (var-get report-counter)
)

(define-read-only (get-total-verified-reports)
  (var-get total-verified-reports)
)

(define-read-only (is-verifier (account principal))
  (match (map-get? verifiers account)
    verifier-data (get authorized verifier-data)
    false
  )
)

(define-read-only (get-verifier-stats (verifier principal))
  (map-get? verifiers verifier)
)

(define-read-only (get-reporter-stats (reporter principal))
  (map-get? reporter-stats reporter)
)

(define-read-only (get-category-count (category uint))
  (default-to u0 (map-get? category-counts category))
)

(define-read-only (get-reports-by-location (lat-region int) (lon-region int))
  (default-to (list) (map-get? location-index { lat-region: lat-region, lon-region: lon-region }))
)

;; Public Functions

;; Submit a new incident report
(define-public (submit-report 
  (latitude int)
  (longitude int)
  (category uint)
  (severity uint)
  (description (string-ascii 500))
  (evidence-hash (string-ascii 100))
)
  (let
    (
      (report-id (+ (var-get report-counter) u1))
      (reporter tx-sender)
      (current-block burn-block-height)
      (lat-region (get-region latitude))
      (lon-region (get-region longitude))
      (existing-stats (default-to 
        { total-reports: u0, verified-reports: u0, first-report: current-block }
        (map-get? reporter-stats reporter)
      ))
    )
    ;; Validation checks
    (asserts! (is-valid-coordinate latitude) err-invalid-coordinates)
    (asserts! (is-valid-coordinate longitude) err-invalid-coordinates)
    (asserts! (is-valid-category category) err-invalid-category)
    (asserts! (is-valid-severity severity) err-invalid-severity)
    (asserts! (> (len description) u0) err-empty-description)
    
    ;; Store the report
    (map-set reports report-id
      {
        reporter: reporter,
        timestamp: current-block,
        latitude: latitude,
        longitude: longitude,
        category: category,
        severity: severity,
        description: description,
        evidence-hash: evidence-hash,
        status: status-pending,
        verified-by: none,
        verification-timestamp: none,
        evidence-count: u1
      }
    )
    
    ;; Update counters and stats
    (var-set report-counter report-id)
    (increment-category-count category)
    
    ;; Update reporter statistics
    (map-set reporter-stats reporter
      (merge existing-stats { total-reports: (+ (get total-reports existing-stats) u1) })
    )
    
    (ok report-id)
  )
)

;; Verify a report (verifiers only)
(define-public (verify-report (report-id uint))
  (let
    (
      (report (unwrap! (map-get? reports report-id) err-report-not-found))
      (verifier tx-sender)
      (verifier-data (unwrap! (map-get? verifiers verifier) err-not-verifier))
      (reporter (get reporter report))
      (reporter-data (unwrap! (map-get? reporter-stats reporter) err-report-not-found))
    )
    ;; Check authorization
    (asserts! (get authorized verifier-data) err-unauthorized)
    ;; Check if already verified
    (asserts! (is-eq (get status report) status-pending) err-already-verified)
    
    ;; Update report with verification
    (map-set reports report-id
      (merge report {
        status: status-verified,
        verified-by: (some verifier),
        verification-timestamp: (some burn-block-height)
      })
    )
    
    ;; Update verifier stats
    (map-set verifiers verifier
      (merge verifier-data { reports-verified: (+ (get reports-verified verifier-data) u1) })
    )
    
    ;; Update reporter stats
    (map-set reporter-stats reporter
      (merge reporter-data { verified-reports: (+ (get verified-reports reporter-data) u1) })
    )
    
    ;; Update global counter
    (var-set total-verified-reports (+ (var-get total-verified-reports) u1))
    
    (ok true)
  )
)

;; Add a new authorized verifier (owner only)
(define-public (add-verifier (new-verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set verifiers new-verifier
      {
        authorized: true,
        reports-verified: u0,
        added-at: burn-block-height
      }
    )
    (ok true)
  )
)

;; Remove verifier authorization (owner only)
(define-public (remove-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? verifiers verifier)
      existing-data
        (begin
          (map-set verifiers verifier (merge existing-data { authorized: false }))
          (ok true)
        )
      err-not-verifier
    )
  )
)

;; Update report status
(define-public (update-report-status (report-id uint) (new-status uint))
  (let
    (
      (report (unwrap! (map-get? reports report-id) err-report-not-found))
      (caller tx-sender)
    )
    ;; Only verifiers or contract owner can update status
    (asserts! 
      (or 
        (is-eq caller contract-owner)
        (is-verifier caller)
      )
      err-unauthorized
    )
    (asserts! (is-valid-status new-status) err-invalid-status)
    
    (map-set reports report-id
      (merge report { status: new-status })
    )
    (ok true)
  )
)

;; Add additional evidence to existing report
(define-public (increment-evidence-count (report-id uint))
  (let
    (
      (report (unwrap! (map-get? reports report-id) err-report-not-found))
    )
    ;; Only the original reporter can add evidence
    (asserts! (is-eq tx-sender (get reporter report)) err-unauthorized)
    
    (map-set reports report-id
      (merge report { evidence-count: (+ (get evidence-count report) u1) })
    )
    (ok true)
  )
)

;; Initialize the contract by adding the deployer as first verifier
(begin
  (map-set verifiers contract-owner
    {
      authorized: true,
      reports-verified: u0,
      added-at: burn-block-height
    }
  )
)

;; title: peace-proof-core
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

