(define (domain street_cleaning-domain)
 (:requirements :strips :typing :negative-preconditions :numeric-fluents)
 (:types zone sweeper)
 (:predicates 
             (cleaned ?z - zone)
 )
 (:functions 
             (engine_hours ?v - sweeper)
             (work_engine_hours ?v - sweeper)
             (downtime_engine_hours ?v - sweeper)
             (required_engine_hours ?z - zone)
 )
 (:action clean
  :parameters ( ?v - sweeper ?z - zone)
  :precondition (and (not (cleaned ?z)) (<= (+ (required_engine_hours ?z) (engine_hours ?v)) 100) (<= (+ (required_engine_hours ?z) (+ (downtime_engine_hours ?v) (work_engine_hours ?v))) 40))
  :effect (and (cleaned ?z) (increase (engine_hours ?v) (required_engine_hours ?z)) (increase (work_engine_hours ?v) (required_engine_hours ?z))))
 (:action perform_maintenance
  :parameters ( ?v - sweeper)
  :precondition (and (<= 85 (engine_hours ?v)) (<= (+ 7 (+ (downtime_engine_hours ?v) (work_engine_hours ?v))) 40))
  :effect (and (assign (engine_hours ?v) 0) (increase (downtime_engine_hours ?v) 7)))
)
