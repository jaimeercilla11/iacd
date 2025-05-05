(deffunction mcd (?a ?b)
   (if (= ?a ?b) then
       ?a  ;
   else
       (if (> ?a ?b) then
           (mcd (- ?a ?b) ?b)  
       else
           (mcd ?a (- ?b ?a))  
       )
   )
)

(defrule solicitar-numeros
   =>
   (printout t "Ingrese el primer numero entero positivo: ")
   (bind ?a (read))
   (printout t "Ingrese el segundo numero entero positivo: ")
   (bind ?b (read))
   (assert (numeros ?a ?b))
)

(defrule calcular-mcd
   (numeros ?a ?b)
   =>
   (bind ?resultado (mcd ?a ?b))
   (printout t "El MCD de " ?a " y " ?b " es: " ?resultado crlf)
)

