;; cipher-grove-platform

;; System failure codes and validation responses
(define-constant MISSING-RECORD-ERROR (err u404))
(define-constant NAME-CHECK-FAILURE (err u410))
(define-constant LOCATION-CHECK-FAILURE (err u411))
(define-constant NO-DATA-ERROR (err u414))
(define-constant ALREADY-EXISTS-ERROR (err u409))
(define-constant DESCRIPTION-CHECK-FAILURE (err u412))
(define-constant TASK-CHECK-FAILURE (err u413))

;; Data storage structures for network participants

;; Individual contributor records with expertise mapping
(define-map contributor-registry
    principal
    {
        display-name: (string-ascii 100),
        skill-categories: (list 10 (string-ascii 50)),
        location-info: (string-ascii 100),
        profile-summary: (string-ascii 500)
    }
)

;; Organization records for business entity participation
(define-map organization-registry
    principal
    {
        company-name: (string-ascii 100),
        industry-type: (string-ascii 50),
        location-info: (string-ascii 100)
    }
)

;; Project listings for collaboration opportunities
(define-map project-registry
    principal
    {
        task-title: (string-ascii 100),
        task-description: (string-ascii 500),
        creator: principal,
        location-info: (string-ascii 100),
        required-skills: (list 10 (string-ascii 50))
    }
)

;; Data retrieval functions for network exploration

;; Fetch project information by identifier
(define-read-only (get-project-info (task-id principal))
    (match (map-get? project-registry task-id)
        project-data (ok project-data)
        MISSING-RECORD-ERROR
    )
)

;; Individual contributor management functions

;; Register new contributor in the network
(define-public (register-contributor
    (display-name (string-ascii 100))
    (skill-categories (list 10 (string-ascii 50)))
    (location-info (string-ascii 100))
    (profile-summary (string-ascii 500)))
    (let
        (
            (caller tx-sender)
            (current-entry (map-get? contributor-registry caller))
        )
        (if (is-none current-entry)
            (begin
                (if (or (is-eq display-name "")
                        (is-eq location-info "")
                        (is-eq (len skill-categories) u0)
                        (is-eq profile-summary ""))
                    (err DESCRIPTION-CHECK-FAILURE)
                    (begin
                        (map-set contributor-registry caller
                            {
                                display-name: display-name,
                                skill-categories: skill-categories,
                                location-info: location-info,
                                profile-summary: profile-summary
                            }
                        )
                        (ok "Contributor profile created successfully in network.")
                    )
                )
            )
            (err ALREADY-EXISTS-ERROR)
        )
    )
)

;; Modify existing contributor profile
(define-public (update-contributor
    (display-name (string-ascii 100))
    (skill-categories (list 10 (string-ascii 50)))
    (location-info (string-ascii 100))
    (profile-summary (string-ascii 500)))
    (let
        (
            (caller tx-sender)
            (current-entry (map-get? contributor-registry caller))
        )
        (if (is-some current-entry)
            (begin
                (if (or (is-eq display-name "")
                        (is-eq location-info "")
                        (is-eq (len skill-categories) u0)
                        (is-eq profile-summary ""))
                    (err DESCRIPTION-CHECK-FAILURE)
                    (begin
                        (map-set contributor-registry caller
                            {
                                display-name: display-name,
                                skill-categories: skill-categories,
                                location-info: location-info,
                                profile-summary: profile-summary
                            }
                        )
                        (ok "Contributor profile updated successfully in network.")
                    )
                )
            )
            (err MISSING-RECORD-ERROR)
        )
    )
)

;; Remove contributor from network
(define-public (remove-contributor)
    (let
        (
            (caller tx-sender)
            (current-entry (map-get? contributor-registry caller))
        )
        (if (is-some current-entry)
            (begin
                (map-delete contributor-registry caller)
                (ok "Contributor profile removed from network.")
            )
            (err MISSING-RECORD-ERROR)
        )
    )
)

;; Organization management functions

