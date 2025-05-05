(deftemplate sintoma
    (slot nombre)
    (slot presente))

(deftemplate enfermedad
    (slot nombre)
    (slot probabilidad-a-priori)
    (multislot sintomas)
    (multislot probabilidades-condicionales)
    (slot probabilidad-final))

(deftemplate diagnostico
    (slot enfermedad)
    (slot probabilidad)
    (slot recomendacion))

; Definir las probabilidades a priori de las enfermedades
(deffacts enfermedades
    (enfermedad (nombre gripe) (probabilidad-a-priori 0.33) 
        (sintomas fiebre tos "dificultad para respirar") 
        (probabilidades-condicionales 0.95 0.82 0.16) (probabilidad-final 0))
    (enfermedad (nombre "resfriado comun") (probabilidad-a-priori 0.493) 
        (sintomas fiebre tos "congestion nasal") 
        (probabilidades-condicionales 0.34 0.19 0.97) (probabilidad-final 0))
    (enfermedad (nombre alergia) (probabilidad-a-priori 0.2322) 
        (sintomas "picazon en los ojos" estornudos "congestion nasal") 
        (probabilidades-condicionales 0.17 0.91 0.87) (probabilidad-final 0))
    (enfermedad (nombre amigdalitis) (probabilidad-a-priori 0.02) 
        (sintomas fiebre "dolor de garganta" "dificultad para tragar") 
        (probabilidades-condicionales 0.91 0.97 0.92) (probabilidad-final 0))
    (enfermedad (nombre bronquitis) (probabilidad-a-priori 0.0318) 
        (sintomas tos flema "dificultad para respirar") 
        (probabilidades-condicionales 0.90 0.89 0.81) (probabilidad-final 0))
    (enfermedad (nombre neumonia) (probabilidad-a-priori 0.005) 
        (sintomas fiebre tos "dolor de pecho") 
        (probabilidades-condicionales 0.93 0.90 0.78) (probabilidad-final 0))
)

; Regla para iniciar la solicitud de síntomas
(defrule iniciar-pedido-sintomas
    (declare (salience 100))
    =>
    (printout t "Ingrese un síntoma (o 'fin' para terminar): " crlf)
    (assert (estado-pedir-sintomas)))

; Regla para procesar la entrada del usuario
(defrule recibir-sintoma
    ?e <- (estado-pedir-sintomas)
    =>
    (bind ?input (read))
    (if (neq ?input fin) then
        (assert (sintoma (nombre ?input) (presente si)))
        (assert (estado-pedir-sintomas))
    else
        (retract ?e)
    )
)

; Regla para calcular la probabilidad de cada enfermedad basada en los síntomas ingresados
(defrule calcular-probabilidad
    ?e <- (enfermedad (nombre ?enfermedad) (probabilidad-a-priori ?p) (sintomas $?s) (probabilidades-condicionales $?probs))
    =>
    (bind ?nueva-probabilidad ?p)
    (loop-for-count (?i 1 (length$ ?s))
        (bind ?sintoma (nth$ ?i ?s))
        (bind ?prob (nth$ ?i ?probs))
        (if (any-factp ((?f sintoma)) (eq ?f:nombre ?sintoma)) then
            (bind ?nueva-probabilidad (* ?nueva-probabilidad ?prob))
        )
    )
    (modify ?e (probabilidad-final ?nueva-probabilidad))
)

; Normalizar las probabilidades
(defrule normalizar-probabilidades
    (declare (salience 50))
    =>
    (bind ?suma-total 0)
    (do-for-all-facts ((?e enfermedad)) TRUE
        (bind ?suma-total (+ ?suma-total ?e:probabilidad-final))
    )
    (if (> ?suma-total 0) then
        (do-for-all-facts ((?e enfermedad)) TRUE
            (modify ?e (probabilidad-final (/ ?e:probabilidad-final ?suma-total)))
        )
    )
)

; Regla para imprimir el diagnóstico final
(defrule print-diagnostico
    (enfermedad (nombre ?e) (probabilidad-final ?p))
    (test (> ?p 0))
    =>
    (printout t "Es probable que tengas " ?e " con una probabilidad de " (* ?p 100) "%" crlf))

; Reglas para asignar recomendaciones basadas en la enfermedad
(defrule recomendacion-gripe
    (enfermedad (nombre gripe) (probabilidad-final ?p))
    (test (> ?p 0.2))
    =>
    (printout t "Recomendación: Descansa y mantente hidratado." crlf))

(defrule recomendacion-neumonia
    (enfermedad (nombre neumonia) (probabilidad-final ?p))
    (test (> ?p 0.2))
    =>
    (printout t "Recomendación: Consulta a un médico de inmediato." crlf))
