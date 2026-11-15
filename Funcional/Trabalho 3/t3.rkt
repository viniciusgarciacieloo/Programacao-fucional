#lang racket

(require rackunit)

;;Palavra é uma String sem espaços em branco. Letras maiúsculas e minúsculas
;;são diferentes ("Casa" e "casa" são palavras diferentes).

(struct faz-contagem (palavra contagem) #:transparent)
;;FazContagem representa quantas vezes uma palavra aparece no texto.
;;  palavra  : Palavra - a palavra contada
;;  contagem : Natural - quantas vezes a palavra aparece (maior que 0)

;;ListaDeFazContagem é um dos valores:
;;- empty
;;- (cons FazContagem ListaDeFazContagem)

;;(X X -> Boolean) (Listof X) (Listof X) -> (Listof X)
;;Junta as listas a e b, que já estão ordenadas pela regra f, em uma única
;;lista ordenada pela mesma regra. f recebe dois elementos e produz #t quando
;;o primeiro deve vir antes do segundo.
(define (merge f a b)
  (cond
    [(empty? a) b]
    [(empty? b) a]
    [(f (first a) (first b)) (cons (first a) (merge f (rest a) b))]
    [else (cons (first b) (merge f a (rest b)))]))

;;(X X -> Boolean) (Listof X) -> (Listof X)
;;Produz uma nova lista com os elementos de lst ordenados pela regra f, usando
;;o algoritmo merge sort: divide lst ao meio, ordena cada metade e junta as
;;duas metades ordenadas com merge.
(define (ordena f lst)
  (cond
    [(empty? lst) empty]
    [(empty? (rest lst)) lst]
    [else
     (define k (quotient (length lst) 2))
     (define metade1 (take lst k))
     (define metade2 (drop lst k))
     (merge f (ordena f metade1) (ordena f metade2))]))

;;(Listof Palavra) -> ListaDeFazContagem
;;Produz a contagem de cada palavra de lst. Requer que lst esteja ordenada,
;;para que as palavras iguais fiquem vizinhas. Cada palavra é comparada só
;;com a primeira contagem do resultado do resto da lista: se for a mesma
;;palavra, essa contagem é trocada por uma com 1 a mais senão, uma contagem
;;nova com 1 é colocada na frente.
(define (contar lst)
  (cond
    [(empty? lst) empty]
    [else
     (define resultado (contar (rest lst)))
     (cond
       [(and (not (empty? resultado))
             (equal? (first lst) (faz-contagem-palavra (first resultado))))
        (cons (faz-contagem (first lst)
                            (add1 (faz-contagem-contagem (first resultado))))
              (rest resultado))]
       [else (cons (faz-contagem (first lst) 1) resultado)])]))

;;FazContagem FazContagem -> Boolean
;;Produz #t se a deve vir antes de b na saída: a contagem maior vem antes e,
;;em caso de empate, vem antes a palavra menor na ordem léxica
;;(A < ... < Z < ... < a < ... < z).
(define (vem-antes? a b)
  (cond
    [(> (faz-contagem-contagem a) (faz-contagem-contagem b)) #t]
    [(< (faz-contagem-contagem a) (faz-contagem-contagem b)) #f]
    [else (string<? (faz-contagem-palavra a) (faz-contagem-palavra b))]))

;;(Listof X) Natural -> (Listof X)
;;Produz uma lista com os n primeiros elementos de lst. Se n for maior que o
;;tamanho de lst, produz lst inteira.
(define (n-primeiros lst n)
  (cond
    [(empty? lst) empty]
    [(= n 0) empty]
    [else (cons (first lst) (n-primeiros (rest lst) (sub1 n)))]))

;;ListaDeFazContagem -> String
;;Produz o texto do arquivo de saída: uma linha "palavra contagem" para cada
;;elemento de lst, na mesma ordem, e cada linha termina com "\n".
(define (formata lst)
  (cond
    [(empty? lst) ""]
    [else
     (string-append (format "~a ~a\n"
                            (faz-contagem-palavra (first lst))
                            (faz-contagem-contagem (first lst)))
                    (formata (rest lst)))]))

;;funcao que recebe a string contendo as palavras a serem contados e retorna
;;a string a ser escrita no arquivo de saida, onde essa string eh formada
;;por n linhas, onde cada linha contem uma palavra e sua contagem de aparicao na
;;string de entrada.
;;;string inteiro -> string
;;Etapas: separa as palavras do texto, ordena as palavras em ordem alfabética
;;(assim as iguais ficam vizinhas), conta cada palavra, ordena as contagens
;;com vem-antes?, pega as n primeiras e monta o texto de saída.
(define (conta-palavras text n)
  (define palavras (string-split text))
  (define ordenadas (ordena string<? palavras))
  (define contagens (contar ordenadas))
  (define por-contagem (ordena vem-antes? contagens))
  (define primeiras (n-primeiros por-contagem n))
  (formata primeiras))

;;Exemplos

;;merge
;;as duas listas ordenadas são intercaladas
(check-equal? (merge < (list 1 4 9) (list 2 3 10)) (list 1 2 3 4 9 10))
(check-equal? (merge string<? (list "a" "d") (list "b" "c"))
              (list "a" "b" "c" "d"))
;;uma das listas vazia, produz a outra
(check-equal? (merge string<? empty (list "x")) (list "x"))
(check-equal? (merge string<? (list "x") empty) (list "x"))
;;elementos iguais não são perdidos
(check-equal? (merge string<? (list "the") (list "the" "zoo"))
              (list "the" "the" "zoo"))

;;ordena
(check-equal? (ordena < empty) empty)
(check-equal? (ordena < (list 7)) (list 7))
;;k = (quotient 6 2) = 3, metades '(5 2 8) e '(1 9 3)
(check-equal? (ordena < (list 5 2 8 1 9 3)) (list 1 2 3 5 8 9))
;;com > a ordem fica decrescente
(check-equal? (ordena > (list 5 2 8 1)) (list 8 5 2 1))
;;palavras repetidas ficam vizinhas
(check-equal? (ordena string<? (list "the" "cat" "the" "dog" "the"))
              (list "cat" "dog" "the" "the" "the"))
;;maiúsculas vêm antes das minúsculas
(check-equal? (ordena string<? (list "b" "Z" "a")) (list "Z" "a" "b"))

;;contar
(check-equal? (contar empty) empty)
(check-equal? (contar (list "the")) (list (faz-contagem "the" 1)))
;;"cat" é diferente de "the", vira uma contagem nova
(check-equal? (contar (list "cat" "the" "the"))
              (list (faz-contagem "cat" 1) (faz-contagem "the" 2)))
(check-equal? (contar (list "cat" "dog" "the" "the" "the"))
              (list (faz-contagem "cat" 1)
                    (faz-contagem "dog" 1)
                    (faz-contagem "the" 3)))
;;"A" e "a" são palavras diferentes
(check-equal? (contar (list "A" "a" "a"))
              (list (faz-contagem "A" 1) (faz-contagem "a" 2)))

;;vem-antes?
;;3 > 1, a contagem maior vem antes
(check-true (vem-antes? (faz-contagem "the" 3) (faz-contagem "cat" 1)))
(check-false (vem-antes? (faz-contagem "cat" 1) (faz-contagem "the" 3)))
;;empate, decide pela palavra: "cat" < "dog"
(check-true (vem-antes? (faz-contagem "cat" 1) (faz-contagem "dog" 1)))
(check-false (vem-antes? (faz-contagem "dog" 1) (faz-contagem "cat" 1)))
;;empate, maiúscula vem antes da minúscula
(check-true (vem-antes? (faz-contagem "Zoo" 2) (faz-contagem "abc" 2)))

;;n-primeiros
(check-equal? (n-primeiros (list 1 2 3) 2) (list 1 2))
(check-equal? (n-primeiros (list 1 2 3) 0) empty)
;;n maior que o tamanho da lista, produz a lista inteira
(check-equal? (n-primeiros (list 1 2 3) 10) (list 1 2 3))
(check-equal? (n-primeiros empty 5) empty)

;;formata
(check-equal? (formata empty) "")
(check-equal? (formata (list (faz-contagem "the" 3) (faz-contagem "cat" 1)))
              "the 3\ncat 1\n")

;;conta-palavras
;;the 3, cat 1 e dog 1 empate entre cat e dog resolvido pela ordem alfabética
(check-equal? (conta-palavras "the cat the dog the" 2) "the 3\ncat 1\n")
(check-equal? (conta-palavras "the cat the dog the" 3) "the 3\ncat 1\ndog 1\n")
;;n maior que a quantidade de palavras, escreve todas
(check-equal? (conta-palavras "the cat the dog the" 10)
              "the 3\ncat 1\ndog 1\n")
;;maiúsculas e minúsculas são diferentes: a 2, b 2, A 1, B 1
(check-equal? (conta-palavras "b a B A a b" 4) "a 2\nb 2\nA 1\nB 1\n")
;;quebras de linha e tabulações também separam as palavras
(check-equal? (conta-palavras "um dois\ndois\tum\num" 5) "um 3\ndois 2\n")
;;texto vazio, nenhuma palavra
(check-equal? (conta-palavras "" 5) "")

;;Parser de argumentos da linha de comando
(define output-function (make-parameter "output.txt"))
(define number-of-words (make-parameter "5"))
(define input-function (make-parameter "texto.txt"))

(define args (command-line #:program "contador-palavras"
                           #:once-each
                           [("-i" "--input") if
                             "nome do arquivo de entrada (default: texto.txt)"
                             (input-function if)]
                           [("-o" "--output") of
                             "nome do arquivo de saida (default: output.txt)"
                             (output-function of)]
                           [("-n") n
                             "numero de palavras (default: 5)"
                             (number-of-words n)]
                           #:args ()
                           (list (input-function) (output-function) (number-of-words))))

(define arg-lst args)

(define input-file (first arg-lst))  
(define output-file (second arg-lst))
(define number-words (third arg-lst))

;;leitura do arquivo de entrada
(define in-port (open-input-file input-file))
(define input-text (port->string in-port))
(close-input-port in-port)

;;criacao do texto de saida
;;Essa criacao eh feita pela chamada da funcao conta palavras
(define output-text (conta-palavras input-text (string->number number-words)))

;;escrita do resultado no arquivo de saida.
(define out-port (open-output-file output-file #:exists 'replace))
(display output-text out-port)
(close-output-port out-port)


