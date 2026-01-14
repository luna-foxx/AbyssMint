;; title: AbyssMint
;; version: 1.0.0
;; summary: Deep ocean exploration protocol providing synthetic exposure to marine research technology
;; description: AbyssMint enables users to mint synthetic tokens representing exposure to subsea
;;              infrastructure, ocean development projects, and marine research technology initiatives.

;; =====================
;; TRAITS
;; =====================

;; =====================
;; TOKEN DEFINITIONS
;; =====================

;; Fungible token for ocean exploration shares
(define-fungible-token abyss-token)

;; Non-fungible token for research expedition certificates
(define-non-fungible-token expedition-certificate uint)

;; =====================
;; CONSTANTS
;; =====================

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INSUFFICIENT-BALANCE (err u101))
(define-constant ERR-INVALID-AMOUNT (err u102))
(define-constant ERR-EXPEDITION-NOT-FOUND (err u103))
(define-constant ERR-EXPEDITION-ALREADY-EXISTS (err u104))
(define-constant ERR-EXPEDITION-CLOSED (err u105))
(define-constant ERR-MINT-FAILED (err u106))
(define-constant ERR-TRANSFER-FAILED (err u107))
(define-constant ERR-INVALID-DEPTH (err u108))
(define-constant ERR-CERTIFICATE-NOT-FOUND (err u109))

;; Protocol constants
(define-constant TOKENS-PER-STX u1000) ;; Exchange rate: 1000 ABYSS per STX
(define-constant MIN-CONTRIBUTION u1000000) ;; Minimum 1 STX (in micro-STX)
(define-constant MAX-DEPTH u11000) ;; Maximum depth in meters (Mariana Trench ~11km)

;; =====================
;; DATA VARIABLES
;; =====================

;; Total expeditions created
(define-data-var expedition-counter uint u0)

;; Total certificates issued
(define-data-var certificate-counter uint u0)

;; Protocol treasury balance
(define-data-var treasury-balance uint u0)

;; Protocol active status
(define-data-var protocol-active bool true)

;; Total research funding collected
(define-data-var total-funding uint u0)

;; =====================
;; DATA MAPS
;; =====================

;; Expedition details
(define-map expeditions
    uint
    {
        name: (string-ascii 64),
        target-depth: uint,
        funding-goal: uint,
        current-funding: uint,
        start-block: uint,
        end-block: uint,
        is-active: bool,
        research-type: (string-ascii 32)
    }
)

;; User contributions to expeditions
(define-map user-contributions
    { user: principal, expedition-id: uint }
    uint
)

;; Certificate metadata
(define-map certificate-data
    uint
    {
        expedition-id: uint,
        owner: principal,
        contribution-amount: uint,
        depth-reached: uint,
        issue-block: uint
    }
)

;; User total contribution history
(define-map user-stats
    principal
    {
        total-contributed: uint,
        expeditions-joined: uint,
        certificates-earned: uint
    }
)

;; =====================
;; PRIVATE FUNCTIONS
;; =====================

;; Check if caller is contract owner
(define-private (is-owner)
    (is-eq tx-sender CONTRACT-OWNER)
)

;; Update user statistics
(define-private (update-user-stats (user principal) (amount uint) (new-expedition bool) (new-cert bool))
    (let
        (
            (current-stats (default-to
                { total-contributed: u0, expeditions-joined: u0, certificates-earned: u0 }
                (map-get? user-stats user)
            ))
        )
        (map-set user-stats user
            {
                total-contributed: (+ (get total-contributed current-stats) amount),
                expeditions-joined: (+ (get expeditions-joined current-stats) (if new-expedition u1 u0)),
                certificates-earned: (+ (get certificates-earned current-stats) (if new-cert u1 u0))
            }
        )
    )
)

;; =====================
;; PUBLIC FUNCTIONS
;; =====================

;; Mint ABYSS tokens by contributing STX
(define-public (mint-abyss (stx-amount uint))
    (let
        (
            (tokens-to-mint (* stx-amount TOKENS-PER-STX))
        )
        (asserts! (var-get protocol-active) ERR-NOT-AUTHORIZED)
        (asserts! (>= stx-amount MIN-CONTRIBUTION) ERR-INVALID-AMOUNT)

        ;; Transfer STX to contract
        (try! (stx-transfer? stx-amount tx-sender (as-contract tx-sender)))

        ;; Update treasury
        (var-set treasury-balance (+ (var-get treasury-balance) stx-amount))

        ;; Mint ABYSS tokens to user
        (try! (ft-mint? abyss-token tokens-to-mint tx-sender))

        (ok tokens-to-mint)
    )
)

;; Create a new research expedition
(define-public (create-expedition
    (name (string-ascii 64))
    (target-depth uint)
    (funding-goal uint)
    (duration-blocks uint)
    (research-type (string-ascii 32))
)
    (let
        (
            (expedition-id (+ (var-get expedition-counter) u1))
        )
        (asserts! (is-owner) ERR-NOT-AUTHORIZED)
        (asserts! (<= target-depth MAX-DEPTH) ERR-INVALID-DEPTH)
        (asserts! (> funding-goal u0) ERR-INVALID-AMOUNT)

        (map-set expeditions expedition-id
            {
                name: name,
                target-depth: target-depth,
                funding-goal: funding-goal,
                current-funding: u0,
                start-block: stacks-block-height,
                end-block: (+ stacks-block-height duration-blocks),
                is-active: true,
                research-type: research-type
            }
        )

        (var-set expedition-counter expedition-id)
        (ok expedition-id)
    )
)

