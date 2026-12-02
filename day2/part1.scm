; roygbv
(define (char-to-idx ch)
  (case ch
    ((#\r) 0)
    ((#\o) 1)
    ((#\y) 2)
    ((#\g) 3)
    ((#\b) 4)
    ((#\v) 5)
    (else -1)))

(let loop ((ch (read-char)) (last-idx 0) (acc '()))
  (if (eqv? ch #\newline)
      (display (apply + acc))
      (let ((idx (char-to-idx ch)))
        (if (>= idx 0)
            (if (> idx last-idx)
                (loop (read-char) idx (cons (- idx last-idx) acc))
                (loop (read-char) idx (cons (+ 6 (- idx last-idx)) acc)))
            (loop (read-char) last-idx acc)))))

(newline)

;  loop (read-char) (cons idx acc)
