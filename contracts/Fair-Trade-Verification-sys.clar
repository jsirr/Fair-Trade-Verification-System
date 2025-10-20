(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u1001))
(define-constant err-product-not-found (err u1002))
(define-constant err-invalid-producer (err u1003))
(define-constant err-already-verified (err u1004))
(define-constant err-invalid-certification (err u1005))
(define-constant err-expired-certification (err u1006))
(define-constant err-insufficient-balance (err u1007))
(define-constant err-invalid-bid (err u1008))
(define-constant err-bid-not-found (err u1009))
(define-constant err-bid-expired (err u1010))
(define-constant err-invalid-quantity (err u1011))
(define-constant err-insufficient-stock (err u1012))
(define-constant err-review-not-found (err u1013))
(define-constant err-already-reviewed (err u1014))
(define-constant err-not-reviewer (err u1015))
(define-constant err-invalid-rating (err u1016))

(define-data-var verification-fee uint u1000000)
(define-data-var total-verifications uint u0)
(define-data-var contract-balance uint u0)
(define-data-var total-bids uint u0)
(define-data-var marketplace-fee-rate uint u250)
(define-data-var total-reviews uint u0)

(define-map producers principal
  {
    name: (string-ascii 50),
    location: (string-ascii 100),
    registration-date: uint,
    is-active: bool,
    total-products: uint,
    reputation-score: uint
  }
)

(define-map products (string-ascii 100)
  {
    producer: principal,
    name: (string-ascii 50),
    category: (string-ascii 30),
    origin: (string-ascii 100),
    harvest-date: uint,
    registration-date: uint,
    fair-trade-certified: bool,
    organic-certified: bool,
    carbon-neutral: bool,
    price-per-unit: uint,
    units-available: uint,
    verification-count: uint
  }
)

(define-map certifications (string-ascii 100)
  {
    product-id: (string-ascii 100),
    certifier: principal,
    certification-type: (string-ascii 30),
    issue-date: uint,
    expiry-date: uint,
    verification-hash: (buff 32),
    is-valid: bool
  }
)

(define-map verifications uint
  {
    product-id: (string-ascii 100),
    verifier: principal,
    verification-date: uint,
    verification-type: (string-ascii 30),
    score: uint,
    notes: (string-ascii 200)
  }
)

(define-map producer-certifiers principal (list 10 principal))

(define-map bids uint
  {
    product-id: (string-ascii 100),
    bidder: principal,
    bid-amount: uint,
    quantity: uint,
    expiry-block: uint,
    is-active: bool,
    created-at: uint
  }
)

(define-map product-bids (string-ascii 100) (list 20 uint))

(define-map reviews uint
  {
    product-id: (string-ascii 100),
    reviewer: principal,
    bid-id: uint,
    rating: uint,
    comment: (string-ascii 500),
    created-at: uint,
    is-verified-purchase: bool
  }
)

(define-map product-reviews (string-ascii 100) (list 50 uint))

(define-map buyer-product-reviews { buyer: principal, product-id: (string-ascii 100) } uint)

(define-map review-responses uint
  {
    review-id: uint,
    responder: principal,
    response: (string-ascii 500),
    created-at: uint
  }
)

(define-read-only (get-producer (producer principal))
  (map-get? producers producer)
)

(define-read-only (get-product (product-id (string-ascii 100)))
  (map-get? products product-id)
)

(define-read-only (get-certification (cert-id (string-ascii 100)))
  (map-get? certifications cert-id)
)

(define-read-only (get-verification (verification-id uint))
  (map-get? verifications verification-id)
)

(define-read-only (get-verification-fee)
  (var-get verification-fee)
)

(define-read-only (get-total-verifications)
  (var-get total-verifications)
)

(define-read-only (get-contract-balance)
  (var-get contract-balance)
)

(define-read-only (is-producer-registered (producer principal))
  (is-some (map-get? producers producer))
)

(define-read-only (is-product-verified (product-id (string-ascii 100)))
  (match (map-get? products product-id)
    product (get fair-trade-certified product)
    false
  )
)

(define-read-only (get-producer-reputation (producer principal))
  (match (map-get? producers producer)
    producer-data (get reputation-score producer-data)
    u0
  )
)

