(deftemplate conexion
    (slot origen)
    (slot destino)
    (slot distancia))

(deftemplate distanciaMasCorta
    (slot nodo)
    (slot valor))

(deftemplate nodoVisitado
    (slot nodo))

(deffacts graph-inicializacion
    (conexion (origen a) (destino b) (distancia 2))
    (conexion (origen a) (destino c) (distancia 3))
    (conexion (origen b) (destino d) (distancia 5))
    (conexion (origen b) (destino e) (distancia 2))
    (conexion (origen c) (destino e) (distancia 5))
    (conexion (origen d) (destino e) (distancia 1))
    (conexion (origen d) (destino c) (distancia 2))
    (conexion (origen e) (destino r) (distancia 3))
    (conexion (origen b) (destino a) (distancia 2))
    (conexion (origen c) (destino a) (distancia 2))
    (conexion (origen a) (destino b) (distancia 5))
    (conexion (origen e) (destino b) (distancia 2))
    (conexion (origen e) (destino c) (distancia 5))
    (conexion (origen e) (destino d) (distancia 1))
    (conexion (origen r) (destino d) (distancia 2))
    (conexion (origen r) (destino e) (distancia 4)))

(defrule solicitar-nodo-inicial
    (declare (salience 100))
    =>
    (printout t "Ingrese el nodo de inicio: " crlf)
    (bind ?inicio (read))
    (assert (distanciaMasCorta (nodo ?inicio) (valor 0))))

(defrule actualizar-distancias
    (distanciaMasCorta (nodo ?actual) (valor ?distancia-actual))
    (conexion (origen ?actual) (destino ?vecino) (distancia ?peso))
    (not (nodoVisitado (nodo ?vecino)))
    =>
    (bind ?nueva-distancia (+ ?distancia-actual ?peso))
    
    ;; Si no hay un registro previo de distancia, se agrega.
    (if (not (any-factp ((?d distanciaMasCorta)) (eq ?vecino (fact-slot-value ?d nodo))))
        then
        (assert (distanciaMasCorta (nodo ?vecino) (valor ?nueva-distancia)))
    else
        (do-for-fact ((?d distanciaMasCorta)) (eq ?vecino (fact-slot-value ?d nodo))
            (if (< ?nueva-distancia (fact-slot-value ?d valor))
                then (modify ?d (valor ?nueva-distancia))))))

(defrule marcar-visitado
    ?d <- (distanciaMasCorta (nodo ?nodo) (valor ?distancia))
    (not (nodoVisitado (nodo ?nodo)))
    =>
    (assert (nodoVisitado (nodo ?nodo))))

(defrule mostrar-resultados
    (declare (salience -10))
    (distanciaMasCorta (nodo ?nodo) (valor ?distancia))
    =>
    (printout t "Distancia mas corta al nodo " ?nodo ": " ?distancia crlf))