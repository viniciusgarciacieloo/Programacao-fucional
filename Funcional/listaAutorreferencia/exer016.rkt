#lang racket

; 16. Declare uma struct para um aluno, contendo o nome, RA e a sua média e em 
; seguida implemente as seguintes funções
(struct aluno(nome RA media) #:transparent)

; a. Uma função que receba uma lista de alunos, uma valor de média e retone 
; uma lista contendo todos os alunos que foram aprovados (notas maiores 
; ou iguais a média).
(define (aprovados lst m)
    (cond
        [(empty? lst) empty]
        [(>= (aluno-media (first lst)) m) (cons (first lst) (aprovados (rest lst) m))]
        [else (aprovados (rest lst) m)]))

; b. Uma função que receba uma lista de alunos, um valor de média e retorne 
; a lista de alunos que foram reprovados (notas menores que a média).
(define (reprovados lst m)
    (cond
        [(empty? lst) empty]
        [(< (aluno-media (first lst)) m) (cons (first lst)(reprovados (rest lst) m))]
        [else (reprovados (rest lst) m)]))

; c. Uma função que receba uma lista de alunos e retorne a média dos alunos.
; soma as médias de todos os alunos da lista
(define (soma-medias lst)
    (cond
        [(empty? lst) 0]
        [else (+ (aluno-media (first lst)) (soma-medias (rest lst)))]))

; soma todas as médias e divide pela quantidade de alunos;
; lista vazia devolve 0 para não dividir por zero
(define (media lst)
    (cond
        [(empty? lst) 0]
        [else (/ (soma-medias lst) (length lst))]))

; d. Uma   função   que   receba   uma   lista   de   alunos,   uma   média   e   retorne   a 
; média dos alunos aprovados.
; Dica: use as funções dos itens (a) e (c).
; a média (item c) calculada só na lista dos aprovados (item a)
(define (media-aprovados lst m)
    (media (aprovados lst m)))


; e. Uma   função   que   receba   uma   lista   de   alunos,   uma   média   e   retorne   a 
; média dos alunos reprovados.
; Dica: use as funções dos itens (b) e (c).
(define (media-reprovados lst m)
    (media (reprovados lst m)))