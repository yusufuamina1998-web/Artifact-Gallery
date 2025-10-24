;; Artifact Gallery - NFT Collection Contract
;; Mint, transfer, and manage unique digital collectibles with metadata and royalties

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-token (err u104))
(define-constant err-not-approved (err u105))

;; Data Variables
(define-data-var token-counter uint u0)
(define-data-var base-uri (string-ascii 256) "ipfs://")
(define-data-var collection-name (string-ascii 64) "Artifact Gallery")
(define-data-var collection-symbol (string-ascii 10) "ARTGAL")
(define-data-var royalty-percentage uint u500) ;; 5%

;; Data Maps
(define-map tokens
    uint
    {
        owner: principal,
        creator: principal,
        token-uri: (string-ascii 256),
        minted-at: uint,
        is-listed: bool,
        price: uint
    }
)

(define-map token-metadata
    uint
    {
        name: (string-ascii 128),
        description: (string-utf8 512),
        attributes: (string-ascii 256),
        rarity: (string-ascii 32)
    }
)

(define-map token-approvals
    uint
    principal
)

(define-map operator-approvals
    {owner: principal, operator: principal}
    bool
)

(define-map owner-tokens
    principal
    (list 200 uint)
)

(define-map token-sales
    uint
    {
        seller: principal,
        buyer: principal,
        price: uint,
        sold-at: uint
    }
)

(define-map creator-royalties
    principal
    uint
)

;; Read-Only Functions
(define-read-only (get-token (token-id uint))
    (map-get? tokens token-id)
)

(define-read-only (get-token-metadata (token-id uint))
    (map-get? token-metadata token-id)
)

(define-read-only (get-owner (token-id uint))
    (match (get-token token-id)
        token (ok (get owner token))
        (err err-not-found)
    )
)

(define-read-only (get-approved (token-id uint))
    (ok (map-get? token-approvals token-id))
)

(define-read-only (is-approved-for-all (owner principal) (operator principal))
    (ok (default-to false (map-get? operator-approvals {owner: owner, operator: operator})))
)

(define-read-only (get-owner-tokens (owner principal))
    (default-to (list) (map-get? owner-tokens owner))
)

(define-read-only (get-total-supply)
    (ok (var-get token-counter))
)

(define-read-only (get-token-uri (token-id uint))
    (match (get-token token-id)
        token (ok (get token-uri token))
        (err err-not-found)
    )
)

(define-read-only (get-creator-royalties (creator principal))
    (ok (default-to u0 (map-get? creator-royalties creator)))
)

;; Private Functions
(define-private (add-to-owner-tokens (owner principal) (token-id uint))
    (let ((current-list (default-to (list) (map-get? owner-tokens owner))))
        (map-set owner-tokens owner 
            (unwrap-panic (as-max-len? (append current-list token-id) u200))
        )
    )
)

(define-private (remove-from-owner-tokens (owner principal) (token-id uint))
    (let ((current-list (default-to (list) (map-get? owner-tokens owner))))
        (map-set owner-tokens owner 
            (filter remove-token current-list)
        )
    )
)

(define-private (remove-token (id uint))
    (not (is-eq id (var-get token-counter)))
)

(define-private (calculate-royalty (price uint))
    (/ (* price (var-get royalty-percentage)) u10000)
)

