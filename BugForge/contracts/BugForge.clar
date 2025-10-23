;; BugForge - Decentralized Bug Bounty Marketplace
;; Secure code through community-driven vulnerability hunting

;; Constants
(define-constant security-chief tx-sender)
(define-constant err-bounty-absent (err u801))
(define-constant err-access-denied (err u802))
(define-constant err-bounty-claimed (err u803))
(define-constant err-insufficient-funds (err u804))
(define-constant err-invalid-params (err u805))
(define-constant err-hunt-over (err u806))

;; Data variables
(define-data-var bounty-tracker uint u0)
(define-data-var protocol-fee uint u190) ;; 1.9%

;; Bug bounties
(define-map security-bounties
  uint
  {
    publisher: principal,
    vulnerability: (string-ascii 100),
    prize: uint,
    hunt-end: uint,
    state: (string-ascii 9), ;; "hunting", "solved", "closed"
    hunter: (optional principal)
  }
)

;; Security researcher stats
(define-map hacker-profiles
  principal
  {
    bugs-found: uint,
    skill-score: uint,
    rewards-total: uint
  }
)

;; Read-only functions
(define-read-only (check-bounty (bounty-id uint))
  (map-get? security-bounties bounty-id)
)

(define-read-only (check-hacker (hunter principal))
  (map-get? hacker-profiles hunter)
)

(define-read-only (bounty-total)
  (var-get bounty-tracker)
)

(define-read-only (protocol-cut (prize uint))
  (/ (* prize (var-get protocol-fee)) u10000)
)

;; Private functions
(define-private (boost-hacker (hunter principal) (prize uint))
  (let ((profile (default-to {bugs-found: u0, skill-score: u60, rewards-total: u0} (map-get? hacker-profiles hunter))))
    (map-set hacker-profiles hunter {
      bugs-found: (+ (get bugs-found profile) u1),
      skill-score: (+ (get skill-score profile) u22),
      rewards-total: (+ (get rewards-total profile) prize)
    })
  )
)

;; Public functions

;; Post bug bounty
(define-public (post-bounty 
  (vulnerability (string-ascii 100))
  (prize-pool uint)
  (hunt-duration uint))
  (let ((bounty-id (+ (var-get bounty-tracker) u1))
        (hunt-end (+ block-height hunt-duration)))
    
    (asserts! (and (>= (len vulnerability) u1) (<= (len vulnerability) u100)) err-invalid-params)
    (asserts! (> prize-pool u0) err-invalid-params)
    (asserts! (> hunt-duration u0) err-invalid-params)
    (asserts! (>= (stx-get-balance tx-sender) prize-pool) err-insufficient-funds)
    
    (try! (stx-transfer? prize-pool tx-sender (as-contract tx-sender)))
    
    (map-set security-bounties bounty-id {
      publisher: tx-sender,
      vulnerability: vulnerability,
      prize: prize-pool,
      hunt-end: hunt-end,
      state: "hunting",
      hunter: none
    })
    
    (var-set bounty-tracker bounty-id)
    (ok bounty-id)
  )
)

;; Claim bounty
(define-public (claim-bounty (bounty-id uint))
  (let ((bounty (unwrap! (map-get? security-bounties bounty-id) err-bounty-absent)))
    (asserts! (is-eq (get state bounty) "hunting") err-bounty-claimed)
    (asserts! (<= block-height (get hunt-end bounty)) err-hunt-over)
    (asserts! (not (is-eq tx-sender (get publisher bounty))) err-access-denied)
    
    (let ((prize (get prize bounty))
          (fee (protocol-cut prize))
          (reward (- prize fee)))
      
      (map-set security-bounties bounty-id (merge bounty {
        state: "solved",
        hunter: (some tx-sender)
      }))
      
      (try! (as-contract (stx-transfer? reward tx-sender tx-sender)))
      (boost-hacker tx-sender reward)
      
      (ok reward)
    )
  )
)

;; Close bounty
(define-public (close-bounty (bounty-id uint))
  (let ((bounty (unwrap! (map-get? security-bounties bounty-id) err-bounty-absent)))
    (asserts! (is-eq tx-sender (get publisher bounty)) err-access-denied)
    (asserts! (is-eq (get state bounty) "hunting") err-bounty-claimed)
    
    (map-set security-bounties bounty-id (merge bounty {state: "closed"}))
    (try! (as-contract (stx-transfer? (get prize bounty) tx-sender (get publisher bounty))))
    
    (ok bounty-id)
  )
)

;; Extend hunt
(define-public (extend-hunt (bounty-id uint) (extra-time uint))
  (let ((bounty (unwrap! (map-get? security-bounties bounty-id) err-bounty-absent)))
    (asserts! (is-eq tx-sender (get publisher bounty)) err-access-denied)
    (asserts! (is-eq (get state bounty) "hunting") err-bounty-claimed)
    
    (map-set security-bounties bounty-id (merge bounty {
      hunt-end: (+ (get hunt-end bounty) extra-time)
    }))
    
    (ok (+ (get hunt-end bounty) extra-time))
  )
)

;; Reward researcher
(define-public (reward-hacker (hunter principal) (reward uint))
  (begin
    (asserts! (not (is-eq (as-contract tx-sender) hunter)) err-invalid-params)
    (asserts! (> reward u0) err-invalid-params)
    (asserts! (>= (stx-get-balance tx-sender) reward) err-insufficient-funds)
    (asserts! (not (is-eq tx-sender hunter)) err-access-denied)
    
    (try! (stx-transfer? reward tx-sender hunter))
    
    (let ((profile (default-to {bugs-found: u0, skill-score: u60, rewards-total: u0} (map-get? hacker-profiles hunter))))
      (map-set hacker-profiles hunter (merge profile {
        skill-score: (+ (get skill-score profile) u14),
        rewards-total: (+ (get rewards-total profile) reward)
      }))
    )
    
    (ok reward)
  )
)

;; Admin function
(define-public (set-protocol-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender security-chief) err-access-denied)
    (asserts! (<= new-fee u950) err-invalid-params)
    (var-set protocol-fee new-fee)
    (ok new-fee)
  )
)

(print "BugForge deployed - Hunt bugs, earn rewards!")