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
