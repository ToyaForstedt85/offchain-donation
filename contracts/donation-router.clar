;; title: donation-router
;; version: 1.0.0
;; summary: Routing and orchestration contract for donation interactions
;; description: Manages donation processing, recipient verification, and fund distribution

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-recipient-not-verified (err u104))
(define-constant err-already-verified (err u105))
(define-constant err-campaign-ended (err u106))
(define-constant err-campaign-inactive (err u107))

(define-constant min-donation u10000) ;; 0.01 STX minimum
(define-constant platform-fee-percent u2) ;; 2% platform fee

;; data vars
(define-data-var donation-nonce uint u0)
(define-data-var recipient-nonce uint u0)
(define-data-var campaign-nonce uint u0)
(define-data-var total-donations uint u0)
(define-data-var total-volume uint u0)
(define-data-var total-recipients uint u0)

;; data maps
(define-map recipients
  principal
  {
    name: (string-utf8 128),
    verified: bool,
    total-received: uint,
    donation-count: uint,
    registered-at: uint
  }
)

(define-map donations
  uint
  {
    donor: principal,
    recipient: principal,
    amount: uint,
    campaign-id: (optional uint),
    message: (string-utf8 256),
    timestamp: uint,
    receipt-hash: (buff 32)
  }
)

(define-map campaigns
  uint
  {
    recipient: principal,
    title: (string-utf8 256),
    goal: uint,
    raised: uint,
    active: bool,
    created-at: uint,
    ends-at: uint
  }
)

(define-map donor-history
  principal
  {
    total-donated: uint,
    donation-count: uint,
    first-donation: uint
  }
)

(define-map donation-receipts
  uint
  {
    generated: bool,
    receipt-data: (string-utf8 512)
  }
)

;; public functions

;; Register as a recipient
(define-public (register-recipient (name (string-utf8 128)))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? recipients caller)) err-already-verified)
    
    (map-set recipients caller {
      name: name,
      verified: false,
      total-received: u0,
      donation-count: u0,
      registered-at: stacks-block-height
    })
    
    (var-set recipient-nonce (+ (var-get recipient-nonce) u1))
    (ok true)
  )
)

;; Verify a recipient (owner only)
(define-public (verify-recipient (recipient principal))
  (let
    (
      (recipient-data (unwrap! (map-get? recipients recipient) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get verified recipient-data)) err-already-verified)
    
    (map-set recipients recipient (merge recipient-data { verified: true }))
    (var-set total-recipients (+ (var-get total-recipients) u1))
    (ok true)
  )
)

;; Make a donation
(define-public (donate 
    (recipient principal) 
    (amount uint)
    (message (string-utf8 256))
    (campaign-id (optional uint)))
  (let
    (
      (caller tx-sender)
      (donation-id (var-get donation-nonce))
      (recipient-data (unwrap! (map-get? recipients recipient) err-not-found))
      (platform-fee (/ (* amount platform-fee-percent) u100))
      (recipient-amount (- amount platform-fee))
      (receipt-hash (sha256 (concat (unwrap-panic (to-consensus-buff? donation-id)) 
                                     (unwrap-panic (to-consensus-buff? amount)))))
    )
    (asserts! (get verified recipient-data) err-recipient-not-verified)
    (asserts! (>= amount min-donation) err-invalid-amount)
    
    ;; Validate campaign if specified
    (match campaign-id
      cid
        (let
          (
            (campaign (unwrap! (map-get? campaigns cid) err-not-found))
          )
          (asserts! (is-eq (get recipient campaign) recipient) err-unauthorized)
          (asserts! (get active campaign) err-campaign-inactive)
          (asserts! (<= stacks-block-height (get ends-at campaign)) err-campaign-ended)
          
          ;; Update campaign
          (map-set campaigns cid (merge campaign {
            raised: (+ (get raised campaign) amount)
          }))
        )
      true
    )
    
    ;; Transfer donation
    (try! (stx-transfer? amount caller (as-contract tx-sender)))
    
    ;; Pay recipient
    (try! (as-contract (stx-transfer? recipient-amount tx-sender recipient)))
    
    ;; Record donation
    (map-set donations donation-id {
      donor: caller,
      recipient: recipient,
      amount: amount,
      campaign-id: campaign-id,
      message: message,
      timestamp: stacks-block-height,
      receipt-hash: receipt-hash
    })
    
    ;; Generate receipt
    (map-set donation-receipts donation-id {
      generated: true,
      receipt-data: message
    })
    
    ;; Update recipient stats
    (map-set recipients recipient (merge recipient-data {
      total-received: (+ (get total-received recipient-data) amount),
      donation-count: (+ (get donation-count recipient-data) u1)
    }))
    
    ;; Update donor history
    (let
      (
        (donor-data (default-to 
          { total-donated: u0, donation-count: u0, first-donation: stacks-block-height }
          (map-get? donor-history caller)))
      )
      (map-set donor-history caller {
        total-donated: (+ (get total-donated donor-data) amount),
        donation-count: (+ (get donation-count donor-data) u1),
        first-donation: (get first-donation donor-data)
      })
    )
    
    (var-set donation-nonce (+ donation-id u1))
    (var-set total-donations (+ (var-get total-donations) u1))
    (var-set total-volume (+ (var-get total-volume) amount))
    (ok donation-id)
  )
)

