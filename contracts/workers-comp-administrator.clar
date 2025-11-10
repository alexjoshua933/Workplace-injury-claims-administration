;; Workers Compensation Administrator Contract
;; Manages workplace injury claims, medical treatment authorization, and benefit calculations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-claim-closed (err u106))

;; Claim status codes
(define-constant status-pending u1)
(define-constant status-investigating u2)
(define-constant status-approved u3)
(define-constant status-denied u4)
(define-constant status-closed u5)

;; Data Variables
(define-data-var claim-nonce uint u0)
(define-data-var treatment-nonce uint u0)
(define-data-var payment-nonce uint u0)

;; Data Maps
(define-map claims
    uint
    {
        employee: principal,
        employer: principal,
        injury-date: uint,
        injury-location: (string-ascii 100),
        injury-description: (string-ascii 500),
        body-parts: (string-ascii 200),
        severity-level: uint,
        status: uint,
        submitted-at: uint,
        updated-at: uint,
        closed-at: (optional uint),
        total-paid: uint
    }
)

(define-map claim-administrators
    uint
    principal
)

(define-map treatment-authorizations
    uint
    {
        claim-id: uint,
        provider-name: (string-ascii 100),
        provider-id: (string-ascii 50),
        service-type: (string-ascii 100),
        authorized-date: uint,
        cost-limit: uint,
        actual-cost: uint,
        treatment-status: uint,
        notes: (string-ascii 500)
    }
)

(define-map disability-benefits
    uint
    {
        claim-id: uint,
        benefit-type: (string-ascii 50),
        weekly-wage: uint,
        disability-rating: uint,
        weekly-benefit: uint,
        total-weeks: uint,
        total-benefit: uint,
        calculated-at: uint
    }
)

(define-map claim-payments
    uint
    {
        claim-id: uint,
        payment-type: (string-ascii 50),
        amount: uint,
        payment-date: uint,
        recipient: principal,
        reference: (string-ascii 100)
    }
)

(define-map work-status
    uint
    {
        claim-id: uint,
        restrictions: (string-ascii 300),
        modified-duty: (string-ascii 300),
        return-date: (optional uint),
        full-duty-date: (optional uint),
        status: (string-ascii 50),
        updated-at: uint
    }
)

(define-map authorized-admins
    principal
    bool
)

;; Authorization functions
(define-public (add-administrator (admin principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-admins admin true))
    )
)

(define-public (remove-administrator (admin principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete authorized-admins admin))
    )
)

(define-read-only (is-administrator (admin principal))
    (default-to false (map-get? authorized-admins admin))
)

;; Claim management functions
(define-public (submit-claim 
    (employer principal)
    (injury-date uint)
    (injury-location (string-ascii 100))
    (injury-description (string-ascii 500))
    (body-parts (string-ascii 200))
    (severity-level uint))
    (let
        (
            (claim-id (+ (var-get claim-nonce) u1))
        )
        (asserts! (<= severity-level u5) err-invalid-status)
        (map-set claims claim-id {
            employee: tx-sender,
            employer: employer,
            injury-date: injury-date,
            injury-location: injury-location,
            injury-description: injury-description,
            body-parts: body-parts,
            severity-level: severity-level,
            status: status-pending,
            submitted-at: block-height,
            updated-at: block-height,
            closed-at: none,
            total-paid: u0
        })
        (var-set claim-nonce claim-id)
        (ok claim-id)
    )
)

(define-public (update-claim-status (claim-id uint) (new-status uint))
    (let
        (
            (claim (unwrap! (map-get? claims claim-id) err-not-found))
        )
        (asserts! (or (is-administrator tx-sender) (is-eq tx-sender contract-owner)) err-unauthorized)
        (asserts! (<= new-status u5) err-invalid-status)
        (asserts! (not (is-eq (get status claim) status-closed)) err-claim-closed)
        (ok (map-set claims claim-id
            (merge claim {
                status: new-status,
                updated-at: block-height,
                closed-at: (if (is-eq new-status status-closed) (some block-height) none)
            })
        ))
    )
)

(define-public (assign-claim-administrator (claim-id uint) (admin principal))
    (begin
        (asserts! (or (is-administrator tx-sender) (is-eq tx-sender contract-owner)) err-unauthorized)
        (asserts! (is-some (map-get? claims claim-id)) err-not-found)
        (ok (map-set claim-administrators claim-id admin))
    )
)

;; Treatment authorization functions
(define-public (authorize-treatment
    (claim-id uint)
    (provider-name (string-ascii 100))
    (provider-id (string-ascii 50))
    (service-type (string-ascii 100))
    (cost-limit uint)
    (notes (string-ascii 500)))
    (let
        (
            (auth-id (+ (var-get treatment-nonce) u1))
            (claim (unwrap! (map-get? claims claim-id) err-not-found))
        )
        (asserts! (or (is-administrator tx-sender) (is-eq tx-sender contract-owner)) err-unauthorized)
        (asserts! (not (is-eq (get status claim) status-closed)) err-claim-closed)
        (asserts! (> cost-limit u0) err-invalid-amount)
        (map-set treatment-authorizations auth-id {
            claim-id: claim-id,
            provider-name: provider-name,
            provider-id: provider-id,
            service-type: service-type,
            authorized-date: block-height,
            cost-limit: cost-limit,
            actual-cost: u0,
            treatment-status: status-pending,
            notes: notes
        })
        (var-set treatment-nonce auth-id)
        (ok auth-id)
    )
)

