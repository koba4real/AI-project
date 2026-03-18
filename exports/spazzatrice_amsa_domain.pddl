(define (domain amsa_pulizia_strade-domain)
 (:requirements :strips :typing :negative-preconditions :numeric-fluents)
 (:types zone spazzatrice)
 (:predicates 
             (pulita ?z - zone)
 )
 (:functions 
             (ore_motore ?v - spazzatrice)
             (ore_motore_lavoro ?v - spazzatrice)
             (ore_motore_fermo ?v - spazzatrice)
             (ore_necessarie ?z - zone)
 )
 (:action pulisci
  :parameters ( ?v - spazzatrice ?z - zone)
  :precondition (and (not (pulita ?z)) (<= (+ (ore_necessarie ?z) (ore_motore ?v)) 100) (<= (+ (ore_necessarie ?z) (+ (ore_motore_fermo ?v) (ore_motore_lavoro ?v))) 40))
  :effect (and (pulita ?z) (increase (ore_motore ?v) (ore_necessarie ?z)) (increase (ore_motore_lavoro ?v) (ore_necessarie ?z))))
 (:action esegui_manutenzione
  :parameters ( ?v - spazzatrice)
  :precondition (and (<= 85 (ore_motore ?v)) (<= (+ 7 (+ (ore_motore_fermo ?v) (ore_motore_lavoro ?v))) 40))
  :effect (and (assign (ore_motore ?v) 0) (increase (ore_motore_fermo ?v) 7)))
)
