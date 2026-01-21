;; title: AutomationIndex
;; version: 1.0.0
;; summary: Mechanized labor protocol for tracking autonomous machine proliferation
;; description: A derivative minting protocol tracking autonomous machine proliferation,
;;              algorithmic workforce integration, and human-robot collaboration infrastructure maturity.

;; ============================================
;; CONSTANTS
;; ============================================

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-PARAMS (err u101))
(define-constant ERR-MACHINE-EXISTS (err u102))
(define-constant ERR-MACHINE-NOT-FOUND (err u103))
(define-constant ERR-DERIVATIVE-EXISTS (err u104))
(define-constant ERR-DERIVATIVE-NOT-FOUND (err u105))
(define-constant ERR-COLLABORATION-EXISTS (err u106))
(define-constant ERR-COLLABORATION-NOT-FOUND (err u107))
(define-constant ERR-INVALID-STATUS (err u108))
(define-constant ERR-INSUFFICIENT-MATURITY (err u109))

;; Machine status constants
(define-constant STATUS-INACTIVE u0)
(define-constant STATUS-ACTIVE u1)
(define-constant STATUS-DEPRECATED u2)

;; Collaboration tiers
(define-constant TIER-BASIC u1)
(define-constant TIER-ADVANCED u2)
(define-constant TIER-EXPERT u3)

;; Maturity thresholds
(define-constant MATURITY-THRESHOLD-BASIC u100)
(define-constant MATURITY-THRESHOLD-ADVANCED u500)
(define-constant MATURITY-THRESHOLD-EXPERT u1000)

;; ============================================
;; DATA VARIABLES
;; ============================================

;; Global counters
(define-data-var machine-counter uint u0)
(define-data-var derivative-counter uint u0)
(define-data-var collaboration-counter uint u0)

;; Protocol statistics
(define-data-var total-workforce-integration uint u0)
(define-data-var total-maturity-score uint u0)

;; Protocol paused state
(define-data-var protocol-paused bool false)

;; ============================================
;; DATA MAPS
;; ============================================

;; Machine registry - tracks autonomous machines
(define-map machines
    { machine-id: uint }
    {
        owner: principal,
        name: (string-ascii 64),
        machine-type: (string-ascii 32),
        status: uint,
        automation-level: uint,
        created-at: uint,
        last-updated: uint
    }
)

;; Derivatives - tokens tracking machine proliferation
(define-map derivatives
    { derivative-id: uint }
    {
        machine-id: uint,
        holder: principal,
        value: uint,
        proliferation-index: uint,
        minted-at: uint
    }
)

;; Human-Robot Collaboration records
(define-map collaborations
    { collaboration-id: uint }
    {
        machine-id: uint,
        human-participant: principal,
        collaboration-tier: uint,
        efficiency-score: uint,
        maturity-level: uint,
        started-at: uint,
        active: bool
    }
)

;; Machine ownership tracking
(define-map machine-owner-count
    { owner: principal }
    { count: uint }
)

;; Derivative holdings per user
(define-map derivative-holdings
    { holder: principal }
    { total-value: uint, count: uint }
)

;; Workforce integration scores per principal
(define-map workforce-integration
    { participant: principal }
    { integration-score: uint, collaborations-count: uint }
)

;; ============================================
;; PRIVATE FUNCTIONS
;; ============================================

;; Check if caller is contract owner
(define-private (is-contract-owner)
    (is-eq tx-sender CONTRACT-OWNER)
)

;; Validate machine status
(define-private (is-valid-status (status uint))
    (or (is-eq status STATUS-INACTIVE)
        (or (is-eq status STATUS-ACTIVE)
            (is-eq status STATUS-DEPRECATED)))
)

;; Validate collaboration tier
(define-private (is-valid-tier (tier uint))
    (or (is-eq tier TIER-BASIC)
        (or (is-eq tier TIER-ADVANCED)
            (is-eq tier TIER-EXPERT)))
)

;; Calculate maturity tier based on score
(define-private (calculate-maturity-tier (score uint))
    (if (>= score MATURITY-THRESHOLD-EXPERT)
        TIER-EXPERT
        (if (>= score MATURITY-THRESHOLD-ADVANCED)
            TIER-ADVANCED
            TIER-BASIC))
)

;; ============================================
;; PUBLIC FUNCTIONS
;; ============================================

;; Register a new autonomous machine
(define-public (register-machine
    (name (string-ascii 64))
    (machine-type (string-ascii 32))
    (automation-level uint))
    (let
        (
            (new-id (+ (var-get machine-counter) u1))
            (current-count (default-to { count: u0 } (map-get? machine-owner-count { owner: tx-sender })))
        )
        ;; Validate automation level (1-100)
        (asserts! (and (>= automation-level u1) (<= automation-level u100)) ERR-INVALID-PARAMS)
        (asserts! (not (var-get protocol-paused)) ERR-NOT-AUTHORIZED)

        ;; Insert machine record
        (map-set machines
            { machine-id: new-id }
            {
                owner: tx-sender,
                name: name,
                machine-type: machine-type,
                status: STATUS-ACTIVE,
                automation-level: automation-level,
                created-at: stacks-block-height,
                last-updated: stacks-block-height
            }
        )

        ;; Update owner count
        (map-set machine-owner-count
            { owner: tx-sender }
            { count: (+ (get count current-count) u1) }
        )

        ;; Increment counter
        (var-set machine-counter new-id)

        (ok new-id)
    )
)

