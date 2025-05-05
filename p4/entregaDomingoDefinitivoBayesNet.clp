(deftemplate sintoma
(slot nombre)
(slot presente (type SYMBOL) (allowed-values si no)))


(deftemplate causa
(slot nombre)
(slot probabilidad (type FLOAT)))


(deffacts sintomas-iniciales
(sintoma (nombre CPU_Alta) (presente no))
(sintoma (nombre RAM_Error) (presente no))
(sintoma (nombre Disco_Error) (presente no))
(sintoma (nombre Temp_Alta) (presente no))
(sintoma (nombre Reinicio) (presente no))
(sintoma (nombre SO_Inestable) (presente no))
(sintoma (nombre Caida_Servidor) (presente no)))


(deffacts causas-iniciales
(causa (nombre CPU_Alta) (probabilidad 0.3))
(causa (nombre RAM_Error) (probabilidad 0.15))
(causa (nombre Disco_Error) (probabilidad 0.1))
(causa (nombre Temp_Alta) (probabilidad 0.8))
(causa (nombre Reinicio) (probabilidad 0.1))
(causa (nombre SO_Inestable) (probabilidad 0.2))
(causa (nombre Caida_Servidor) (probabilidad 0.01)))


(defrule calcular-temp-alta
"Si CPU_Alta está presente, aumenta la probabilidad de Temp_Alta."
(sintoma (nombre CPU_Alta) (presente si))
?t <- (causa (nombre Temp_Alta) (probabilidad ?p))
(test (< ?p 0.9))
=>
(modify ?t (probabilidad 0.9))
(printout t "Se ha actualizado la probabilidad de Temp_Alta a 0.9" crlf))


(defrule calcular-so-inestable
"Si CPU_Alta o Disco_Error están presentes, aumenta SO_Inestable."
(or
(sintoma (nombre CPU_Alta) (presente si))
(sintoma (nombre Disco_Error) (presente si)))
?s <- (causa (nombre SO_Inestable) (probabilidad ?p))
(test (< ?p 0.85))
=>
(modify ?s (probabilidad 0.85))
(printout t "Se ha actualizado la probabilidad de SO_Inestable a 0.85" crlf))


(defrule calcular-reinicio
"Evalúa la probabilidad de reinicio basado en RAM_Error y/o Temp_Alta."
(or
(sintoma (nombre RAM_Error) (presente si))
(sintoma (nombre Temp_Alta) (presente si)))
?r <- (causa (nombre Reinicio) (probabilidad ?p))
(test (< ?p 0.9))
=>
(modify ?r (probabilidad 0.9))
(printout t "Se ha actualizado la probabilidad de Reinicio a 0.9" crlf))


(defrule calcular-caida-servidor
"Calcula la probabilidad de caida del servidor considerando Reinicio, SO_Inestable y Temp_Alta."
(or
(sintoma (nombre Reinicio) (presente si))
(sintoma (nombre SO_Inestable) (presente si))
(sintoma (nombre Temp_Alta) (presente si)))
?c <- (causa (nombre Caida_Servidor) (probabilidad ?p))
(test (< ?p 0.98))
=>
(modify ?c (probabilidad 0.98))
(printout t "Se ha actualizado la probabilidad de Caida_Servidor a 0.98" crlf))


(defrule ingresar-sintomas
"Permite ingresar síntomas manualmente antes de ejecutar (run)."
(declare (salience 100))
=>
(printout t "Ingrese (de uno en uno aplicando enter) un síntoma válido (CPU_Alta, RAM_Error, Disco_Error, Temp_Alta, Reinicio, SO_Inestable, Caida_Servidor): ")
(bind ?input (read))
(while (neq ?input fin) do
(if (or (eq ?input CPU_Alta) (eq ?input RAM_Error) (eq ?input Disco_Error)
(eq ?input Temp_Alta) (eq ?input Reinicio) (eq ?input SO_Inestable)
(eq ?input Caida_Servidor))
then
(assert (sintoma (nombre ?input) (presente si)))
else
(printout t "Debe ingresar los síntomas de uno en uno aplicando enter cada vez." crlf))
(printout t "Ingrese otro síntoma o 'fin': ")
(bind ?input (read))))


(defrule mostrar-resultados
"Muestra los resultados después de (run)."
(declare (salience -100))
?c <- (causa (nombre ?nombre) (probabilidad ?p))
=>
(printout t "Causa: " ?nombre " - Probabilidad: " ?p crlf))

