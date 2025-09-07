;; Vortex Partnership Engine
;; =====================================================
;; SYSTEM STATUS CODES FOR PROTOCOL OPERATIONS
;; =====================================================

(define-constant MISSING-RECORD-ERROR (err u404))
(define-constant INVALID-NAME-INPUT (err u410))
(define-constant REGION-VALIDATION-ERROR (err u411))
(define-constant BIO-VALIDATION-ERROR (err u412))
(define-constant PROJECT-VALIDATION-ERROR (err u413))
(define-constant NO-DATA-PROVIDED (err u414))
(define-constant RECORD-EXISTS-ERROR (err u409))

;; =====================================================
;; DATA STORAGE MAPS FOR PROTOCOL PARTICIPANTS
;; =====================================================

;; Storage for individual contributor profiles in the protocol
(define-map contributor-profiles
    principal
    {
        display-name: (string-ascii 100),
        skill-set: (list 10 (string-ascii 50)),
        location-info: (string-ascii 100),
        profile-description: (string-ascii 500)
    }
)

;; Storage for organization entities within the protocol network
(define-map organization-registry
    principal
    {
        company-name: (string-ascii 100),
        industry-type: (string-ascii 50),
        location-info: (string-ascii 100)
    }
)

;; Storage for project listings and collaboration opportunities
(define-map project-listings
    principal
    {
        title-text: (string-ascii 100),
        description-content: (string-ascii 500),
        creator-address: principal,
        location-info: (string-ascii 100),
        required-skills: (list 10 (string-ascii 50))
    }
)

;; =====================================================
;; READ FUNCTIONS FOR DATA RETRIEVAL
;; =====================================================

;; Function to get project information by principal identifier
(define-read-only (get-project-info (project-id principal))
    (match (map-get? project-listings project-id)
        found-project (ok found-project)
        MISSING-RECORD-ERROR
    )
)

;; =====================================================
;; CONTRIBUTOR PROFILE MANAGEMENT FUNCTIONS
;; =====================================================

;; Function to register new contributor in the protocol
(define-public (register-contributor-profile
    (display-name (string-ascii 100))
    (skill-set (list 10 (string-ascii 50)))
    (location-info (string-ascii 100))
    (profile-description (string-ascii 500)))
    (let
        (
            (caller-principal tx-sender)
            (current-profile (map-get? contributor-profiles caller-principal))
        )
        ;; Check if profile already exists
        (if (is-none current-profile)
            (begin
                ;; Validate all required fields are not empty
                (if (or (is-eq display-name "")
                        (is-eq location-info "")
                        (is-eq (len skill-set) u0)
                        (is-eq profile-description ""))
                    (err BIO-VALIDATION-ERROR)
                    (begin
                        ;; Store new contributor profile
                        (map-set contributor-profiles caller-principal
                            {
                                display-name: display-name,
                                skill-set: skill-set,
                                location-info: location-info,
                                profile-description: profile-description
                            }
                        )
                        (ok "Contributor profile registered successfully in protocol.")
                    )
                )
            )
            (err RECORD-EXISTS-ERROR)
        )
    )
)

;; Function to modify existing contributor profile information
(define-public (update-contributor-profile
    (display-name (string-ascii 100))
    (skill-set (list 10 (string-ascii 50)))
    (location-info (string-ascii 100))
    (profile-description (string-ascii 500)))
    (let
        (
            (caller-principal tx-sender)
            (current-profile (map-get? contributor-profiles caller-principal))
        )
        ;; Verify profile exists before updating
        (if (is-some current-profile)
            (begin
                ;; Validate all required fields are not empty
                (if (or (is-eq display-name "")
                        (is-eq location-info "")
                        (is-eq (len skill-set) u0)
                        (is-eq profile-description ""))
                    (err BIO-VALIDATION-ERROR)
                    (begin
                        ;; Update existing contributor profile
                        (map-set contributor-profiles caller-principal
                            {
                                display-name: display-name,
                                skill-set: skill-set,
                                location-info: location-info,
                                profile-description: profile-description
                            }
                        )
                        (ok "Contributor profile updated successfully in protocol.")
                    )
                )
            )
            (err MISSING-RECORD-ERROR)
        )
    )
)

;; Function to remove contributor profile from protocol
(define-public (remove-contributor-profile)
    (let
        (
            (caller-principal tx-sender)
            (current-profile (map-get? contributor-profiles caller-principal))
        )
        ;; Verify profile exists before deletion
        (if (is-some current-profile)
            (begin
                ;; Delete contributor profile from storage
                (map-delete contributor-profiles caller-principal)
                (ok "Contributor profile removed successfully from protocol.")
            )
            (err MISSING-RECORD-ERROR)
        )
    )
)

;; =====================================================
;; ORGANIZATION REGISTRY MANAGEMENT FUNCTIONS
;; =====================================================

