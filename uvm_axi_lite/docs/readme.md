# UVM AXI-Lite Verification Environment

This project builds a compact UVM testbench targeting a clock-gated AXI-Lite slave. It demonstrates basic to abusive stimulus, power-aware assertions, scoreboard-driven checking, and coverage for read/write/reg/backpressure/abuse conditions.

## Directory Layout

- `dut/axi_lite_slave.v` – RTL for the clock-gated AXI-Lite slave peripheral with three registers and exposed gated clock.
- `uvm/axi_lite_if.sv` – AXI-Lite interface with modports for DUT/driver/monitor plus register mirrors.
- `uvm/axi_lite_pkg.sv` – Package that collects sequence item, config, env, agent, driver, monitor, scoreboard, coverage, and sequences.
- `uvm/env/` – Component implementations (`axi_env`, `axi_agent`, `axi_driver`, `axi_monitor`, `axi_scoreboard`, `axi_coverage`, `axi_sequencer`).
- `uvm/seqs/` – Basic, random, and abuse stimulus sequences.
- `uvm/tb_top.sv` – Top-level testbench with DUT instantiation, assertions, config distribution, and the default test.
- `sim/run.f` – Example file list for your simulator.

## Simulation Notes

Use your preferred simulator with `run.f` and enable UVM (e.g., `xrun -uvm -f sim/run.f`). The default test (`axi_full_test`) automatically runs the basic, random, and abuse sequences. Reset requests coming from the abuse sequence are forwarded through a `uvm_event` so that the testbench can asynchronously pulse reset mid-transaction.

Power-aware assertions inside `tb_top.sv` enforce that the gated clock turns off after five idle cycles and wakes up within one cycle of renewed bus activity.
