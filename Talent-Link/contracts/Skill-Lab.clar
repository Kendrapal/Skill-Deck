;; SkillChain - Decentralized Professional Competency Verification Platform Smart Contract
;; A comprehensive blockchain-based ecosystem for transparent skill validation, 
;; peer-to-peer competency assessment, and decentralized professional certification
;; Built on Stacks blockchain for immutable credential verification

;; ADMINISTRATIVE CONFIGURATION

(define-constant contract-owner tx-sender)

;; SYSTEM PARAMETERS & THRESHOLDS

(define-constant min-evaluators-required u3)
(define-constant passing-score-threshold u70)
(define-constant max-evaluators-allowed u20)
(define-constant consensus-variance-limit u15)

;; REPUTATION SYSTEM CONFIGURATION  

(define-constant reputation-penalty-amount u5)
(define-constant reputation-reward-amount u2)

;; ERROR CONSTANTS

(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-USER-ALREADY-EXISTS (err u101))
(define-constant ERR-USER-NOT-REGISTERED (err u102))
(define-constant ERR-INSUFFICIENT-EVALUATORS (err u103))
(define-constant ERR-ASSESSMENT-IN-PROGRESS (err u104))
(define-constant ERR-EVALUATOR-LIMIT-EXCEEDED (err u105))
(define-constant ERR-INVALID-SCORE-RANGE (err u106))
(define-constant ERR-SKILL-NOT-FOUND (err u107))
(define-constant ERR-INVALID-INPUT-DATA (err u108))

;; DATA STRUCTURES

;; User Profile Management
(define-map professional-user-profiles 
    principal 
    {
        is-active-member: bool,
        certified-skill-list: (list 20 uint),
        overall-reputation-points: uint,
        total-assessments-given: uint,
        outlier-assessment-count: uint
    }
)

;; Domain-Specific Expertise Tracking
(define-map skill-domain-expertise
    {user-principal: principal, skill-identifier: uint}
    {
        domain-reputation-score: uint,
        assessments-in-domain: uint,
        consensus-assessments-count: uint
    }
)

;; Professional Skill Definitions
(define-map professional-skill-catalog 
    uint 
    {
        skill-title: (string-ascii 50),
        detailed-skill-description: (string-ascii 200),
        required-passing-score: uint,
        skill-category-type: (string-ascii 50)
    }
)

;; Assessment Process Management
(define-map skill-assessment-sessions
    {skill-identifier: uint, candidate-user: principal}
    {
        assigned-evaluator-list: (list 20 principal),
        collected-assessment-scores: (list 20 uint),
        certification-status-achieved: bool,
        assessment-initiated-at-block: uint,
        calculated-average-score: uint,
        score-distribution-variance: uint
    }
)

;; STATE VARIABLES

(define-data-var skill-id-counter uint u0)

;; INPUT VALIDATION UTILITIES

(define-private (is-skill-registered (skill-id uint))
    (match (map-get? professional-skill-catalog skill-id)
        skill-data true
        false
    )
)

(define-private (is-valid-long-text (text-input (string-ascii 200)))
    (and 
        (not (is-eq text-input ""))
        (<= (len text-input) u200)
    )
)

(define-private (is-valid-short-text (text-input (string-ascii 50)))
    (and 
        (not (is-eq text-input ""))
        (<= (len text-input) u50)
    )
)

(define-private (validate-skill-name-format (skill-name (string-ascii 50)))
    (and 
        (not (is-eq skill-name ""))
        (<= (len skill-name) u50)
    )
)

(define-private (validate-category-format (category-name (string-ascii 50)))
    (and 
        (not (is-eq category-name ""))
        (<= (len category-name) u50)
    )
)

(define-private (validate-description-format (description-text (string-ascii 200)))
    (and 
        (not (is-eq description-text ""))
        (<= (len description-text) u200)
    )
)

;; MATHEMATICAL & STATISTICAL FUNCTIONS

(define-private (square-number (input-number uint))
    (* input-number input-number)
)

(define-private (compute-list-average (number-list (list 20 uint)))
    (let (
        (sum-of-numbers (fold + number-list u0))
        (list-length (len number-list))
    )
    (if (> list-length u0)
        (/ sum-of-numbers list-length)
        u0
    ))
)

(define-private (calculate-squared-difference (value uint) (mean uint))
    (square-number (if (> value mean) 
        (- value mean)
        (- mean value)
    ))
)

(define-private (compute-standard-deviation (score-list (list 20 uint)) (mean-score uint))
    (let (
        (list-size (len score-list))
        (squared-differences (map calculate-squared-difference score-list (list list-size mean-score)))
        (variance-sum (fold + squared-differences u0))
    )
    (if (> list-size u1)
        (integer-square-root-approximation (/ variance-sum (- list-size u1)))
        u0
    ))
)

(define-private (integer-square-root-approximation (target-value uint))
    (let ((initial-guess (/ target-value u2)))
        (if (>= initial-guess target-value)
            u1
            initial-guess
        )
    )
)

;; REPUTATION MANAGEMENT SYSTEM

