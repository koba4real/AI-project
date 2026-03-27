# Unified Planning Showcase: Street Sweeper Fleet Optimization

This repository showcases a practical **numeric planning** use case built with the [**Unified Planning Framework (UPF)**](https://github.com/aiplan4eu/unified-planning): scheduling a fleet of street sweepers under coupled operational constraints.

The showcase problem models:
- 3 sweepers (`Spazzatrice`)
- 12 zones (`Zone`)
- A weekly budget per vehicle
- A preventive maintenance policy that resets cumulative engine hours
- An optimization objective: minimize total fleet downtime

## Why Unified Planning Framework

UPF is used here to model and solve a constrained decision process end-to-end:
- declarative domain and problem modeling
- optimal plan search (`enhsp-opt`)
- optional anytime improvement (`enhsp-any`)
- plan simulation and validation
- PDDL export/import round-trip for interoperability

## Repository Structure

- `spazzatrice.ipynb`: original notebook (Italian)
- `spazzatrice_en.ipynb`: English-accessible showcase notebook
- `01-numeric-planning.ipynb`: UPF numeric planning reference example
- `02-optimal-planning.ipynb`: UPF optimal planning reference example
- `exports/spazzatrice_domain.pddl`: exported domain
- `exports/spazzatrice_problem.pddl`: exported problem

## Prerequisites

- Python 3.10+ (tested with modern Python environments)
- Java installed and available in `PATH` (required by ENHSP on Windows)

## Quickstart

1. Create and activate a virtual environment.
2. Install dependencies:

```bash
pip install -r requirements.txt
```

3. Open Jupyter and run notebooks in this order:
   - `01-numeric-planning.ipynb`
   - `02-optimal-planning.ipynb`
   - `spazzatrice_en.ipynb` (main showcase)

## Expected Showcase Outcome

In the default scenario, the planner should:
- find a valid (typically optimal) plan for all 12 zones
- validate the plan with a certified objective value
- report a compact per-vehicle analysis table
- produce/verify a valid plan after PDDL round-trip

The current baseline often yields:
- optimal status with `enhsp-opt`
- 14 actions
- certified downtime metric equal to `14`

## Notes on Language Versions

- `spazzatrice.ipynb` preserves the original Italian narrative.
- `spazzatrice_en.ipynb` is the English version for broader accessibility.
- Model identifiers (action/fluent/object names and exported PDDL file names) are intentionally kept stable across both versions.

## License

This project is released under the MIT License. See `LICENSE`.
