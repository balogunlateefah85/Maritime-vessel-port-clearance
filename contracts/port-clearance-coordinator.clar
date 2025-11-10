;; Maritime Vessel Port Clearance Coordinator
;; Manages customs clearance, cargo manifests, crew documentation, and port approvals

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-missing-documents (err u105))
(define-constant err-invalid-vessel (err u106))
(define-constant err-clearance-expired (err u107))

;; Data Variables
(define-data-var clearance-counter uint u0)
(define-data-var vessel-counter uint u0)

;; Data Maps

;; Vessel Registry
(define-map vessels
    { vessel-id: uint }
    {
        owner: principal,
        vessel-name: (string-ascii 100),
        imo-number: (string-ascii 20),
        flag-state: (string-ascii 50),
        vessel-type: (string-ascii 50),
        gross-tonnage: uint,
        registration-date: uint,
        active: bool
    }
)

;; Clearance Requests
(define-map clearance-requests
    { clearance-id: uint }
    {
        vessel-id: uint,
        port-name: (string-ascii 100),
        arrival-date: uint,
        departure-date: uint,
        purpose: (string-ascii 200),
        status: (string-ascii 20),
        requester: principal,
        submission-date: uint,
        approval-date: (optional uint),
        approved-by: (optional principal)
    }
)

;; Customs Documentation
(define-map customs-documents
    { clearance-id: uint, doc-type: (string-ascii 50) }
    {
        document-hash: (buff 32),
        submission-date: uint,
        verified: bool,
        verified-by: (optional principal),
        verification-date: (optional uint)
    }
)

;; Crew Documentation
(define-map crew-documents
    { clearance-id: uint, crew-member-id: uint }
    {
        crew-name: (string-ascii 100),
        passport-number: (string-ascii 50),
        nationality: (string-ascii 50),
        role: (string-ascii 50),
        document-hash: (buff 32),
        verified: bool,
        verification-date: (optional uint)
    }
)

;; Cargo Manifests
(define-map cargo-manifests
    { clearance-id: uint, cargo-id: uint }
    {
        cargo-description: (string-ascii 200),
        cargo-type: (string-ascii 50),
        weight: uint,
        quantity: uint,
        hazardous: bool,
        un-number: (optional (string-ascii 10)),
        manifest-hash: (buff 32),
        verified: bool
    }
)

;; Port Authorities (authorized approvers)
(define-map port-authorities
    { authority: principal }
    {
        port-name: (string-ascii 100),
        active: bool,
        registration-date: uint
    }
)

;; Vessel owner mapping
(define-map vessel-owners
    { owner: principal, vessel-id: uint }
    { active: bool }
)

;; Clearance approvals tracking
(define-map clearance-approvals
    { clearance-id: uint }
    {
        customs-approved: bool,
        port-approved: bool,
        health-approved: bool,
        security-approved: bool
    }
)

;; Private Functions

(define-private (is-vessel-owner (vessel-id uint) (caller principal))
    (match (map-get? vessels { vessel-id: vessel-id })
        vessel (is-eq (get owner vessel) caller)
        false
    )
)

(define-private (is-port-authority (caller principal))
    (match (map-get? port-authorities { authority: caller })
        authority (get active authority)
        false
    )
)

(define-private (is-clearance-complete (clearance-id uint))
    (match (map-get? clearance-approvals { clearance-id: clearance-id })
        approvals (and 
            (get customs-approved approvals)
            (get port-approved approvals)
            (get health-approved approvals)
            (get security-approved approvals)
        )
        false
    )
)

;; Read-Only Functions

(define-read-only (get-vessel-info (vessel-id uint))
    (ok (map-get? vessels { vessel-id: vessel-id }))
)

(define-read-only (get-clearance-status (clearance-id uint))
    (ok (map-get? clearance-requests { clearance-id: clearance-id }))
)

(define-read-only (get-customs-document (clearance-id uint) (doc-type (string-ascii 50)))
    (ok (map-get? customs-documents { clearance-id: clearance-id, doc-type: doc-type }))
)

(define-read-only (get-crew-document (clearance-id uint) (crew-member-id uint))
    (ok (map-get? crew-documents { clearance-id: clearance-id, crew-member-id: crew-member-id }))
)

(define-read-only (get-cargo-manifest (clearance-id uint) (cargo-id uint))
    (ok (map-get? cargo-manifests { clearance-id: clearance-id, cargo-id: cargo-id }))
)

(define-read-only (get-approval-status (clearance-id uint))
    (ok (map-get? clearance-approvals { clearance-id: clearance-id }))
)

(define-read-only (is-authority (authority principal))
    (ok (is-port-authority authority))
)

(define-read-only (get-vessel-count)
    (ok (var-get vessel-counter))
)

