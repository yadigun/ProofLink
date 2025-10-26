;; title: ProofLink
;; version: 1.0.0
;; summary: Decentralized identity attestation system for verifiable credentials
;; description: A system that issues verifiable credentials (vNFTs) for reputation,
;;              education, or certifications with attestation and revocation capabilities

;; traits
;; We implement SIP-009 NFT standard functions below

;; token definitions
(define-non-fungible-token credential uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-not-found (err u102))
(define-constant err-not-authorized (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-revoked (err u105))
(define-constant err-invalid-issuer (err u106))

;; Credential types
(define-constant CREDENTIAL-TYPE-REPUTATION u1)
(define-constant CREDENTIAL-TYPE-EDUCATION u2)
(define-constant CREDENTIAL-TYPE-CERTIFICATION u3)

;; data vars
(define-data-var last-token-id uint u0)
(define-data-var platform-fee uint u1000000) ;; 1 STX in microSTX

;; data maps
;; Track authorized issuers
(define-map authorized-issuers principal bool)

;; Store credential metadata
(define-map credential-metadata
  uint
  {
    credential-type: uint,
    issuer: principal,
    issued-at: uint,
    expires-at: (optional uint),
    metadata-uri: (string-ascii 256),
    revoked: bool
  }
)

;; Track credentials by owner
(define-map owner-credentials principal (list 100 uint))

;; Track total credentials issued per type
(define-map credentials-by-type uint uint)

;; Track issuer statistics
(define-map issuer-stats
  principal
  {
    total-issued: uint,
    total-revoked: uint
  }
)

;; private functions

(define-private (is-authorized-issuer (issuer principal))
  (default-to false (map-get? authorized-issuers issuer))
)

(define-private (increment-credential-type-count (credential-type uint))
  (let
    (
      (current-count (default-to u0 (map-get? credentials-by-type credential-type)))
    )
    (map-set credentials-by-type credential-type (+ current-count u1))
  )
)

(define-private (update-issuer-stats (issuer principal) (issued bool))
  (let
    (
      (current-stats (default-to {total-issued: u0, total-revoked: u0}
                                  (map-get? issuer-stats issuer)))
    )
    (if issued
      (map-set issuer-stats issuer
        (merge current-stats {total-issued: (+ (get total-issued current-stats) u1)}))
      (map-set issuer-stats issuer
        (merge current-stats {total-revoked: (+ (get total-revoked current-stats) u1)}))
    )
  )
)

(define-private (add-credential-to-owner (owner principal) (token-id uint))
  (let
    (
      (current-credentials (default-to (list) (map-get? owner-credentials owner)))
    )
    (map-set owner-credentials owner (unwrap-panic (as-max-len? (append current-credentials token-id) u100)))
  )
)

;; public functions

;; SIP-009 NFT trait functions
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
  (ok (some (get metadata-uri (unwrap! (map-get? credential-metadata token-id) err-not-found))))
)

(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? credential token-id))
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-token-owner)
    (asserts! (is-some (nft-get-owner? credential token-id)) err-not-found)
    (let
      (
        (metadata (unwrap! (map-get? credential-metadata token-id) err-not-found))
      )
      (asserts! (not (get revoked metadata)) err-revoked)
      (nft-transfer? credential token-id sender recipient)
    )
  )
)

;; Administrative functions
(define-public (add-authorized-issuer (issuer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-issuers issuer true))
  )
)

(define-public (remove-authorized-issuer (issuer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-delete authorized-issuers issuer))
  )
)

(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set platform-fee new-fee))
  )
)

;; Core credential functions
(define-public (issue-credential
    (recipient principal)
    (credential-type uint)
    (metadata-uri (string-ascii 256))
    (expires-at (optional uint))
  )
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
    )
    (asserts! (is-authorized-issuer tx-sender) err-not-authorized)
    (try! (stx-transfer? (var-get platform-fee) tx-sender contract-owner))
    (try! (nft-mint? credential token-id recipient))
    (map-set credential-metadata token-id {
      credential-type: credential-type,
      issuer: tx-sender,
      issued-at: stacks-block-height,
      expires-at: expires-at,
      metadata-uri: metadata-uri,
      revoked: false
    })
    (var-set last-token-id token-id)
    (increment-credential-type-count credential-type)
    (update-issuer-stats tx-sender true)
    (add-credential-to-owner recipient token-id)
    (ok token-id)
  )
)

(define-public (revoke-credential (token-id uint))
  (let
    (
      (metadata (unwrap! (map-get? credential-metadata token-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get issuer metadata)) err-not-authorized)
    (asserts! (not (get revoked metadata)) err-already-exists)
    (map-set credential-metadata token-id (merge metadata {revoked: true}))
    (update-issuer-stats tx-sender false)
    (ok true)
  )
)

(define-public (batch-issue-credentials
    (recipients (list 10 principal))
    (credential-type uint)
    (metadata-uri (string-ascii 256))
    (expires-at (optional uint))
  )
  (begin
    (asserts! (is-authorized-issuer tx-sender) err-not-authorized)
    (ok (map issue-single-credential recipients))
  )
)

(define-private (issue-single-credential (recipient principal))
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
    )
    (unwrap-panic (nft-mint? credential token-id recipient))
    (var-set last-token-id token-id)
    token-id
  )
)

;; read only functions

(define-read-only (is-credential-valid (token-id uint))
  (match (map-get? credential-metadata token-id)
    metadata
      (let
        (
          (is-not-revoked (not (get revoked metadata)))
          (is-not-expired
            (match (get expires-at metadata)
              expiry (< stacks-block-height expiry)
              true
            )
          )
        )
        (ok (and is-not-revoked is-not-expired))
      )
    err-not-found
  )
)

(define-read-only (get-credential-metadata (token-id uint))
  (ok (map-get? credential-metadata token-id))
)

(define-read-only (get-credentials-by-owner (owner principal))
  (ok (default-to (list) (map-get? owner-credentials owner)))
)

(define-read-only (get-credential-type-count (credential-type uint))
  (ok (default-to u0 (map-get? credentials-by-type credential-type)))
)

(define-read-only (get-issuer-statistics (issuer principal))
  (ok (map-get? issuer-stats issuer))
)

(define-read-only (check-issuer-authorization (issuer principal))
  (ok (is-authorized-issuer issuer))
)

(define-read-only (get-platform-fee)
  (ok (var-get platform-fee))
)

;; Initialize contract owner as authorized issuer
(map-set authorized-issuers contract-owner true)