;; Create a campaign (verified recipient only)
(define-public (create-campaign 
    (title (string-utf8 256))
    (goal uint)
    (duration uint))
  (let
    (
      (caller tx-sender)
      (campaign-id (var-get campaign-nonce))
      (recipient-data (unwrap! (map-get? recipients caller) err-not-found))
      (ends-at (+ stacks-block-height duration))
    )
    (asserts! (get verified recipient-data) err-recipient-not-verified)
    (asserts! (> goal u0) err-invalid-amount)
    
    (map-set campaigns campaign-id {
      recipient: caller,
      title: title,
      goal: goal,
      raised: u0,
      active: true,
      created-at: stacks-block-height,
      ends-at: ends-at
    })
    
    (var-set campaign-nonce (+ campaign-id u1))
    (ok campaign-id)
  )
)

;; End a campaign (recipient only)
(define-public (end-campaign (campaign-id uint))
  (let
    (
      (caller tx-sender)
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
    )
    (asserts! (is-eq caller (get recipient campaign)) err-unauthorized)
    (asserts! (get active campaign) err-campaign-inactive)
    
    (map-set campaigns campaign-id (merge campaign { active: false }))
    (ok true)
  )
)

;; Batch donate to multiple recipients
(define-public (batch-donate 
    (recipients-list (list 10 { recipient: principal, amount: uint }))
    (message (string-utf8 256)))
  (let
    (
      (caller tx-sender)
    )
    (ok (map process-single-donation recipients-list))
  )
)

;; private functions

(define-private (process-single-donation (donation-info { recipient: principal, amount: uint }))
  (begin
    (unwrap-panic (donate 
      (get recipient donation-info) 
      (get amount donation-info)
      u"Batch donation"
      none))
    true
  )
)

;; read only functions

;; Get recipient info
(define-read-only (get-recipient (recipient principal))
  (map-get? recipients recipient)
)

;; Get donation details
(define-read-only (get-donation (donation-id uint))
  (map-get? donations donation-id)
)

;; Get campaign details
(define-read-only (get-campaign (campaign-id uint))
  (map-get? campaigns campaign-id)
)

;; Get donor history
(define-read-only (get-donor-history (donor principal))
  (map-get? donor-history donor)
)

;; Get donation receipt
(define-read-only (get-receipt (donation-id uint))
  (map-get? donation-receipts donation-id)
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  (ok {
    total-donations: (var-get total-donations),
    total-volume: (var-get total-volume),
    total-recipients: (var-get total-recipients),
    platform-fee-percent: platform-fee-percent
  })
)

;; Check if recipient is verified
(define-read-only (is-verified-recipient (recipient principal))
  (match (map-get? recipients recipient)
    recipient-data (ok (get verified recipient-data))
    (ok false)
  )
)

;; Check if campaign is active
(define-read-only (is-campaign-active (campaign-id uint))
  (match (map-get? campaigns campaign-id)
    campaign (ok (and
      (get active campaign)
      (<= stacks-block-height (get ends-at campaign))))
    (ok false)
  )
)

