;; BlackPearl - Cosmic Mining Lottery Smart Contract
;; A decentralized space exploration competition system on Stacks blockchain

;; Contract constants
(define-constant COMMANDER tx-sender)
(define-constant FUEL-COST u1000000) ;; 1 STX in micro-STX
(define-constant MIN-MINERS u2)
(define-constant MAX-MINERS u100)
(define-constant STATION-TAX-PERCENT u5) ;; 5% station tax

;; Error constants
(define-constant ERR-NOT-COMMANDER (err u100))
(define-constant ERR-ALREADY-REGISTERED (err u101))
(define-constant ERR-STATION-FULL (err u102))
(define-constant ERR-INSUFFICIENT-FUEL (err u103))
(define-constant ERR-NOT-ENOUGH-MINERS (err u104))
(define-constant ERR-EXPEDITION-NOT-ACTIVE (err u105))
(define-constant ERR-FUEL-TRANSFER-FAILED (err u106))

;; Data variables
(define-data-var mining-expedition uint u0)
(define-data-var exploration-active bool false)
(define-data-var fuel-reserves uint u0)
(define-data-var active-miners uint u0)
(define-data-var champion-miner principal 'SP000000000000000000002Q6VF78)

;; Data maps
(define-map space-crews uint (list 100 principal))
(define-map miner-registration {expedition: uint, pilot: principal} bool)
(define-map expedition-logs uint {champion-miner: principal, fuel-reward: uint, crew-size: uint, mission-timestamp: uint})

;; Read-only functions
(define-read-only (get-station-status)
  {
    mining-expedition: (var-get mining-expedition),
    exploration-active: (var-get exploration-active),
    fuel-reserves: (var-get fuel-reserves),
    active-miners: (var-get active-miners),
    fuel-cost: FUEL-COST,
    max-miners: MAX-MINERS
  }
)

(define-read-only (get-current-crew)
  (default-to (list) (map-get? space-crews (var-get mining-expedition)))
)

(define-read-only (has-miner-registered (pilot principal))
  (default-to false (map-get? miner-registration {expedition: (var-get mining-expedition), pilot: pilot}))
)

(define-read-only (get-expedition-log (mission uint))
  (map-get? expedition-logs mission)
)

(define-read-only (get-fuel-cost)
  FUEL-COST
)

;; Private functions
(define-private (add-miner-to-crew (pilot principal))
  (let ((current-crew (default-to (list) (map-get? space-crews (var-get mining-expedition)))))
    (begin
      (map-set space-crews (var-get mining-expedition) (unwrap! (as-max-len? (append current-crew pilot) u100) (err u999)))
      (ok true)
    )
  )
)

(define-private (select-champion-miner)
  (let (
    (crew-members (default-to (list) (map-get? space-crews (var-get mining-expedition))))
    (crew-size (var-get active-miners))
    (mission-time (default-to u0 (get-block-info? time (- block-height u1))))
    (cosmic-variance block-height)
    (selection-seed (+ mission-time cosmic-variance (var-get fuel-reserves)))
    (winner-position (mod selection-seed crew-size))
  )
    (unwrap-panic (element-at crew-members winner-position))
  )
)

;; Public functions
(define-public (launch-new-expedition)
  (begin
    (asserts! (is-eq tx-sender COMMANDER) ERR-NOT-COMMANDER)
    (asserts! (not (var-get exploration-active)) ERR-EXPEDITION-NOT-ACTIVE)
    (var-set mining-expedition (+ (var-get mining-expedition) u1))
    (var-set exploration-active true)
    (var-set fuel-reserves u0)
    (var-set active-miners u0)
    (map-set space-crews (var-get mining-expedition) (list))
    (ok true)
  )
)

(define-public (join-expedition)
  (let (
    (current-expedition (var-get mining-expedition))
    (current-crew-size (var-get active-miners))
  )
    (asserts! (var-get exploration-active) ERR-EXPEDITION-NOT-ACTIVE)
    (asserts! (< current-crew-size MAX-MINERS) ERR-STATION-FULL)
    (asserts! (not (has-miner-registered tx-sender)) ERR-ALREADY-REGISTERED)
    
    ;; Transfer fuel cost from miner
    (try! (stx-transfer? FUEL-COST tx-sender (as-contract tx-sender)))
    
    ;; Add miner to crew
    (try! (add-miner-to-crew tx-sender))
    (map-set miner-registration {expedition: current-expedition, pilot: tx-sender} true)
    (var-set active-miners (+ current-crew-size u1))
    (var-set fuel-reserves (+ (var-get fuel-reserves) FUEL-COST))
    
    ;; Check if expedition should conclude
    (if (is-eq (+ current-crew-size u1) MAX-MINERS)
      (begin
        (try! (conclude-expedition))
        (ok true)
      )
      (ok true)
    )
  )
)

(define-public (conclude-expedition)
  (let (
    (current-crew-size (var-get active-miners))
    (total-fuel (var-get fuel-reserves))
    (station-tax (/ (* total-fuel STATION-TAX-PERCENT) u100))
    (miner-reward (- total-fuel station-tax))
    (selected-champion (select-champion-miner))
  )
    (asserts! (var-get exploration-active) ERR-EXPEDITION-NOT-ACTIVE)
    (asserts! (>= current-crew-size MIN-MINERS) ERR-NOT-ENOUGH-MINERS)
    
    ;; Announce champion miner
    (var-set champion-miner selected-champion)
    
    ;; Transfer reward to champion
    (try! (as-contract (stx-transfer? miner-reward tx-sender selected-champion)))
    
    ;; Transfer station tax to commander
    (try! (as-contract (stx-transfer? station-tax tx-sender COMMANDER)))
    
    ;; Record in expedition logs
    (map-set expedition-logs (var-get mining-expedition) {
      champion-miner: selected-champion,
      fuel-reward: miner-reward,
      crew-size: current-crew-size,
      mission-timestamp: (unwrap-panic (get-block-info? time block-height))
    })
    
    ;; Reset expedition state
    (var-set exploration-active false)
    (var-set fuel-reserves u0)
    (var-set active-miners u0)
    
    (ok selected-champion)
  )
)

(define-public (force-conclude-expedition)
  (begin
    (asserts! (is-eq tx-sender COMMANDER) ERR-NOT-COMMANDER)
    (conclude-expedition)
  )
)

;; Emergency functions
(define-public (emergency-abort)
  (begin
    (asserts! (is-eq tx-sender COMMANDER) ERR-NOT-COMMANDER)
    (var-set exploration-active false)
    (ok true)
  )
)

(define-public (emergency-fuel-drain)
  (let ((station-vault (stx-get-balance (as-contract tx-sender))))
    (asserts! (is-eq tx-sender COMMANDER) ERR-NOT-COMMANDER)
    (asserts! (not (var-get exploration-active)) ERR-EXPEDITION-NOT-ACTIVE)
    (try! (as-contract (stx-transfer? station-vault tx-sender COMMANDER)))
    (ok station-vault)
  )
)

;; Initialize contract
(var-set exploration-active false)