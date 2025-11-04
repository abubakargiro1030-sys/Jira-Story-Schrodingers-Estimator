;; Acceptance Criteria Nebulizer
;; Continuously redefines 'done' throughout the sprint lifecycle
;; Manages quantum superposition of story points and acceptance criteria

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-collapsed (err u102))
(define-constant err-invalid-probability (err u103))
(define-constant err-invalid-points (err u104))
(define-constant err-unauthorized (err u105))

;; Data Variables
(define-data-var story-nonce uint u0)
(define-data-var criteria-nonce uint u0)
(define-data-var total-stories uint u0)
(define-data-var sprint-active bool true)

;; Data Maps
(define-map stories
  uint
  {
    title: (string-ascii 100),
    owner: principal,
    min-points: uint,
    max-points: uint,
    current-probability: uint,
    collapsed: bool,
    final-points: (optional uint),
    created-at: uint,
    updated-at: uint,
    sprint-id: uint
  }
)

(define-map criteria
  uint
  {
    story-id: uint,
    description: (string-ascii 200),
    completion-probability: uint,
    active: bool,
    redefinition-count: uint,
    last-updated: uint,
    entropy-level: uint
  }
)

(define-map story-criteria-index
  uint
  (list 20 uint)
)

(define-map user-stories
  principal
  (list 100 uint)
)

(define-map sprint-stories
  uint
  (list 50 uint)
)

;; Private Functions
(define-private (calculate-superposition (min-val uint) (max-val uint) (probability uint))
  (+ min-val (/ (* (- max-val min-val) probability) u100))
)

(define-private (update-entropy (current-entropy uint) (redefinitions uint))
  (if (< redefinitions u5)
    (+ current-entropy u10)
    (if (< current-entropy u20) u0 (- current-entropy u20))
  )
)

(define-private (is-story-owner (story-id uint) (caller principal))
  (match (map-get? stories story-id)
    story (is-eq (get owner story) caller)
    false
  )
)

;; Public Functions

;; Create a new story in quantum superposition
(define-public (create-story (title (string-ascii 100)) (min-points uint) (max-points uint) (sprint-id uint))
  (let
    (
      (new-story-id (+ (var-get story-nonce) u1))
    )
    (asserts! (and (>= min-points u1) (<= min-points u13)) err-invalid-points)
    (asserts! (and (>= max-points min-points) (<= max-points u13)) err-invalid-points)
    (map-set stories new-story-id {
      title: title,
      owner: tx-sender,
      min-points: min-points,
      max-points: max-points,
      current-probability: u50,
      collapsed: false,
      final-points: none,
      created-at: stacks-block-height,
      updated-at: stacks-block-height,
      sprint-id: sprint-id
    })
    (var-set story-nonce new-story-id)
    (var-set total-stories (+ (var-get total-stories) u1))
    (map-set story-criteria-index new-story-id (list))
    (ok new-story-id)
  )
)

;; Add or redefine acceptance criteria for a story
(define-public (add-criteria (story-id uint) (description (string-ascii 200)) (probability uint))
  (let
    (
      (new-criteria-id (+ (var-get criteria-nonce) u1))
    )
    (asserts! (is-some (map-get? stories story-id)) err-not-found)
    (asserts! (is-story-owner story-id tx-sender) err-unauthorized)
    (asserts! (<= probability u100) err-invalid-probability)
    (map-set criteria new-criteria-id {
      story-id: story-id,
      description: description,
      completion-probability: probability,
      active: true,
      redefinition-count: u0,
      last-updated: stacks-block-height,
      entropy-level: u50
    })
    (var-set criteria-nonce new-criteria-id)
    (ok new-criteria-id)
  )
)

;; Update existing criteria (nebulization)
(define-public (redefine-criteria (criteria-id uint) (new-description (string-ascii 200)) (new-probability uint))
  (let
    (
      (criteria-data (unwrap! (map-get? criteria criteria-id) err-not-found))
      (story-id (get story-id criteria-data))
      (redefs (get redefinition-count criteria-data))
      (current-entropy (get entropy-level criteria-data))
    )
    (asserts! (is-story-owner story-id tx-sender) err-unauthorized)
    (asserts! (<= new-probability u100) err-invalid-probability)
    (map-set criteria criteria-id {
      story-id: story-id,
      description: new-description,
      completion-probability: new-probability,
      active: (get active criteria-data),
      redefinition-count: (+ redefs u1),
      last-updated: stacks-block-height,
      entropy-level: (update-entropy current-entropy (+ redefs u1))
    })
    (ok true)
  )
)

;; Observe story - collapses the wave function to determine final points
(define-public (observe-story (story-id uint))
  (let
    (
      (story-data (unwrap! (map-get? stories story-id) err-not-found))
      (min-pts (get min-points story-data))
      (max-pts (get max-points story-data))
      (prob (get current-probability story-data))
      (final-estimate (calculate-superposition min-pts max-pts prob))
    )
    (asserts! (is-story-owner story-id tx-sender) err-unauthorized)
    (asserts! (not (get collapsed story-data)) err-already-collapsed)
    (map-set stories story-id (merge story-data {
      collapsed: true,
      final-points: (some final-estimate),
      updated-at: stacks-block-height
    }))
    (ok final-estimate)
  )
)

;; Update probability based on sprint progress
(define-public (adjust-probability (story-id uint) (new-probability uint))
  (let
    (
      (story-data (unwrap! (map-get? stories story-id) err-not-found))
    )
    (asserts! (is-story-owner story-id tx-sender) err-unauthorized)
    (asserts! (not (get collapsed story-data)) err-already-collapsed)
    (asserts! (<= new-probability u100) err-invalid-probability)
    (map-set stories story-id (merge story-data {
      current-probability: new-probability,
      updated-at: stacks-block-height
    }))
    (ok true)
  )
)

;; Read-only Functions

;; Get story state
(define-read-only (get-story (story-id uint))
  (map-get? stories story-id)
)

;; Get criteria details
(define-read-only (get-criteria (criteria-id uint))
  (map-get? criteria criteria-id)
)

;; Get current superposition value
(define-read-only (get-superposition-value (story-id uint))
  (match (map-get? stories story-id)
    story
      (if (get collapsed story)
        (get final-points story)
        (some (calculate-superposition 
          (get min-points story) 
          (get max-points story) 
          (get current-probability story)
        ))
      )
    none
  )
)

;; Get total stories created
(define-read-only (get-total-stories)
  (var-get total-stories)
)

;; Check if story is collapsed
(define-read-only (is-collapsed (story-id uint))
  (match (map-get? stories story-id)
    story (get collapsed story)
    false
  )
)

;; Get story owner
(define-read-only (get-story-owner (story-id uint))
  (match (map-get? stories story-id)
    story (some (get owner story))
    none
  )
)

;; Get sprint status
(define-read-only (get-sprint-status)
  (var-get sprint-active)
)

;; Admin function to toggle sprint
(define-public (toggle-sprint)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set sprint-active (not (var-get sprint-active)))
    (ok (var-get sprint-active))
  )
)

;; title: acceptance-criteria-nebulizer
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

