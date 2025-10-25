;; title: ArtistDistricts
;; version: 1.0.0
;; summary: Creative spaces where digital artists can showcase and sell work
;; description: A smart contract that allows artists to register, create districts (galleries),
;; list artworks for sale, and enables buyers to purchase digital art.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-price (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-not-for-sale (err u106))
(define-constant err-invalid-input (err u107))

;; data vars
(define-data-var district-count uint u0)
(define-data-var artwork-count uint u0)
(define-data-var platform-fee-percentage uint u5) ;; 5% platform fee

;; data maps
;; Artist registry
(define-map artists
  principal
  {
    name: (string-ascii 50),
    bio: (string-utf8 500),
    registered-at: uint,
    active: bool
  }
)

;; Districts (artist galleries/spaces)
(define-map districts
  uint
  {
    district-id: uint,
    owner: principal,
    name: (string-utf8 100),
    description: (string-utf8 500),
    created-at: uint,
    active: bool
  }
)

;; Artist's districts mapping
(define-map artist-districts
  principal
  (list 100 uint)
)

;; Artworks
(define-map artworks
  uint
  {
    artwork-id: uint,
    district-id: uint,
    artist: principal,
    title: (string-utf8 100),
    description: (string-utf8 500),
    ipfs-hash: (string-ascii 100),
    price: uint,
    for-sale: bool,
    created-at: uint,
    owner: principal
  }
)

;; District artworks mapping
(define-map district-artworks
  uint
  (list 200 uint)
)

;; Sales history
(define-map sales
  uint
  {
    artwork-id: uint,
    seller: principal,
    buyer: principal,
    price: uint,
    sold-at: uint
  }
)

;; read only functions

;; Get artist details
(define-read-only (get-artist (artist principal))
  (ok (map-get? artists artist))
)

;; Get district details
(define-read-only (get-district (district-id uint))
  (ok (map-get? districts district-id))
)

;; Get artwork details
(define-read-only (get-artwork (artwork-id uint))
  (ok (map-get? artworks artwork-id))
)

;; Get artist's districts
(define-read-only (get-artist-districts (artist principal))
  (ok (default-to (list) (map-get? artist-districts artist)))
)

;; Get district's artworks
(define-read-only (get-district-artworks (district-id uint))
  (ok (default-to (list) (map-get? district-artworks district-id)))
)

;; Get total districts
(define-read-only (get-district-count)
  (ok (var-get district-count))
)

;; Get total artworks
(define-read-only (get-artwork-count)
  (ok (var-get artwork-count))
)

;; Get platform fee percentage
(define-read-only (get-platform-fee)
  (ok (var-get platform-fee-percentage))
)

;; Check if artist is registered
(define-read-only (is-artist-registered (artist principal))
  (is-some (map-get? artists artist))
)

;; public functions

;; Register as an artist
(define-public (register-artist (name (string-ascii 50)) (bio (string-utf8 500)))
  (let
    (
      (caller tx-sender)
    )
    ;; Check if artist is already registered
    (asserts! (is-none (map-get? artists caller)) err-already-exists)

    ;; Register the artist
    (ok (map-set artists caller {
      name: name,
      bio: bio,
      registered-at: stacks-block-height,
      active: true
    }))
  )
)

;; Update artist profile
(define-public (update-artist-profile (name (string-ascii 50)) (bio (string-utf8 500)))
  (let
    (
      (caller tx-sender)
      (artist-data (unwrap! (map-get? artists caller) err-not-found))
    )
    ;; Update artist profile
    (ok (map-set artists caller (merge artist-data {
      name: name,
      bio: bio
    })))
  )
)

;; Create a district (gallery)
(define-public (create-district (name (string-utf8 100)) (description (string-utf8 500)))
  (let
    (
      (caller tx-sender)
      (new-district-id (+ (var-get district-count) u1))
      (current-districts (default-to (list) (map-get? artist-districts caller)))
    )
    ;; Check if artist is registered
    (asserts! (is-artist-registered caller) err-unauthorized)

    ;; Create the district
    (map-set districts new-district-id {
      district-id: new-district-id,
      owner: caller,
      name: name,
      description: description,
      created-at: stacks-block-height,
      active: true
    })

    ;; Add district to artist's districts
    (map-set artist-districts caller (unwrap-panic (as-max-len? (append current-districts new-district-id) u100)))

    ;; Increment district count
    (var-set district-count new-district-id)

    (ok new-district-id)
  )
)

