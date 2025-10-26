;; InnovateLab - Decentralized Research & Innovation Funding Platform

(define-trait innovation-proof-trait
  (
    (transfer (uint principal principal) (response bool uint))
    (get-owner (uint) (response (optional principal) uint))
    (get-last-token-id () (response uint uint))
    (get-token-uri (uint) (response (optional (string-utf8 256)) uint))
  )
)

(define-constant ERR-UNAUTHORIZED-ACCESS (err u800))
(define-constant ERR-FUNDING-MINIMUM (err u801))
(define-constant ERR-INVALID-REQUEST (err u802))
(define-constant ERR-PIONEER-CLAIMED (err u803))
(define-constant ERR-BAD-RESEARCHER (err u804))
(define-constant ERR-LAB-SHUTDOWN (err u805))
(define-constant ERR-TRANSACTION-ERROR (err u806))
(define-constant ERR-GRANTS-INSUFFICIENT (err u807))
(define-constant ERR-PROOF-INVALID (err u808))
(define-constant ERR-RESEARCHER-ABSENT (err u809))
(define-constant ERR-VALUE-ZERO (err u810))

(define-constant lab-director tx-sender)
(define-constant proof-uri "https://innovatelab.science/proof")
(define-constant pioneer-grant-factor u22)
(define-constant discovery-bonus-rate u16)
(define-constant quarterly-blocks u12960)

(define-data-var min-grant-size uint u3000000)
(define-data-var total-funding-deployed uint u0)
(define-data-var active-researchers uint u0)
(define-data-var lab-operational bool true)
(define-data-var grant-counter uint u0)

(define-map researcher-portfolio 
    principal 
    {
        lifetime-grants: uint,
        projects-funded: uint,
        last-grant-block: uint,
        pioneer-status-claimed: bool,
        quarterly-momentum: uint
    }
)

(define-map grant-registry 
    uint 
    {
        researcher: principal,
        grant-amount: uint,
        awarded-at: uint,
        proof-id: uint,
        research-domain: (optional (string-ascii 64))
    }
)

(define-fungible-token discovery-tokens)

(define-private (verify-director)
    (is-eq tx-sender lab-director)
)

(define-private (fetch-researcher-portfolio (scientist principal))
    (default-to 
        {
            lifetime-grants: u0,
            projects-funded: u0,
            last-grant-block: u0,
            pioneer-status-claimed: false,
            quarterly-momentum: u0
        }
        (map-get? researcher-portfolio scientist)
    )
)

(define-private (update-research-metrics (scientist principal) (grant uint))
    (let (
        (portfolio (fetch-researcher-portfolio scientist))
        (projects (+ (get projects-funded portfolio) u1))
        (total-grants (+ (get lifetime-grants portfolio) grant))
        (momentum (get quarterly-momentum portfolio))
        (last-grant (get last-grant-block portfolio))
        (new-momentum (if (< (- block-height last-grant) quarterly-blocks)
            (+ momentum u1)
            u1))
    )
    (map-set researcher-portfolio 
        scientist
        {
            lifetime-grants: total-grants,
            projects-funded: projects,
            last-grant-block: block-height,
            pioneer-status-claimed: (get pioneer-status-claimed portfolio),
            quarterly-momentum: new-momentum
        }
    ))
)

(define-public (apply-for-grant (grant uint) (domain (optional (string-ascii 64))))
    (begin
        (asserts! (var-get lab-operational) ERR-LAB-SHUTDOWN)
        (asserts! (> grant u0) ERR-VALUE-ZERO)
        (asserts! (>= grant (var-get min-grant-size)) ERR-FUNDING-MINIMUM)
        
        (try! (stx-transfer? grant tx-sender (as-contract tx-sender)))
        
        (var-set total-funding-deployed (+ (var-get total-funding-deployed) grant))
        (update-research-metrics tx-sender grant)
        
        (try! (ft-mint? discovery-tokens grant tx-sender))
        
        (map-set grant-registry 
            (var-get grant-counter)
            {
                researcher: tx-sender,
                grant-amount: grant,
                awarded-at: block-height,
                proof-id: (var-get grant-counter),
                research-domain: domain
            }
        )
        
        (var-set grant-counter (+ (var-get grant-counter) u1))
        
        (if (is-eq (get projects-funded (fetch-researcher-portfolio tx-sender)) u1)
            (var-set active-researchers (+ (var-get active-researchers) u1))
            true
        )
        
        (ok true)
    )
)

(define-public (claim-pioneer-recognition)
    (let (
        (portfolio (fetch-researcher-portfolio tx-sender))
    )
    (begin
        (asserts! (var-get lab-operational) ERR-LAB-SHUTDOWN)
        (asserts! (>= (get lifetime-grants portfolio) 
            (* (var-get min-grant-size) pioneer-grant-factor)) 
            ERR-GRANTS-INSUFFICIENT)
        (asserts! (not (get pioneer-status-claimed portfolio)) ERR-PIONEER-CLAIMED)
        
        (map-set researcher-portfolio 
            tx-sender
            (merge portfolio { pioneer-status-claimed: true })
        )
        
        (try! (ft-mint? discovery-tokens 
            (/ (get lifetime-grants portfolio) discovery-bonus-rate) 
            tx-sender))
        
        (ok true)
    ))
)

(define-public (set-grant-minimum (new-min uint))
    (begin
        (asserts! (verify-director) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (> new-min u0) ERR-VALUE-ZERO)
        (var-set min-grant-size new-min)
        (ok true)
    )
)

(define-public (toggle-operations)
    (begin
        (asserts! (verify-director) ERR-UNAUTHORIZED-ACCESS)
        (var-set lab-operational (not (var-get lab-operational)))
        (ok true)
    )
)

(define-public (withdraw-funding (amount uint))
    (begin
        (asserts! (verify-director) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (> amount u0) ERR-VALUE-ZERO)
        (try! (as-contract (stx-transfer? amount tx-sender lab-director)))
        (ok true)
    )
)

(define-read-only (get-researcher-stats (scientist principal))
    (match (map-get? researcher-portfolio scientist)
        stats (ok stats)
        ERR-RESEARCHER-ABSENT
    )
)

(define-read-only (get-grant-details (id uint))
    (match (map-get? grant-registry id)
        details (ok details)
        ERR-RESEARCHER-ABSENT
    )
)

(define-read-only (lab-metrics)
    (ok {
        total-funding: (var-get total-funding-deployed),
        researcher-count: (var-get active-researchers),
        minimum-grant: (var-get min-grant-size),
        operational-status: (var-get lab-operational),
        grants-issued: (var-get grant-counter)
    })
)