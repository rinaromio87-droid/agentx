;; AgentX Marketplace - On-Chain AI Agent Trading Platform
;; A decentralized marketplace for trading verified autonomous AI agents
;; Enables secure registration, trading, and verification of AI agents

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INSUFFICIENT-FUNDS (err u103))
(define-constant ERR-UNAUTHORIZED (err u104))
(define-constant ERR-INVALID-PRICE (err u105))
(define-constant ERR-AGENT-NOT-FOR-SALE (err u106))
(define-constant ERR-CANNOT-BUY-OWN-AGENT (err u107))
(define-constant ERR-VERIFICATION-FAILED (err u108))
(define-constant ERR-INVALID-RATING (err u109))
(define-constant ERR-AGENT-SUSPENDED (err u110))

(define-constant PLATFORM-FEE-RATE u250) ;; 2.5% in basis points
(define-constant BASIS-POINTS u10000)
(define-constant MIN-PRICE u1000000) ;; 1 STX minimum price
(define-constant MAX-AGENTS-PER-USER u100)

;; Data Variables
(define-data-var next-agent-id uint u1)
(define-data-var platform-fee-collector principal CONTRACT-OWNER)
(define-data-var verification-fee uint u500000) ;; 0.5 STX for verification
(define-data-var total-agents uint u0)
(define-data-var total-trades uint u0)
(define-data-var total-volume uint u0)

;; Data Maps
(define-map agents
    { agent-id: uint }
    {
        owner: principal,
        name: (string-ascii 64),
        description: (string-ascii 256),
        category: (string-ascii 32),
        price: uint,
        for-sale: bool,
        verified: bool,
        created-at: uint,
        total-sales: uint,
        rating-sum: uint,
        rating-count: uint,
        suspended: bool,
        metadata-uri: (optional (string-ascii 256))
    }
)

(define-map user-agents
    { user: principal }
    { agent-ids: (list 100 uint), agent-count: uint }
)

(define-map agent-ratings
    { agent-id: uint, rater: principal }
    { rating: uint, review: (string-ascii 256), timestamp: uint }
)

(define-map trade-history
    { trade-id: uint }
    {
        agent-id: uint,
        seller: principal,
        buyer: principal,
        price: uint,
        fee: uint,
        timestamp: uint
    }
)

(define-map user-reputation
    { user: principal }
    {
        total-sales: uint,
        total-purchases: uint,
        reputation-score: uint,
        joined-at: uint
    }
)

(define-map verification-requests
    { agent-id: uint }
    {
        requester: principal,
        fee-paid: uint,
        status: (string-ascii 20),
        submitted-at: uint,
        reviewer: (optional principal)
    }
)

;; Private Functions

(define-private (calculate-platform-fee (price uint))
    (/ (* price PLATFORM-FEE-RATE) BASIS-POINTS)
)

(define-private (is-agent-owner (agent-id uint) (user principal))
    (match (map-get? agents { agent-id: agent-id })
        agent-data (is-eq (get owner agent-data) user)
        false
    )
)

(define-private (increment-agent-id)
    (let ((current-id (var-get next-agent-id)))
        (var-set next-agent-id (+ current-id u1))
        current-id
    )
)

(define-private (update-user-reputation (user principal) (is-seller bool) (amount uint))
    (let (
        (current-rep (default-to 
            { total-sales: u0, total-purchases: u0, reputation-score: u0, joined-at: stacks-block-height }
            (map-get? user-reputation { user: user })
        ))
    )
        (map-set user-reputation 
            { user: user }
            (if is-seller
                (merge current-rep { 
                    total-sales: (+ (get total-sales current-rep) u1),
                    reputation-score: (+ (get reputation-score current-rep) u10)
                })
                (merge current-rep { 
                    total-purchases: (+ (get total-purchases current-rep) u1),
                    reputation-score: (+ (get reputation-score current-rep) u5)
                })
            )
        )
    )
)

