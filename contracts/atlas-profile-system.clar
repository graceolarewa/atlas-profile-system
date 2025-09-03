;; atlas-profile-system

;; ====================================
;; Core System Constants
;; ====================================

;; Contract deployment authority
(define-constant NETWORK-CONTROLLER tx-sender)

;; Protocol error definitions
(define-constant ERR-INVALID-PARAMETERS (err u503))
(define-constant ERR-ACCESS-VIOLATION (err u504))
(define-constant ERR-RESTRICTED-OPERATION (err u500))
(define-constant ERR-ENTITY-NOT-LOCATED (err u501))
(define-constant ERR-DUPLICATE-REGISTRATION (err u502))

;; ====================================
;; Primary Data Structures
;; ====================================

;; Global counter for registered network participants
(define-data-var total-registered-entities uint u0)

;; Comprehensive participant information repository
(define-map participant-data-records
  { entity-id: uint }
  {
    display-identifier: (string-ascii 50),
    blockchain-address: principal,
    registration-timestamp: uint,
    description-content: (string-ascii 160),
    interest-categories: (list 5 (string-ascii 30))
  }
)

;; Behavioral analytics for registered entities
(define-map entity-interaction-logs
  { entity-id: uint }
  {
    last-interaction-block: uint,
    total-interaction-count: uint,
    recent-interaction-category: (string-ascii 50)
  }
)

;; Access control management for data visibility
(define-map data-access-permissions
  { entity-id: uint, requesting-address: principal }
  { access-authorized: bool }
)

;; ====================================
;; Internal Validation Functions
;; ====================================

;; Confirms existence of registered participant
(define-private (entity-registration-exists? (entity-id uint))
  (is-some (map-get? participant-data-records { entity-id: entity-id }))
)

;; Validates individual interest category format
(define-private (interest-category-valid? (category (string-ascii 30)))
  (and
    (> (len category) u0)
    (< (len category) u31)
  )
)

;; Comprehensive validation for interest category collections
(define-private (interest-collection-valid? (categories (list 5 (string-ascii 30))))
  (and
    (> (len categories) u0)
    (<= (len categories) u5)
    (is-eq (len (filter interest-category-valid? categories)) (len categories))
  )
)

;; Authentication check for entity ownership
(define-private (validate-entity-ownership (entity-id uint) (caller-address principal))
  (match (map-get? participant-data-records { entity-id: entity-id })
    entity-record (is-eq (get blockchain-address entity-record) caller-address)
    false
  )
)

;; Enhanced validation for system integrity
(define-private (comprehensive-entity-validation (entity-id uint))
  (and
    (entity-registration-exists? entity-id)
    (< entity-id (+ (var-get total-registered-entities) u1))
  )
)

;; ====================================
;; Public Registration Functions
;; ====================================

;; Complete participant registration with full profile creation
(define-public (establish-network-presence
    (display-identifier (string-ascii 50)) 
    (description-content (string-ascii 160)) 
    (interest-categories (list 5 (string-ascii 30))))
  (let
    (
      (assigned-entity-id (+ (var-get total-registered-entities) u1))
    )
    ;; Input parameter validation
    (asserts! (and (> (len display-identifier) u0) (< (len display-identifier) u51)) ERR-INVALID-PARAMETERS)
    (asserts! (and (> (len description-content) u0) (< (len description-content) u161)) ERR-INVALID-PARAMETERS)
    (asserts! (interest-collection-valid? interest-categories) ERR-INVALID-PARAMETERS)

    ;; Create participant record in system database
    (map-insert participant-data-records
      { entity-id: assigned-entity-id }
      {
        display-identifier: display-identifier,
        blockchain-address: tx-sender,
        registration-timestamp: block-height,
        description-content: description-content,
        interest-categories: interest-categories
      }
    )

    ;; Establish initial access permissions
    (map-insert data-access-permissions
      { entity-id: assigned-entity-id, requesting-address: tx-sender }
      { access-authorized: true }
    )

    ;; Update global entity counter
    (var-set total-registered-entities assigned-entity-id)
    (ok assigned-entity-id)
  )
)

