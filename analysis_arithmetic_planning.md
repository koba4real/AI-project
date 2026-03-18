# Arithmetic Analysis of the Street Sweeping Planning Problem

> Note: the canonical project baseline is the notebook model in `spazzatrice_amsa.ipynb`, which uses `QUOTA_SETTIMANALE = 40`.
> This markdown analyzes an earlier exploratory variant with a 49h weekly quota and should be read as a separate what-if study, not as the current baseline implementation.

## 1. Problem Overview

The AMSA street sweeping problem models a fleet of **3 street sweepers** (spazzatrici) that must clean **12 urban zones** within a single weekly planning horizon. Each sweeper is subject to two coupled resource constraints: a **weekly hour budget** and a **cumulative motor-hour threshold** that triggers mandatory maintenance.

### 1.1 Problem Parameters (from notebook)

| Parameter                        | Symbol                | Value    |
| -------------------------------- | --------------------- | -------- |
| Weekly hour budget per sweeper   | `QUOTA_SETTIMANALE`   | **49 h** |
| Motor hour threshold (service)   | `SOGLIA_SERVICE`      | 100 h    |
| Maintenance cost (weekly hours)  | `QUOTA_GIORNALIERA`   | **7 h**  |
| Preventive maintenance threshold | `SOGLIA_SERVICE − 15` | 85 h     |
| Number of sweepers               | N                     | 3        |
| Number of zones                  | n                     | 12       |

### 1.2 Initial Motor Hours (from previous cycles)

| Sweeper | ore_motore₀ | Residual before service R_i = 100 − ore_motore₀ |
| ------- | ----------- | ----------------------------------------------- |
| spaz1   | 90 h        | 10 h                                            |
| spaz2   | 75 h        | 25 h                                            |
| spaz3   | 88 h        | 12 h                                            |

### 1.3 Zone Cleaning Costs

| Zone  | z1  | z2  | z3  | z4  | z5  | z6  | z7  | z8  | z9  | z10 | z11 | z12 |
| ----- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Hours | 5   | 5   | 6   | 6   | 7   | 7   | 7   | 8   | 8   | 8   | 9   | 10  |

**Total workload: W = 86 h**

### 1.4 Action Semantics

- **`pulisci(v, z)`**: Sweeper `v` cleans zone `z`. Preconditions: zone not yet cleaned, `ore_motore(v) + ore_necessarie(z) ≤ 100`, `ore_settimanali(v) + ore_necessarie(z) ≤ 49`. Effects: zone marked clean, both hour counters increase by `ore_necessarie(z)`.

- **`esegui_manutenzione(v)`**: Sweeper `v` undergoes service. Precondition: `ore_motore(v) ≥ 85` (preventive threshold), `ore_settimanali(v) + 7 ≤ 49`. Effects: `ore_motore(v) := 0`, `ore_settimanali(v) += 7`.

---

## 2. Plan Observations

The ENHSP planner produced the following 14-step plan:

| Step | Action                     | spaz1 mot | spaz1 sett | spaz2 mot | spaz2 sett | spaz3 mot | spaz3 sett |
| ---- | -------------------------- | --------- | ---------- | --------- | ---------- | --------- | ---------- |
| 1    | pulisci(spaz2, z2)         | 90        | 0          | 80        | 5          | 88        | 0          |
| 2    | pulisci(spaz2, z1)         | 90        | 0          | 85        | 10         | 88        | 0          |
| 3    | pulisci(spaz2, z4)         | 90        | 0          | 91        | 16         | 88        | 0          |
| 4    | pulisci(spaz2, z3)         | 90        | 0          | 97        | 22         | 88        | 0          |
| 5    | pulisci(spaz1, z12)        | 100       | 10         | 97        | 22         | 88        | 0          |
| 6    | esegui_manutenzione(spaz3) | 100       | 10         | 97        | 22         | 0         | 7          |
| 7    | pulisci(spaz3, z5)         | 100       | 10         | 97        | 22         | 7         | 14         |
| 8    | pulisci(spaz3, z7)         | 100       | 10         | 97        | 22         | 14        | 21         |
| 9    | pulisci(spaz3, z6)         | 100       | 10         | 97        | 22         | 21        | 28         |
| 10   | pulisci(spaz3, z9)         | 100       | 10         | 97        | 22         | 29        | 36         |
| 11   | esegui_manutenzione(spaz1) | 0         | 17         | 97        | 22         | 29        | 36         |
| 12   | pulisci(spaz3, z8)         | 0         | 17         | 97        | 22         | 37        | 44         |
| 13   | pulisci(spaz1, z10)        | 8         | 25         | 97        | 22         | 37        | 44         |
| 14   | pulisci(spaz1, z11)        | 17        | 34         | 97        | 22         | 37        | 44         |

### 2.1 Plan Summary

| Sweeper | Zones cleaned      | Cleaning hours | Maintenance events | Weekly hours used | Weekly budget remaining |
| ------- | ------------------ | -------------- | ------------------ | ----------------- | ----------------------- |
| spaz1   | z12, z10, z11      | 27 h           | 1 (cost 7 h)       | 34 h              | **15 h unused**         |
| spaz2   | z2, z1, z4, z3     | 22 h           | 0                  | 22 h              | **27 h unused**         |
| spaz3   | z5, z7, z6, z9, z8 | 37 h           | 1 (cost 7 h)       | 44 h              | **5 h unused**          |

