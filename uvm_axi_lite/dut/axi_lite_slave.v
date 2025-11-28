//------------------------------------------------------------------------------
// Simple AXI-Lite slave with internal clock gating
//------------------------------------------------------------------------------
module axi_lite_slave (
    input  logic         clk,
    input  logic         rst_n,
    // Write address channel
    input  logic [31:0]  s_awaddr,
    input  logic         s_awvalid,
    output logic         s_awready,
    // Write data channel
    input  logic [31:0]  s_wdata,
    input  logic [3:0]   s_wstrb,
    input  logic         s_wvalid,
    output logic         s_wready,
    // Write response channel
    output logic [1:0]   s_bresp,
    output logic         s_bvalid,
    input  logic         s_bready,
    // Read address channel
    input  logic [31:0]  s_araddr,
    input  logic         s_arvalid,
    output logic         s_arready,
    // Read data channel
    output logic [31:0]  s_rdata,
    output logic [1:0]   s_rresp,
    output logic         s_rvalid,
    input  logic         s_rready,
    // Exposed registers and gated clock
    output logic         gated_clk,
    output logic [31:0]  reg0,
    output logic [31:0]  reg1,
    output logic [31:0]  reg2
);

  //------------------------------------------------------------------------------
  // Clock gating: 5 idle cycles -> gate off. Any valid request wakes up next cycle
  //------------------------------------------------------------------------------
  logic [2:0] idle_cnt;
  logic       any_req;

  assign any_req = s_awvalid | s_wvalid | s_arvalid;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      gated_clk <= 1'b0;
      idle_cnt  <= '0;
    end else begin
      if (any_req) begin
        gated_clk <= 1'b1;
        idle_cnt  <= '0;
      end else if (gated_clk) begin
        if (idle_cnt == 3'd4) begin
          gated_clk <= 1'b0;
        end else begin
          idle_cnt <= idle_cnt + 3'd1;
        end
      end
    end
  end

  //------------------------------------------------------------------------------
  // Write address/data capture
  //------------------------------------------------------------------------------
  logic        aw_pending, w_pending;
  logic [31:0] awaddr_q, wdata_q;
  logic [3:0]  wstrb_q;

  assign s_awready = gated_clk & ~aw_pending;
  assign s_wready  = gated_clk & ~w_pending;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      aw_pending <= 1'b0;
      awaddr_q   <= '0;
    end else if (gated_clk) begin
      if (s_awvalid && s_awready) begin
        aw_pending <= 1'b1;
        awaddr_q   <= s_awaddr;
      end else if (aw_pending && w_pending) begin
        aw_pending <= 1'b0;
      end
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      w_pending <= 1'b0;
      wdata_q   <= '0;
      wstrb_q   <= '0;
    end else if (gated_clk) begin
      if (s_wvalid && s_wready) begin
        w_pending <= 1'b1;
        wdata_q   <= s_wdata;
        wstrb_q   <= s_wstrb;
      end else if (aw_pending && w_pending) begin
        w_pending <= 1'b0;
      end
    end
  end

  //------------------------------------------------------------------------------
  // Register storage
  //------------------------------------------------------------------------------
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      reg0 <= '0;
      reg1 <= '0;
    end else if (gated_clk && aw_pending && w_pending) begin
      case (awaddr_q[3:2])
        2'b00: if (wstrb_q[0]) reg0 <= wdata_q;
        2'b01: if (wstrb_q[0]) reg1 <= wdata_q;
        default: ;
      endcase
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      reg2 <= '0;
    end else if (gated_clk) begin
      reg2 <= reg0 + reg1;
    end
  end

  //------------------------------------------------------------------------------
  // Write response
  //------------------------------------------------------------------------------
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      s_bvalid <= 1'b0;
      s_bresp  <= 2'b00;
    end else begin
      if (aw_pending && w_pending && gated_clk) begin
        s_bvalid <= 1'b1;
        s_bresp  <= 2'b00;
      end else if (s_bvalid && s_bready) begin
        s_bvalid <= 1'b0;
      end
    end
  end

  //------------------------------------------------------------------------------
  // Read logic
  //------------------------------------------------------------------------------
  logic [31:0] read_data;

  assign s_arready = gated_clk;

  always_comb begin
    case (s_araddr[3:2])
      2'b00: read_data = reg0;
      2'b01: read_data = reg1;
      2'b10: read_data = reg2;
      default: read_data = 32'hDEAD_BEEF;
    endcase
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      s_rvalid <= 1'b0;
      s_rdata  <= '0;
      s_rresp  <= 2'b00;
    end else begin
      if (s_arvalid && s_arready) begin
        s_rvalid <= 1'b1;
        s_rdata  <= read_data;
        s_rresp  <= 2'b00;
      end else if (s_rvalid && s_rready) begin
        s_rvalid <= 1'b0;
      end
    end
  end
endmodule
