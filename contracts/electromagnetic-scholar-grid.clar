;; electromagnetic-scholar-grid

;; System Administrator Configuration
(define-constant VAULT_OVERSEER tx-sender)

;; Protocol Error Definitions

(define-constant ERR_DOCUMENT_ALREADY_EXISTS (err u302))
(define-constant ERR_MALFORMED_TITLE (err u303))
(define-constant ERR_PERMISSION_DENIED (err u305))
(define-constant ERR_INVALID_CREDENTIALS (err u300))
(define-constant ERR_DOCUMENT_NOT_FOUND (err u301))
(define-constant ERR_INVALID_FILESIZE (err u304))

;; Global Document Counter Management
(define-data-var manuscript-counter uint u0)

;; Core Data Architecture
(define-map quantum-manuscripts
  { manuscript-identifier: uint }
  {
    document-headline: (string-ascii 80),
    creator-address: principal,
    file-dimensions: uint,
    registration-height: uint,
    content-summary: (string-ascii 256),
    classification-tags: (list 8 (string-ascii 40))
  }
)

;; Permission Control Matrix
(define-map viewer-permissions
  { manuscript-identifier: uint, accessor-principal: principal }
  { viewing-authorized: bool }
)

;; Document Classification Validation Logic
(define-private (validate-tag-format (tag (string-ascii 40)))
  (and 
    (> (len tag) u0)
    (< (len tag) u41)
  )
)

;; Tag List Verification Protocol
(define-private (verify-tag-collection (tag-list (list 8 (string-ascii 40))))
  (and
    (> (len tag-list) u0)
    (<= (len tag-list) u8)
    (is-eq (len (filter validate-tag-format tag-list)) (len tag-list))
  )
)

;; Ownership Verification Utility
(define-private (confirm-authorship (manuscript-identifier uint) (claimant principal))
  (match (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier })
    document-record (is-eq (get creator-address document-record) claimant)
    false
  )
)

;; Document Registry Existence Check
(define-private (manuscript-registered (manuscript-identifier uint))
  (is-some (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }))
)

;; File Size Extraction Utility
(define-private (extract-document-size (manuscript-identifier uint))
  (default-to u0 
    (get file-dimensions 
      (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier })
    )
  )
)

;; Content Summary Retrieval Function
(define-public (fetch-manuscript-summary (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) ERR_DOCUMENT_NOT_FOUND))
    )
    (ok (get content-summary document-record))
  )
)

;; Comprehensive Input Validation Suite
(define-public (validate-manuscript-data (headline (string-ascii 80)) (dimensions uint) (summary (string-ascii 256)) (tags (list 8 (string-ascii 40))))
  (begin
    ;; Title Format Verification
    (asserts! (> (len headline) u0) ERR_MALFORMED_TITLE)
    (asserts! (< (len headline) u81) ERR_MALFORMED_TITLE)

    ;; File Size Boundary Checks
    (asserts! (> dimensions u0) ERR_INVALID_FILESIZE)
    (asserts! (< dimensions u2000000000) ERR_INVALID_FILESIZE)

    ;; Summary Length Validation
    (asserts! (> (len summary) u0) ERR_MALFORMED_TITLE)
    (asserts! (< (len summary) u257) ERR_MALFORMED_TITLE)

    ;; Tag Collection Validation
    (asserts! (verify-tag-collection tags) ERR_MALFORMED_TITLE)

    ;; Return success status
    (ok true)
  )
)

;; Minimal Document Information Retrieval
(define-public (get-manuscript-essentials (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) ERR_DOCUMENT_NOT_FOUND))
    )
    ;; Return core identification data
    (ok {
      document-headline: (get document-headline document-record),
      creator-address: (get creator-address document-record)
    })
  )
)

;; Extended Document Metadata Extraction
(define-public (get-manuscript-details (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) ERR_DOCUMENT_NOT_FOUND))
    )
    ;; Compile comprehensive metadata
    (ok {
      headline: (get document-headline document-record),
      creator: (get creator-address document-record),
      dimensions: (get file-dimensions document-record),
      summary: (get content-summary document-record),
      tags: (get classification-tags document-record)
    })
  )
)

;; User Interface Data Generation
(define-public (build-manuscript-presentation (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) ERR_DOCUMENT_NOT_FOUND))
    )
    ;; Generate UI-ready data structure
    (ok {
      page-headline: "Quantum Manuscript Archive",
      document-headline: (get document-headline document-record),
      creator-address: (get creator-address document-record),
      content-summary: (get content-summary document-record),
      classification-tags: (get classification-tags document-record)
    })
  )
)

;; Primary Document Registration Protocol
(define-public (register-new-manuscript (headline (string-ascii 80)) (dimensions uint) (summary (string-ascii 256)) (tags (list 8 (string-ascii 40))))
  (let
    (
      (manuscript-identifier (+ (var-get manuscript-counter) u1))
    )
    ;; Execute comprehensive validation sequence
    (asserts! (> (len headline) u0) ERR_MALFORMED_TITLE)
    (asserts! (< (len headline) u81) ERR_MALFORMED_TITLE)
    (asserts! (> dimensions u0) ERR_INVALID_FILESIZE)
    (asserts! (< dimensions u2000000000) ERR_INVALID_FILESIZE)
    (asserts! (> (len summary) u0) ERR_MALFORMED_TITLE)
    (asserts! (< (len summary) u257) ERR_MALFORMED_TITLE)
    (asserts! (verify-tag-collection tags) ERR_MALFORMED_TITLE)

    ;; Archive document in quantum vault
    (map-insert quantum-manuscripts
      { manuscript-identifier: manuscript-identifier }
      {
        document-headline: headline,
        creator-address: tx-sender,
        file-dimensions: dimensions,
        registration-height: block-height,
        content-summary: summary,
        classification-tags: tags
      }
    )

    ;; Establish creator access privileges
    (map-insert viewer-permissions
      { manuscript-identifier: manuscript-identifier, accessor-principal: tx-sender }
      { viewing-authorized: true }
    )

    ;; Update global identifier counter
    (var-set manuscript-counter manuscript-identifier)
    (ok manuscript-identifier)
  )
)

