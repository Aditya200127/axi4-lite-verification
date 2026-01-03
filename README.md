# AXI4-Lite Verification (Runnable)

This is a **practical AXI4-Lite** learning project:
- AXI4-Lite RAM slave (32-bit data)
- AXI4-Lite Master BFM (drives reads/writes)
- Checks: data integrity, protocol ordering, basic assertions (tool-dependent)

## Run
```bash
cd AXI_Lite_Verification
make
./sim_axi_lite
```

You should see `PASS` at the end.

## What to learn
- Handshake: `VALID/READY`
- Separate address & data channels (AW/W and AR/R)
- Response channels (B and R)
- Scoreboard + randomized stimulus
