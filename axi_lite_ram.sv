`timescale 1ns/1ps
import axi_lite_pkg::*;

module axi_lite_ram #(
  parameter int DEPTH_WORDS = 1024 // 4KB / 4 bytes
)(
  input  logic                clk,
  input  logic                rst_n,

  // Write address
  input  logic [ADDR_W-1:0]   s_awaddr,
  input  logic                s_awvalid,
  output logic                s_awready,

  // Write data
  input  logic [DATA_W-1:0]   s_wdata,
  input  logic [STRB_W-1:0]   s_wstrb,
  input  logic                s_wvalid,
  output logic                s_wready,

  // Write response
  output logic [1:0]          s_bresp,
  output logic                s_bvalid,
  input  logic                s_bready,

  // Read address
  input  logic [ADDR_W-1:0]   s_araddr,
  input  logic                s_arvalid,
  output logic                s_arready,

  // Read data/resp
  output logic [DATA_W-1:0]   s_rdata,
  output logic [1:0]          s_rresp,
  output logic                s_rvalid,
  input  logic                s_rready
);

  logic [DATA_W-1:0] mem [0:DEPTH_WORDS-1];

  // Simple, single outstanding transaction per direction
  logic [ADDR_W-1:0] awaddr_q;
  logic              aw_holding;

  logic [ADDR_W-1:0] araddr_q;
  logic              ar_holding;

  // Always ready unless holding address waiting for data/resp completion
  always_comb begin
    s_awready = rst_n && !aw_holding;
    s_wready  = rst_n && aw_holding;   // accept W only after AW accepted
    s_arready = rst_n && !ar_holding;
  end

  // Write path
  always_ff @(posedge clk) begin
    if (!rst_n) begin
      aw_holding <= 1'b0;
      awaddr_q   <= '0;
      s_bvalid   <= 1'b0;
      s_bresp    <= 2'b00;
    end else begin
      // Accept AW
      if (s_awvalid && s_awready) begin
        aw_holding <= 1'b1;
        awaddr_q   <= s_awaddr;
      end

      // Accept W only if holding AW, then perform write and raise BVALID
      if (s_wvalid && s_wready) begin
        int idx;
        idx = awaddr_q[ADDR_W-1:2]; // word index
        if (idx >= 0 && idx < DEPTH_WORDS) begin
          mem[idx] <= apply_strb(mem[idx], s_wdata, s_wstrb);
          s_bresp  <= 2'b00; // OKAY
        end else begin
          s_bresp  <= 2'b10; // SLVERR
        end
        s_bvalid    <= 1'b1;
        aw_holding  <= 1'b0;
      end

      // Complete B channel
      if (s_bvalid && s_bready) begin
        s_bvalid <= 1'b0;
      end
    end
  end

  // Read path
  always_ff @(posedge clk) begin
    if (!rst_n) begin
      ar_holding <= 1'b0;
      araddr_q   <= '0;
      s_rvalid   <= 1'b0;
      s_rdata    <= '0;
      s_rresp    <= 2'b00;
    end else begin
      // Accept AR
      if (s_arvalid && s_arready) begin
        ar_holding <= 1'b1;
        araddr_q   <= s_araddr;
      end

      // If holding AR and not already driving R, produce RVALID
      if (ar_holding && !s_rvalid) begin
        int idx;
        idx = araddr_q[ADDR_W-1:2];
        if (idx >= 0 && idx < DEPTH_WORDS) begin
          s_rdata <= mem[idx];
          s_rresp <= 2'b00;
        end else begin
          s_rdata <= '0;
          s_rresp <= 2'b10;
        end
        s_rvalid   <= 1'b1;
        ar_holding <= 1'b0;
      end

      // Complete R channel
      if (s_rvalid && s_rready) begin
        s_rvalid <= 1'b0;
      end
    end
  end

endmodule