(define-read-only (get-clearance-count)
    (ok (var-get clearance-counter))
)

;; Public Functions

;; Register a new vessel
(define-public (register-vessel 
    (vessel-name (string-ascii 100))
    (imo-number (string-ascii 20))
    (flag-state (string-ascii 50))
    (vessel-type (string-ascii 50))
    (gross-tonnage uint))
    
    (let
        (
            (new-vessel-id (+ (var-get vessel-counter) u1))
        )
        (map-set vessels
            { vessel-id: new-vessel-id }
            {
                owner: tx-sender,
                vessel-name: vessel-name,
                imo-number: imo-number,
                flag-state: flag-state,
                vessel-type: vessel-type,
                gross-tonnage: gross-tonnage,
                registration-date: block-height,
                active: true
            }
        )
        (map-set vessel-owners
            { owner: tx-sender, vessel-id: new-vessel-id }
            { active: true }
        )
        (var-set vessel-counter new-vessel-id)
        (ok new-vessel-id)
    )
)

;; Submit clearance request
(define-public (submit-clearance-request
    (vessel-id uint)
    (port-name (string-ascii 100))
    (arrival-date uint)
    (departure-date uint)
    (purpose (string-ascii 200)))
    
    (let
        (
            (new-clearance-id (+ (var-get clearance-counter) u1))
        )
        (asserts! (is-vessel-owner vessel-id tx-sender) err-unauthorized)
        (asserts! (is-some (map-get? vessels { vessel-id: vessel-id })) err-invalid-vessel)
        
        (map-set clearance-requests
            { clearance-id: new-clearance-id }
            {
                vessel-id: vessel-id,
                port-name: port-name,
                arrival-date: arrival-date,
                departure-date: departure-date,
                purpose: purpose,
                status: "pending",
                requester: tx-sender,
                submission-date: block-height,
                approval-date: none,
                approved-by: none
            }
        )
        
        (map-set clearance-approvals
            { clearance-id: new-clearance-id }
            {
                customs-approved: false,
                port-approved: false,
                health-approved: false,
                security-approved: false
            }
        )
        
        (var-set clearance-counter new-clearance-id)
        (ok new-clearance-id)
    )
)

;; Submit customs documentation
(define-public (submit-customs-docs
    (clearance-id uint)
    (doc-type (string-ascii 50))
    (document-hash (buff 32)))
    
    (let
        (
            (clearance (unwrap! (map-get? clearance-requests { clearance-id: clearance-id }) err-not-found))
        )
        (asserts! (is-eq (get requester clearance) tx-sender) err-unauthorized)
        
        (map-set customs-documents
            { clearance-id: clearance-id, doc-type: doc-type }
            {
                document-hash: document-hash,
                submission-date: block-height,
                verified: false,
                verified-by: none,
                verification-date: none
            }
        )
        (ok true)
    )
)

;; Add crew documentation
(define-public (add-crew-document
    (clearance-id uint)
    (crew-member-id uint)
    (crew-name (string-ascii 100))
    (passport-number (string-ascii 50))
    (nationality (string-ascii 50))
    (role (string-ascii 50))
    (document-hash (buff 32)))
    
    (let
        (
            (clearance (unwrap! (map-get? clearance-requests { clearance-id: clearance-id }) err-not-found))
        )
        (asserts! (is-eq (get requester clearance) tx-sender) err-unauthorized)
        
        (map-set crew-documents
            { clearance-id: clearance-id, crew-member-id: crew-member-id }
            {
                crew-name: crew-name,
                passport-number: passport-number,
                nationality: nationality,
                role: role,
                document-hash: document-hash,
                verified: false,
                verification-date: none
            }
        )
        (ok true)
    )
)

;; Add cargo to manifest
(define-public (add-cargo-manifest
    (clearance-id uint)
    (cargo-id uint)
    (cargo-description (string-ascii 200))
    (cargo-type (string-ascii 50))
    (weight uint)
    (quantity uint)
    (hazardous bool)
    (un-number (optional (string-ascii 10)))
    (manifest-hash (buff 32)))
    
    (let
        (
            (clearance (unwrap! (map-get? clearance-requests { clearance-id: clearance-id }) err-not-found))
        )
        (asserts! (is-eq (get requester clearance) tx-sender) err-unauthorized)
        
        (map-set cargo-manifests
            { clearance-id: clearance-id, cargo-id: cargo-id }
            {
                cargo-description: cargo-description,
                cargo-type: cargo-type,
                weight: weight,
                quantity: quantity,
                hazardous: hazardous,
                un-number: un-number,
                manifest-hash: manifest-hash,
                verified: false
            }
        )
        (ok true)
    )
)

