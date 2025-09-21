
;; title: BotOperator
;; version: 1.0.0
;; summary: Address reputation system for trading bot operator performance and legitimacy scoring
;; description: A smart contract that tracks and manages reputation scores for trading bot operators
;;             based on their performance metrics and community feedback

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_OPERATOR_NOT_FOUND (err u101))
(define-constant ERR_INVALID_SCORE (err u102))
(define-constant ERR_ALREADY_REGISTERED (err u103))
(define-constant ERR_INVALID_RATING (err u104))
(define-constant ERR_SELF_RATING (err u105))

;; Reputation score boundaries
(define-constant MIN_SCORE u0)
(define-constant MAX_SCORE u1000)

;; Rating boundaries (1-5 stars)
(define-constant MIN_RATING u1)
(define-constant MAX_RATING u5)

;; data vars
;;
(define-data-var contract-owner principal CONTRACT_OWNER)

;; data maps
;;
;; Main operator registry
(define-map operators
  principal
  {
    reputation-score: uint,
    total-trades: uint,
    successful-trades: uint,
    total-volume: uint,
    registration-block: uint,
    is-verified: bool,
    rating-sum: uint,
    rating-count: uint
  }
)

;; Individual ratings given by users to operators
(define-map user-ratings
  { rater: principal, operator: principal }
  { rating: uint, block-height: uint }
)

;; Operator performance metrics
(define-map performance-metrics
  principal
  {
    profit-loss-ratio: uint, ;; Multiplied by 100 for precision (e.g., 150 = 1.5x)
    average-trade-duration: uint, ;; In blocks
    risk-score: uint, ;; 0-100, lower is better
    consistency-score: uint ;; 0-100, higher is better
  }
)

;; public functions
;;

;; Register a new trading bot operator
(define-public (register-operator)
  (let ((caller tx-sender))
    (match (map-get? operators caller)
      operator-data (err ERR_ALREADY_REGISTERED)
      (ok (map-set operators caller {
        reputation-score: u500, ;; Start with neutral score
        total-trades: u0,
        successful-trades: u0,
        total-volume: u0,
        registration-block: block-height,
        is-verified: false,
        rating-sum: u0,
        rating-count: u0
      }))
    )
  )
)

;; Update operator's trade statistics (only the operator can update their own stats)
(define-public (update-trade-stats (total-trades uint) (successful-trades uint) (total-volume uint))
  (let ((caller tx-sender))
    (match (map-get? operators caller)
      operator-data
      (begin
        (asserts! (<= successful-trades total-trades) (err ERR_INVALID_SCORE))
        (ok (map-set operators caller
          (merge operator-data {
            total-trades: total-trades,
            successful-trades: successful-trades,
            total-volume: total-volume,
            reputation-score: (calculate-reputation-score total-trades successful-trades total-volume)
          })
        ))
      )
      (err ERR_OPERATOR_NOT_FOUND)
    )
  )
)

;; Rate an operator (1-5 stars)
(define-public (rate-operator (operator principal) (rating uint))
  (let ((caller tx-sender))
    (asserts! (not (is-eq caller operator)) (err ERR_SELF_RATING))
    (asserts! (and (>= rating MIN_RATING) (<= rating MAX_RATING)) (err ERR_INVALID_RATING))

    (match (map-get? operators operator)
      operator-data
      (let
        (
          (existing-rating (map-get? user-ratings { rater: caller, operator: operator }))
          (new-rating-sum (if (is-some existing-rating)
                            (+ (- (get rating-sum operator-data) (get rating (unwrap-panic existing-rating))) rating)
                            (+ (get rating-sum operator-data) rating)))
          (new-rating-count (if (is-some existing-rating)
                              (get rating-count operator-data)
                              (+ (get rating-count operator-data) u1)))
        )
        (map-set user-ratings { rater: caller, operator: operator }
          { rating: rating, block-height: block-height })
        (ok (map-set operators operator
          (merge operator-data {
            rating-sum: new-rating-sum,
            rating-count: new-rating-count
          })
        ))
      )
      (err ERR_OPERATOR_NOT_FOUND)
    )
  )
)

;; Update performance metrics (only the operator can update their own metrics)
(define-public (update-performance-metrics
  (profit-loss-ratio uint)
  (average-trade-duration uint)
  (risk-score uint)
  (consistency-score uint))
  (let ((caller tx-sender))
    (asserts! (<= risk-score u100) (err ERR_INVALID_SCORE))
    (asserts! (<= consistency-score u100) (err ERR_INVALID_SCORE))

    (match (map-get? operators caller)
      operator-data
      (ok (map-set performance-metrics caller {
        profit-loss-ratio: profit-loss-ratio,
        average-trade-duration: average-trade-duration,
        risk-score: risk-score,
        consistency-score: consistency-score
      }))
      (err ERR_OPERATOR_NOT_FOUND)
    )
  )
)

;; Verify an operator (only contract owner)
(define-public (verify-operator (operator principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err ERR_UNAUTHORIZED))

    (match (map-get? operators operator)
      operator-data
      (ok (map-set operators operator (merge operator-data { is-verified: true })))
      (err ERR_OPERATOR_NOT_FOUND)
    )
  )
)

;; Transfer contract ownership
(define-public (transfer-ownership (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err ERR_UNAUTHORIZED))
    (ok (var-set contract-owner new-owner))
  )
)

;; read only functions
;;

;; Get operator information
(define-read-only (get-operator (operator principal))
  (map-get? operators operator)
)

;; Get operator's performance metrics
(define-read-only (get-performance-metrics (operator principal))
  (map-get? performance-metrics operator)
)

;; Get rating given by a user to an operator
(define-read-only (get-user-rating (rater principal) (operator principal))
  (map-get? user-ratings { rater: rater, operator: operator })
)

;; Calculate average rating for an operator
(define-read-only (get-average-rating (operator principal))
  (match (map-get? operators operator)
    operator-data
    (if (> (get rating-count operator-data) u0)
      (some (/ (get rating-sum operator-data) (get rating-count operator-data)))
      none
    )
    none
  )
)

;; Get operator's success rate as percentage
(define-read-only (get-success-rate (operator principal))
  (match (map-get? operators operator)
    operator-data
    (if (> (get total-trades operator-data) u0)
      (some (/ (* (get successful-trades operator-data) u100) (get total-trades operator-data)))
      (some u0)
    )
    none
  )
)

;; Check if operator is registered
(define-read-only (is-operator-registered (operator principal))
  (is-some (map-get? operators operator))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (var-get contract-owner)
)

;; private functions
;;

;; Calculate reputation score based on performance metrics
(define-private (calculate-reputation-score (total-trades uint) (successful-trades uint) (total-volume uint))
  (let
    (
      (success-rate (if (> total-trades u0)
                      (/ (* successful-trades u100) total-trades)
                      u50))
      (volume-bonus (if (> total-volume u1000000) u50 (/ total-volume u20000)))
      (trade-bonus (if (> total-trades u100) u50 (/ total-trades u2)))
      (base-score (+ success-rate volume-bonus trade-bonus))
    )
    (if (> base-score MAX_SCORE)
      MAX_SCORE
      (if (< base-score MIN_SCORE)
        MIN_SCORE
        base-score
      )
    )
  )
)
