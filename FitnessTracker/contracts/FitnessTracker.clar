;; Fitness Tracker Smart Contract
;; Enhanced with input validation and safety checks

(define-constant CONTRACT-ADMIN tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u1))
(define-constant ERR-INVALID-MEMBER (err u2))
(define-constant ERR-INSUFFICIENT-POINTS (err u3))
(define-constant ERR-WORKOUT-NOT-FOUND (err u4))
(define-constant ERR-BADGE-EXISTS (err u5))
(define-constant ERR-BADGE-NOT-FOUND (err u6))
(define-constant ERR-INVALID-INPUT (err u7))

;; Helper functions for input validation
(define-private (is-valid-workout-id (id uint))
  (< id u1000000))

(define-private (is-valid-intensity (intensity uint))
  (and (> intensity u0) (< intensity u100)))

(define-private (is-valid-completion-rate (rate uint))
  (<= rate u100))

(define-private (is-valid-badge-title (title (string-ascii 100)))
  (and (> (len title) u0) (<= (len title) u100)))

(define-private (is-valid-badge-info (info (string-ascii 255)))
  (and (> (len info) u0) (<= (len info) u255)))

;; Simplified member name validation
(define-private (is-valid-member-name (member-name (string-ascii 50)))
  (and 
    (> (len member-name) u2)  ;; Minimum 3 characters
    (<= (len member-name) u50)  ;; Maximum 50 characters
  ))

;; Data Maps
(define-map member-profiles 
  principal 
  {
    member-name: (string-ascii 50),
    total-points: uint,
    fitness-level: uint,
    workouts-completed: uint
  })

(define-map workout-tracking 
  { member: principal, workout-id: uint }
  {
    current-intensity: uint,
    completion-rate: uint,
    finished: bool
  })

(define-map fitness-badges 
  { member: principal, badge-id: uint }
  {
    title: (string-ascii 100),
    badge-info: (string-ascii 255),
    points-earned: uint,
    earned-at: uint
  })

(define-map health-coins 
  principal 
  uint)

;; Helper function to check if badge exists
(define-private (badge-exists? (member principal) (badge-id uint))
  (is-some (map-get? fitness-badges { member: member, badge-id: badge-id })))

;; Public functions
(define-public (join-fitness-program (member-name (string-ascii 50)))
  (begin
    (asserts! (is-valid-member-name member-name) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? member-profiles tx-sender)) ERR-INVALID-MEMBER)
    
    (map-set member-profiles 
      tx-sender 
      {
        member-name: member-name,
        total-points: u0,
        fitness-level: u1,
        workouts-completed: u0
      })
    (ok true)))

(define-public (log-workout-progress 
  (workout-id uint) 
  (current-intensity uint) 
  (completion-rate uint))
  (let 
    ((member-profile (unwrap! 
      (map-get? member-profiles tx-sender) 
      ERR-INVALID-MEMBER)))
    
    (asserts! (is-valid-workout-id workout-id) ERR-INVALID-INPUT)
    (asserts! (is-valid-intensity current-intensity) ERR-INVALID-INPUT)
    (asserts! (is-valid-completion-rate completion-rate) ERR-INVALID-INPUT)
    
    (map-set workout-tracking 
      { member: tx-sender, workout-id: workout-id }
      {
        current-intensity: current-intensity,
        completion-rate: completion-rate,
        finished: (is-eq completion-rate u100)
      })
    
    (map-set member-profiles 
      tx-sender 
      (merge member-profile { 
        workouts-completed: (+ (get workouts-completed member-profile) u1) 
      }))
    
    (ok true)))

(define-public (earn-fitness-badge 
  (badge-id uint) 
  (title (string-ascii 100)) 
  (badge-info (string-ascii 255)) 
  (points-earned uint))
  (let 
    ((member-profile (unwrap! 
      (map-get? member-profiles tx-sender) 
      ERR-INVALID-MEMBER)))
    
    (asserts! (is-valid-badge-title title) ERR-INVALID-INPUT)
    (asserts! (is-valid-badge-info badge-info) ERR-INVALID-INPUT)
    (asserts! (> points-earned u0) ERR-INVALID-INPUT)
    (asserts! 
      (not (badge-exists? tx-sender badge-id)) 
      ERR-BADGE-EXISTS)
    
    (map-set fitness-badges 
      { member: tx-sender, badge-id: badge-id }
      {
        title: title,
        badge-info: badge-info,
        points-earned: points-earned,
        earned-at: stacks-block-height
      })
    
    (map-set member-profiles 
      tx-sender 
      (merge member-profile { 
        total-points: (+ (get total-points member-profile) points-earned) 
      }))
    
    (ok true)))

(define-public (admin-reset-member-data (member principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-ADMIN) ERR-NOT-AUTHORIZED)
    (asserts! 
      (is-some (map-get? member-profiles member)) 
      ERR-INVALID-MEMBER)
    
    (map-delete member-profiles member)
    (ok true)))

(define-public (mint-health-coins (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-INPUT)
    
    (let 
      ((current-balance (default-to u0 (map-get? health-coins tx-sender))))
      (map-set health-coins 
        tx-sender 
        (+ current-balance amount))
      (ok true))))

;; Read-only functions
(define-read-only (get-member-profile (member principal))
  (map-get? member-profiles member))

(define-read-only (get-workout-progress (member principal) (workout-id uint))
  (map-get? workout-tracking { member: member, workout-id: workout-id }))

(define-read-only (get-member-badges (member principal))
  (begin
    (list 
      (map-get? fitness-badges { member: member, badge-id: u1 })
      (map-get? fitness-badges { member: member, badge-id: u2 })
      (map-get? fitness-badges { member: member, badge-id: u3 })
      (map-get? fitness-badges { member: member, badge-id: u4 })
      (map-get? fitness-badges { member: member, badge-id: u5 }))))

(define-read-only (get-health-coin-balance (member principal))
  (default-to u0 (map-get? health-coins member)))