;; Alternative registration pathway with identical functionality
(define-public (register-protocol-participant 
    (display-identifier (string-ascii 50)) 
    (description-content (string-ascii 160)) 
    (interest-categories (list 5 (string-ascii 30))))
  (let
    (
      (new-participant-id (+ (var-get total-registered-entities) u1))
    )
    ;; Duplicate validation for alternative entry point
    (asserts! (and (> (len display-identifier) u0) (< (len display-identifier) u51)) ERR-INVALID-PARAMETERS)
    (asserts! (and (> (len description-content) u0) (< (len description-content) u161)) ERR-INVALID-PARAMETERS)
    (asserts! (interest-collection-valid? interest-categories) ERR-INVALID-PARAMETERS)

    ;; Insert participant data into registry
    (map-insert participant-data-records
      { entity-id: new-participant-id }
      {
        display-identifier: display-identifier,
        blockchain-address: tx-sender,
        registration-timestamp: block-height,
        description-content: description-content,
        interest-categories: interest-categories
      }
    )

    ;; Initialize permission structure
    (map-insert data-access-permissions
      { entity-id: new-participant-id, requesting-address: tx-sender }
      { access-authorized: true }
    )

    ;; Increment participant counter
    (var-set total-registered-entities new-participant-id)
    (ok new-participant-id)
  )
)

;; ====================================
;; Activity Tracking Functions
;; ====================================

;; Register participant interaction for analytics
(define-public (log-participant-interaction (entity-id uint))
  (let
    (
      (current-interaction-data (default-to 
        { last-interaction-block: u0, total-interaction-count: u0, recent-interaction-category: "None" }
        (map-get? entity-interaction-logs { entity-id: entity-id })))
    )
    (asserts! (entity-registration-exists? entity-id) ERR-ENTITY-NOT-LOCATED)
    (map-set entity-interaction-logs
      { entity-id: entity-id }
      {
        last-interaction-block: block-height,
        total-interaction-count: (+ (get total-interaction-count current-interaction-data) u1),
        recent-interaction-category: "visit"
      }
    )
    (ok true)
  )
)

;; Advanced interaction logging with categorization
(define-public (record-categorized-engagement (entity-id uint) (engagement-type (string-ascii 30)))
  (let
    (
      (existing-interaction-metrics (default-to 
        { last-interaction-block: u0, total-interaction-count: u0, recent-interaction-category: "None" }
        (map-get? entity-interaction-logs { entity-id: entity-id })))
    )
    (asserts! (entity-registration-exists? entity-id) ERR-ENTITY-NOT-LOCATED)
    (asserts! (> (len engagement-type) u0) ERR-INVALID-PARAMETERS)

    ;; Store enhanced interaction metrics
    (map-set entity-interaction-logs
      { entity-id: entity-id }
      {
        last-interaction-block: block-height,
        total-interaction-count: (+ (get total-interaction-count existing-interaction-metrics) u1),
        recent-interaction-category: engagement-type
      }
    )
    (ok true)
  )
)

;; ====================================
;; Profile Management Operations
;; ====================================

;; Modify participant display identifier
(define-public (update-display-identifier (entity-id uint) (updated-identifier (string-ascii 50)))
  (let
    (
      (participant-record (unwrap! (map-get? participant-data-records { entity-id: entity-id }) ERR-ENTITY-NOT-LOCATED))
    )
    ;; Authorization and validation checks
    (asserts! (entity-registration-exists? entity-id) ERR-ENTITY-NOT-LOCATED)
    (asserts! (is-eq (get blockchain-address participant-record) tx-sender) ERR-ACCESS-VIOLATION)

    ;; Execute identifier modification
    (map-set participant-data-records
      { entity-id: entity-id }
      (merge participant-record { display-identifier: updated-identifier })
    )
    (ok true)
  )
)

