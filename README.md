# AXI4-Lite Verification Environment

## Overview

This project implements a SystemVerilog-based verification environment for an AXI4-Lite slave interface. The objective is to validate protocol compliance, data integrity, and transaction correctness using a self-checking testbench, randomized stimulus generation, and automated result checking.

The environment consists of an AXI4-Lite RAM slave DUT, a Bus Functional Model (BFM) acting as the master, protocol monitors, assertions, and a scoreboard for end-to-end transaction verification.

---

## Design Under Test (DUT)

### AXI4-Lite RAM Slave

* 32-bit AXI4-Lite slave interface
* Read and write transaction support
* Memory-mapped register/RAM model
* AXI-compliant VALID/READY handshaking

---

## Verification Features

### AXI4-Lite Master BFM

* Generates AXI4-Lite read and write transactions
* Supports randomized address and data generation
* Exercises multiple transaction sequences

### Self-Checking Environment

* Scoreboard-based data integrity checking
* Automatic comparison of expected and actual responses
* PASS/FAIL reporting

### Assertions

* Protocol-level handshake validation
* Transaction ordering checks
* Response channel consistency verification

### Functional Verification

* Directed test scenarios
* Randomized transaction generation
* Corner-case validation

---

## Verification Architecture

```text
AXI Master BFM
      |
      v
+-------------------+
| AXI4-Lite RAM DUT |
+-------------------+
      |
      v
Monitor → Scoreboard → PASS/FAIL
```

---

## Key Concepts Demonstrated

* AXI4-Lite protocol verification
* VALID/READY handshake mechanism
* Separate address and data channels
* Read and write transaction flows
* Response channel verification
* Scoreboard-based checking
* Assertion-based verification
* Randomized stimulus generation

---

## Build and Run

```bash
cd AXI_Lite_Verification
make
./sim_axi_lite
```

Successful execution should display:

```text
PASS
```

at the end of simulation.

---

## Technologies Used

* SystemVerilog
* Assertion-Based Verification (SVA)
* Bus Functional Models (BFM)
* Scoreboard Verification
* Functional Coverage Concepts

---

## Future Enhancements

* Full UVM migration
* Functional coverage collection
* Error injection scenarios
* Protocol coverage metrics
* Multi-master verification support
