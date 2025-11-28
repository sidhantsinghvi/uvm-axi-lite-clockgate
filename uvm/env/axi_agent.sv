class axi_agent extends uvm_agent;
  `uvm_component_utils(axi_agent)

  axi_env_cfg cfg;
  axi_sequencer seqr;
  axi_driver    drv;
  axi_monitor   mon;
  uvm_analysis_port #(axi_lite_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(axi_env_cfg)::get(this, "", "cfg", cfg))
      `uvm_fatal(get_type_name(), "axi_env_cfg missing")

    seqr = axi_sequencer::type_id::create("seqr", this);
    drv  = axi_driver   ::type_id::create("drv", this);
    mon  = axi_monitor  ::type_id::create("mon", this);

    uvm_config_db#(axi_env_cfg)::set(this, "seqr", "cfg", cfg);
    uvm_config_db#(axi_env_cfg)::set(this, "drv",  "cfg", cfg);
    uvm_config_db#(axi_env_cfg)::set(this, "mon",  "cfg", cfg);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    drv.seq_item_port.connect(seqr.seq_item_export);
    mon.ap.connect(ap);
  endfunction
endclass
