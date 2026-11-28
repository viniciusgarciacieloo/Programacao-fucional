#lang racket
; fazer a distancia entre dois pontos
(struct ponto (x y))
(define (distancia p1 p2)
    (sqrt (+(expt (- (ponto-x p1)(ponto-x p2)) 2) (expt(-(ponto-y p1) (ponto-y p2)) 2)))) ;sqr é elevar ao quadrado poderia substituir

; definir triangulo valido se é obtusangulo, retngulo e afins
(define (classifica a b c)
    (cond
        [(not (and (> (+ a b) c) (> (+ a c) b) (> (+ b c) a))) "triangulo invalido"]
        [(= a b c) "é equilatero"]
        [(or (= a b) (= b c) (= c a)) "é isoceles"]
        [else "é escaleno"]))

; lista de str e retorna a quantidade de caraceter
(define (conta lst)
  (cond
    [(empty? lst) 0]
    [else (+ (string-length (first lst)) (conta (rest lst)))]))

; n x de n ate 1 os divisiveis de x
(define (divide n x)
  (cond
    [(<= n 0) empty] 
    [(= (remainder x n) 0) (cons n (divide (sub1 n) x))] 
    [else (divide (sub1 n) x)])) 


(define (soma-divisores n x)
  (cond
    [(<= n 0) 0]
    [(= (remainder x n) 0)
     (+ n (soma-divisores (sub1 n) x))] ; Soma n com o resto se for para contar divisores so substituir o + n por + 1
    [else
     (soma-divisores (sub1 n) x)]))

