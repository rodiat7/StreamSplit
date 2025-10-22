;; StreamSplit - Content Creator Revenue Sharing Platform
;; Automatically splits streaming revenue among collaborators

(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-INPUT (err u201))
(define-constant ERR-SPLIT-LIMIT (err u202))
(define-constant ERR-NO-FUNDS (err u203))
(define-constant ERR-INVALID-SHARE (err u204))

(define-constant ADMIN tx-sender)
(define-constant MAX-COLLABORATORS u8)

(define-map collaborators
  { collab-id: uint }
  {
    creator: principal,
    share-points: uint,
    cap-per-payout: uint,
    earnings: uint,
    enabled: bool
  }
)

(define-data-var collab-count uint u0)
(define-data-var revenue-pool uint u0)
(define-data-var total-revenue uint u0)
(define-data-var payout-cycle uint u0)

(define-private (valid-share (points uint))
  (and (> points u0) (<= points u10000))
)

(define-read-only (get-collaborator (collab-id uint))
  (map-get? collaborators { collab-id: collab-id })
)

(define-private (compute-share (collab-id uint) (pool uint))
  (match (map-get? collaborators { collab-id: collab-id })
    collab
    (let
      (
        (points (get share-points collab))
        (cap (get cap-per-payout collab))
        (calculated (/ (* pool points) u10000))
      )
      (if (> calculated cap) cap calculated)
    )
    u0
  )
)

(define-private (send-to-collaborator (collab-id uint) (pool uint))
  (match (map-get? collaborators { collab-id: collab-id })
    collab
    (let
      (
        (creator (get creator collab))
        (earned (get earnings collab))
        (payout (compute-share collab-id pool))
      )
      (if (and (get enabled collab) (> payout u0))
        (begin
          (map-set collaborators
            { collab-id: collab-id }
            (merge collab { earnings: (+ earned payout) })
          )
          (match (as-contract (stx-transfer? payout tx-sender creator))
            success (ok payout)
            error (err error)
          )
        )
        (ok u0)
      )
    )
    (ok u0)
  )
)

(define-private (distribute-all (pool uint))
  (let ((count (var-get collab-count)))
    (begin
      (if (> count u0) (try! (send-to-collaborator u1 pool)) u0)
      (if (> count u1) (try! (send-to-collaborator u2 pool)) u0)
      (if (> count u2) (try! (send-to-collaborator u3 pool)) u0)
      (if (> count u3) (try! (send-to-collaborator u4 pool)) u0)
      (if (> count u4) (try! (send-to-collaborator u5 pool)) u0)
      (if (> count u5) (try! (send-to-collaborator u6 pool)) u0)
      (if (> count u6) (try! (send-to-collaborator u7 pool)) u0)
      (if (> count u7) (try! (send-to-collaborator u8 pool)) u0)
      (ok true)
    )
  )
)

(define-public (register-collaborator (creator principal) (share-points uint) (cap-per-payout uint))
  (let
    (
      (current (var-get collab-count))
      (new-id (+ current u1))
    )
    (asserts! (is-eq tx-sender ADMIN) ERR-NOT-AUTHORIZED)
    (asserts! (< current MAX-COLLABORATORS) ERR-SPLIT-LIMIT)
    (asserts! (valid-share share-points) ERR-INVALID-SHARE)
    (asserts! (> cap-per-payout u0) ERR-INVALID-INPUT)
    
    (map-set collaborators
      { collab-id: new-id }
      {
        creator: creator,
        share-points: share-points,
        cap-per-payout: cap-per-payout,
        earnings: u0,
        enabled: true
      }
    )
    
    (var-set collab-count new-id)
    (ok new-id)
  )
)

(define-public (toggle-collaborator (collab-id uint) (enabled bool))
  (match (map-get? collaborators { collab-id: collab-id })
    collab
    (begin
      (asserts! (is-eq tx-sender ADMIN) ERR-NOT-AUTHORIZED)
      (map-set collaborators
        { collab-id: collab-id }
        (merge collab { enabled: enabled })
      )
      (ok true)
    )
    ERR-INVALID-INPUT
  )
)

(define-public (deposit-revenue (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-INPUT)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set total-revenue (+ (var-get total-revenue) amount))
    (var-set revenue-pool (+ (var-get revenue-pool) amount))
    (ok amount)
  )
)

(define-public (execute-payout)
  (let
    (
      (pool (var-get revenue-pool))
      (cycle (+ (var-get payout-cycle) u1))
    )
    (asserts! (> pool u0) ERR-NO-FUNDS)
    (try! (distribute-all pool))
    (var-set payout-cycle cycle)
    (var-set revenue-pool u0)
    (ok cycle)
  )
)

(define-read-only (get-stats)
  {
    collaborators: (var-get collab-count),
    total-revenue: (var-get total-revenue),
    revenue-pool: (var-get revenue-pool),
    payout-cycle: (var-get payout-cycle)
  }
)

(define-read-only (get-all-collaborators)
  (map get-collaborator (list u1 u2 u3 u4 u5 u6 u7 u8))
)