### 2.2 Key Observations

1. **All 3 sweepers are used** — no sweeper is idle.
2. **2 out of 3 sweepers undergo maintenance** (spaz1 and spaz3).
3. **spaz2 avoids maintenance** entirely: 75 + 22 = 97 < 100.
4. **Total weekly hours consumed**: 34 + 22 + 44 = **100 h** out of 147 h fleet capacity.
5. **47 h of fleet weekly budget is unused** (32% slack).
6. spaz2 uses only **45% of its weekly budget**.
7. The plan succeeds comfortably — no constraint is critically tight.

---

## 3. Workload Analysis

### 3.1 Aggregate Statistics

| Metric                   | Value          |
| ------------------------ | -------------- |
| Number of zones n        | 12             |
| Total workload W         | 86 h           |
| Minimum zone cost c_min  | 5 h            |
| Maximum zone cost c_max  | 10 h           |
| Mean zone cost c̄         | 86/12 ≈ 7.17 h |
| Median zone cost         | 7 h            |
| Standard deviation σ     | 1.59 h         |
| Coefficient of variation | 22.2%          |

### 3.2 Workload Distribution by Cost

| Cost (h)  | Zones       | Count  | Subtotal |
| --------- | ----------- | ------ | -------- |
| 5         | z1, z2      | 2      | 10 h     |
| 6         | z3, z4      | 2      | 12 h     |
| 7         | z5, z6, z7  | 3      | 21 h     |
| 8         | z8, z9, z10 | 3      | 24 h     |
| 9         | z11         | 1      | 9 h      |
| 10        | z12         | 1      | 10 h     |
| **Total** |             | **12** | **86 h** |

The workload is relatively homogeneous (σ/c̄ = 22%), with a slight right skew toward larger zones. This low variance reduces bin-packing difficulty.

---

## 4. Resource Capacity Analysis

### 4.1 Gross Fleet Weekly Capacity

```
C_gross = N × QUOTA_SETTIMANALE = 3 × 49 = 147 h
```

### 4.2 Pre-Maintenance Motor Capacity

Before any maintenance, each sweeper can only clean until `ore_motore` reaches 100:

| Sweeper   | ore_motore₀ | Residual R_i | Weekly limit | Pre-maint effective C_pre(i) |
| --------- | ----------- | ------------ | ------------ | ---------------------------- |
| spaz1     | 90          | 10 h         | 49 h         | min(10, 49) = **10 h**       |
| spaz2     | 75          | 25 h         | 49 h         | min(25, 49) = **25 h**       |
| spaz3     | 88          | 12 h         | 49 h         | min(12, 49) = **12 h**       |
| **Total** |             | **47 h**     |              | **47 h**                     |

**R_total = 47 h < W = 86 h** → Maintenance is mandatory. The fleet cannot complete the workload without at least some sweepers undergoing service.

### 4.3 Maintenance Eligibility

Maintenance requires `ore_motore ≥ 85` (preventive threshold):

| Sweeper | ore_motore₀ | Can maintain immediately? | Hours needed to reach threshold |
| ------- | ----------- | ------------------------- | ------------------------------- |
| spaz1   | 90 ≥ 85     | **Yes**                   | 0 h                             |
| spaz2   | 75 < 85     | **No**                    | 10 h of cleaning to reach 85    |
| spaz3   | 88 ≥ 85     | **Yes**                   | 0 h                             |

**spaz2 cannot immediately maintain** — it must first clean at least 10 h of zones (reaching ore_motore = 85) before it becomes eligible for maintenance. This is a meaningful constraint.

### 4.4 Post-Maintenance Effective Capacity

After maintenance, `ore_motore` resets to 0, giving 100 h of motor capacity. The binding constraint becomes the remaining weekly budget:

```
C_post(i) = QUOTA_SETTIMANALE − R_i − QUOTA_GIORNALIERA = 49 − R_i − 7
(where R_i is the cleaning done before maintenance)
```

**Total effective capacity per sweeper (pre-maint cleaning + post-maint cleaning):**

For a sweeper that cleans R_i hours, then maintains, then cleans more:

```
C_eff(i) = R_i + (49 − R_i − 7) = 42 h    (independent of R_i!)
```

This is a key result: **the effective cleaning capacity of any sweeper that performs exactly one maintenance is always 42 h**, regardless of when in its schedule the maintenance occurs.

| Sweeper            | Strategy                                  | Effective cleaning capacity |
| ------------------ | ----------------------------------------- | --------------------------- |
| spaz1              | 1 maintenance                             | 42 h                        |
| spaz2 (no maint)   | 0 maintenances                            | 25 h (motor-limited)        |
| spaz2 (with maint) | 1 maintenance (needs 10 h cleaning first) | 42 h                        |
| spaz3              | 1 maintenance                             | 42 h                        |

### 4.5 Fleet Effective Capacity Scenarios