;; Update machine status
(define-public (update-machine-status (machine-id uint) (new-status uint))
    (let
        (
            (machine (unwrap! (map-get? machines { machine-id: machine-id }) ERR-MACHINE-NOT-FOUND))
        )
        ;; Only owner can update
        (asserts! (is-eq (get owner machine) tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (is-valid-status new-status) ERR-INVALID-STATUS)

        ;; Update machine
        (map-set machines
            { machine-id: machine-id }
            (merge machine {
                status: new-status,
                last-updated: stacks-block-height
            })
        )

        (ok true)
    )
)

;; Mint a derivative token tracking machine proliferation
(define-public (mint-derivative (machine-id uint) (value uint))
    (let
        (
            (machine (unwrap! (map-get? machines { machine-id: machine-id }) ERR-MACHINE-NOT-FOUND))
            (new-derivative-id (+ (var-get derivative-counter) u1))
            (current-holdings (default-to { total-value: u0, count: u0 }
                (map-get? derivative-holdings { holder: tx-sender })))
            (proliferation-index (calculate-proliferation-index machine-id))
        )
        ;; Machine must be active
        (asserts! (is-eq (get status machine) STATUS-ACTIVE) ERR-INVALID-STATUS)
        (asserts! (> value u0) ERR-INVALID-PARAMS)
        (asserts! (not (var-get protocol-paused)) ERR-NOT-AUTHORIZED)

        ;; Create derivative
        (map-set derivatives
            { derivative-id: new-derivative-id }
            {
                machine-id: machine-id,
                holder: tx-sender,
                value: value,
                proliferation-index: proliferation-index,
                minted-at: stacks-block-height
            }
        )

        ;; Update holder stats
        (map-set derivative-holdings
            { holder: tx-sender }
            {
                total-value: (+ (get total-value current-holdings) value),
                count: (+ (get count current-holdings) u1)
            }
        )

        ;; Increment counter
        (var-set derivative-counter new-derivative-id)

        (ok new-derivative-id)
    )
)

;; Transfer derivative to another user
(define-public (transfer-derivative (derivative-id uint) (recipient principal))
    (let
        (
            (derivative (unwrap! (map-get? derivatives { derivative-id: derivative-id }) ERR-DERIVATIVE-NOT-FOUND))
            (sender-holdings (default-to { total-value: u0, count: u0 }
                (map-get? derivative-holdings { holder: tx-sender })))
            (recipient-holdings (default-to { total-value: u0, count: u0 }
                (map-get? derivative-holdings { holder: recipient })))
            (derivative-value (get value derivative))
        )
        ;; Only holder can transfer
        (asserts! (is-eq (get holder derivative) tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (not (is-eq tx-sender recipient)) ERR-INVALID-PARAMS)

        ;; Update derivative holder
        (map-set derivatives
            { derivative-id: derivative-id }
            (merge derivative { holder: recipient })
        )

        ;; Update sender holdings
        (map-set derivative-holdings
            { holder: tx-sender }
            {
                total-value: (- (get total-value sender-holdings) derivative-value),
                count: (- (get count sender-holdings) u1)
            }
        )

        ;; Update recipient holdings
        (map-set derivative-holdings
            { holder: recipient }
            {
                total-value: (+ (get total-value recipient-holdings) derivative-value),
                count: (+ (get count recipient-holdings) u1)
            }
        )

        (ok true)
    )
)

;; Start a human-robot collaboration
(define-public (start-collaboration (machine-id uint) (collaboration-tier uint))
    (let
        (
            (machine (unwrap! (map-get? machines { machine-id: machine-id }) ERR-MACHINE-NOT-FOUND))
            (new-collaboration-id (+ (var-get collaboration-counter) u1))
            (current-integration (default-to { integration-score: u0, collaborations-count: u0 }
                (map-get? workforce-integration { participant: tx-sender })))
        )
        ;; Validate inputs
        (asserts! (is-eq (get status machine) STATUS-ACTIVE) ERR-INVALID-STATUS)
        (asserts! (is-valid-tier collaboration-tier) ERR-INVALID-PARAMS)
        (asserts! (not (var-get protocol-paused)) ERR-NOT-AUTHORIZED)

        ;; Create collaboration record
        (map-set collaborations
            { collaboration-id: new-collaboration-id }
            {
                machine-id: machine-id,
                human-participant: tx-sender,
                collaboration-tier: collaboration-tier,
                efficiency-score: u0,
                maturity-level: u0,
                started-at: stacks-block-height,
                active: true
            }
        )

        ;; Update workforce integration
        (map-set workforce-integration
            { participant: tx-sender }
            {
                integration-score: (get integration-score current-integration),
                collaborations-count: (+ (get collaborations-count current-integration) u1)
            }
        )

        ;; Update global stats
        (var-set collaboration-counter new-collaboration-id)
        (var-set total-workforce-integration (+ (var-get total-workforce-integration) u1))

        (ok new-collaboration-id)
    )
)

;; Update collaboration efficiency and maturity
(define-public (update-collaboration-metrics
    (collaboration-id uint)
    (efficiency-score uint)
    (maturity-points uint))
    (let
        (
            (collab (unwrap! (map-get? collaborations { collaboration-id: collaboration-id }) ERR-COLLABORATION-NOT-FOUND))
            (current-integration (default-to { integration-score: u0, collaborations-count: u0 }
                (map-get? workforce-integration { participant: (get human-participant collab) })))
            (new-maturity (+ (get maturity-level collab) maturity-points))
        )
        ;; Only participant can update
        (asserts! (is-eq (get human-participant collab) tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (get active collab) ERR-INVALID-STATUS)
        (asserts! (<= efficiency-score u100) ERR-INVALID-PARAMS)

        ;; Update collaboration
        (map-set collaborations
            { collaboration-id: collaboration-id }
            (merge collab {
                efficiency-score: efficiency-score,
                maturity-level: new-maturity
            })
        )

        ;; Update integration score
        (map-set workforce-integration
            { participant: tx-sender }
            {
                integration-score: (+ (get integration-score current-integration) maturity-points),
                collaborations-count: (get collaborations-count current-integration)
            }
        )

        ;; Update global maturity
        (var-set total-maturity-score (+ (var-get total-maturity-score) maturity-points))

        (ok true)
    )
)

;; End a collaboration
(define-public (end-collaboration (collaboration-id uint))
    (let
        (
            (collab (unwrap! (map-get? collaborations { collaboration-id: collaboration-id }) ERR-COLLABORATION-NOT-FOUND))
        )
        ;; Only participant can end
        (asserts! (is-eq (get human-participant collab) tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (get active collab) ERR-INVALID-STATUS)

        ;; Update collaboration to inactive
        (map-set collaborations
            { collaboration-id: collaboration-id }
            (merge collab { active: false })
        )

        (ok true)
    )
)

;; Admin function: Pause protocol
(define-public (pause-protocol)
    (begin
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (var-set protocol-paused true)
        (ok true)
    )
)

;; Admin function: Unpause protocol
(define-public (unpause-protocol)
    (begin
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (var-set protocol-paused false)
        (ok true)
    )
)

;; ============================================
;; READ-ONLY FUNCTIONS
;; ============================================

;; Get machine details
(define-read-only (get-machine (machine-id uint))
    (map-get? machines { machine-id: machine-id })
)

;; Get derivative details
(define-read-only (get-derivative (derivative-id uint))
    (map-get? derivatives { derivative-id: derivative-id })
)

;; Get collaboration details
(define-read-only (get-collaboration (collaboration-id uint))
    (map-get? collaborations { collaboration-id: collaboration-id })
)

;; Get machine count for owner
(define-read-only (get-owner-machine-count (owner principal))
    (default-to { count: u0 } (map-get? machine-owner-count { owner: owner }))
)

;; Get derivative holdings for holder
(define-read-only (get-holder-derivatives (holder principal))
    (default-to { total-value: u0, count: u0 } (map-get? derivative-holdings { holder: holder }))
)

;; Get workforce integration stats for participant
(define-read-only (get-workforce-integration-stats (participant principal))
    (default-to { integration-score: u0, collaborations-count: u0 }
        (map-get? workforce-integration { participant: participant }))
)

;; Get protocol statistics
(define-read-only (get-protocol-stats)
    {
        total-machines: (var-get machine-counter),
        total-derivatives: (var-get derivative-counter),
        total-collaborations: (var-get collaboration-counter),
        total-workforce-integration: (var-get total-workforce-integration),
        total-maturity-score: (var-get total-maturity-score),
        is-paused: (var-get protocol-paused)
    }
)

;; Calculate proliferation index for a machine
(define-read-only (calculate-proliferation-index (machine-id uint))
    (let
        (
            (machine (map-get? machines { machine-id: machine-id }))
        )
        (match machine
            machine-data
            (let
                (
                    (automation-level (get automation-level machine-data))
                    (age (- stacks-block-height (get created-at machine-data)))
                )
                ;; Proliferation index = automation level * sqrt(age) approximation
                (+ (* automation-level u10) (/ age u100))
            )
            u0
        )
    )
)

;; Get collaboration maturity tier
(define-read-only (get-collaboration-maturity-tier (collaboration-id uint))
    (let
        (
            (collab (map-get? collaborations { collaboration-id: collaboration-id }))
        )
        (match collab
            collab-data
            (calculate-maturity-tier (get maturity-level collab-data))
            u0
        )
    )
)

;; Check if protocol is paused
(define-read-only (is-protocol-paused)
    (var-get protocol-paused)
)

;; Get contract owner
(define-read-only (get-contract-owner)
    CONTRACT-OWNER
)