(define-private (update-evaluator-reputation-scores (evaluator-principal principal) (skill-id uint) (achieved-consensus bool))
    (begin
        (let (
            (user-profile (unwrap! (map-get? professional-user-profiles evaluator-principal) false))
            (skill-expertise (default-to 
                {domain-reputation-score: u0, assessments-in-domain: u0, consensus-assessments-count: u0}
                (map-get? skill-domain-expertise {user-principal: evaluator-principal, skill-identifier: skill-id})))
        )
            ;; Update global user reputation
            (map-set professional-user-profiles evaluator-principal
                (merge user-profile {
                    overall-reputation-points: (if achieved-consensus
                        (+ (get overall-reputation-points user-profile) reputation-reward-amount)
                        (if (> (get overall-reputation-points user-profile) reputation-penalty-amount)
                            (- (get overall-reputation-points user-profile) reputation-penalty-amount)
                            u0
                        )),
                    total-assessments-given: (+ (get total-assessments-given user-profile) u1),
                    outlier-assessment-count: (if achieved-consensus
                        (get outlier-assessment-count user-profile)
                        (+ (get outlier-assessment-count user-profile) u1)
                    )
                })
            )
            
            ;; Update skill-specific expertise
            (map-set skill-domain-expertise
                {user-principal: evaluator-principal, skill-identifier: skill-id}
                {
                    domain-reputation-score: (if achieved-consensus
                        (+ (get domain-reputation-score skill-expertise) reputation-reward-amount)
                        (if (> (get domain-reputation-score skill-expertise) reputation-penalty-amount)
                            (- (get domain-reputation-score skill-expertise) reputation-penalty-amount)
                            u0
                        )),
                    assessments-in-domain: (+ (get assessments-in-domain skill-expertise) u1),
                    consensus-assessments-count: (if achieved-consensus
                        (+ (get consensus-assessments-count skill-expertise) u1)
                        (get consensus-assessments-count skill-expertise)
                    )
                }
            )
        )
        true
    )
)

;; IDENTIFIER GENERATION

(define-private (generate-next-skill-identifier)
    (let ((current-counter (var-get skill-id-counter)))
        (var-set skill-id-counter (+ current-counter u1))
        current-counter
    )
)

;; CONSENSUS ANALYSIS ENGINE

(define-private (process-consensus-analysis (evaluator-principal principal) (submitted-score uint) (consensus-average uint) (deviation-score uint) (skill-id uint))
    (let (
        (score-deviation (if (> submitted-score consensus-average)
            (- submitted-score consensus-average)
            (- consensus-average submitted-score)
        ))
    )
        (update-evaluator-reputation-scores 
            evaluator-principal 
            skill-id
            (< score-deviation consensus-variance-limit)
        )
    )
)

;; PUBLIC INTERFACE - USER REGISTRATION

(define-public (join-skillchain-platform)
    (let ((registering-user tx-sender))
        (asserts! (not (default-to false (get is-active-member (map-get? professional-user-profiles registering-user)))) ERR-USER-ALREADY-EXISTS)
        (ok (map-set professional-user-profiles 
            registering-user
            {
                is-active-member: true,
                certified-skill-list: (list ),
                overall-reputation-points: u0,
                total-assessments-given: u0,
                outlier-assessment-count: u0
            }
        ))
    )
)

;; PUBLIC INTERFACE - SKILL MANAGEMENT

(define-public (create-new-skill-definition (skill-name (string-ascii 50)) (skill-description (string-ascii 200)) (passing-score uint) (category-type (string-ascii 50)))
    (let ((new-skill-id (generate-next-skill-identifier)))
        (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (validate-skill-name-format skill-name) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-description-format skill-description) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-category-format category-type) ERR-INVALID-INPUT-DATA)
        (asserts! (<= passing-score max-evaluators-allowed) ERR-INVALID-SCORE-RANGE)
        (asserts! (> passing-score u0) ERR-INVALID-INPUT-DATA)
        
        (ok (map-set professional-skill-catalog 
            new-skill-id
            {
                skill-title: skill-name,
                detailed-skill-description: skill-description,
                required-passing-score: passing-score,
                skill-category-type: category-type
            }
        ))
    )
)

;; PUBLIC INTERFACE - ASSESSMENT WORKFLOW

(define-public (begin-skill-assessment (skill-id uint))
    (let ((assessment-candidate tx-sender))
        (asserts! (is-skill-registered skill-id) ERR-SKILL-NOT-FOUND)
        (asserts! (default-to false (get is-active-member (map-get? professional-user-profiles assessment-candidate))) ERR-USER-NOT-REGISTERED)
        (asserts! (is-none (map-get? skill-assessment-sessions {skill-identifier: skill-id, candidate-user: assessment-candidate})) ERR-ASSESSMENT-IN-PROGRESS)
        
        (ok (map-set skill-assessment-sessions
            {skill-identifier: skill-id, candidate-user: assessment-candidate}
            {
                assigned-evaluator-list: (list ),
                collected-assessment-scores: (list ),
                certification-status-achieved: false,
                assessment-initiated-at-block: block-height,
                calculated-average-score: u0,
                score-distribution-variance: u0
            }
        ))
    )
)