(define-private (add-agent-to-user (user principal) (agent-id uint))
    (let (
        (user-data (default-to 
            { agent-ids: (list), agent-count: u0 }
            (map-get? user-agents { user: user })
        ))
        (current-ids (get agent-ids user-data))
        (current-count (get agent-count user-data))
    )
        (if (< current-count MAX-AGENTS-PER-USER)
            (map-set user-agents
                { user: user }
                {
                    agent-ids: (unwrap-panic (as-max-len? (append current-ids agent-id) u100)),
                    agent-count: (+ current-count u1)
                }
            )
            false
        )
    )
)

(define-private (validate-rating (rating uint))
    (and (>= rating u1) (<= rating u5))
)

;; Read-only Functions

(define-read-only (get-agent-info (agent-id uint))
    (map-get? agents { agent-id: agent-id })
)

(define-read-only (get-user-agents (user principal))
    (map-get? user-agents { user: user })
)

(define-read-only (get-user-reputation (user principal))
    (map-get? user-reputation { user: user })
)

(define-read-only (get-agent-rating (agent-id uint) (rater principal))
    (map-get? agent-ratings { agent-id: agent-id, rater: rater })
)

(define-read-only (get-verification-request (agent-id uint))
    (map-get? verification-requests { agent-id: agent-id })
)

(define-read-only (get-marketplace-stats)
    {
        total-agents: (var-get total-agents),
        total-trades: (var-get total-trades),
        total-volume: (var-get total-volume),
        verification-fee: (var-get verification-fee)
    }
)

(define-read-only (calculate-agent-rating (agent-id uint))
    (match (map-get? agents { agent-id: agent-id })
        agent-data
            (let (
                (rating-sum (get rating-sum agent-data))
                (rating-count (get rating-count agent-data))
            )
                (if (> rating-count u0)
                    (some (/ rating-sum rating-count))
                    none
                )
            )
        none
    )
)

;; Public Functions

(define-public (register-agent 
    (name (string-ascii 64))
    (description (string-ascii 256))
    (category (string-ascii 32))
    (price uint)
    (metadata-uri (optional (string-ascii 256)))
)
    (let (
        (agent-id (increment-agent-id))
        (user tx-sender)
    )
        (asserts! (>= price MIN-PRICE) ERR-INVALID-PRICE)
        (asserts! (add-agent-to-user user agent-id) ERR-ALREADY-EXISTS)
        
        (map-set agents
            { agent-id: agent-id }
            {
                owner: user,
                name: name,
                description: description,
                category: category,
                price: price,
                for-sale: true,
                verified: false,
                created-at: stacks-block-height,
                total-sales: u0,
                rating-sum: u0,
                rating-count: u0,
                suspended: false,
                metadata-uri: metadata-uri
            }
        )
        
        (var-set total-agents (+ (var-get total-agents) u1))
        (update-user-reputation user true u0)
        (ok agent-id)
    )
)

(define-public (update-agent-price (agent-id uint) (new-price uint))
    (let (
        (agent-data (unwrap! (map-get? agents { agent-id: agent-id }) ERR-NOT-FOUND))
    )
        (asserts! (is-agent-owner agent-id tx-sender) ERR-UNAUTHORIZED)
        (asserts! (>= new-price MIN-PRICE) ERR-INVALID-PRICE)
        (asserts! (not (get suspended agent-data)) ERR-AGENT-SUSPENDED)
        
        (map-set agents
            { agent-id: agent-id }
            (merge agent-data { price: new-price })
        )
        (ok true)
    )
)

(define-public (toggle-for-sale (agent-id uint))
    (let (
        (agent-data (unwrap! (map-get? agents { agent-id: agent-id }) ERR-NOT-FOUND))
    )
        (asserts! (is-agent-owner agent-id tx-sender) ERR-UNAUTHORIZED)
        (asserts! (not (get suspended agent-data)) ERR-AGENT-SUSPENDED)
        
        (map-set agents
            { agent-id: agent-id }
            (merge agent-data { for-sale: (not (get for-sale agent-data)) })
        )
        (ok true)
    )
)