;; Update participant interest categories
(define-public (modify-interest-categories (entity-id uint) (revised-categories (list 5 (string-ascii 30))))
  (let
    (
      (participant-record (unwrap! (map-get? participant-data-records { entity-id: entity-id }) ERR-ENTITY-NOT-LOCATED))
    )
    ;; Security and data integrity verification
    (asserts! (entity-registration-exists? entity-id) ERR-ENTITY-NOT-LOCATED)
    (asserts! (is-eq (get blockchain-address participant-record) tx-sender) ERR-ACCESS-VIOLATION)
    (asserts! (interest-collection-valid? revised-categories) ERR-INVALID-PARAMETERS)

    ;; Apply category modifications
    (map-set participant-data-records
      { entity-id: entity-id }
      (merge participant-record { interest-categories: revised-categories })
    )
    (ok true)
  )
)

;; Comprehensive profile update functionality
(define-public (execute-complete-profile-update (entity-id uint) (updated-identifier (string-ascii 50)) 
                                      (revised-description (string-ascii 160)) (new-categories (list 5 (string-ascii 30))))
  (let
    (
      (participant-record (unwrap! (map-get? participant-data-records { entity-id: entity-id }) ERR-ENTITY-NOT-LOCATED))
    )
    ;; Extensive validation for all modification parameters
    (asserts! (entity-registration-exists? entity-id) ERR-ENTITY-NOT-LOCATED)
    (asserts! (is-eq (get blockchain-address participant-record) tx-sender) ERR-ACCESS-VIOLATION)
    (asserts! (> (len updated-identifier) u0) ERR-INVALID-PARAMETERS)
    (asserts! (< (len updated-identifier) u51) ERR-INVALID-PARAMETERS)
    (asserts! (interest-collection-valid? new-categories) ERR-INVALID-PARAMETERS)

    ;; Execute comprehensive profile modifications
    (map-set participant-data-records
      { entity-id: entity-id }
      (merge participant-record { 
        display-identifier: updated-identifier, 
        description-content: revised-description, 
        interest-categories: new-categories 
      })
    )
    (ok true)
  )
)

;; ====================================
;; Advanced Protocol Operations
;; ====================================

;; Streamlined category modification process
(define-public (swift-category-modification (entity-id uint) (replacement-categories (list 5 (string-ascii 30))))
  (begin
    (asserts! (entity-registration-exists? entity-id) ERR-ENTITY-NOT-LOCATED)
    (asserts! (interest-collection-valid? replacement-categories) ERR-INVALID-PARAMETERS)
    (map-set participant-data-records
      { entity-id: entity-id }
      (merge (unwrap! (map-get? participant-data-records { entity-id: entity-id }) ERR-ENTITY-NOT-LOCATED) 
             { interest-categories: replacement-categories })
    )
    (ok "Interest categories successfully updated")
  )
)

;; Access control validation for profile data
(define-public (validate-profile-access-rights (entity-id uint) (requesting-wallet principal))
  (let
    (
      (participant-record (unwrap! (map-get? participant-data-records { entity-id: entity-id }) ERR-ENTITY-NOT-LOCATED))
    )
    ;; Verify requesting wallet has appropriate access permissions
    (asserts! (is-eq (get blockchain-address participant-record) requesting-wallet) ERR-ACCESS-VIOLATION)
    (ok true)
  )
)

;; Ownership verification for registered entities
(define-public (confirm-entity-ownership (entity-id uint) (potential-owner principal))
  (let
    (
      (participant-record (unwrap! (map-get? participant-data-records { entity-id: entity-id }) ERR-ENTITY-NOT-LOCATED))
    )
    (ok (is-eq potential-owner (get blockchain-address participant-record)))
  )
)