;; Fund an expedition with ABYSS tokens
(define-public (fund-expedition (expedition-id uint) (amount uint))
    (let
        (
            (expedition (unwrap! (map-get? expeditions expedition-id) ERR-EXPEDITION-NOT-FOUND))
            (current-contribution (default-to u0
                (map-get? user-contributions { user: tx-sender, expedition-id: expedition-id })
            ))
            (is-first-contribution (is-eq current-contribution u0))
        )
        (asserts! (var-get protocol-active) ERR-NOT-AUTHORIZED)
        (asserts! (get is-active expedition) ERR-EXPEDITION-CLOSED)
        (asserts! (<= stacks-block-height (get end-block expedition)) ERR-EXPEDITION-CLOSED)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)

        ;; Burn ABYSS tokens as funding
        (try! (ft-burn? abyss-token amount tx-sender))

        ;; Update expedition funding
        (map-set expeditions expedition-id
            (merge expedition { current-funding: (+ (get current-funding expedition) amount) })
        )

        ;; Update user contribution
        (map-set user-contributions
            { user: tx-sender, expedition-id: expedition-id }
            (+ current-contribution amount)
        )

        ;; Update total funding
        (var-set total-funding (+ (var-get total-funding) amount))

        ;; Update user stats
        (update-user-stats tx-sender amount is-first-contribution false)

        (ok true)
    )
)

;; Claim expedition certificate (NFT) after contributing
(define-public (claim-certificate (expedition-id uint))
    (let
        (
            (expedition (unwrap! (map-get? expeditions expedition-id) ERR-EXPEDITION-NOT-FOUND))
            (contribution (default-to u0
                (map-get? user-contributions { user: tx-sender, expedition-id: expedition-id })
            ))
            (cert-id (+ (var-get certificate-counter) u1))
        )
        (asserts! (> contribution u0) ERR-INSUFFICIENT-BALANCE)

        ;; Mint certificate NFT
        (try! (nft-mint? expedition-certificate cert-id tx-sender))

        ;; Store certificate metadata
        (map-set certificate-data cert-id
            {
                expedition-id: expedition-id,
                owner: tx-sender,
                contribution-amount: contribution,
                depth-reached: (get target-depth expedition),
                issue-block: stacks-block-height
            }
        )

        ;; Update counter
        (var-set certificate-counter cert-id)

        ;; Update user stats
        (update-user-stats tx-sender u0 false true)

        (ok cert-id)
    )
)

;; Transfer ABYSS tokens
(define-public (transfer-abyss (amount uint) (recipient principal))
    (begin
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (try! (ft-transfer? abyss-token amount tx-sender recipient))
        (ok true)
    )
)

;; Close an expedition
(define-public (close-expedition (expedition-id uint))
    (let
        (
            (expedition (unwrap! (map-get? expeditions expedition-id) ERR-EXPEDITION-NOT-FOUND))
        )
        (asserts! (is-owner) ERR-NOT-AUTHORIZED)

        (map-set expeditions expedition-id
            (merge expedition { is-active: false })
        )

        (ok true)
    )
)

;; Toggle protocol active status (emergency stop)
(define-public (toggle-protocol-status)
    (begin
        (asserts! (is-owner) ERR-NOT-AUTHORIZED)
        (var-set protocol-active (not (var-get protocol-active)))
        (ok (var-get protocol-active))
    )
)

;; Withdraw from treasury (owner only)
(define-public (withdraw-treasury (amount uint) (recipient principal))
    (begin
        (asserts! (is-owner) ERR-NOT-AUTHORIZED)
        (asserts! (<= amount (var-get treasury-balance)) ERR-INSUFFICIENT-BALANCE)

        (try! (as-contract (stx-transfer? amount tx-sender recipient)))
        (var-set treasury-balance (- (var-get treasury-balance) amount))

        (ok amount)
    )
)

;; =====================
;; READ ONLY FUNCTIONS
;; =====================

;; Get ABYSS token balance
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance abyss-token account))
)

;; Get total ABYSS token supply
(define-read-only (get-total-supply)
    (ok (ft-get-supply abyss-token))
)

;; Get expedition details
(define-read-only (get-expedition (expedition-id uint))
    (map-get? expeditions expedition-id)
)

;; Get user contribution to expedition
(define-read-only (get-user-contribution (user principal) (expedition-id uint))
    (default-to u0 (map-get? user-contributions { user: user, expedition-id: expedition-id }))
)

;; Get certificate data
(define-read-only (get-certificate (cert-id uint))
    (map-get? certificate-data cert-id)
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
    (default-to
        { total-contributed: u0, expeditions-joined: u0, certificates-earned: u0 }
        (map-get? user-stats user)
    )
)

;; Get protocol statistics
(define-read-only (get-protocol-stats)
    {
        total-expeditions: (var-get expedition-counter),
        total-certificates: (var-get certificate-counter),
        treasury-balance: (var-get treasury-balance),
        total-funding: (var-get total-funding),
        is-active: (var-get protocol-active)
    }
)

;; Get certificate owner
(define-read-only (get-certificate-owner (cert-id uint))
    (nft-get-owner? expedition-certificate cert-id)
)

;; Check if expedition is fundable
(define-read-only (is-expedition-fundable (expedition-id uint))
    (match (map-get? expeditions expedition-id)
        expedition (and
            (get is-active expedition)
            (<= stacks-block-height (get end-block expedition))
        )
        false
    )
)

;; Calculate tokens for STX amount
(define-read-only (calculate-tokens (stx-amount uint))
    (* stx-amount TOKENS-PER-STX)
)