| Scenario                              | spaz1 | spaz2 | spaz3 | Fleet total         |
| ------------------------------------- | ----- | ----- | ----- | ------------------- |
| No maintenance                        | 10    | 25    | 12    | **47 h** ✗ (< 86 h) |
| spaz1 + spaz3 maintain, spaz2 doesn't | 42    | 25    | 42    | **109 h** ✓         |
| All three maintain                    | 42    | 42    | 42    | **126 h** ✓         |

The actual plan uses the second scenario (spaz1 + spaz3 maintain, spaz2 doesn't), with fleet capacity = 109 h.

---

## 5. Slack and Triviality Detection

### 5.1 System Slack

```
Fleet net capacity (2 maintenances):  147 − 2×7 = 133 h available for cleaning
Total cleaning workload:              86 h
──────────────────────────────────────────
Absolute slack:                       47 h
Relative slack:                       47/133 = 35.3%
```

**Alternatively, measuring against effective capacity:**

```
Fleet effective capacity:  109 h  (actual scenario)
Total workload:             86 h
──────────────────────────────────────────
Absolute slack:             23 h
Relative slack:             23/109 = 21.1%
```

### 5.2 Single-Sweeper Sufficiency Test

Can a **single sweeper** complete all 86 h of cleaning?

- Maximum effective capacity of one sweeper (with 1 maintenance): 42 h
- **42 h < 86 h → No single sweeper can complete all zones** ✓

Can **two sweepers** complete all zones?

- Best case (both maintain): 42 + 42 = 84 h
- **84 h < 86 h → Two sweepers cannot reliably complete all zones** ✓

**All three sweepers are required.** This is a genuine fleet-coordination requirement.

### 5.3 Two-Sweeper Marginal Infeasibility (Detailed)

The fact that 84 h < 86 h (by only 2 h) is noteworthy. If any zone cost were reduced by 2 h, two sweepers would suffice. This marginal infeasibility of the two-sweeper case is a positive structural feature — but it is undermined by the excessive slack when all three sweepers are used.

### 5.4 Constraint Tightness in the Actual Plan

| Sweeper | Weekly hours used | Budget remaining      | Final ore_motore | Motor headroom |
| ------- | ----------------- | --------------------- | ---------------- | -------------- |
| spaz1   | 34 / 49           | **15 h (31% unused)** | 17 / 100         | 83 h           |
| spaz2   | 22 / 49           | **27 h (55% unused)** | 97 / 100         | 3 h            |
| spaz3   | 44 / 49           | **5 h (10% unused)**  | 37 / 100         | 63 h           |

Only spaz3's weekly budget is somewhat tight (5 h remaining). spaz2's weekly budget is **more than half unused**. This confirms the planning problem has substantial slack in the weekly-budget dimension.

### 5.5 Triviality Diagnosis

| Criterion                           | Status               | Assessment             |
| ----------------------------------- | -------------------- | ---------------------- |
| Single sweeper can do all work      | No                   | ✓ Non-trivial          |
| Two sweepers can do all work        | No (barely)          | ✓ Non-trivial          |
| All 3 sweepers required             | Yes                  | ✓ Non-trivial          |
| Maintenance is required             | Yes (for 2 sweepers) | ✓ Non-trivial          |
| Weekly budget is tight              | **No (32% slack)**   | ✗ Trivial dimension    |
| Motor constraint binds post-service | **No (42 < 100)**    | ✗ Trivial post-service |
| Allocation decisions are forced     | **Weakly**           | Partially trivial      |

**Overall assessment:** The problem is **structurally non-trivial** (all sweepers needed, maintenance required) but **arithmetically loose** in the weekly-budget dimension. The planner is never forced into genuinely difficult allocation choices because the weekly budget slack absorbs suboptimal decisions. After a single maintenance, the motor-hour constraint becomes irrelevant for the remainder of the week (42 h cleaning < 100 h motor capacity), eliminating multi-cycle maintenance complexity.

---

## 6. Mathematical Conditions for Trivial Planning

### 6.1 Definitions

Let:

- W = total cleaning workload (sum of all zone costs)
- N = number of sweepers
- Q = weekly hour quota per sweeper (QUOTA_SETTIMANALE)
- S = service threshold (SOGLIA_SERVICE)
- M = maintenance cost in weekly hours (QUOTA_GIORNALIERA)
- R_i = S − ore_motore₀(i) = residual motor hours before service for sweeper i
- R_total = Σ R_i
- n_m = number of maintenance events in the plan

### 6.2 Utilization Ratio

```
ρ = (W + n_m × M) / (N × Q)
```

This is the fraction of the fleet's total weekly budget consumed by cleaning and maintenance.

| ρ range         | Planning difficulty                          |
| --------------- | -------------------------------------------- |
| ρ < 0.50        | Trivially easy — massive overcapacity        |
| 0.50 ≤ ρ < 0.70 | Easy — significant slack                     |
| 0.70 ≤ ρ < 0.85 | Moderate — some allocation pressure          |
| 0.85 ≤ ρ < 0.95 | Hard — tight constraints, meaningful choices |
| 0.95 ≤ ρ ≤ 1.00 | Very hard — near-limit feasibility           |
| ρ > 1.00        | Infeasible                                   |

**Current instance:** ρ = (86 + 14) / 147 = 100/147 = **0.68 → Easy**

### 6.3 Motor-Hour Tightness Ratio

```
μ = R_total / W
```

| μ range       | Motor constraint difficulty                                    |
| ------------- | -------------------------------------------------------------- |
| μ > 1.0       | No maintenance needed — motor constraint never binds           |
| 0.5 < μ ≤ 1.0 | Some maintenance, flexible scheduling                          |
| 0.3 < μ ≤ 0.5 | Maintenance critical, limited flexibility                      |
| μ ≤ 0.3       | Very tight — early mandatory maintenance, possible multi-cycle |

**Current instance:** μ = 47/86 = **0.55 → Some maintenance, flexible**

### 6.4 Formal Triviality Conditions

**Condition T1 — Weekly-budget trivial:**

```
W + n_m × M ≪ N × Q    (equivalently: ρ < 0.70)
```

Current: 100 ≪ 147 (ρ = 0.68). **Satisfied → trivial in weekly budget.**

**Condition T2 — Motor-hour trivial (no maintenance needed):**

```
R_total ≥ W
```

Current: 47 < 86. **Not satisfied → maintenance is needed.** ✓

**Condition T3 — Post-service motor trivial:**

```
Q − M ≤ S    (net weekly cleaning capacity fits within one motor cycle)
```

Current: 49 − 7 = 42 ≤ 100. **Satisfied → after one maintenance, motor hours never trigger again within the week.** This means maintenance planning is a one-shot decision, not a recurring challenge.

**Condition T4 — Single-sweeper trivial:**

```
W ≤ Q − M    (all work fits on one sweeper after one maintenance)
```

Current: 86 > 42. **Not satisfied** ✓

**Condition T5 — Maintenance irrelevant:**

```
∀i: ore_motore₀(i) + W/N < S
```

Current: 90 + 28.7 = 118.7 > 100. **Not satisfied** ✓

### 6.5 Summary

| Condition                         | Trivial?         | Impact                                                       |
| --------------------------------- | ---------------- | ------------------------------------------------------------ |
| T1: Weekly budget is loose        | **Yes** (ρ=0.68) | Planner has 32% slack — suboptimal allocation still feasible |
| T2: No maintenance needed         | **No**           | Maintenance is mandatory for at least 2 sweepers ✓           |
| T3: Post-service motor is trivial | **Yes**          | After one service, motor never binds again in the week       |
| T4: Single sweeper suffices       | **No**           | All 3 sweepers required ✓                                    |
| T5: Maintenance irrelevant        | **No**           | Sweepers near threshold ✓                                    |

**The problem is non-trivial in the motor-hour/maintenance dimension, but trivial in the weekly-budget dimension. The weekly budget slack (32%) is the primary source of planning ease.**

---

## 7. Threshold Analysis

### 7.1 Target Ranges for Non-Trivial Problems

For a genuinely challenging planning instance, both constraints should be tight simultaneously:

```
ρ ∈ [0.85, 0.95]    → weekly budget is tight
μ ∈ [0.15, 0.35]    → motor constraint is binding and frequent
```

### 7.2 Parameter Sensitivity Analysis

#### Effect of QUOTA_SETTIMANALE (Q)

Reducing Q is the most direct way to increase ρ:

| Q            | Fleet capacity N×Q | ρ (with 2 maint.) | ρ (with 3 maint.) | Assessment                                      |
| ------------ | ------------------ | ----------------- | ----------------- | ----------------------------------------------- |
| 49 (current) | 147                | 0.68              | 0.72              | Easy                                            |
| 45           | 135                | 0.74              | 0.79              | Moderate                                        |
| 40           | 120                | 0.83              | 0.88              | Moderate-to-Hard                                |
| 38           | 114                | 0.88              | 0.94              | Hard                                            |
| 35           | 105                | 0.95              | 1.00              | Very hard / borderline                          |
| 33           | 99                 | 1.01              | 1.07              | Infeasible (without extraordinary optimization) |

#### Effect of QUOTA_GIORNALIERA (M)

Increasing maintenance cost makes the maintain-vs-clean trade-off more significant:

| M           | Maintenance cost 2× | Maintenance cost 3× | ρ (Q=49, 2 maint) | ρ (Q=49, 3 maint) |
| ----------- | ------------------- | ------------------- | ----------------- | ----------------- |
| 7 (current) | 14                  | 21                  | 0.68              | 0.73              |
| 10          | 20                  | 30                  | 0.72              | 0.79              |
| 12          | 24                  | 36                  | 0.75              | 0.83              |
| 14          | 28                  | 42                  | 0.78              | 0.87              |

#### Effect of Initial Motor Hours (ore_motore₀)

Increasing initial motor hours reduces R_total and μ:

| Configuration        | R_total | μ    | Pre-maint fleet capacity | Maint mandatory?         |
| -------------------- | ------- | ---- | ------------------------ | ------------------------ |
| 90, 75, 88 (current) | 47      | 0.55 | 47 h                     | Yes (2+ sweepers)        |
| 95, 85, 92           | 23      | 0.27 | 23 h                     | Yes (all 3)              |
| 95, 90, 95           | 15      | 0.17 | 15 h                     | Yes (all 3, immediately) |
| 98, 95, 97           | 7       | 0.08 | 7 h                      | Yes (all 3, critically)  |

#### Effect of Number of Zones / Workload W

| n zones      | W    | ρ (Q=49, 2 maint) | ρ (Q=49, 3 maint) |
| ------------ | ---- | ----------------- | ----------------- |
| 12 (current) | 86   | 0.68              | 0.73              |
| 14           | ~100 | 0.78              | 0.82              |
| 16           | ~115 | 0.88              | 0.93              |
| 18           | ~130 | 0.98              | 1.03              |

#### Effect of SOGLIA_SERVICE (S)

Lowering S forces more frequent maintenance:

| S             | R_i (spaz1, spaz2, spaz3) for same ratios | Post-maint capacity per sweeper       | Multi-cycle?                                                           |
| ------------- | ----------------------------------------- | ------------------------------------- | ---------------------------------------------------------------------- |
| 100 (current) | 10, 25, 12                                | Q−M = 42 h > any single workload need | No                                                                     |
| 70            | 7, 18, 8                                  | Q−M = 42 h                            | No (42 < 70)                                                           |
| 50            | 5, 12, 6                                  | Q−M = 42 h                            | Maybe (42 < 50, but close)                                             |
| 40            | 4, 10, 5                                  | Q−M = 42 h > 40                       | **Yes** — sweeper hits 40 h motor after 40 h cleaning, needs 2nd maint |

At S=40 with Q=49: after first maint, a sweeper can clean 42 h but the motor limit is 40 h. So it hits the motor limit again at 40 h, requiring a **second maintenance** (if eligible and budget allows). This creates **multi-cycle maintenance planning**, dramatically increasing complexity.

Second maintenance budget: 49 − R_i − 7 − 40 − 7 = 49 − R_i − 54 < 0 for any R_i > 0. So a second maintenance is **infeasible within a single week** at Q=49, S=40. This means the effective per-sweeper capacity becomes `R_i + min(Q − R_i − 7, 40)`.

---

## 8. Realistic Non-Trivial Parameter Configurations

### Configuration A: "Tight Weekly Budget" (Recommended)

The simplest change with the greatest impact: reduce QUOTA_SETTIMANALE.

| Parameter           | Value                            | Change from current |
| ------------------- | -------------------------------- | ------------------- |
| N_sweepers          | 3                                | —                   |
| N_zones             | 12                               | —                   |
| QUOTA_SETTIMANALE   | **38 h**                         | ↓ from 49           |
| SOGLIA_SERVICE      | 100 h                            | —                   |
| QUOTA_GIORNALIERA   | 7 h                              | —                   |
| Zone costs          | 5,5,6,6,7,7,7,8,8,8,9,10 (W=86h) | —                   |
| Initial motor hours | 90, 75, 88                       | —                   |

**Analysis:**

Maintenance timing for each sweeper:

- **spaz1** (R=10): Can clean 10 h, then maintain (eligible at 90 ≥ 85). Post-maint budget: 38 − 10 − 7 = 21 h. Total cleaning: 10 + 21 = **31 h**.
- **spaz2** (R=25): Must clean 10 h to reach ore_motore = 85, then can maintain. Post-maint budget: 38 − 10 − 7 = 21 h. But spaz2 can also clean up to 25 h without maintenance. If it cleans 25 h (motor full), then maintains: 38 − 25 − 7 = 6 h post-maint. Total: 25 + 6 = **31 h**. Alternatively, if spaz2 skips maintenance entirely: **25 h** (motor-limited). The optimal strategy depends on workload assignment.
- **spaz3** (R=12): Can clean 12 h, then maintain. Post-maint budget: 38 − 12 − 7 = 19 h. Total: 12 + 19 = **31 h**.

**Fleet effective capacity:**

- All maintain: 31 + 31 + 31 = **93 h** > 86 h ✓
- spaz2 skips maintenance: 31 + 25 + 31 = **87 h** > 86 h ✓ (just barely!)

**Utilization metrics:**

- With all maintaining (3 × 7 = 21 h maintenance): ρ = (86 + 21) / 114 = **0.94 → Hard**
- With spaz2 skipping maint (2 × 7 = 14 h): ρ = (86 + 14) / 114 = **0.88 → Hard**
- Slack (best case): 93 − 86 = 7 h (**7.5%**)
- Slack (spaz2 no maint): 87 − 86 = **1 h (1.1%!)** → Extremely tight

**Why this is non-trivial:**

1. The planner must decide whether spaz2 should maintain (gaining 6 h post-maint) or skip maintenance (saving 7 h but losing motor capacity). This is a genuine optimization choice.
2. Zone assignment directly affects feasibility — assigning a 10 h zone to the wrong sweeper can make the plan infeasible.
3. The 1 h slack in the spaz2-no-maint scenario means the planner effectively has **zero margin for suboptimal decisions**.
4. spaz2 must specifically accumulate to 85 h motor hours before it can even maintain — requiring careful zone selection.

**Code changes:**

```python
QUOTA_SETTIMANALE = 38
```

---

### Configuration B: "More Zones, Higher Workload"

Increase workload to stress the fleet while keeping parameters otherwise unchanged.

| Parameter         | Value     | Change    |
| ----------------- | --------- | --------- |
| N_zones           | **16**    | ↑ from 12 |
| QUOTA_SETTIMANALE | 49 h      | —         |
| Other params      | unchanged | —         |

**New zone costs (W = 120 h):**

| Zone  | z1  | z2  | z3  | z4  | z5  | z6  | z7  | z8  | z9  | z10 | z11 | z12 | z13 | z14 | z15 | z16 |
| ----- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Hours | 5   | 5   | 6   | 7   | 7   | 7   | 8   | 8   | 8   | 8   | 8   | 8   | 9   | 9   | 9   | 8   |

**Analysis:**

- R_total = 47 h < 120 h → All 3 sweepers must maintain
- Per-sweeper effective (1 maint each): 42 h
- Fleet effective: 3 × 42 = **126 h** > 120 h ✓
- ρ = (120 + 21) / 147 = **0.96 → Very hard**
- Slack: 126 − 120 = **6 h (5%)**

**Why this is non-trivial:**

1. ρ = 0.96 means near-optimal allocation is required
2. All three sweepers must maintain — sequencing decisions matter
3. 6 h slack means misallocating one large zone can cause infeasibility
4. With 16 zones instead of 12, the combinatorial space of zone-to-sweeper assignments increases significantly

**Code changes:**

```python
zone_data = {
    'z1': 5, 'z2': 5, 'z3': 6, 'z4': 7, 'z5': 7, 'z6': 7,
    'z7': 8, 'z8': 8, 'z9': 8, 'z10': 8, 'z11': 8, 'z12': 8,
    'z13': 9, 'z14': 9, 'z15': 9, 'z16': 8,
}
# W = 120 h
```

---

### Configuration C: "Low Service Threshold — Multi-Cycle Maintenance"

Reduce the motor-hour threshold to force more frequent maintenance decisions.

| Parameter            | Value              | Change                            |
| -------------------- | ------------------ | --------------------------------- |
| SOGLIA_SERVICE       | **50 h**           | ↓ from 100                        |
| QUOTA_SETTIMANALE    | **45 h**           | ↓ from 49                         |
| Preventive threshold | 50 − 15 = **35 h** |                                   |
| Initial motor hours  | **45, 38, 43**     | Adjusted to be near new threshold |
| Zone costs           | unchanged (W=86h)  | —                                 |

**Analysis:**

Residual before first service: spaz1=5, spaz2=12, spaz3=7 → R_total = 24 h
μ = 24/86 = **0.28 → Very tight motor constraint**

Post-maintenance capacity:

- spaz1: 5 + min(45 − 5 − 7, 50) = 5 + 33 = **38 h** (weekly-limited since 33 < 50)
- spaz2: 12 + min(45 − 12 − 7, 50) = 12 + 26 = **38 h** (weekly-limited)
- spaz3: 7 + min(45 − 7 − 7, 50) = 7 + 31 = **38 h** (weekly-limited)

BUT: after maintenance, if a sweeper cleans 33 h post-maint, its ore_motore reaches 33, which is < 35 (new preventive threshold). So no second maintenance is triggered. However, if a sweeper tries to clean 38 h post-maint, ore_motore reaches 38 ≥ 35 → could trigger a **second maintenance** if budget allows.

Second maintenance feasibility: 45 − R_i − 7 − cleaning_1 − 7 = budget for post-2nd-maint cleaning. This is 45 − R_i − 14 − cleaning_1. Since cleaning_1 ≤ 50 (motor) and cleaning_1 ≤ 45 − R_i − 14, this is self-limiting. For spaz1: 45 − 5 − 14 = 26 h max cleaning before 2nd maint. But does ore_motore reach 35 after 26 h? Yes (26 < 50 but ≥ 35). So technically a 2nd maint is possible: cleaning budget after = 45 − 5 − 14 − 26 is negative. So **no feasible 2nd maintenance** — weekly budget exhausted.

Fleet effective: 38 + 38 + 38 = **114 h** > 86 h ✓ (but generous)

Let's tighten: **QUOTA_SETTIMANALE = 38 h**

- spaz1: 5 + (38 − 5 − 7) = 5 + 26 = **31 h**
- spaz2: 12 + (38 − 12 − 7) = 12 + 19 = **31 h**
- spaz3: 7 + (38 − 7 − 7) = 7 + 24 = **31 h**
- Fleet: 93 h > 86 h ✓
- ρ = (86 + 21) / 114 = **0.94 → Hard**
- Slack: 7 h (7.5%)

**Why this is non-trivial:**

1. μ = 0.28: Motor constraint is very tight — only 24 h of cleaning before _any_ maintenance
2. All 3 sweepers must maintain almost immediately (within 5-12 h of cleaning)
3. Maintenance timing directly affects which zones can be cleaned pre-service
4. Zone assignment pre-maintenance is heavily constrained (spaz1 can only do 5 h, spaz3 only 7 h)

**Code changes:**

```python
SOGLIA_SERVICE = 50
QUOTA_SETTIMANALE = 38
problem.set_initial_value(ore_motore(spaz1), 45)
problem.set_initial_value(ore_motore(spaz2), 38)
problem.set_initial_value(ore_motore(spaz3), 43)
# Preventive threshold: esegui_manutenzione precondition changes to GE(ore_motore(v), 35)
```

---

### Configuration D: "Asymmetric Fleet + Expensive Maintenance" (Best Overall)

Create asymmetric starting conditions with expensive maintenance, forcing the planner into genuinely difficult trade-offs.

| Parameter         | Value             | Change                                     |
| ----------------- | ----------------- | ------------------------------------------ |
| QUOTA_SETTIMANALE | **40 h**          | ↓ from 49                                  |
| SOGLIA_SERVICE    | 100 h             | —                                          |
| QUOTA_GIORNALIERA | **10 h**          | ↑ from 7 (full working shift)              |
| spaz1 ore_motore₀ | **95**            | Only 5 h before service                    |
| spaz2 ore_motore₀ | **60**            | 40 h before service, below maint threshold |
| spaz3 ore_motore₀ | **92**            | Only 8 h before service                    |
| Zone costs        | unchanged (W=86h) | —                                          |

**Analysis:**

Pre-maintenance capacity:

- spaz1: min(5, 40) = **5 h**
- spaz2: min(40, 40) = **40 h** (motor and weekly align perfectly!)
- spaz3: min(8, 40) = **8 h**
- Fleet pre-maint: **53 h** < 86 h → Maintenance required

Maintenance eligibility:

- spaz1: 95 ≥ 85 → **immediately eligible**
- spaz2: 60 < 85 → **not eligible** until it cleans 25 h (reaching 85)
- spaz3: 92 ≥ 85 → **immediately eligible**

Post-maintenance effective capacity:

- spaz1 (1 maint): 5 + (40 − 5 − 10) = 5 + 25 = **30 h**
- spaz2 (no maint): **40 h** (motor-limited at exactly 100)
- spaz2 (1 maint, after cleaning 25 h to reach 85): 25 + (40 − 25 − 10) = 25 + 5 = **30 h** — worse than no maintenance!
- spaz3 (1 maint): 8 + (40 − 8 − 10) = 8 + 22 = **30 h**
- Fleet effective: 30 + 40 + 30 = **100 h** > 86 h ✓

**Key insight:** spaz2 should **not** maintain, because maintenance costs 10 h but only adds capacity if motor hours would otherwise exceed 100. Since spaz2's 40 h residual exactly matches the 40 h weekly budget, maintenance would strictly reduce its capacity (from 40 h to 30 h). **The planner must discover this.**

**Utilization metrics:**

- ρ = (86 + 20) / 120 = **0.88 → Hard**
- Slack: 100 − 86 = **14 h (14%)**
- spaz1 slack: 30 − assigned hours
- spaz2 is the **critical workhorse**: must absorb ~40 h (5-6 zones)
- spaz1 and spaz3 each have only 30 h → 3-4 zones each

**Why this is the best configuration:**

1. **Asymmetric decisions**: spaz1/spaz3 must maintain early; spaz2 must NOT maintain (counter-intuitive)
2. **Expensive maintenance (10 h)**: Makes the maintain/don't-maintain trade-off significant — 25% of weekly budget
3. **spaz2 is capacity-critical**: If spaz2 is under-utilized, the plan fails
4. **Pre-maintenance zone assignment is constrained**: spaz1 can only clean zones ≤ 5 h (only z1 or z2); spaz3 can clean zones ≤ 8 h
5. **Misallocation is costly**: Assigning z12 (10 h) to spaz1 is infeasible pre-maint (10 > 5), and post-maint it consumes 10/25 = 40% of remaining budget
6. **No trivial dominant strategy**: The planner cannot simply "dump everything on one sweeper"

**Expected plan structure:**

1. spaz1 cleans z1 (5 h) → at motor 95+5=100 → must maintain before doing anything else
2. spaz3 cleans z5 or z6 (7 h) → at motor 92+7=99 → can clean one more 1h zone... but all zones ≥ 5 → must maintain
3. Actually spaz3 at 99 can clean z2 (5h)? No: 99+5=104 > 100. So spaz3 can only clean zones ≤ 8 h such that 92+cost ≤ 100, i.e., cost ≤ 8. After one zone of cost 8: motor=100, must maintain. After one zone of cost 7: motor=99, cannot clean any more zone (min cost 5, 99+5>100), so must maintain.
4. Maintenance interleaving decisions are **forced and consequential**

**Code changes:**

```python
QUOTA_GIORNALIERA = 10
QUOTA_SETTIMANALE = 40
SOGLIA_SERVICE = 100

problem.set_initial_value(ore_motore(spaz1), 95)
problem.set_initial_value(ore_motore(spaz2), 60)
problem.set_initial_value(ore_motore(spaz3), 92)
```

---

### Configuration Summary Table

| Config      | Key change                   | Q      | S      | M      | Init hours | W       | ρ         | Slack | μ    | Difficulty    |
| ----------- | ---------------------------- | ------ | ------ | ------ | ---------- | ------- | --------- | ----- | ---- | ------------- |
| **Current** | —                            | 49     | 100    | 7      | 90,75,88   | 86      | 0.68      | 32%   | 0.55 | **Easy**      |
| **A**       | ↓ weekly budget              | **38** | 100    | 7      | 90,75,88   | 86      | 0.88–0.94 | 1–8%  | 0.55 | **Hard**      |
| **B**       | ↑ zones/workload             | 49     | 100    | 7      | 90,75,88   | **120** | 0.96      | 5%    | 0.39 | **Very Hard** |
| **C**       | ↓ service threshold          | **38** | **50** | 7      | 45,38,43   | 86      | 0.94      | 8%    | 0.28 | **Hard**      |
| **D**       | Asymmetric + expensive maint | **40** | 100    | **10** | 95,60,92   | 86      | 0.88      | 14%   | 0.52 | **Hard**      |

---

## 9. Recommendations for a Balanced Planning Problem

### 9.1 Primary Recommendation: Configuration D

**Configuration D** is recommended as the best balanced configuration because it:

1. **Requires 14% slack** — enough to guarantee feasibility but tight enough that suboptimal allocation can fail
2. **Creates asymmetric roles**: spaz2 is the workhorse (no maintenance), spaz1/spaz3 are maintenance-bound
3. **Makes maintenance expensive** (10 h = 25% of budget), so the decision to maintain has real cost
4. **Forces non-obvious optimization**: spaz2 should NOT maintain despite being eligible after 25 h of cleaning — the planner must discover this
5. **Constrains pre-maintenance zone assignment**: spaz1 limited to ≤ 5 h zones, spaz3 to ≤ 8 h zones before service
6. **Retains the same zone structure** — no need to redesign the zone configuration

### 9.2 Alternative: Configuration A for Minimal Code Change

If only a single parameter change is desired, **Configuration A** (QUOTA_SETTIMANALE = 38) provides the highest impact-to-change ratio. A single constant modification transforms the problem from Easy (ρ=0.68) to Hard (ρ=0.88–0.94).

### 9.3 Alternative: Configuration B for Maximum Challenge

**Configuration B** (16 zones, W=120 h, ρ=0.96) provides the most demanding instance while remaining feasible. However, it requires defining 4 additional zones.

### 9.4 Parameter Tuning Guidelines

To **increase difficulty** (move ρ toward 0.95):

- ↓ QUOTA_SETTIMANALE (strongest single lever)
- ↑ Total workload W (add zones or increase zone costs)
- ↑ QUOTA_GIORNALIERA (makes maintenance more expensive)
- ↑ Initial motor hours (push closer to SOGLIA_SERVICE)

To **decrease difficulty** (if the planner cannot find a solution):

- ↑ QUOTA_SETTIMANALE
- ↓ Zone costs
- ↓ Initial motor hours
- ↓ QUOTA_GIORNALIERA

### 9.5 Non-Triviality Checklist

A well-designed instance should satisfy **all** of the following:

| #   | Condition                                                      | Formula                        |
| --- | -------------------------------------------------------------- | ------------------------------ |
| 1   | No single sweeper can complete all work                        | W > max_i C_eff(i)             |
| 2   | Weekly budget is tight                                         | ρ ≥ 0.80                       |
| 3   | Motor constraint is binding                                    | μ ≤ 0.40                       |
| 4   | At least one sweeper must maintain before cleaning large zones | ∃i: ore_motore₀(i) ≥ S − c_max |
| 5   | Maintenance cost is significant                                | M / Q ≥ 0.15                   |
| 6   | Slack is limited                                               | (C_fleet − W) / C_fleet ≤ 0.15 |

**Current instance score: 2/6** (conditions 1 and 4 only)
**Configuration D score: 5/6** (all except condition 3, where μ=0.52 is close but above 0.40)
**Configuration A score: 5/6** (all except condition 5, where M/Q = 7/38 = 0.18 ✓ — actually 6/6)

---

## Appendix: Key Formulas

**Utilization ratio:**

```
ρ = (W + n_m × M) / (N × Q)
```

**Motor-hour tightness:**

```
μ = R_total / W = Σ(S − ore_motore₀(i)) / W
```

**Per-sweeper effective capacity (with k maintenances):**

```
C_eff(i, k) = min(Q − k×M, R_i + k×S)
```

Note: For k=1, C_eff(i,1) = min(Q − M, R_i + S). Since typically R_i + S > Q − M:

```
C_eff(i, 1) = Q − M    (weekly-budget limited)
```

**Fleet effective capacity:**

```
C_fleet = Σᵢ max_k C_eff(i, k)
```

**Feasibility condition:**

```
C_fleet ≥ W
```

**Non-triviality conditions (all should hold simultaneously):**

```
1. W > Q − M                          single sweeper insufficient
2. ρ ≥ 0.80                           weekly budget is tight
3. μ ≤ 0.40                           motor constraint is binding
4. ∃i: ore_motore₀(i) ≥ S − c_max    at least one sweeper must maintain before cleaning large zones
5. M / Q ≥ 0.15                       maintenance cost is significant
6. (C_fleet − W) / C_fleet ≤ 0.15    slack ≤ 15%
```
