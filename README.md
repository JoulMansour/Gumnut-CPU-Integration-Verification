# Gumnut CPU – Integration & Verification

Implementation and verification of the Gumnut 8-bit processor as part of the Digital Logic Design course at the Hebrew University of Jerusalem (HUJI).

## Overview

This project focuses on integrating the Gumnut processor's existing RTL building blocks into a functional CPU and verifying its operation using SystemVerilog.

## Main Components

- **CPU Integration:** Connected the processor core with instruction and data memories.
- **Core Integration:** Integrated the control unit, processor unit, and program counter unit.
- **Clock and I/O Logic:** Implemented clock division and registered input/output stages.
- **SystemVerilog Verification:** Developed self-checking testbenches to verify instruction execution, branching, memory transactions, and I/O operations.
- **Application Testing:** Executed a modulo algorithm (A mod B) on the assembled CPU and verified its results across multiple corner cases.

## Technologies

- SystemVerilog
- RTL Design
- Digital Logic Design
- CPU Architecture
- Hardware Verification
- Simulation and Waveform Analysis

## Key Learning Outcomes

- Integrating modular RTL designs into a complete processor.
- Understanding CPU datapaths, control units, and memory interfaces.
- Developing self-checking hardware testbenches.
- Debugging and verifying processor functionality through simulation.