(define-public (provide-skill-evaluation (skill-id uint) (candidate-principal principal) (assessment-score uint))
    (let (
        (evaluating-user tx-sender)
        (current-assessment (unwrap! (map-get? skill-assessment-sessions {skill-identifier: skill-id, candidate-user: candidate-principal}) ERR-USER-NOT-REGISTERED))
        (current-evaluators (get assigned-evaluator-list current-assessment))
        (current-scores (get collected-assessment-scores current-assessment))
        )
        (asserts! (is-skill-registered skill-id) ERR-SKILL-NOT-FOUND)
        (asserts! (default-to false (get is-active-member (map-get? professional-user-profiles evaluating-user))) ERR-USER-NOT-REGISTERED)
        (asserts! (not (is-eq evaluating-user candidate-principal)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (< assessment-score u101) ERR-INVALID-SCORE-RANGE)
        (asserts! (not (is-some (index-of current-evaluators evaluating-user))) ERR-ASSESSMENT-IN-PROGRESS)
        (asserts! (< (len current-evaluators) max-evaluators-allowed) ERR-EVALUATOR-LIMIT-EXCEEDED)
        
        (asserts! (< (len current-evaluators) u20) ERR-EVALUATOR-LIMIT-EXCEEDED)
        (asserts! (< (len current-scores) u20) ERR-EVALUATOR-LIMIT-EXCEEDED)
        
        (let (
            (updated-evaluators (unwrap! (as-max-len? (append current-evaluators evaluating-user) u20) ERR-EVALUATOR-LIMIT-EXCEEDED))
            (updated-scores (unwrap! (as-max-len? (append current-scores assessment-score) u20) ERR-EVALUATOR-LIMIT-EXCEEDED))
            (new-average (compute-list-average updated-scores))
        )
            (ok (map-set skill-assessment-sessions
                {skill-identifier: skill-id, candidate-user: candidate-principal}
                (merge current-assessment {
                    assigned-evaluator-list: updated-evaluators,
                    collected-assessment-scores: updated-scores,
                    calculated-average-score: new-average,
                    score-distribution-variance: (compute-standard-deviation updated-scores new-average)
                })
            ))
        )
    )
)

(define-public (finalize-skill-certification (skill-id uint))
    (let (
        (certification-candidate tx-sender)
        (final-assessment (unwrap! (map-get? skill-assessment-sessions {skill-identifier: skill-id, candidate-user: certification-candidate}) ERR-USER-NOT-REGISTERED))
        (final-scores (get collected-assessment-scores final-assessment))
        (final-evaluators (get assigned-evaluator-list final-assessment))
        (final-average (get calculated-average-score final-assessment))
        (final-variance (get score-distribution-variance final-assessment))
        (evaluator-count (len final-evaluators))
        )
        (asserts! (is-skill-registered skill-id) ERR-SKILL-NOT-FOUND)
        (asserts! (>= evaluator-count min-evaluators-required) ERR-INSUFFICIENT-EVALUATORS)
        
        ;; Process reputation updates for all evaluators
        (map process-consensus-analysis 
            final-evaluators 
            final-scores
            (list evaluator-count final-average)
            (list evaluator-count final-variance)
            (list evaluator-count skill-id)
        )
        
        ;; Determine certification outcome
        (ok (map-set skill-assessment-sessions
            {skill-identifier: skill-id, candidate-user: certification-candidate}
            (merge final-assessment {
                certification-status-achieved: (>= final-average passing-score-threshold)
            })
        ))
    )
)

;; READ-ONLY QUERY FUNCTIONS

(define-read-only (get-user-profile-information (user-principal principal))
    (map-get? professional-user-profiles user-principal)
)

(define-read-only (get-skill-definition-details (skill-id uint))
    (map-get? professional-skill-catalog skill-id)
)

(define-read-only (get-assessment-session-status (skill-id uint) (candidate-principal principal))
    (map-get? skill-assessment-sessions {skill-identifier: skill-id, candidate-user: candidate-principal})
)

(define-read-only (get-current-evaluator-count (skill-id uint) (candidate-principal principal))
    (match (map-get? skill-assessment-sessions {skill-identifier: skill-id, candidate-user: candidate-principal})
        assessment-data (len (get assigned-evaluator-list assessment-data))
        u0
    )
)

(define-read-only (get-user-global-reputation (user-principal principal))
    (match (map-get? professional-user-profiles user-principal)
        user-data (get overall-reputation-points user-data)
        u0
    )
)

(define-read-only (get-user-skill-specific-reputation (user-principal principal) (skill-id uint))
    (get domain-reputation-score (default-to 
        {domain-reputation-score: u0, assessments-in-domain: u0, consensus-assessments-count: u0}
        (map-get? skill-domain-expertise {user-principal: user-principal, skill-identifier: skill-id})))
)

(define-read-only (get-comprehensive-assessment-analytics (skill-id uint) (candidate-principal principal))
    (map-get? skill-assessment-sessions {skill-identifier: skill-id, candidate-user: candidate-principal})
)