;; Register port authority
(define-public (register-port-authority
    (authority principal)
    (port-name (string-ascii 100)))
    
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set port-authorities
            { authority: authority }
            {
                port-name: port-name,
                active: true,
                registration-date: block-height
            }
        )
        (ok true)
    )
)

;; Approve customs clearance
(define-public (approve-customs (clearance-id uint))
    (let
        (
            (approvals (unwrap! (map-get? clearance-approvals { clearance-id: clearance-id }) err-not-found))
        )
        (asserts! (is-port-authority tx-sender) err-unauthorized)
        
        (map-set clearance-approvals
            { clearance-id: clearance-id }
            (merge approvals { customs-approved: true })
        )
        (ok true)
    )
)

;; Approve port clearance
(define-public (approve-port (clearance-id uint))
    (let
        (
            (approvals (unwrap! (map-get? clearance-approvals { clearance-id: clearance-id }) err-not-found))
        )
        (asserts! (is-port-authority tx-sender) err-unauthorized)
        
        (map-set clearance-approvals
            { clearance-id: clearance-id }
            (merge approvals { port-approved: true })
        )
        (ok true)
    )
)

;; Approve health clearance
(define-public (approve-health (clearance-id uint))
    (let
        (
            (approvals (unwrap! (map-get? clearance-approvals { clearance-id: clearance-id }) err-not-found))
        )
        (asserts! (is-port-authority tx-sender) err-unauthorized)
        
        (map-set clearance-approvals
            { clearance-id: clearance-id }
            (merge approvals { health-approved: true })
        )
        (ok true)
    )
)

;; Approve security clearance
(define-public (approve-security (clearance-id uint))
    (let
        (
            (approvals (unwrap! (map-get? clearance-approvals { clearance-id: clearance-id }) err-not-found))
        )
        (asserts! (is-port-authority tx-sender) err-unauthorized)
        
        (map-set clearance-approvals
            { clearance-id: clearance-id }
            (merge approvals { security-approved: true })
        )
        (ok true)
    )
)

;; Finalize clearance (only when all approvals are complete)
(define-public (finalize-clearance (clearance-id uint))
    (let
        (
            (clearance (unwrap! (map-get? clearance-requests { clearance-id: clearance-id }) err-not-found))
        )
        (asserts! (is-port-authority tx-sender) err-unauthorized)
        (asserts! (is-clearance-complete clearance-id) err-invalid-status)
        
        (map-set clearance-requests
            { clearance-id: clearance-id }
            (merge clearance {
                status: "approved",
                approval-date: (some block-height),
                approved-by: (some tx-sender)
            })
        )
        (ok true)
    )
)

;; Verify customs document
(define-public (verify-customs-document
    (clearance-id uint)
    (doc-type (string-ascii 50)))
    
    (let
        (
            (document (unwrap! (map-get? customs-documents { clearance-id: clearance-id, doc-type: doc-type }) err-not-found))
        )
        (asserts! (is-port-authority tx-sender) err-unauthorized)
        
        (map-set customs-documents
            { clearance-id: clearance-id, doc-type: doc-type }
            (merge document {
                verified: true,
                verified-by: (some tx-sender),
                verification-date: (some block-height)
            })
        )
        (ok true)
    )
)

;; Verify crew document
(define-public (verify-crew-document
    (clearance-id uint)
    (crew-member-id uint))
    
    (let
        (
            (document (unwrap! (map-get? crew-documents { clearance-id: clearance-id, crew-member-id: crew-member-id }) err-not-found))
        )
        (asserts! (is-port-authority tx-sender) err-unauthorized)
        
        (map-set crew-documents
            { clearance-id: clearance-id, crew-member-id: crew-member-id }
            (merge document {
                verified: true,
                verification-date: (some block-height)
            })
        )
        (ok true)
    )
)

;; Verify cargo manifest
(define-public (verify-cargo
    (clearance-id uint)
    (cargo-id uint))
    
    (let
        (
            (cargo (unwrap! (map-get? cargo-manifests { clearance-id: clearance-id, cargo-id: cargo-id }) err-not-found))
        )
        (asserts! (is-port-authority tx-sender) err-unauthorized)
        
        (map-set cargo-manifests
            { clearance-id: clearance-id, cargo-id: cargo-id }
            (merge cargo { verified: true })
        )
        (ok true)
    )
)

;; Reject clearance
(define-public (reject-clearance 
    (clearance-id uint)
    (reason (string-ascii 200)))
    
    (let
        (
            (clearance (unwrap! (map-get? clearance-requests { clearance-id: clearance-id }) err-not-found))
        )
        (asserts! (is-port-authority tx-sender) err-unauthorized)
        
        (map-set clearance-requests
            { clearance-id: clearance-id }
            (merge clearance { status: "rejected" })
        )
        (ok true)
    )
)

