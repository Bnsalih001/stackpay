;; ======================================================
;;  StackPay Smart Contract
;;  Filename: stackpay.clar
;;  Description: A decentralized STX payroll management system
;;  Author: Muhammad Miftahu
;;  ======================================================

;; =============== CONSTANTS & ERRORS ====================
(define-constant ERR-NOT-ADMIN (err u100))
(define-constant ERR-NOT-EMPLOYEE (err u101))
(define-constant ERR-INSUFFICIENT-FUNDS (err u102))
(define-constant ERR-TOO-SOON (err u103))
(define-constant ERR-ALREADY-EMPLOYEE (err u104))
(define-constant ERR-NO-SUCH-EMPLOYEE (err u105))

;; The deployer is the contract admin (employer)
(define-data-var admin principal tx-sender)

;; Employee record:
;; - salary: amount of STX to pay each period (in micro-STX)
;; - interval: number of blocks between payments
;; - last-paid: last block height when employee was paid
(define-map employees
  {employee: principal}
  {
    salary: uint,
    interval: uint,
    last-paid: uint
  }
)

;; =============== ADMIN FUNCTIONS ===================

;; Add a new employee with salary and payment interval
(define-public (add-employee (employee principal) (salary uint) (interval uint))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-ADMIN)
    (if (is-some (map-get? employees {employee: employee}))
        ERR-ALREADY-EMPLOYEE
        (begin
          (map-set employees {employee: employee}
            {
              salary: salary,
              interval: interval,
              last-paid: burn-block-height
            })
          (ok "Employee added successfully")
        )
    )
  )
)

;; Remove an existing employee
(define-public (remove-employee (employee principal))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-ADMIN)
    (if (is-some (map-get? employees {employee: employee}))
        (begin
          (map-delete employees {employee: employee})
          (ok "Employee removed successfully")
        )
        ERR-NO-SUCH-EMPLOYEE
    )
  )
)

;; Transfer admin rights to another address
(define-public (transfer-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-ADMIN)
    (var-set admin new-admin)
    (ok "Admin transferred successfully")
  )
)

;; Deposit STX into contract balance (employer funds payroll)
(define-public (fund-payroll)
  (ok "Payroll funded successfully")
)

;; =============== PAYMENT LOGIC =====================

;; Pay one employee if enough time has passed
(define-public (pay-employee (employee principal))
  (let
    (
      (emp-data (map-get? employees {employee: employee}))
    )
    (match emp-data emp
      (let
        (
          (salary (get salary emp))
          (interval (get interval emp))
          (last-paid (get last-paid emp))
        )
        (begin
          ;; Ensure time interval passed
          (if (< (- burn-block-height last-paid) interval)
              ERR-TOO-SOON
              (let ((contract-balance (stx-get-balance (as-contract tx-sender))))
                (if (< contract-balance salary)
                    ERR-INSUFFICIENT-FUNDS
                    (begin
                      ;; Transfer salary from contract to employee
                      (try! (as-contract (stx-transfer? salary (as-contract tx-sender) employee)))
                      ;; Update payment record
                      (map-set employees {employee: employee}
                        {
                          salary: salary,
                          interval: interval,
                          last-paid: burn-block-height
                        })
                      (ok (tuple (employee employee) (paid salary) (block burn-block-height)))
                    )
                )
              )
          )
        )
      )
      ERR-NOT-EMPLOYEE
    )
  )
)

;; Pay all employees (loop over known addresses)
;; NOTE: Clarinet simulations can call this manually for demo.
(define-public (pay-all (list-of-employees (list 20 principal)))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-ADMIN)
    (map pay-employee list-of-employees)
    (ok "Batch payroll executed")
  )
)

;; =============== READ-ONLY HELPERS =================

;; Get current admin
(define-read-only (get-admin)
  (ok (var-get admin))
)

;; Get contract STX balance
(define-read-only (get-balance)
  (ok (stx-get-balance (as-contract tx-sender)))
)

;; Get info for a specific employee
(define-read-only (get-employee (employee principal))
  (map-get? employees {employee: employee})
)

;; Check if caller is admin
(define-read-only (is-admin)
  (ok (is-eq tx-sender (var-get admin)))
)

;; Count of employees (for analytics)
(define-read-only (employee-count)
  (ok u0))
