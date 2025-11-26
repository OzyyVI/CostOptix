;; CostOptix - Advanced Transaction Fee Intelligence Platform
;; A decentralized fee analytics and optimization network for the Stacks blockchain

;; Constants
(define-constant system-admin tx-sender)
(define-constant err-admin-restricted (err u500))
(define-constant err-invalid-fee-amount (err u501))
(define-constant err-invalid-load-metric (err u502))
(define-constant err-unauthorized-action (err u503))
(define-constant err-entity-exists (err u504))
(define-constant err-entity-missing (err u505))

;; Data Variables
(define-data-var minimum-fee uint u1000) ;; Minimum fee in microSTX
(define-data-var load-multiplier uint u150) ;; 1.5x multiplier (150%)
(define-data-var contributor-count uint u0)

;; Data Maps
(define-map fee-snapshots
  { snapshot-height: uint }
  {
    low-tier: uint,
    mid-tier: uint,
    high-tier: uint,
    load-metric: uint,
    captured-at: uint
  }
)

(define-map fee-contributors
  { contributor: principal }
  { is-active: bool, contributions-made: uint }
)

(define-map account-settings
  { account: principal }
  {
    max-fee-limit: uint,
    auto-adjust: bool,
    tier-preference: (string-ascii 10)
  }
)

(define-map tx-records
  { record-id: (buff 32) }
  {
    creator: principal,
    recommended-fee: uint,
    chosen-tier: (string-ascii 10),
    created-at: uint,
    is-executed: bool
  }
)

;; Read-only functions

(define-read-only (get-current-fees)
  (let ((height stacks-block-height))
    (default-to
      {
        low-tier: (var-get minimum-fee),
        mid-tier: (* (var-get minimum-fee) u2),
        high-tier: (* (var-get minimum-fee) u3),
        load-metric: u50,
        captured-at: u0
      }
      (map-get? fee-snapshots { snapshot-height: height })
    )
  )
)

(define-read-only (get-tier-fee (chosen-tier (string-ascii 10)))
  (let ((fees (get-current-fees)))
    (if (is-eq chosen-tier "low-tier")
      (ok (get low-tier fees))
      (if (is-eq chosen-tier "mid-tier")
        (ok (get mid-tier fees))
        (if (is-eq chosen-tier "high-tier")
          (ok (get high-tier fees))
          (ok (get mid-tier fees))
        )
      )
    )
  )
)

(define-read-only (get-account-settings (account principal))
  (default-to
    {
      max-fee-limit: u10000000,
      auto-adjust: false,
      tier-preference: "mid-tier"
    }
    (map-get? account-settings { account: account })
  )
)

(define-read-only (calculate-total-fee (chosen-tier (string-ascii 10)) (multiplier uint))
  (let ((fee (unwrap! (get-tier-fee chosen-tier) (err u0))))
    (ok (* fee multiplier))
  )
)

(define-read-only (get-load-metric)
  (ok (get load-metric (get-current-fees)))
)

(define-read-only (is-contributor (address principal))
  (match (map-get? fee-contributors { contributor: address })
    contributor-info (ok (get is-active contributor-info))
    (ok false)
  )
)

;; Public functions

(define-public (become-contributor)
  (let ((existing-entry (map-get? fee-contributors { contributor: tx-sender })))
    (asserts! (is-none existing-entry) err-entity-exists)
    (map-set fee-contributors
      { contributor: tx-sender }
      { is-active: true, contributions-made: u0 }
    )
    (var-set contributor-count (+ (var-get contributor-count) u1))
    (ok true)
  )
)

(define-public (submit-fee-snapshot 
    (low-fee uint) 
    (mid-fee uint) 
    (high-fee uint) 
    (load uint))
  (let ((contributor-info (unwrap! (map-get? fee-contributors { contributor: tx-sender }) err-unauthorized-action)))
    (asserts! (get is-active contributor-info) err-unauthorized-action)
    (asserts! (and (> low-fee u0) (> mid-fee low-fee) (> high-fee mid-fee)) err-invalid-fee-amount)
    (asserts! (<= load u100) err-invalid-load-metric)
    
    (map-set fee-snapshots
      { snapshot-height: stacks-block-height }
      {
        low-tier: low-fee,
        mid-tier: mid-fee,
        high-tier: high-fee,
        load-metric: load,
        captured-at: stacks-block-height
      }
    )
    
    (map-set fee-contributors
      { contributor: tx-sender }
      { 
        is-active: true, 
        contributions-made: (+ (get contributions-made contributor-info) u1)
      }
    )
    (ok true)
  )
)

(define-public (configure-account 
    (limit uint) 
    (adjust bool) 
    (chosen-tier (string-ascii 10)))
  (begin
    (map-set account-settings
      { account: tx-sender }
      {
        max-fee-limit: limit,
        auto-adjust: adjust,
        tier-preference: chosen-tier
      }
    )
    (ok true)
  )
)

(define-public (record-transaction 
    (record-id (buff 32)) 
    (chosen-tier (string-ascii 10)))
  (let ((tier-fee (unwrap! (get-tier-fee chosen-tier) err-invalid-fee-amount)))
    (map-set tx-records
      { record-id: record-id }
      {
        creator: tx-sender,
        recommended-fee: tier-fee,
        chosen-tier: chosen-tier,
        created-at: stacks-block-height,
        is-executed: false
      }
    )
    (ok tier-fee)
  )
)

(define-public (confirm-execution (record-id (buff 32)))
  (let ((tx-info (unwrap! (map-get? tx-records { record-id: record-id }) err-entity-missing)))
    (asserts! (is-eq (get creator tx-info) tx-sender) err-unauthorized-action)
    (map-set tx-records
      { record-id: record-id }
      (merge tx-info { is-executed: true })
    )
    (ok true)
  )
)

;; Admin functions

(define-public (update-minimum-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender system-admin) err-admin-restricted)
    (asserts! (> new-fee u0) err-invalid-fee-amount)
    (var-set minimum-fee new-fee)
    (ok true)
  )
)

(define-public (update-load-multiplier (new-multiplier uint))
  (begin
    (asserts! (is-eq tx-sender system-admin) err-admin-restricted)
    (asserts! (> new-multiplier u100) err-invalid-fee-amount)
    (var-set load-multiplier new-multiplier)
    (ok true)
  )
)

(define-public (disable-contributor (contributor principal))
  (begin
    (asserts! (is-eq tx-sender system-admin) err-admin-restricted)
    (let ((contributor-info (unwrap! (map-get? fee-contributors { contributor: contributor }) err-entity-missing)))
      (map-set fee-contributors
        { contributor: contributor }
        (merge contributor-info { is-active: false })
      )
      (ok true)
    )
  )
)