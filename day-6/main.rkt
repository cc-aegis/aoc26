#lang racket

(define input (file->string "data.txt"))

(define (parseLine line)
    (let ([dashSep (string-split line "-")])
        (let ([source (first dashSep)] [destinations (string-split (second dashSep) ",")])
            (map (lambda [dst] (list source dst)) destinations))))

(define wires
    (append* (map parseLine (port->lines (open-input-string input)))))

(define (wires-to-light grid light)
    (length (filter (lambda [wire] (or (equal? light (first wire)) (equal? light (second wire)))) grid)))

; look for lights with fewest wires -> remove all of them -> repeat
; v2: look for highest amunt of connection -> remove all with fewer connections

(define (lights grid)
    (remove-duplicates (append* grid)))

; returns list (remaining-lights-after-peel, remaining-wires-after-peel)
(define (peel-grid grid)
    (let ([remaining-lights (lights grid)])
        (let ([remaining-lights-by-wire-count (map (lambda [light] (list light (wires-to-light grid light))) remaining-lights)])
            (let ([max-wire-count (second (argmax second remaining-lights-by-wire-count))])
                (let ([not-to-be-peeled (map first (filter (lambda [light-wires] (equal? max-wire-count (second light-wires))) remaining-lights-by-wire-count))])
                    (list not-to-be-peeled (filter (lambda [wire] (subset? wire not-to-be-peeled)) grid)))))))

; doesn't work on 1x1 grids but atp idc
(define (centered-light grid)
    (let ([rem-lights-wires (peel-grid grid)])
        (cond
            [(equal? 1 (length (first rem-lights-wires))) (first (first rem-lights-wires))]
            [else (centered-light (second rem-lights-wires))])))

(displayln (centered-light wires))

; TODO: use currying

(define (spread-search-radius visited)
  (remove-duplicates (append* (filter (lambda [wire] (or (member (first wire) visited) (member (second wire) visited))) wires))))

(define (search visited target)
  (cond
    [(member target visited) 0]
    [else (+ 1 (search (spread-search-radius visited) target))]))

(define dis1 (search (list "1") "2026")) ; 39
(define dis2 (search (list "2") "2026")) ; 8
(define dis3 (search (list "3") "2026")) ; 43

; does not work with 0 but idc
(define (coords-with-distance origin distance)
  (let ([x (first origin)] [y (second origin)])
    (append*
      (list
        (map (lambda [step] (list (- (+ x step) distance) (- y step))) (range distance))
        (map (lambda [step] (list (+ (- x step) distance) (+ y step))) (range distance))
        (map (lambda [step] (list (- x step) (- (+ y distance) step))) (range distance))
        (map (lambda [step] (list (+ x step) (+ (- y distance) step))) (range distance))))))

(writeln (set-intersect
          (coords-with-distance (list 47 30) dis1)
          (coords-with-distance (list 29 59) dis2)
          (coords-with-distance (list 56 35) dis3)))

; i just tried all solutions by hand to get this over with (it was 31,53)