;; Function to register new organization in the protocol
(define-public (register-organization-entity
    (company-name (string-ascii 100))
    (industry-type (string-ascii 50))
    (location-info (string-ascii 100)))
    (let
        (
            (caller-principal tx-sender)
            (current-org (map-get? organization-registry caller-principal))
        )
        ;; Check if organization already exists
        (if (is-none current-org)
            (begin
                ;; Validate all required fields are not empty
                (if (or (is-eq company-name "")
                        (is-eq industry-type "")
                        (is-eq location-info ""))
                    (err REGION-VALIDATION-ERROR)
                    (begin
                        ;; Store new organization entity
                        (map-set organization-registry caller-principal
                            {
                                company-name: company-name,
                                industry-type: industry-type,
                                location-info: location-info
                            }
                        )
                        (ok "Organization entity registered successfully in protocol.")
                    )
                )
            )
            (err RECORD-EXISTS-ERROR)
        )
    )
)

;; Function to modify existing organization information
(define-public (update-organization-entity
    (company-name (string-ascii 100))
    (industry-type (string-ascii 50))
    (location-info (string-ascii 100)))
    (let
        (
            (caller-principal tx-sender)
            (current-org (map-get? organization-registry caller-principal))
        )
        ;; Verify organization exists before updating
        (if (is-some current-org)
            (begin
                ;; Validate all required fields are not empty
                (if (or (is-eq company-name "")
                        (is-eq industry-type "")
                        (is-eq location-info ""))
                    (err REGION-VALIDATION-ERROR)
                    (begin
                        ;; Update existing organization entity
                        (map-set organization-registry caller-principal
                            {
                                company-name: company-name,
                                industry-type: industry-type,
                                location-info: location-info
                            }
                        )
                        (ok "Organization entity updated successfully in protocol.")
                    )
                )
            )
            (err MISSING-RECORD-ERROR)
        )
    )
)

;; Function to remove organization from protocol registry
(define-public (remove-organization-entity)
    (let
        (
            (caller-principal tx-sender)
            (current-org (map-get? organization-registry caller-principal))
        )
        ;; Verify organization exists before deletion
        (if (is-some current-org)
            (begin
                ;; Delete organization entity from storage
                (map-delete organization-registry caller-principal)
                (ok "Organization entity removed successfully from protocol.")
            )
            (err MISSING-RECORD-ERROR)
        )
    )
)

;; =====================================================
;; PROJECT LISTING MANAGEMENT FUNCTIONS
;; =====================================================

;; Function to create new project listing in protocol
(define-public (create-project-listing
    (title-text (string-ascii 100))
    (description-content (string-ascii 500))
    (location-info (string-ascii 100))
    (required-skills (list 10 (string-ascii 50))))
    (let
        (
            (caller-principal tx-sender)
            (current-project (map-get? project-listings caller-principal))
        )
        ;; Check if project listing already exists
        (if (is-none current-project)
            (begin
                ;; Validate all required fields are not empty
                (if (or (is-eq title-text "")
                        (is-eq description-content "")
                        (is-eq location-info "")
                        (is-eq (len required-skills) u0))
                    (err PROJECT-VALIDATION-ERROR)
                    (begin
                        ;; Store new project listing
                        (map-set project-listings caller-principal
                            {
                                title-text: title-text,
                                description-content: description-content,
                                creator-address: caller-principal,
                                location-info: location-info,
                                required-skills: required-skills
                            }
                        )
                        (ok "Project listing created successfully in protocol.")
                    )
                )
            )
            (err RECORD-EXISTS-ERROR)
        )
    )
)

;; Function to modify existing project listing information
(define-public (update-project-listing
    (title-text (string-ascii 100))
    (description-content (string-ascii 500))
    (location-info (string-ascii 100))
    (required-skills (list 10 (string-ascii 50))))
    (let
        (
            (caller-principal tx-sender)
            (current-project (map-get? project-listings caller-principal))
        )
        ;; Verify project listing exists before updating
        (if (is-some current-project)
            (begin
                ;; Validate all required fields are not empty
                (if (or (is-eq title-text "")
                        (is-eq description-content "")
                        (is-eq location-info "")
                        (is-eq (len required-skills) u0))
                    (err PROJECT-VALIDATION-ERROR)
                    (begin
                        ;; Update existing project listing
                        (map-set project-listings caller-principal
                            {
                                title-text: title-text,
                                description-content: description-content,
                                creator-address: caller-principal,
                                location-info: location-info,
                                required-skills: required-skills
                            }
                        )
                        (ok "Project listing updated successfully in protocol.")
                    )
                )
            )
            (err MISSING-RECORD-ERROR)
        )
    )
)

;; Function to remove project listing from protocol
(define-public (remove-project-listing)
    (let
        (
            (caller-principal tx-sender)
            (current-project (map-get? project-listings caller-principal))
        )
        ;; Verify project listing exists before deletion
        (if (is-some current-project)
            (begin
                ;; Delete project listing from storage
                (map-delete project-listings caller-principal)
                (ok "Project listing removed successfully from protocol.")
            )
            (err MISSING-RECORD-ERROR)
        )
    )
)