;; Update district
(define-public (update-district (district-id uint) (name (string-utf8 100)) (description (string-utf8 500)))
  (let
    (
      (caller tx-sender)
      (district-data (unwrap! (map-get? districts district-id) err-not-found))
    )
    ;; Check if caller is the district owner
    (asserts! (is-eq caller (get owner district-data)) err-unauthorized)

    ;; Update the district
    (ok (map-set districts district-id (merge district-data {
      name: name,
      description: description
    })))
  )
)

;; Create artwork
(define-public (create-artwork
  (district-id uint)
  (title (string-utf8 100))
  (description (string-utf8 500))
  (ipfs-hash (string-ascii 100))
  (price uint))
  (let
    (
      (caller tx-sender)
      (new-artwork-id (+ (var-get artwork-count) u1))
      (district-data (unwrap! (map-get? districts district-id) err-not-found))
      (current-artworks (default-to (list) (map-get? district-artworks district-id)))
    )
    ;; Check if caller is the district owner
    (asserts! (is-eq caller (get owner district-data)) err-unauthorized)

    ;; Check if price is valid
    (asserts! (> price u0) err-invalid-price)

    ;; Create the artwork
    (map-set artworks new-artwork-id {
      artwork-id: new-artwork-id,
      district-id: district-id,
      artist: caller,
      title: title,
      description: description,
      ipfs-hash: ipfs-hash,
      price: price,
      for-sale: true,
      created-at: stacks-block-height,
      owner: caller
    })

    ;; Add artwork to district's artworks
    (map-set district-artworks district-id (unwrap-panic (as-max-len? (append current-artworks new-artwork-id) u200)))

    ;; Increment artwork count
    (var-set artwork-count new-artwork-id)

    (ok new-artwork-id)
  )
)

;; Update artwork
(define-public (update-artwork
  (artwork-id uint)
  (title (string-utf8 100))
  (description (string-utf8 500))
  (price uint)
  (for-sale bool))
  (let
    (
      (caller tx-sender)
      (artwork-data (unwrap! (map-get? artworks artwork-id) err-not-found))
    )
    ;; Check if caller is the artwork owner
    (asserts! (is-eq caller (get owner artwork-data)) err-unauthorized)

    ;; Check if price is valid
    (asserts! (> price u0) err-invalid-price)

    ;; Update the artwork
    (ok (map-set artworks artwork-id (merge artwork-data {
      title: title,
      description: description,
      price: price,
      for-sale: for-sale
    })))
  )
)

;; Purchase artwork
(define-public (purchase-artwork (artwork-id uint))
  (let
    (
      (caller tx-sender)
      (artwork-data (unwrap! (map-get? artworks artwork-id) err-not-found))
      (seller (get owner artwork-data))
      (price (get price artwork-data))
      (platform-fee (/ (* price (var-get platform-fee-percentage)) u100))
      (seller-amount (- price platform-fee))
    )
    ;; Check if artwork is for sale
    (asserts! (get for-sale artwork-data) err-not-for-sale)

    ;; Check if buyer is not the seller
    (asserts! (not (is-eq caller seller)) err-unauthorized)

    ;; Transfer payment to seller
    (try! (stx-transfer? seller-amount caller seller))

    ;; Transfer platform fee to contract owner
    (try! (stx-transfer? platform-fee caller contract-owner))

    ;; Update artwork ownership and mark as not for sale
    (map-set artworks artwork-id (merge artwork-data {
      owner: caller,
      for-sale: false
    }))

    ;; Record sale
    (map-set sales artwork-id {
      artwork-id: artwork-id,
      seller: seller,
      buyer: caller,
      price: price,
      sold-at: stacks-block-height
    })

    (ok true)
  )
)

;; Resell artwork
(define-public (resell-artwork (artwork-id uint) (new-price uint))
  (let
    (
      (caller tx-sender)
      (artwork-data (unwrap! (map-get? artworks artwork-id) err-not-found))
    )
    ;; Check if caller is the artwork owner
    (asserts! (is-eq caller (get owner artwork-data)) err-unauthorized)

    ;; Check if price is valid
    (asserts! (> new-price u0) err-invalid-price)

    ;; Update the artwork to be for sale with new price
    (ok (map-set artworks artwork-id (merge artwork-data {
      price: new-price,
      for-sale: true
    })))
  )
)

;; Admin function to update platform fee (only contract owner)
(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u20) err-invalid-input) ;; Max 20% fee
    (ok (var-set platform-fee-percentage new-fee))
  )
)
