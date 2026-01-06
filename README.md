# Lean Process Simulation & Bottleneck Analysis
This project implements a discrete-event simulation of a multi-stage production process in MATLAB to analyze material flow, identify bottlenecks, and evaluate Lean improvement measures using quantitative KPIs.

The simulation models realistic production behavior including stochastic arrivals, variable processing times, finite buffers, and machine downtime.


## Project Objective
The goal of this project is to demonstrate how Lean and Process Management concepts such as flow, bottlenecks, WIP control, and variability can be analyzed using simulation rather than static averages.
The model supports data-driven evaluation of questions such as:
- Where does the true system bottleneck occur?
- Why does inventory build up at certain process steps?
- How do WIP limits (Kanban) affect cycle time and throughput?
- Does line balancing or variability reduction improve overall performance?


## System Description
The simulated system consists of:
- A serial production line with multiple stations
- FIFO buffers between stations with configurable capacity
- Random interarrival times (Gamma-distributed)
- Random processing times (Lognormal-distributed)
- Optional machine breakdowns and repairs

The system is simulated over a full production shift using a discrete-event approach.


## Key Performance Indicators (KPIs)
The following Lean KPIs are measured based on time-dependent system behavior:
- Throughput (parts per hour)
- Cycle time (mean and percentile)
- Work-in-Process (WIP)
- Station utilization
- Blocking time
- Starvation time
- Downtime

KPIs are derived from accumulated system states during the simulation rather than predefined values.


## Bottleneck Identification
The bottleneck is identified using **time-based performance metrics**, not nominal processing times.
Stations are ranked based on a combination of:
- Utilization
- Blocking behavior
- Starvation effects

This allows identification of the true constraint limiting system throughput.


## Improvement Scenarios
The parameter structure enables easy evaluation of Lean improvements such as:
- WIP limits (Kanban / pull systems)
- Line balancing
- Variability reduction
- Reliability improvements at critical stations
Only parameter values need to be changed to compare scenarios.

## Future Improvements

Possible extensions to further increase realism and analytical depth:

- **Parallel Machines / Workstations**  
  Extend the model to allow multiple machines per station to analyze capacity pooling and resource flexibility.
- **Shift Models and Workforce Constraints**  
  Introduce shift calendars, operator availability, and skill-based assignment to study labor-driven bottlenecks.
- **Product Mix and Routing Variants**  
  Simulate multiple product types with different processing times and routes to analyze complexity and mix effects.
- **Advanced Bottleneck Detection**  
  Implement moving-window bottleneck analysis and dynamic constraint shifting over time.
- **Cost-Based KPIs**  
  Integrate cost models (inventory cost, downtime cost, overtime) to support economic decision-making.
- **Visualization Dashboard**  
  Develop a simple dashboard (e.g. with App Designer) for interactive scenario comparison and KPI visualization.