(define-read-only (get-product-verification-count (product-id (string-ascii 100)))
  (match (map-get? products product-id)
    product (get verification-count product)
    u0
  )
)

(define-read-only (get-bid (bid-id uint))
  (map-get? bids bid-id)
)

(define-read-only (get-product-bids (product-id (string-ascii 100)))
  (map-get? product-bids product-id)
)

(define-read-only (get-total-bids)
  (var-get total-bids)
)

(define-read-only (get-marketplace-fee-rate)
  (var-get marketplace-fee-rate)
)

(define-read-only (is-bid-active (bid-id uint))
  (match (map-get? bids bid-id)
    bid (and (get is-active bid) (> (get expiry-block bid) stacks-block-height))
    false
  )
)

(define-read-only (get-highest-bid (product-id (string-ascii 100)))
  (match (map-get? product-bids product-id)
    bid-list (fold get-max-bid bid-list u0)
    u0
  )
)

(define-read-only (get-review (review-id uint))
  (map-get? reviews review-id)
)

(define-read-only (get-product-reviews (product-id (string-ascii 100)))
  (map-get? product-reviews product-id)
)

(define-read-only (get-review-response (review-id uint))
  (map-get? review-responses review-id)
)

(define-read-only (get-total-reviews)
  (var-get total-reviews)
)

(define-read-only (has-reviewed (buyer principal) (product-id (string-ascii 100)))
  (is-some (map-get? buyer-product-reviews { buyer: buyer, product-id: product-id }))
)

(define-read-only (get-product-average-rating (product-id (string-ascii 100)))
  (match (map-get? product-reviews product-id)
    review-list
    (let 
      (
        (total-rating (fold sum-ratings review-list u0))
        (review-count (len review-list))
      )
      (if (> review-count u0)
        (/ total-rating review-count)
        u0
      )
    )
    u0
  )
)

(define-public (register-producer (name (string-ascii 50)) (location (string-ascii 100)))
  (let ((current-block stacks-block-height))
    (if (is-producer-registered tx-sender)
      err-invalid-producer
      (ok (map-set producers tx-sender
        {
          name: name,
          location: location,
          registration-date: current-block,
          is-active: true,
          total-products: u0,
          reputation-score: u100
        }
      ))
    )
  )
)

(define-public (register-product 
  (product-id (string-ascii 100))
  (name (string-ascii 50))
  (category (string-ascii 30))
  (origin (string-ascii 100))
  (harvest-date uint)
  (price-per-unit uint)
  (units-available uint)
)
  (let ((current-block stacks-block-height))
    (if (and (is-producer-registered tx-sender) (is-none (map-get? products product-id)))
      (begin
        (map-set products product-id
          {
            producer: tx-sender,
            name: name,
            category: category,
            origin: origin,
            harvest-date: harvest-date,
            registration-date: current-block,
            fair-trade-certified: false,
            organic-certified: false,
            carbon-neutral: false,
            price-per-unit: price-per-unit,
            units-available: units-available,
            verification-count: u0
          }
        )
        (update-producer-product-count tx-sender)
        (ok true)
      )
      err-invalid-producer
    )
  )
)

(define-public (verify-product 
  (product-id (string-ascii 100))
  (verification-type (string-ascii 30))
  (score uint)
  (notes (string-ascii 200))
)
  (let 
    (
      (current-block stacks-block-height)
      (verification-id (var-get total-verifications))
      (fee (var-get verification-fee))
    )
    (if (>= (stx-get-balance tx-sender) fee)
      (match (map-get? products product-id)
        product
        (begin
          (try! (stx-transfer? fee tx-sender (as-contract tx-sender)))
          (var-set contract-balance (+ (var-get contract-balance) fee))
          (map-set verifications verification-id
            {
              product-id: product-id,
              verifier: tx-sender,
              verification-date: current-block,
              verification-type: verification-type,
              score: score,
              notes: notes
            }
          )
          (update-product-verification-count product-id)
          (var-set total-verifications (+ verification-id u1))
          (if (>= score u80)
            (certify-product product-id verification-type)
            (ok true)
          )
        )
        err-product-not-found
      )
      err-insufficient-balance
    )
  )
)

