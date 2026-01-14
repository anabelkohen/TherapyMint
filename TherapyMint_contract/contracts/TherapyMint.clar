;; title: TherapyMint
;; version: 1.0.0
;; summary: Digital therapeutics protocol tokenizing software medicine adoption
;; description: A comprehensive smart contract for tokenizing AI-driven treatment protocols,
;;              digital health innovation, and software medicine adoption tracking.

;; traits
;;

;; token definitions
(define-fungible-token therapy-token)
(define-non-fungible-token treatment-protocol uint)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-PROTOCOL-INACTIVE (err u104))
(define-constant ERR-PATIENT-NOT-ENROLLED (err u105))
(define-constant ERR-INSUFFICIENT-BALANCE (err u106))
(define-constant ERR-MILESTONE-NOT-MET (err u107))
(define-constant ERR-INVALID-PROTOCOL (err u108))

;; Protocol status constants
(define-constant PROTOCOL-STATUS-ACTIVE u1)
(define-constant PROTOCOL-STATUS-PAUSED u2)
(define-constant PROTOCOL-STATUS-COMPLETED u3)
(define-constant PROTOCOL-STATUS-ARCHIVED u4)

;; Token reward amounts
(define-constant ENROLLMENT-REWARD u100)
(define-constant MILESTONE-REWARD u50)
(define-constant COMPLETION-REWARD u200)
(define-constant ADHERENCE-BONUS u25)

;; data vars
(define-data-var protocol-counter uint u0)
(define-data-var total-patients-enrolled uint u0)
(define-data-var total-treatments-completed uint u0)
(define-data-var contract-paused bool false)
(define-data-var platform-fee-percentage uint u5) ;; 5% platform fee

;; data maps

;; Treatment Protocol - represents an AI-driven treatment program
(define-map treatment-protocols
    uint
    {
        name: (string-ascii 64),
        description: (string-ascii 256),
        creator: principal,
        created-at: uint,
        status: uint,
        total-milestones: uint,
        reward-per-milestone: uint,
        enrolled-count: uint,
        completion-count: uint
    }
)

;; Patient enrollment in protocols
(define-map patient-enrollments
    { patient: principal, protocol-id: uint }
    {
        enrolled-at: uint,
        current-milestone: uint,
        completed: bool,
        total-rewards-earned: uint,
        adherence-score: uint
    }
)

;; Patient profile data
(define-map patient-profiles
    principal
    {
        registered-at: uint,
        total-protocols-completed: uint,
        total-tokens-earned: uint,
        reputation-score: uint,
        is-active: bool
    }
)

;; Protocol creators/healthcare providers
(define-map healthcare-providers
    principal
    {
        registered-at: uint,
        protocols-created: uint,
        total-patients-treated: uint,
        is-verified: bool,
        is-active: bool
    }
)

;; Milestone completion records
(define-map milestone-completions
    { patient: principal, protocol-id: uint, milestone-id: uint }
    {
        completed-at: uint,
        verified-by: principal,
        reward-amount: uint
    }
)

;; Authorized verifiers (AI systems, healthcare providers)
(define-map authorized-verifiers
    principal
    bool
)

;; public functions

;; Register as a healthcare provider
(define-public (register-provider)
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? healthcare-providers caller)) ERR-ALREADY-EXISTS)
        (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
        (map-set healthcare-providers caller
            {
                registered-at: stacks-block-height,
                protocols-created: u0,
                total-patients-treated: u0,
                is-verified: false,
                is-active: true
            }
        )
        (ok true)
    )
)

;; Register as a patient
(define-public (register-patient)
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? patient-profiles caller)) ERR-ALREADY-EXISTS)
        (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
        (map-set patient-profiles caller
            {
                registered-at: stacks-block-height,
                total-protocols-completed: u0,
                total-tokens-earned: u0,
                reputation-score: u100,
                is-active: true
            }
        )
        (ok true)
    )
)

;; Create a new treatment protocol (healthcare providers only)
(define-public (create-protocol
    (name (string-ascii 64))
    (description (string-ascii 256))
    (total-milestones uint)
    (reward-per-milestone uint))
    (let
        (
            (caller tx-sender)
            (provider-data (map-get? healthcare-providers caller))
            (new-protocol-id (+ (var-get protocol-counter) u1))
        )
        (asserts! (is-some provider-data) ERR-NOT-AUTHORIZED)
        (asserts! (get is-active (unwrap-panic provider-data)) ERR-NOT-AUTHORIZED)
        (asserts! (> total-milestones u0) ERR-INVALID-AMOUNT)
        (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)

        ;; Create the protocol
        (map-set treatment-protocols new-protocol-id
            {
                name: name,
                description: description,
                creator: caller,
                created-at: stacks-block-height,
                status: PROTOCOL-STATUS-ACTIVE,
                total-milestones: total-milestones,
                reward-per-milestone: reward-per-milestone,
                enrolled-count: u0,
                completion-count: u0
            }
        )

        ;; Mint NFT for the protocol
        (try! (nft-mint? treatment-protocol new-protocol-id caller))

        ;; Update provider stats
        (map-set healthcare-providers caller
            (merge (unwrap-panic provider-data)
                { protocols-created: (+ (get protocols-created (unwrap-panic provider-data)) u1) }
            )
        )

        ;; Update counter
        (var-set protocol-counter new-protocol-id)

        (ok new-protocol-id)
    )
)