(define-public (purchase-agent (agent-id uint))
    (let (
        (agent-data (unwrap! (map-get? agents { agent-id: agent-id }) ERR-NOT-FOUND))
        (seller (get owner agent-data))
        (price (get price agent-data))
        (platform-fee (calculate-platform-fee price))
        (seller-amount (- price platform-fee))
        (buyer tx-sender)
    )
        (asserts! (get for-sale agent-data) ERR-AGENT-NOT-FOR-SALE)
        (asserts! (not (get suspended agent-data)) ERR-AGENT-SUSPENDED)
        (asserts! (not (is-eq buyer seller)) ERR-CANNOT-BUY-OWN-AGENT)
        
        ;; Transfer payment
        (try! (stx-transfer? seller-amount buyer seller))
        (try! (stx-transfer? platform-fee buyer (var-get platform-fee-collector)))
        
        ;; Update agent ownership
        (map-set agents
            { agent-id: agent-id }
            (merge agent-data {
                owner: buyer,
                for-sale: false,
                total-sales: (+ (get total-sales agent-data) u1)
            })
        )
        
        ;; Update user reputations
        (update-user-reputation seller true seller-amount)
        (update-user-reputation buyer false price)
        
        ;; Record trade
        (var-set total-trades (+ (var-get total-trades) u1))
        (var-set total-volume (+ (var-get total-volume) price))
        
        (add-agent-to-user buyer agent-id)
        (ok true)
    )
)

(define-public (rate-agent 
    (agent-id uint) 
    (rating uint) 
    (review (string-ascii 256))
)
    (let (
        (agent-data (unwrap! (map-get? agents { agent-id: agent-id }) ERR-NOT-FOUND))
        (rater tx-sender)
    )
        (asserts! (validate-rating rating) ERR-INVALID-RATING)
        (asserts! (not (is-agent-owner agent-id rater)) ERR-UNAUTHORIZED)
        
        ;; Store the rating
        (map-set agent-ratings
            { agent-id: agent-id, rater: rater }
            { rating: rating, review: review, timestamp: stacks-block-height }
        )
        
        ;; Update agent rating totals
        (map-set agents
            { agent-id: agent-id }
            (merge agent-data {
                rating-sum: (+ (get rating-sum agent-data) rating),
                rating-count: (+ (get rating-count agent-data) u1)
            })
        )
        
        (ok true)
    )
)

(define-public (request-verification (agent-id uint))
    (let (
        (agent-data (unwrap! (map-get? agents { agent-id: agent-id }) ERR-NOT-FOUND))
        (verification-cost (var-get verification-fee))
    )
        (asserts! (is-agent-owner agent-id tx-sender) ERR-UNAUTHORIZED)
        (asserts! (not (get verified agent-data)) ERR-ALREADY-EXISTS)
        
        ;; Pay verification fee
        (try! (stx-transfer? verification-cost tx-sender (var-get platform-fee-collector)))
        
        ;; Create verification request
        (map-set verification-requests
            { agent-id: agent-id }
            {
                requester: tx-sender,
                fee-paid: verification-cost,
                status: "pending",
                submitted-at: stacks-block-height,
                reviewer: none
            }
        )
        
        (ok true)
    )
)

;; Admin Functions

(define-public (verify-agent (agent-id uint) (approved bool))
    (let (
        (agent-data (unwrap! (map-get? agents { agent-id: agent-id }) ERR-NOT-FOUND))
        (verification-request (unwrap! (map-get? verification-requests { agent-id: agent-id }) ERR-NOT-FOUND))
    )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        
        (if approved
            (map-set agents
                { agent-id: agent-id }
                (merge agent-data { verified: true })
            )
            true
        )
        
        ;; Update verification request status
        (map-set verification-requests
            { agent-id: agent-id }
            (merge verification-request {
                status: (if approved "approved" "rejected"),
                reviewer: (some tx-sender)
            })
        )
        
        (ok approved)
    )
)

(define-public (suspend-agent (agent-id uint) (suspended bool))
    (let (
        (agent-data (unwrap! (map-get? agents { agent-id: agent-id }) ERR-NOT-FOUND))
    )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        
        (map-set agents
            { agent-id: agent-id }
            (merge agent-data { suspended: suspended, for-sale: false })
        )
        
        (ok true)
    )
)

(define-public (update-verification-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (var-set verification-fee new-fee)
        (ok true)
    )
)

(define-public (update-fee-collector (new-collector principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (var-set platform-fee-collector new-collector)
        (ok true)
    )
)

