; roygbv
(define (char-to-idx ch)
  (case ch
    ((#\r) 0)
    ((#\o) 5)
    ((#\y) 4)
    ((#\g) 3)
    ((#\b) 2)
    ((#\v) 1)
    (else -1)))

(define (inc-counts counts idx)
  (if (null? counts)
      '()
      (if (eqv? idx 0)
          (cons (+ 1 (car counts)) (inc-counts (cdr counts) (- idx 1)))
          (cons (car counts) (inc-counts (cdr counts) (- idx 1))))))

(define (process-list values init)
  (if (null? values)
      0
      (if (eqv? (car values) 0)
          (process-list (cdr values) (- init 1))
          (+ (+ init (* (- (car values) 1) 6))
             (process-list (cdr values) 5)))))

(let loop ((ch (read-char)) (counts '(0 0 0 0 0 0)))
  (if (eqv? ch #\newline)
      (display (process-list counts 6))
      (let ((idx (char-to-idx ch)))
        (if (>= idx 0)
            (loop (read-char) (inc-counts counts idx))
            (loop (read-char) counts)))))

(newline)