;; Enroll a patient in a treatment protocol
(define-public (enroll-in-protocol (protocol-id uint))
    (let
        (
            (caller tx-sender)
            (patient-data (map-get? patient-profiles caller))
            (protocol-data (map-get? treatment-protocols protocol-id))
        )
        (asserts! (is-some patient-data) ERR-NOT-AUTHORIZED)
        (asserts! (is-some protocol-data) ERR-NOT-FOUND)
        (asserts! (is-eq (get status (unwrap-panic protocol-data)) PROTOCOL-STATUS-ACTIVE) ERR-PROTOCOL-INACTIVE)
        (asserts! (is-none (map-get? patient-enrollments { patient: caller, protocol-id: protocol-id })) ERR-ALREADY-EXISTS)
        (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)

        ;; Create enrollment
        (map-set patient-enrollments { patient: caller, protocol-id: protocol-id }
            {
                enrolled-at: stacks-block-height,
                current-milestone: u0,
                completed: false,
                total-rewards-earned: u0,
                adherence-score: u100
            }
        )

        ;; Update protocol enrolled count
        (map-set treatment-protocols protocol-id
            (merge (unwrap-panic protocol-data)
                { enrolled-count: (+ (get enrolled-count (unwrap-panic protocol-data)) u1) }
            )
        )

        ;; Update total patients enrolled
        (var-set total-patients-enrolled (+ (var-get total-patients-enrolled) u1))

        ;; Mint enrollment reward tokens
        (try! (ft-mint? therapy-token ENROLLMENT-REWARD caller))

        ;; Update patient profile
        (map-set patient-profiles caller
            (merge (unwrap-panic patient-data)
                { total-tokens-earned: (+ (get total-tokens-earned (unwrap-panic patient-data)) ENROLLMENT-REWARD) }
            )
        )

        (ok true)
    )
)