;; Public Functions
(define-public (mint 
    (token-uri (string-ascii 256))
    (name (string-ascii 128))
    (description (string-utf8 512))
    (attributes (string-ascii 256))
    (rarity (string-ascii 32))
)
    (let ((token-id (+ (var-get token-counter) u1)))
        (asserts! (> (len token-uri) u0) err-invalid-token)
        
        (map-set tokens token-id {
            owner: tx-sender,
            creator: tx-sender,
            token-uri: token-uri,
            minted-at: stacks-block-height,
            is-listed: false,
            price: u0
        })
        
        (map-set token-metadata token-id {
            name: name,
            description: description,
            attributes: attributes,
            rarity: rarity
        })
        
        (add-to-owner-tokens tx-sender token-id)
        (var-set token-counter token-id)
        
        (ok token-id)
    )
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (let ((token (unwrap! (get-token token-id) err-not-found)))
        (asserts! (is-eq (get owner token) sender) err-unauthorized)
        (asserts! (or 
            (is-eq tx-sender sender)
            (is-eq (some tx-sender) (map-get? token-approvals token-id))
            (default-to false (map-get? operator-approvals {owner: sender, operator: tx-sender}))
        ) err-not-approved)
        
        (map-set tokens token-id
            (merge token {owner: recipient})
        )
        
        (map-delete token-approvals token-id)
        (remove-from-owner-tokens sender token-id)
        (add-to-owner-tokens recipient token-id)
        
        (ok true)
    )
)

(define-public (approve (token-id uint) (approved principal))
    (let ((token (unwrap! (get-token token-id) err-not-found)))
        (asserts! (is-eq tx-sender (get owner token)) err-unauthorized)
        
        (map-set token-approvals token-id approved)
        
        (ok true)
    )
)

(define-public (set-approval-for-all (operator principal) (approved bool))
    (begin
        (map-set operator-approvals 
            {owner: tx-sender, operator: operator}
            approved
        )
        
        (ok true)
    )
)

(define-public (list-for-sale (token-id uint) (price uint))
    (let ((token (unwrap! (get-token token-id) err-not-found)))
        (asserts! (is-eq tx-sender (get owner token)) err-unauthorized)
        (asserts! (> price u0) err-invalid-token)
        
        (map-set tokens token-id
            (merge token {
                is-listed: true,
                price: price
            })
        )
        
        (ok true)
    )
)

(define-public (unlist (token-id uint))
    (let ((token (unwrap! (get-token token-id) err-not-found)))
        (asserts! (is-eq tx-sender (get owner token)) err-unauthorized)
        
        (map-set tokens token-id
            (merge token {
                is-listed: false,
                price: u0
            })
        )
        
        (ok true)
    )
)

(define-public (buy (token-id uint))
    (let (
        (token (unwrap! (get-token token-id) err-not-found))
        (royalty (calculate-royalty (get price token)))
        (seller-payment (- (get price token) royalty))
    )
        (asserts! (get is-listed token) err-not-approved)
        (asserts! (> (get price token) u0) err-invalid-token)
        
        (map-set token-sales token-id {
            seller: (get owner token),
            buyer: tx-sender,
            price: (get price token),
            sold-at: stacks-block-height
        })
        
        (map-set tokens token-id
            (merge token {
                owner: tx-sender,
                is-listed: false,
                price: u0
            })
        )
        
        (map-set creator-royalties (get creator token)
            (+ (default-to u0 (map-get? creator-royalties (get creator token))) royalty)
        )
        
        (remove-from-owner-tokens (get owner token) token-id)
        (add-to-owner-tokens tx-sender token-id)
        
        (ok {
            seller: (get owner token),
            buyer: tx-sender,
            price: (get price token),
            royalty: royalty
        })
    )
)

(define-public (burn (token-id uint))
    (let ((token (unwrap! (get-token token-id) err-not-found)))
        (asserts! (is-eq tx-sender (get owner token)) err-unauthorized)
        
        (map-delete tokens token-id)
        (map-delete token-metadata token-id)
        (map-delete token-approvals token-id)
        (remove-from-owner-tokens tx-sender token-id)
        
        (ok true)
    )
)

(define-public (claim-royalties)
    (let ((royalties (default-to u0 (map-get? creator-royalties tx-sender))))
        (asserts! (> royalties u0) err-invalid-token)
        
        (map-set creator-royalties tx-sender u0)
        
        (ok royalties)
    )
)

(define-public (update-base-uri (new-uri (string-ascii 256)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set base-uri new-uri)
        (ok true)
    )
)

(define-public (update-royalty-percentage (new-percentage uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-percentage u2000) err-invalid-token) ;; Max 20%
        (var-set royalty-percentage new-percentage)
        (ok true)
    )
)