(define-public (add-certification 
  (cert-id (string-ascii 100))
  (product-id (string-ascii 100))
  (certification-type (string-ascii 30))
  (expiry-date uint)
  (verification-hash (buff 32))
)
  (let ((current-block stacks-block-height))
    (if (is-some (map-get? products product-id))
      (ok (map-set certifications cert-id
        {
          product-id: product-id,
          certifier: tx-sender,
          certification-type: certification-type,
          issue-date: current-block,
          expiry-date: expiry-date,
          verification-hash: verification-hash,
          is-valid: true
        }
      ))
      err-product-not-found
    )
  )
)

(define-public (revoke-certification (cert-id (string-ascii 100)))
  (match (map-get? certifications cert-id)
    certification
    (if (is-eq (get certifier certification) tx-sender)
      (ok (map-set certifications cert-id
        (merge certification { is-valid: false })
      ))
      err-not-authorized
    )
    err-invalid-certification
  )
)

(define-public (update-verification-fee (new-fee uint))
  (if (is-eq tx-sender contract-owner)
    (ok (var-set verification-fee new-fee))
    err-not-authorized
  )
)

(define-public (withdraw-fees (amount uint))
  (if (is-eq tx-sender contract-owner)
    (if (<= amount (var-get contract-balance))
      (begin
        (try! (as-contract (stx-transfer? amount tx-sender contract-owner)))
        (var-set contract-balance (- (var-get contract-balance) amount))
        (ok true)
      )
      err-insufficient-balance
    )
    err-not-authorized
  )
)

(define-public (place-bid 
  (product-id (string-ascii 100))
  (bid-amount uint)
  (quantity uint)
  (expiry-blocks uint)
)
  (let 
    (
      (current-block stacks-block-height)
      (bid-id (var-get total-bids))
      (expiry-block (+ current-block expiry-blocks))
    )
    (if (and (> bid-amount u0) (> quantity u0) (is-some (map-get? products product-id)))
      (begin
        (try! (stx-transfer? bid-amount tx-sender (as-contract tx-sender)))
        (map-set bids bid-id
          {
            product-id: product-id,
            bidder: tx-sender,
            bid-amount: bid-amount,
            quantity: quantity,
            expiry-block: expiry-block,
            is-active: true,
            created-at: current-block
          }
        )
        (update-product-bids product-id bid-id)
        (var-set total-bids (+ bid-id u1))
        (ok bid-id)
      )
      err-invalid-bid
    )
  )
)

(define-public (accept-bid (bid-id uint))
  (match (map-get? bids bid-id)
    bid
    (match (map-get? products (get product-id bid))
      product
      (if (and 
            (is-eq tx-sender (get producer product))
            (get is-active bid)
            (> (get expiry-block bid) stacks-block-height)
            (>= (get units-available product) (get quantity bid))
          )
        (let 
          (
            (marketplace-fee (/ (* (get bid-amount bid) (var-get marketplace-fee-rate)) u10000))
            (producer-payment (- (get bid-amount bid) marketplace-fee))
            (new-stock (- (get units-available product) (get quantity bid)))
          )
          (begin
            (try! (as-contract (stx-transfer? producer-payment tx-sender (get producer product))))
            (var-set contract-balance (+ (var-get contract-balance) marketplace-fee))
            (map-set bids bid-id (merge bid { is-active: false }))
            (map-set products (get product-id bid)
              (merge product { units-available: new-stock })
            )
            (ok true)
          )
        )
        err-invalid-bid
      )
      err-product-not-found
    )
    err-bid-not-found
  )
)

(define-public (cancel-bid (bid-id uint))
  (match (map-get? bids bid-id)
    bid
    (if (or (is-eq tx-sender (get bidder bid)) (<= (get expiry-block bid) stacks-block-height))
      (begin
        (try! (as-contract (stx-transfer? (get bid-amount bid) tx-sender (get bidder bid))))
        (map-set bids bid-id (merge bid { is-active: false }))
        (ok true)
      )
      err-not-authorized
    )
    err-bid-not-found
  )
)

