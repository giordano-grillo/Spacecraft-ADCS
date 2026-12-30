# Attitude Determination and Control of a MiniSat
 
This repository contains a Simulink simulation of the attitude determination and control system (ADCS) of a 300 kg MiniSat in medium Earth orbit. The simulation covers one full orbit: the spacecraft is released tumbling, detumbles, slews to an Earth-pointing attitude and then holds it. It was developed for the **Spacecraft Attitude Dynamics** course at Politecnico di Milano (A.Y. 2021-22).
 
## Spacecraft and mission
 
| Item | Value |
|---|---|
| Spacecraft | 300 kg, 1 × 1 × 1.2 m body with two 1.2 × 1 m solar panels; principal inertia 87.6, 68.2, 83.8 kg·m² |
| Orbit | a = 10,000 km, e = 0.0254, i = 23.4°, Ω = 5°, ω = 40° (period 10,760 s) |
| Initial state | Random tumble: ω₀ = [−0.4, 0.6, 0.1] rad/s, about 42 deg/s in magnitude |
| Sensors | Sun sensors (Hyperion SS200), Earth horizon sensors (Maryland Aerospace MAI-SES) and STIM202 MEMS gyroscopes |
| Actuators | Four 1 N and four 100 mN HPGP thrusters (Bradford ECAPS), and four reaction wheels (Bradford W18) in a pyramid |
 
## Model
 
```mermaid
flowchart LR
    ORB["Orbit propagation"]
    SUN["Sun position and eclipse"]
    DIST["Disturbances<br/>gravity gradient, IGRF magnetic field, SRP"]
    DYN["Dynamics<br/>Euler equations"]
    KIN["Kinematics<br/>quaternions"]
    SENS["Sensors<br/>Sun, Earth horizon, gyroscopes"]
    AD["Attitude determination<br/>QUEST or gyro integration"]
    TGT["Target frames<br/>Earth-pointing reference"]
    CTRL["Control<br/>detumbling, slew, pointing"]
    ACT["Actuators<br/>thrusters and reaction wheels"]
    ACT --> DYN
    DIST --> DYN
    DYN --> KIN & SENS & TGT
    KIN --> ORB & SUN & DIST & TGT
    ORB --> SUN & SENS & DIST & AD & TGT
    SUN --> SENS & AD & DIST
    SENS --> AD & CTRL & ACT
    AD --> CTRL
    TGT --> CTRL & DIST
    CTRL --> ACT
```
 
All spacecraft, orbit, sensor and actuator data, and the initial conditions, are defined in the model's Data block.
 
- **Dynamics and kinematics.** Euler's equations with control and disturbance torques, and quaternion kinematics.
- **Disturbances.**
  - Gravity gradient.
  - Magnetic torque from the IGRF model, to degree 4 with 2020 coefficients, acting on an assumed residual dipole.
  - Solar radiation pressure on the body and panels, with a cylindrical eclipse model.
- **Sensors.** Sensor noise is taken from the datasheets. The Sun and Earth sensors carry random pointing errors. The gyroscopes include angle and rate random walk.
- **Attitude determination.** QUEST combines the Sun and Earth directions. During eclipse, and when the two directions become nearly anti-parallel, the attitude comes from integrating the gyro rates, starting from the last QUEST estimate.
- **Control.** Lyapunov-based nonlinear laws are used for each phase:
 
  | Phase | Control law | Time constant | Damping |
  |---|---|---|---|
  | Detumbling | Rate damping | 20 s | — |
  | Slew | Attitude and rate tracking towards the Earth-pointing frame | 300 s | 0.3 |
  | Pointing | Same law with stiffer gains | 50 s | 0.5 |
 
- **Actuators.**
  - The thrusters are on/off devices driven by a Schmitt trigger. The 1 N set fires for large torque demands and the 100 mN set for smaller ones, with a 1% thrust uncertainty.
  - The reaction wheels take over for fine control.
  - The thrusters also desaturate the wheels when needed.
 
## Results
 
- **Detumbling.** The thrusters remove most of the initial rate, and the reaction wheels complete the detumbling in about 400 s.
- **Slew and pointing.** After a 100 s hold, the slew brings the pointing error from about 68° to around 1° in roughly 250 s. For the rest of the orbit the error stays between 0.5° and 1°.
- **Attitude estimation.** The estimation error stays around 0.2° while the Sun and Earth sensors are available. It grows to about 0.9° during eclipse, between 2,500 and 4,900 s, when the gyroscopes alone are used. Near the Sun–Earth singularity, between 8,500 and 9,000 s, it peaks at about 1.3°.
- **Wheel momentum.** The stored momentum peaks at about 1 N·m·s, well within the 18 N·m·s capacity of each wheel.
- **Disturbances.** The gravity gradient reaches about 12 µN·m during detumbling and then falls below 1 µN·m. After that, the magnetic torque (up to about 2.5 µN·m) dominates, and solar radiation pressure is negligible.
 
| Angular velocity during detumbling | Thruster activity (2 = 1 N set, 1 = 100 mN set) |
|---|---|
| ![Angular velocity during detumbling](results/angular_velocity_detumbling.png) | ![Thruster activation](results/thruster_activation.png) |
 
| Pointing error during slew and pointing | Attitude estimation error over one orbit |
|---|---|
| ![Pointing error](results/pointing_error.png) | ![Estimation error](results/estimation_error.png) |
 
| Reaction wheel momentum | Disturbance torques |
|---|---|
| ![Reaction wheel momentum](results/reaction_wheel_momentum.png) | ![Disturbance torques](results/disturbance_torques.png) |
 
## How to run
 
The model needs MATLAB and Simulink R2021a or later, with the Aerospace Blockset and Simulink 3D Animation (two vector utility blocks).
 
Run `run_simulation.m`. It simulates one orbit (10,760 s with a fixed 0.1 s step) and plots the body angular velocity and the attitude quaternion. The scopes inside `Final_Simulation.slx` show the pointing error, estimation error, actuator activity and disturbance torques.
 
## Assumptions and limitations
 
- The Sun direction is constant over the orbit, and the Earth's shadow is modelled as a cylinder.
- The residual magnetic dipole of the spacecraft (0.1 in each axis) is an assumption, not a measured value.
- The thruster minimum impulse bit is not modelled, since the control step is longer than the thruster pulse.
- Atmospheric drag is neglected at this altitude.
 
## Notes on this version
 
The Simulink model is unchanged from the submitted project. `run_simulation.m` was added to run it and plot the main outputs, and the figures come from the project report.