;; Alternative Document Cataloging Implementation
(define-public (archive-quantum-document (headline (string-ascii 80)) (dimensions uint) (summary (string-ascii 256)) (tags (list 8 (string-ascii 40))))
  (let
    (
      (manuscript-identifier (+ (var-get manuscript-counter) u1))
    )
    ;; Rigorous input validation protocol
    (asserts! (> (len headline) u0) ERR_MALFORMED_TITLE)
    (asserts! (< (len headline) u81) ERR_MALFORMED_TITLE)
    (asserts! (> dimensions u0) ERR_INVALID_FILESIZE)
    (asserts! (< dimensions u2000000000) ERR_INVALID_FILESIZE)
    (asserts! (> (len summary) u0) ERR_MALFORMED_TITLE)
    (asserts! (< (len summary) u257) ERR_MALFORMED_TITLE)
    (asserts! (verify-tag-collection tags) ERR_MALFORMED_TITLE)

    ;; Store in quantum manuscript registry
    (map-insert quantum-manuscripts
      { manuscript-identifier: manuscript-identifier }
      {
        document-headline: headline,
        creator-address: tx-sender,
        file-dimensions: dimensions,
        registration-height: block-height,
        content-summary: summary,
        classification-tags: tags
      }
    )

    ;; Initialize access control settings
    (map-insert viewer-permissions
      { manuscript-identifier: manuscript-identifier, accessor-principal: tx-sender }
      { viewing-authorized: true }
    )

    ;; Advance sequence counter
    (var-set manuscript-counter manuscript-identifier)
    (ok manuscript-identifier)
  )
)

;; Document Revision Management System
(define-public (modify-manuscript-attributes (manuscript-identifier uint) (updated-headline (string-ascii 80)) (updated-dimensions uint) (updated-summary (string-ascii 256)) (updated-tags (list 8 (string-ascii 40))))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) ERR_DOCUMENT_NOT_FOUND))
    )
    ;; Verify document registration status
    (asserts! (manuscript-registered manuscript-identifier) ERR_DOCUMENT_NOT_FOUND)
    ;; Authenticate modification authority
    (asserts! (is-eq (get creator-address document-record) tx-sender) ERR_PERMISSION_DENIED)

    ;; Validate revised content parameters
    (asserts! (> (len updated-headline) u0) ERR_MALFORMED_TITLE)
    (asserts! (< (len updated-headline) u81) ERR_MALFORMED_TITLE)
    (asserts! (> updated-dimensions u0) ERR_INVALID_FILESIZE)
    (asserts! (< updated-dimensions u2000000000) ERR_INVALID_FILESIZE)
    (asserts! (> (len updated-summary) u0) ERR_MALFORMED_TITLE)
    (asserts! (< (len updated-summary) u257) ERR_MALFORMED_TITLE)
    (asserts! (verify-tag-collection updated-tags) ERR_MALFORMED_TITLE)

    ;; Execute attribute modification while preserving immutable data
    (map-set quantum-manuscripts
      { manuscript-identifier: manuscript-identifier }
      (merge document-record { 
        document-headline: updated-headline, 
        file-dimensions: updated-dimensions, 
        content-summary: updated-summary, 
        classification-tags: updated-tags 
      })
    )
    (ok true)
  )
)

;; Archive Removal Protocol
(define-public (remove-manuscript-from-vault (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) ERR_DOCUMENT_NOT_FOUND))
    )
    ;; Confirm document exists in registry
    (asserts! (manuscript-registered manuscript-identifier) ERR_DOCUMENT_NOT_FOUND)
    ;; Verify removal authorization
    (asserts! (is-eq (get creator-address document-record) tx-sender) ERR_PERMISSION_DENIED)

    ;; Execute document purge from quantum vault
    (map-delete quantum-manuscripts { manuscript-identifier: manuscript-identifier })
    (ok true)
  )
)

;; Optimized Metadata Retrieval Functions

;; Basic Document Information Extractor
(define-public (fetch-manuscript-basics (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) ERR_DOCUMENT_NOT_FOUND))
    )
    ;; Return fundamental document properties
    (ok {
      document-headline: (get document-headline document-record),
      creator-address: (get creator-address document-record),
      file-dimensions: (get file-dimensions document-record)
    })
  )
)

;; Enhanced UI Data Generator
(define-public (construct-manuscript-view (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) ERR_DOCUMENT_NOT_FOUND))
    )
    ;; Assemble presentation-ready data object
    (ok {
      headline: (get document-headline document-record),
      creator: (get creator-address document-record),
      dimensions: (get file-dimensions document-record),
      summary: (get content-summary document-record),
      tags: (get classification-tags document-record)
    })
  )
)

;; Performance-Optimized Document Lookup
;; This function provides rapid access to essential manuscript identification
(define-public (query-manuscript-identity (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) ERR_DOCUMENT_NOT_FOUND))
    )
    ;; Return core identification elements for optimal performance
    (ok {
      document-headline: (get document-headline document-record),
      creator-address: (get creator-address document-record)
    })
  )
)

;; Specialized Content Preview Function
;; This utility extracts document summaries for preview functionality
(define-public (extract-manuscript-preview (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) ERR_DOCUMENT_NOT_FOUND))
    )
    (ok (get content-summary document-record))
  )
)