(define-public (submit-review 
  (product-id (string-ascii 100))
  (bid-id uint)
  (rating uint)
  (comment (string-ascii 500))
)
  (let 
    (
      (review-id (var-get total-reviews))
      (current-block stacks-block-height)
      (review-key { buyer: tx-sender, product-id: product-id })
    )
    (asserts! (and (> rating u0) (<= rating u100)) err-invalid-rating)
    (asserts! (not (has-reviewed tx-sender product-id)) err-already-reviewed)
    (match (map-get? bids bid-id)
      bid
      (match (map-get? products product-id)
        product
        (if (and 
              (is-eq (get product-id bid) product-id)
              (is-eq (get bidder bid) tx-sender)
              (not (get is-active bid))
            )
          (begin
            (map-set reviews review-id
              {
                product-id: product-id,
                reviewer: tx-sender,
                bid-id: bid-id,
                rating: rating,
                comment: comment,
                created-at: current-block,
                is-verified-purchase: true
              }
            )
            (update-product-reviews-list product-id review-id)
            (map-set buyer-product-reviews review-key review-id)
            (var-set total-reviews (+ review-id u1))
            (ok review-id)
          )
          err-not-authorized
        )
        err-product-not-found
      )
      err-bid-not-found
    )
  )
)

(define-public (respond-to-review (review-id uint) (response (string-ascii 500)))
  (match (map-get? reviews review-id)
    review
    (match (map-get? products (get product-id review))
      product
      (if (is-eq tx-sender (get producer product))
        (let ((current-block stacks-block-height))
          (ok (map-set review-responses review-id
            {
              review-id: review-id,
              responder: tx-sender,
              response: response,
              created-at: current-block
            }
          ))
        )
        err-not-authorized
      )
      err-product-not-found
    )
    err-review-not-found
  )
)

(define-private (update-producer-product-count (producer principal))
  (match (map-get? producers producer)
    producer-data
    (map-set producers producer
      (merge producer-data 
        { 
          total-products: (+ (get total-products producer-data) u1),
          reputation-score: (+ (get reputation-score producer-data) u5)
        }
      )
    )
    false
  )
)

(define-private (update-product-verification-count (product-id (string-ascii 100)))
  (match (map-get? products product-id)
    product
    (map-set products product-id
      (merge product 
        { verification-count: (+ (get verification-count product) u1) }
      )
    )
    false
  )
)

(define-private (certify-product (product-id (string-ascii 100)) (cert-type (string-ascii 30)))
  (match (map-get? products product-id)
    product
    (let 
      (
        (updated-product 
          (if (is-eq cert-type "fair-trade")
            (merge product { fair-trade-certified: true })
            (if (is-eq cert-type "organic")
              (merge product { organic-certified: true })
              (if (is-eq cert-type "carbon-neutral")
                (merge product { carbon-neutral: true })
                product
              )
            )
          )
        )
      )
      (ok (map-set products product-id updated-product))
    )
    err-product-not-found
  )
)

(define-private (update-product-bids (product-id (string-ascii 100)) (bid-id uint))
  (match (map-get? product-bids product-id)
    current-bids
    (let ((updated-bids (unwrap-panic (as-max-len? (append current-bids bid-id) u20))))
      (map-set product-bids product-id updated-bids)
    )
    (map-set product-bids product-id (list bid-id))
  )
)

(define-private (get-max-bid (bid-id uint) (current-max uint))
  (match (map-get? bids bid-id)
    bid
    (if (and (get is-active bid) (> (get bid-amount bid) current-max))
      (get bid-amount bid)
      current-max
    )
    current-max
  )
)

(define-private (update-product-reviews-list (product-id (string-ascii 100)) (review-id uint))
  (match (map-get? product-reviews product-id)
    current-reviews
    (let ((updated-reviews (unwrap-panic (as-max-len? (append current-reviews review-id) u50))))
      (map-set product-reviews product-id updated-reviews)
    )
    (map-set product-reviews product-id (list review-id))
  )
)

(define-private (sum-ratings (review-id uint) (total uint))
  (match (map-get? reviews review-id)
    review (+ total (get rating review))
    total
  )
)
