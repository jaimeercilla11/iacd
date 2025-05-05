(deftemplate roll
   (slot frame)      
   (slot intento)    
   (slot pinos)      )

(deftemplate frame
   (slot numero)     
   (slot roll1 (default 0))  
   (slot roll2 (default 0))  
   (slot roll3 (default 0))  
   (slot tipo (default "Normal"))       
   (slot bonus (default 0))             
   (slot puntuacion (default 0))        
)

(defrule inicializar-juego
   (declare (salience 100))
   =>
   (loop-for-count (?i 1 10)
      (assert (frame (numero ?i)))
   )
)

(defrule registrar-lanzamientos
   =>
   (assert (roll (frame 1) (intento 1) (pinos 10)))  ; Strike
   (assert (roll (frame 2) (intento 1) (pinos 9)))
   (assert (roll (frame 2) (intento 2) (pinos 1)))  ; Spare
   (assert (roll (frame 3) (intento 1) (pinos 5)))
   (assert (roll (frame 3) (intento 2) (pinos 5)))  ; Spare
   (assert (roll (frame 4) (intento 1) (pinos 7)))
   (assert (roll (frame 4) (intento 2) (pinos 2)))
   (assert (roll (frame 5) (intento 1) (pinos 10)))  ; Strike
   (assert (roll (frame 6) (intento 1) (pinos 10)))  ; Strike
   (assert (roll (frame 7) (intento 1) (pinos 10)))  ; Strike
   (assert (roll (frame 8) (intento 1) (pinos 2)))
   (assert (roll (frame 8) (intento 2) (pinos 3)))
   (assert (roll (frame 9) (intento 1) (pinos 6)))
   (assert (roll (frame 9) (intento 2) (pinos 4)))  ; Spare
   (assert (roll (frame 10) (intento 1) (pinos 7)))
   (assert (roll (frame 10) (intento 2) (pinos 3))) ; Spare
   (assert (roll (frame 10) (intento 3) (pinos 3))) ; Bonus
)

(defrule asignar-lanzamientos
   ?r <- (roll (frame ?n) (intento ?i) (pinos ?p))
   ?f <- (frame (numero ?n))
   =>
   (if (= ?i 1) then (modify ?f (roll1 ?p)))
   (if (= ?i 2) then (modify ?f (roll2 ?p)))
   (if (= ?i 3) then (modify ?f (roll3 ?p)))
   (retract ?r)
)

(defrule identificar-strike
   ?f <- (frame (numero ?n) (roll1 10) (tipo "Normal"))
   =>
   (modify ?f (tipo "Strike"))
)

(defrule identificar-spare
   ?f <- (frame (numero ?n) (roll1 ?r1&~0) (roll2 ?r2&~0) (tipo "Normal"))
   (test (= (+ ?r1 ?r2) 10))
   =>
   (modify ?f (tipo "Spare"))
)

(defrule calcular-bonus-strike
   ?f <- (frame (numero ?n) (tipo "Strike") (puntuacion ?p))
   ?s1 <- (frame (numero ?n2&:(= ?n2 (+ ?n 1))) (roll1 ?p1))
   ?s2 <- (frame (numero ?n3&:(= ?n3 (+ ?n 2))) (roll1 ?p2))
   =>
   (modify ?f (bonus (+ ?p1 ?p2)))
)

(defrule calcular-bonus-spare
   ?f <- (frame (numero ?n) (tipo "Spare") (puntuacion ?p))
   ?s1 <- (frame (numero ?n2&:(= ?n2 (+ ?n 1))) (roll1 ?p1))
   =>
   (modify ?f (bonus ?p1))
)

(defrule calcular-puntuacion-frames
   ?f <- (frame (numero ?n) (roll1 ?r1) (roll2 ?r2) (roll3 ?r3) (bonus ?b) (puntuacion ?p))
   =>
   (modify ?f (puntuacion (+ ?r1 ?r2 ?r3 ?b)))
)

(defrule calcular-puntuacion-total
   (not (roll))  
   =>
   (bind ?total 0)
   (do-for-all-facts ((?f frame)) TRUE
      (bind ?total (+ ?total ?f:puntuacion))
   )
   (printout t "Puntuacion Total: " ?total crlf)
)