;; Complete a milestone (verified by authorized verifier or AI system)
(define-public (complete-milestone (patient principal) (protocol-id uint) (milestone-id uint))
    (let
        (
            (caller tx-sender)
            (is-verifier (default-to false (map-get? authorized-verifiers caller)))
            (enrollment-data (map-get? patient-enrollments { patient: patient, protocol-id: protocol-id }))
            (protocol-data (map-get? treatment-protocols protocol-id))
            (patient-data (map-get? patient-profiles patient))
        )
        ;; Verify authorization
        (asserts! (or is-verifier (is-eq caller CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
        (asserts! (is-some enrollment-data) ERR-PATIENT-NOT-ENROLLED)
        (asserts! (is-some protocol-data) ERR-NOT-FOUND)
        (asserts! (is-some patient-data) ERR-NOT-FOUND)
        (asserts! (not (get completed (unwrap-panic enrollment-data))) ERR-ALREADY-EXISTS)
        (asserts! (is-eq (get status (unwrap-panic protocol-data)) PROTOCOL-STATUS-ACTIVE) ERR-PROTOCOL-INACTIVE)

        ;; Verify milestone is the next expected one
        (asserts! (is-eq milestone-id (+ (get current-milestone (unwrap-panic enrollment-data)) u1)) ERR-MILESTONE-NOT-MET)
        (asserts! (<= milestone-id (get total-milestones (unwrap-panic protocol-data))) ERR-INVALID-PROTOCOL)

        (let
            (
                (reward-amount (get reward-per-milestone (unwrap-panic protocol-data)))
                (is-final-milestone (is-eq milestone-id (get total-milestones (unwrap-panic protocol-data))))
                (total-reward (if is-final-milestone (+ reward-amount COMPLETION-REWARD) reward-amount))
            )

            ;; Record milestone completion
            (map-set milestone-completions { patient: patient, protocol-id: protocol-id, milestone-id: milestone-id }
                {
                    completed-at: stacks-block-height,
                    verified-by: caller,
                    reward-amount: total-reward
                }
            )

            ;; Update enrollment data
            (map-set patient-enrollments { patient: patient, protocol-id: protocol-id }
                (merge (unwrap-panic enrollment-data)
                    {
                        current-milestone: milestone-id,
                        completed: is-final-milestone,
                        total-rewards-earned: (+ (get total-rewards-earned (unwrap-panic enrollment-data)) total-reward)
                    }
                )
            )

            ;; Mint reward tokens
            (try! (ft-mint? therapy-token total-reward patient))

            ;; Update patient profile
            (map-set patient-profiles patient
                (merge (unwrap-panic patient-data)
                    {
                        total-tokens-earned: (+ (get total-tokens-earned (unwrap-panic patient-data)) total-reward),
                        total-protocols-completed: (if is-final-milestone
                            (+ (get total-protocols-completed (unwrap-panic patient-data)) u1)
                            (get total-protocols-completed (unwrap-panic patient-data)))
                    }
                )
            )

            ;; Update protocol completion count if final milestone
            (if is-final-milestone
                (begin
                    (map-set treatment-protocols protocol-id
                        (merge (unwrap-panic protocol-data)
                            { completion-count: (+ (get completion-count (unwrap-panic protocol-data)) u1) }
                        )
                    )
                    (var-set total-treatments-completed (+ (var-get total-treatments-completed) u1))
                )
                true
            )

            (ok total-reward)
        )
    )
)

;; Transfer therapy tokens between users
(define-public (transfer-tokens (amount uint) (recipient principal))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
        (try! (ft-transfer? therapy-token amount caller recipient))
        (ok true)
    )
)

;; Add authorized verifier (contract owner only)
(define-public (add-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (map-set authorized-verifiers verifier true)
        (ok true)
    )
)

;; Remove authorized verifier (contract owner only)
(define-public (remove-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (map-set authorized-verifiers verifier false)
        (ok true)
    )
)

;; Verify a healthcare provider (contract owner only)
(define-public (verify-provider (provider principal))
    (let
        (
            (provider-data (map-get? healthcare-providers provider))
        )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (is-some provider-data) ERR-NOT-FOUND)
        (map-set healthcare-providers provider
            (merge (unwrap-panic provider-data) { is-verified: true })
        )
        (ok true)
    )
)

;; Update protocol status (protocol creator only)
(define-public (update-protocol-status (protocol-id uint) (new-status uint))
    (let
        (
            (caller tx-sender)
            (protocol-data (map-get? treatment-protocols protocol-id))
        )
        (asserts! (is-some protocol-data) ERR-NOT-FOUND)
        (asserts! (is-eq (get creator (unwrap-panic protocol-data)) caller) ERR-NOT-AUTHORIZED)
        (asserts! (or (is-eq new-status PROTOCOL-STATUS-ACTIVE)
                     (is-eq new-status PROTOCOL-STATUS-PAUSED)
                     (is-eq new-status PROTOCOL-STATUS-COMPLETED)
                     (is-eq new-status PROTOCOL-STATUS-ARCHIVED)) ERR-INVALID-PROTOCOL)
        (map-set treatment-protocols protocol-id
            (merge (unwrap-panic protocol-data) { status: new-status })
        )
        (ok true)
    )
)

;; Pause/unpause contract (owner only)
(define-public (set-contract-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (var-set contract-paused paused)
        (ok true)
    )
)

;; Update platform fee (owner only)
(define-public (set-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (<= new-fee u100) ERR-INVALID-AMOUNT)
        (var-set platform-fee-percentage new-fee)
        (ok true)
    )
)

;; read only functions

;; Get protocol details
(define-read-only (get-protocol (protocol-id uint))
    (map-get? treatment-protocols protocol-id)
)

;; Get patient profile
(define-read-only (get-patient-profile (patient principal))
    (map-get? patient-profiles patient)
)

;; Get provider profile
(define-read-only (get-provider-profile (provider principal))
    (map-get? healthcare-providers provider)
)

;; Get patient enrollment in a protocol
(define-read-only (get-enrollment (patient principal) (protocol-id uint))
    (map-get? patient-enrollments { patient: patient, protocol-id: protocol-id })
)

;; Get milestone completion details
(define-read-only (get-milestone-completion (patient principal) (protocol-id uint) (milestone-id uint))
    (map-get? milestone-completions { patient: patient, protocol-id: protocol-id, milestone-id: milestone-id })
)

;; Check if address is authorized verifier
(define-read-only (is-authorized-verifier (address principal))
    (default-to false (map-get? authorized-verifiers address))
)

;; Get total protocols created
(define-read-only (get-total-protocols)
    (var-get protocol-counter)
)

;; Get total patients enrolled
(define-read-only (get-total-patients-enrolled)
    (var-get total-patients-enrolled)
)

;; Get total treatments completed
(define-read-only (get-total-treatments-completed)
    (var-get total-treatments-completed)
)

;; Get token balance for a user
(define-read-only (get-token-balance (user principal))
    (ft-get-balance therapy-token user)
)

;; Get total token supply
(define-read-only (get-total-token-supply)
    (ft-get-supply therapy-token)
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
    (var-get contract-paused)
)

;; Get platform fee percentage
(define-read-only (get-platform-fee)
    (var-get platform-fee-percentage)
)

;; Get protocol owner (NFT owner)
(define-read-only (get-protocol-owner (protocol-id uint))
    (nft-get-owner? treatment-protocol protocol-id)
)

;; private functions

;; Calculate adherence bonus based on score
(define-private (calculate-adherence-bonus (adherence-score uint))
    (if (>= adherence-score u90)
        ADHERENCE-BONUS
        u0
    )
)
