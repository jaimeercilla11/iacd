(deftemplate sintoma
  (slot nombre)
  (slot presente (type SYMBOL) (allowed-values si no)))

(deftemplate causa
  (slot nombre)
  (slot probabilidad (type FLOAT)))

(deffacts probabilidades-iniciales
  ;; Probabilidades extraídas del Anexo A.1
  (causa (nombre CPU_Alta) (probabilidad 0.3))
  (causa (nombre RAM_Error) (probabilidad 0.15))
  (causa (nombre Disco_Error) (probabilidad 0.1))
  (causa (nombre Temp_Alta) (probabilidad 0.8))
  (causa (nombre Reinicio) (probabilidad 0.7))
  (causa (nombre SO_Inestable) (probabilidad 0.6))
  (causa (nombre Caida_Servidor) (probabilidad 0.98)))

(defrule solicitar-sintomas
  "Solicita los síntomas al usuario."
  (declare (salience 100))
  =>
  (printout t "Ingrese si o no para los siguientes síntomas:" crlf)
  (printout t "CPU Alta: ")
  (bind ?cpu (read))
  (assert (sintoma (nombre CPU_Alta) (presente ?cpu)))
  
  (printout t "RAM Error: ")
  (bind ?ram (read))
  (assert (sintoma (nombre RAM_Error) (presente ?ram)))
  
  (printout t "Disco Error: ")
  (bind ?disco (read))
  (assert (sintoma (nombre Disco_Error) (presente ?disco)))
  
  (printout t "Temperatura Alta: ")
  (bind ?temp (read))
  (assert (sintoma (nombre Temp_Alta) (presente ?temp))))

(defrule evaluar-reinicio
  "Evalúa la probabilidad de reinicio basado en la tabla de probabilidades."
  (sintoma (nombre RAM_Error) (presente si))
  (sintoma (nombre Temp_Alta) (presente si))
  =>
  (assert (causa (nombre Reinicio) (probabilidad 0.9))))

(defrule evaluar-reinicio-sin-temp
  "Caso cuando hay RAM_Error pero no Temp_Alta."
  (sintoma (nombre RAM_Error) (presente si))
  (not (sintoma (nombre Temp_Alta) (presente si)))
  =>
  (assert (causa (nombre Reinicio) (probabilidad 0.75))))

(defrule evaluar-so-inestable
  "Evalúa la inestabilidad del sistema operativo basado en CPU y Disco."
  (sintoma (nombre CPU_Alta) (presente si))
  (sintoma (nombre Disco_Error) (presente si))
  =>
  (assert (causa (nombre SO_Inestable) (probabilidad 0.95))))

(defrule evaluar-so-inestable-sin-disco
  "Caso cuando hay CPU alta pero sin errores en disco."
  (sintoma (nombre CPU_Alta) (presente si))
  (not (sintoma (nombre Disco_Error) (presente si)))
  =>
  (assert (causa (nombre SO_Inestable) (probabilidad 0.9))))

(defrule evaluar-temp-alta
  "Evalúa la temperatura del servidor basada en CPU_Alta."
  (sintoma (nombre CPU_Alta) (presente si))
  =>
  (assert (causa (nombre Temp_Alta) (probabilidad 0.8))))

(defrule evaluar-caida-servidor
  "Calcula la probabilidad de caída del servidor con los valores exactos de la tabla."
  (causa (nombre Reinicio) (probabilidad ?p1))
  (causa (nombre SO_Inestable) (probabilidad ?p2))
  (causa (nombre Temp_Alta) (probabilidad ?p3))
  =>
  (bind ?prob-caida (* ?p1 ?p2 ?p3))
  (assert (causa (nombre Caida_Servidor) (probabilidad ?prob-caida))))

(defrule mostrar-diagnostico
  "Muestra las probabilidades calculadas de cada causa."
  (causa (nombre ?nombre) (probabilidad ?prob))
  =>
  (printout t "Probabilidad de " ?nombre " es " ?prob crlf))
