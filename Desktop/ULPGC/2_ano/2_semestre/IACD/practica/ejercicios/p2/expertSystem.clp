(deftemplate sintoma
    (slot nombre)
    (slot probabilidad)
)

(deftemplate enfermedad
    (slot nombre)
    (slot probabilidad-a-priori)
)

(deftemplate diagnostico
    (slot enfermedad)
    (slot probabilidad)
    (slot recomendacion)
)

(deffacts enfermedades
    (enfermedad (nombre gripe) (probabilidad-a-priori 0.33))
    (enfermedad (nombre "resfriado comun") (probabilidad-a-priori 0.433))
    (enfermedad (nombre alergia) (probabilidad-a-priori 0.2322))
    (enfermedad (nombre amigdalitis) (probabilidad-a-priori 0.02))
    (enfermedad (nombre bronquitis) (probabilidad-a-priori 0.02))
    (enfermedad (nombre neumonia) (probabilidad-a-priori 0.02))
)

(defrule calcular-probabilidad
    ?e <- (enfermedad (nombre ?enfermedad) (probabilidad-a-priori ?p))
    (sintoma (nombre ?sintoma) (probabilidad ?prob))
    =>
    (bind ?nueva-probabilidad (* ?p ?prob))
    (modify ?e (probabilidad ?nueva-probabilidad))
)

(defrule print-diagnostico
    ?d <- (diagnostico (enfermedad ?e) (probabilidad ?p) (recomendacion ?r))
    =>
    (printout t "Es probable que tengas " ?e " con una probabilidad de " ?p ". " ?r crlf)
)

(deffacts sintomas-usuario
    (sintoma (nombre fiebre) (probabilidad 0.95))
    (sintoma (nombre tos) (probabilidad 0.82))
    (sintoma (nombre "dificultad para respirar") (probabilidad 0.03))
)

(defrule recomendacion-gripe
    (diagnostico (enfermedad gripe) (probabilidad ?p))
    =>
    (assert (diagnostico (enfermedad gripe) (probabilidad ?p) (recomendacion "Descansa y mantente hidratado.")))
)

(defrule recomendacion-neumonia
    (diagnostico (enfermedad neumonia) (probabilidad ?p))
    =>
    (assert (diagnostico (enfermedad neumonia) (probabilidad ?p) (recomendacion "Consulta a un médico de inmediato.")))
)