;; Register new organization in the network
(define-public (register-organization
    (company-name (string-ascii 100))
    (industry-type (string-ascii 50))
    (location-info (string-ascii 100)))
    (let
        (
            (caller tx-sender)
            (current-entry (map-get? organization-registry caller))
        )
        (if (is-none current-entry)
            (begin
                (if (or (is-eq company-name "")
                        (is-eq industry-type "")
                        (is-eq location-info ""))
                    (err LOCATION-CHECK-FAILURE)
                    (begin
                        (map-set organization-registry caller
                            {
                                company-name: company-name,
                                industry-type: industry-type,
                                location-info: location-info
                            }
                        )
                        (ok "Organization profile created successfully in network.")
                    )
                )
            )
            (err ALREADY-EXISTS-ERROR)
        )
    )
)

;; Modify existing organization profile
(define-public (update-organization
    (company-name (string-ascii 100))
    (industry-type (string-ascii 50))
    (location-info (string-ascii 100)))
    (let
        (
            (caller tx-sender)
            (current-entry (map-get? organization-registry caller))
        )
        (if (is-some current-entry)
            (begin
                (if (or (is-eq company-name "")
                        (is-eq industry-type "")
                        (is-eq location-info ""))
                    (err LOCATION-CHECK-FAILURE)
                    (begin
                        (map-set organization-registry caller
                            {
                                company-name: company-name,
                                industry-type: industry-type,
                                location-info: location-info
                            }
                        )
                        (ok "Organization profile updated successfully in network.")
                    )
                )
            )
            (err MISSING-RECORD-ERROR)
        )
    )
)

;; Remove organization from network
(define-public (remove-organization)
    (let
        (
            (caller tx-sender)
            (current-entry (map-get? organization-registry caller))
        )
        (if (is-some current-entry)
            (begin
                (map-delete organization-registry caller)
                (ok "Organization profile removed from network.")
            )
            (err MISSING-RECORD-ERROR)
        )
    )
)

;; Project management functions

;; Create new project in the network
(define-public (create-project
    (task-title (string-ascii 100))
    (task-description (string-ascii 500))
    (location-info (string-ascii 100))
    (required-skills (list 10 (string-ascii 50))))
    (let
        (
            (caller tx-sender)
            (current-entry (map-get? project-registry caller))
        )
        (if (is-none current-entry)
            (begin
                (if (or (is-eq task-title "")
                        (is-eq task-description "")
                        (is-eq location-info "")
                        (is-eq (len required-skills) u0))
                    (err TASK-CHECK-FAILURE)
                    (begin
                        (map-set project-registry caller
                            {
                                task-title: task-title,
                                task-description: task-description,
                                creator: caller,
                                location-info: location-info,
                                required-skills: required-skills
                            }
                        )
                        (ok "Project created successfully in network.")
                    )
                )
            )
            (err ALREADY-EXISTS-ERROR)
        )
    )
)

;; Modify existing project details
(define-public (update-project
    (task-title (string-ascii 100))
    (task-description (string-ascii 500))
    (location-info (string-ascii 100))
    (required-skills (list 10 (string-ascii 50))))
    (let
        (
            (caller tx-sender)
            (current-entry (map-get? project-registry caller))
        )
        (if (is-some current-entry)
            (begin
                (if (or (is-eq task-title "")
                        (is-eq task-description "")
                        (is-eq location-info "")
                        (is-eq (len required-skills) u0))
                    (err TASK-CHECK-FAILURE)
                    (begin
                        (map-set project-registry caller
                            {
                                task-title: task-title,
                                task-description: task-description,
                                creator: caller,
                                location-info: location-info,
                                required-skills: required-skills
                            }
                        )
                        (ok "Project updated successfully in network.")
                    )
                )
            )
            (err MISSING-RECORD-ERROR)
        )
    )
)

;; Remove project from network
(define-public (remove-project)
    (let
        (
            (caller tx-sender)
            (current-entry (map-get? project-registry caller))
        )
        (if (is-some current-entry)
            (begin
                (map-delete project-registry caller)
                (ok "Project removed from network.")
            )
            (err MISSING-RECORD-ERROR)
        )
    )
)