(define-public (update-treatment-cost (auth-id uint) (actual-cost uint))
    (let
        (
            (auth (unwrap! (map-get? treatment-authorizations auth-id) err-not-found))
        )
        (asserts! (or (is-administrator tx-sender) (is-eq tx-sender contract-owner)) err-unauthorized)
        (asserts! (<= actual-cost (get cost-limit auth)) err-invalid-amount)
        (ok (map-set treatment-authorizations auth-id
            (merge auth {
                actual-cost: actual-cost,
                treatment-status: status-approved
            })
        ))
    )
)

;; Benefit calculation functions
(define-public (calculate-temp-disability
    (claim-id uint)
    (weekly-wage uint)
    (disability-rating uint)
    (total-weeks uint))
    (let
        (
            (claim (unwrap! (map-get? claims claim-id) err-not-found))
            (weekly-benefit (/ (* weekly-wage disability-rating) u100))
            (total-benefit (* weekly-benefit total-weeks))
        )
        (asserts! (or (is-administrator tx-sender) (is-eq tx-sender contract-owner)) err-unauthorized)
        (asserts! (not (is-eq (get status claim) status-closed)) err-claim-closed)
        (map-set disability-benefits claim-id {
            claim-id: claim-id,
            benefit-type: "temporary-disability",
            weekly-wage: weekly-wage,
            disability-rating: disability-rating,
            weekly-benefit: weekly-benefit,
            total-weeks: total-weeks,
            total-benefit: total-benefit,
            calculated-at: block-height
        })
        (ok total-benefit)
    )
)

(define-public (calculate-perm-disability
    (claim-id uint)
    (weekly-wage uint)
    (disability-rating uint))
    (let
        (
            (claim (unwrap! (map-get? claims claim-id) err-not-found))
            (weeks-factor (* disability-rating u4))
            (weekly-benefit (/ (* weekly-wage u66) u100))
            (total-benefit (* weekly-benefit weeks-factor))
        )
        (asserts! (or (is-administrator tx-sender) (is-eq tx-sender contract-owner)) err-unauthorized)
        (asserts! (not (is-eq (get status claim) status-closed)) err-claim-closed)
        (map-set disability-benefits claim-id {
            claim-id: claim-id,
            benefit-type: "permanent-disability",
            weekly-wage: weekly-wage,
            disability-rating: disability-rating,
            weekly-benefit: weekly-benefit,
            total-weeks: weeks-factor,
            total-benefit: total-benefit,
            calculated-at: block-height
        })
        (ok total-benefit)
    )
)

(define-public (record-payment
    (claim-id uint)
    (payment-type (string-ascii 50))
    (amount uint)
    (recipient principal)
    (reference (string-ascii 100)))
    (let
        (
            (payment-id (+ (var-get payment-nonce) u1))
            (claim (unwrap! (map-get? claims claim-id) err-not-found))
            (new-total (+ (get total-paid claim) amount))
        )
        (asserts! (or (is-administrator tx-sender) (is-eq tx-sender contract-owner)) err-unauthorized)
        (asserts! (> amount u0) err-invalid-amount)
        (map-set claim-payments payment-id {
            claim-id: claim-id,
            payment-type: payment-type,
            amount: amount,
            payment-date: block-height,
            recipient: recipient,
            reference: reference
        })
        (map-set claims claim-id (merge claim { total-paid: new-total }))
        (var-set payment-nonce payment-id)
        (ok payment-id)
    )
)

;; Work status functions
(define-public (document-work-restrictions
    (claim-id uint)
    (restrictions (string-ascii 300))
    (modified-duty (string-ascii 300)))
    (let
        (
            (claim (unwrap! (map-get? claims claim-id) err-not-found))
        )
        (asserts! (or (is-administrator tx-sender) (is-eq tx-sender contract-owner)) err-unauthorized)
        (map-set work-status claim-id {
            claim-id: claim-id,
            restrictions: restrictions,
            modified-duty: modified-duty,
            return-date: none,
            full-duty-date: none,
            status: "restricted",
            updated-at: block-height
        })
        (ok true)
    )
)

(define-public (update-return-to-work
    (claim-id uint)
    (return-date uint)
    (full-duty-date (optional uint)))
    (let
        (
            (work-info (unwrap! (map-get? work-status claim-id) err-not-found))
        )
        (asserts! (or (is-administrator tx-sender) (is-eq tx-sender contract-owner)) err-unauthorized)
        (ok (map-set work-status claim-id
            (merge work-info {
                return-date: (some return-date),
                full-duty-date: full-duty-date,
                status: "returned",
                updated-at: block-height
            })
        ))
    )
)

;; Read-only functions
(define-read-only (get-claim (claim-id uint))
    (map-get? claims claim-id)
)

(define-read-only (get-claim-administrator (claim-id uint))
    (map-get? claim-administrators claim-id)
)

(define-read-only (get-treatment-authorization (auth-id uint))
    (map-get? treatment-authorizations auth-id)
)

(define-read-only (get-disability-benefits (claim-id uint))
    (map-get? disability-benefits claim-id)
)

(define-read-only (get-claim-payment (payment-id uint))
    (map-get? claim-payments payment-id)
)

(define-read-only (get-work-status (claim-id uint))
    (map-get? work-status claim-id)
)

(define-read-only (get-claim-nonce)
    (var-get claim-nonce)
)

(define-read-only (get-treatment-nonce)
    (var-get treatment-nonce)
)

(define-read-only (get-payment-nonce)
    (var-get payment-nonce)
)

