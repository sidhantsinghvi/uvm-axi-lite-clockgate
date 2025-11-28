`timescale 1ns/1ps
import uvm_pkg::*;
`include "uvm_macros.svh"
import axi_lite_pkg::*;

module tb_top;
  logic clk;
  logic rst_n;

  axi_lite_if axi_if(.clk(clk), .rst_n(rst_n));
  uvm_event reset_event = new("reset_event");

  axi_lite_slave dut (
      .clk(clk),
      .rst_n(rst_n),
      .s_awaddr(axi_if.awaddr),
      .s_awvalid(axi_if.awvalid),
      .s_awready(axi_if.awready),
      .s_wdata(axi_if.wdata),
      .s_wstrb(axi_if.wstrb),
      .s_wvalid(axi_if.wvalid),
      .s_wready(axi_if.wready),
      .s_bresp(axi_if.bresp),
      .s_bvalid(axi_if.bvalid),
      .s_bready(axi_if.bready),
      .s_araddr(axi_if.araddr),
      .s_arvalid(axi_if.arvalid),
      .s_arready(axi_if.arready),
      .s_rdata(axi_if.rdata),
      .s_rresp(axi_if.rresp),
      .s_rvalid(axi_if.rvalid),
      .s_rready(axi_if.rready),
      .gated_clk(axi_if.gated_clk),
      .reg0(axi_if.reg0),
      .reg1(axi_if.reg1),
      .reg2(axi_if.reg2)
  );

  // Clock generation
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  task automatic apply_reset();
    rst_n = 0;
    repeat (5) @(posedge clk);
    rst_n = 1;
  endtask

  initial begin
    apply_reset();
  end

  initial begin
    forever begin
      reset_event.wait_trigger();
      reset_event.reset();
      apply_reset();
    end
  end

  initial begin
    axi_env_cfg cfg = axi_env_cfg::type_id::create("cfg");
    cfg.drv_vif     = axi_if;
    cfg.reset_event = reset_event;
    uvm_config_db#(axi_env_cfg)::set(null, "*", "cfg", cfg);
    uvm_config_db#(virtual axi_lite_if)::set(null, "*", "vif", axi_if);
  end

  // Power aware assertions
  property p_idle_gates_clk;
    @(posedge clk) disable iff (!rst_n)
      (!axi_if.awvalid && !axi_if.wvalid && !axi_if.arvalid)[*5] |-> (axi_if.gated_clk == 1'b0);
  endproperty
  property p_valid_wakes_clk;
    @(posedge clk) disable iff (!rst_n)
      $rose(axi_if.awvalid || axi_if.wvalid || axi_if.arvalid) |-> ##[0:1] axi_if.gated_clk;
  endproperty

  assert property (p_idle_gates_clk) else $error("Clock failed to gate after inactivity");
  assert property (p_valid_wakes_clk) else $error("Clock did not wake after activity");

  initial begin
    run_test("axi_full_test");
  end
endmodule

class axi_full_test extends uvm_test;
  `uvm_component_utils(axi_full_test)

  axi_env     env;
  axi_env_cfg cfg;
  virtual axi_lite_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = axi_env::type_id::create("env", this);
    if (!uvm_config_db#(axi_env_cfg)::get(this, "", "cfg", cfg))
      `uvm_fatal(get_type_name(), "cfg missing")
    if (!uvm_config_db#(virtual axi_lite_if)::get(this, "", "vif", vif))
      `uvm_fatal(get_type_name(), "vif missing")
    uvm_config_db#(axi_env_cfg)::set(this, "env", "cfg", cfg);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    basic_seq::type_id::create("basic").start(env.agent.seqr);
    random_seq::type_id::create("rand").start(env.agent.seqr);
    abuse_seq ::type_id::create("abuse").start(env.agent.seqr);
    phase.drop_objection(this);
  endtask
endclass
