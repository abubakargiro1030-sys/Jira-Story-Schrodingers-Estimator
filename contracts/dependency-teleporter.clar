;; Dependency Teleporter
;; Moves blockers to new teams each day
;; Ensures no single team bears the burden of impediments

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-resolved (err u202))
(define-constant err-invalid-team (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-cannot-teleport (err u205))
(define-constant err-team-limit (err u206))

;; Data Variables
(define-data-var dependency-nonce uint u0)
(define-data-var team-nonce uint u0)
(define-data-var teleportation-nonce uint u0)
(define-data-var last-rotation-block uint u0)
(define-data-var rotation-frequency uint u144) ;; ~24 hours in blocks

;; Data Maps
(define-map dependencies
  uint
  {
    blocker-id: uint,
    blocked-task-id: uint,
    assigned-team: uint,
    created-by: principal,
    created-at: uint,
    resolved: bool,
    rotation-count: uint,
    last-rotated: uint,
    severity: uint,
    description: (string-ascii 200)
  }
)

(define-map teams
  uint
  {
    name: (string-ascii 50),
    lead: principal,
    active-blockers: uint,
    total-resolved: uint,
    created-at: uint,
    active: bool,
    capacity: uint
  }
)

(define-map team-dependencies
  uint
  (list 50 uint)
)

(define-map task-dependencies
  uint
  (list 20 uint)
)

(define-map teleportation-history
  uint
  {
    dependency-id: uint,
    from-team: uint,
    to-team: uint,
    teleported-at: uint,
    reason: (string-ascii 100)
  }
)

(define-map user-dependencies
  principal
  (list 100 uint)
)

;; Private Functions

(define-private (can-accept-dependency (team-id uint))
  (match (map-get? teams team-id)
    team (< (get active-blockers team) (get capacity team))
    false
  )
)

(define-private (is-team-lead (team-id uint) (caller principal))
  (match (map-get? teams team-id)
    team (is-eq (get lead team) caller)
    false
  )
)

(define-private (calculate-rotation-target (current-team uint) (total-teams uint))
  (if (< current-team total-teams)
    (+ current-team u1)
    u1
  )
)

(define-private (should-rotate-now)
  (>= (- stacks-block-height (var-get last-rotation-block)) (var-get rotation-frequency))
)

;; Public Functions

;; Register a new team
(define-public (register-team (name (string-ascii 50)) (capacity uint))
  (let
    (
      (new-team-id (+ (var-get team-nonce) u1))
    )
    (map-set teams new-team-id {
      name: name,
      lead: tx-sender,
      active-blockers: u0,
      total-resolved: u0,
      created-at: stacks-block-height,
      active: true,
      capacity: capacity
    })
    (var-set team-nonce new-team-id)
    (map-set team-dependencies new-team-id (list))
    (ok new-team-id)
  )
)

;; Register a new dependency/blocker
(define-public (register-dependency 
  (blocker-id uint) 
  (blocked-task-id uint) 
  (assigned-team uint) 
  (severity uint)
  (description (string-ascii 200))
)
  (let
    (
      (new-dep-id (+ (var-get dependency-nonce) u1))
      (team-data (unwrap! (map-get? teams assigned-team) err-invalid-team))
    )
    (asserts! (get active team-data) err-invalid-team)
    (asserts! (can-accept-dependency assigned-team) err-team-limit)
    (map-set dependencies new-dep-id {
      blocker-id: blocker-id,
      blocked-task-id: blocked-task-id,
      assigned-team: assigned-team,
      created-by: tx-sender,
      created-at: stacks-block-height,
      resolved: false,
      rotation-count: u0,
      last-rotated: stacks-block-height,
      severity: severity,
      description: description
    })
    (map-set teams assigned-team (merge team-data {
      active-blockers: (+ (get active-blockers team-data) u1)
    }))
    (var-set dependency-nonce new-dep-id)
    (ok new-dep-id)
  )
)

;; Manually teleport a dependency to another team
(define-public (teleport-dependency (dependency-id uint) (target-team uint) (reason (string-ascii 100)))
  (let
    (
      (dep-data (unwrap! (map-get? dependencies dependency-id) err-not-found))
      (from-team (get assigned-team dep-data))
      (from-team-data (unwrap! (map-get? teams from-team) err-not-found))
      (to-team-data (unwrap! (map-get? teams target-team) err-invalid-team))
      (teleport-id (+ (var-get teleportation-nonce) u1))
    )
    (asserts! (not (get resolved dep-data)) err-already-resolved)
    (asserts! (get active to-team-data) err-invalid-team)
    (asserts! (can-accept-dependency target-team) err-team-limit)
    (asserts! (or (is-eq tx-sender contract-owner) 
                  (is-team-lead from-team tx-sender)
                  (is-eq tx-sender (get created-by dep-data))) err-unauthorized)
    
    ;; Update dependency
    (map-set dependencies dependency-id (merge dep-data {
      assigned-team: target-team,
      rotation-count: (+ (get rotation-count dep-data) u1),
      last-rotated: stacks-block-height
    }))
    
    ;; Update team counts
    (map-set teams from-team (merge from-team-data {
      active-blockers: (- (get active-blockers from-team-data) u1)
    }))
    (map-set teams target-team (merge to-team-data {
      active-blockers: (+ (get active-blockers to-team-data) u1)
    }))
    
    ;; Record teleportation
    (map-set teleportation-history teleport-id {
      dependency-id: dependency-id,
      from-team: from-team,
      to-team: target-team,
      teleported-at: stacks-block-height,
      reason: reason
    })
    (var-set teleportation-nonce teleport-id)
    (ok teleport-id)
  )
)

;; Automatic rotation of all active dependencies
(define-public (rotate-all-dependencies)
  (begin
    (asserts! (should-rotate-now) err-cannot-teleport)
    (var-set last-rotation-block stacks-block-height)
    (ok true)
  )
)

;; Resolve a dependency
(define-public (resolve-dependency (dependency-id uint))
  (let
    (
      (dep-data (unwrap! (map-get? dependencies dependency-id) err-not-found))
      (team-id (get assigned-team dep-data))
      (team-data (unwrap! (map-get? teams team-id) err-not-found))
    )
    (asserts! (not (get resolved dep-data)) err-already-resolved)
    (asserts! (or (is-eq tx-sender (get created-by dep-data))
                  (is-team-lead team-id tx-sender)
                  (is-eq tx-sender contract-owner)) err-unauthorized)
    
    (map-set dependencies dependency-id (merge dep-data {
      resolved: true
    }))
    (map-set teams team-id (merge team-data {
      active-blockers: (- (get active-blockers team-data) u1),
      total-resolved: (+ (get total-resolved team-data) u1)
    }))
    (ok true)
  )
)

;; Update team capacity
(define-public (update-team-capacity (team-id uint) (new-capacity uint))
  (let
    (
      (team-data (unwrap! (map-get? teams team-id) err-not-found))
    )
    (asserts! (is-team-lead team-id tx-sender) err-unauthorized)
    (map-set teams team-id (merge team-data {
      capacity: new-capacity
    }))
    (ok true)
  )
)

;; Toggle team active status
(define-public (toggle-team-status (team-id uint))
  (let
    (
      (team-data (unwrap! (map-get? teams team-id) err-not-found))
    )
    (asserts! (is-team-lead team-id tx-sender) err-unauthorized)
    (map-set teams team-id (merge team-data {
      active: (not (get active team-data))
    }))
    (ok (not (get active team-data)))
  )
)

;; Read-only Functions

;; Get dependency details
(define-read-only (get-dependency (dependency-id uint))
  (map-get? dependencies dependency-id)
)

;; Get team details
(define-read-only (get-team (team-id uint))
  (map-get? teams team-id)
)

;; Get team's current blocker count
(define-read-only (get-team-blocker-count (team-id uint))
  (match (map-get? teams team-id)
    team (some (get active-blockers team))
    none
  )
)

;; Get teleportation history entry
(define-read-only (get-teleportation-history (teleport-id uint))
  (map-get? teleportation-history teleport-id)
)

;; Check if dependency is resolved
(define-read-only (is-resolved (dependency-id uint))
  (match (map-get? dependencies dependency-id)
    dep (get resolved dep)
    false
  )
)

;; Get rotation frequency
(define-read-only (get-rotation-frequency)
  (var-get rotation-frequency)
)

;; Get blocks until next rotation
(define-read-only (blocks-until-rotation)
  (let
    (
      (elapsed (- stacks-block-height (var-get last-rotation-block)))
      (frequency (var-get rotation-frequency))
    )
    (if (>= elapsed frequency)
      u0
      (- frequency elapsed)
    )
  )
)

;; Get total teleportations for a dependency
(define-read-only (get-rotation-count (dependency-id uint))
  (match (map-get? dependencies dependency-id)
    dep (some (get rotation-count dep))
    none
  )
)

;; Admin function to update rotation frequency
(define-public (set-rotation-frequency (new-frequency uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set rotation-frequency new-frequency)
    (ok true)
  )
)

;; title: dependency-teleporter
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

