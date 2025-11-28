package axi_lite_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  typedef enum {AXI_WRITE, AXI_READ} axi_op_e;
  typedef enum {ABUSE_NONE, ABUSE_EARLY_VALID_DROP, ABUSE_STALL_READY,
                ABUSE_RESET_DURING_WRITE, ABUSE_ILLEGAL_ADDR} axi_abuse_e;

  class axi_lite_item extends uvm_sequence_item;
    rand axi_op_e    op;
    rand bit [31:0]  addr;
    rand bit [31:0]  data;
    rand bit [3:0]   strb;
    rand axi_abuse_e abuse_kind;
    bit [31:0]       obs_reg0;
    bit [31:0]       obs_reg1;
    bit [31:0]       obs_reg2;
    int unsigned     latency_cycles;

    constraint c_default_strb { strb inside {4'hF, 4'h1}; }

    `uvm_object_utils_begin(axi_lite_item)
      `uvm_field_enum(axi_op_e, op, UVM_ALL_ON)
      `uvm_field_int(addr, UVM_ALL_ON)
      `uvm_field_int(data, UVM_ALL_ON)
      `uvm_field_int(strb, UVM_ALL_ON)
      `uvm_field_enum(axi_abuse_e, abuse_kind, UVM_ALL_ON)
      `uvm_field_int(obs_reg0, UVM_DEC)
      `uvm_field_int(obs_reg1, UVM_DEC)
      `uvm_field_int(obs_reg2, UVM_DEC)
      `uvm_field_int(latency_cycles, UVM_DEC)
    `uvm_object_utils_end

    function new(string name = "axi_lite_item");
      super.new(name);
      op          = AXI_WRITE;
      strb        = 4'hF;
      abuse_kind  = ABUSE_NONE;
    endfunction
  endclass

  class axi_env_cfg extends uvm_object;
    `uvm_object_utils(axi_env_cfg)
    virtual axi_lite_if drv_vif;
    bit enable_coverage;
    uvm_event reset_event;
    function new(string name = "axi_env_cfg");
      super.new(name);
      enable_coverage = 1;
    endfunction
  endclass

  `include "env/axi_sequencer.sv"
  `include "env/axi_driver.sv"
  `include "env/axi_monitor.sv"
  `include "env/axi_agent.sv"
  `include "env/axi_scoreboard.sv"
  `include "env/axi_coverage.sv"
  `include "env/axi_env.sv"

  `include "seqs/basic_seq.sv"
  `include "seqs/random_seq.sv"
  `include "seqs/abuse_seq.sv"
endpackage
