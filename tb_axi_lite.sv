`timescale 1ns/1ps
import axi_lite_pkg::*;

module tb_axi_lite;
  logic clk, rst_n;

  // Master <-> Slave wires
  logic [ADDR_W-1:0] awaddr; logic awvalid; logic awready;
  logic [DATA_W-1:0] wdata;  logic [STRB_W-1:0] wstrb; logic wvalid; logic wready;
  logic [1:0]        bresp;  logic bvalid;  logic bready;
  logic [ADDR_W-1:0] araddr; logic arvalid; logic arready;
  logic [DATA_W-1:0] rdata;  logic [1:0] rresp; logic rvalid; logic rready;

  // DUT
  axi_lite_ram dut (
    .clk(clk), .rst_n(rst_n),
    .s_awaddr(awaddr), .s_awvalid(awvalid), .s_awready(awready),
    .s_wdata(wdata), .s_wstrb(wstrb), .s_wvalid(wvalid), .s_wready(wready),
    .s_bresp(bresp), .s_bvalid(bvalid), .s_bready(bready),
    .s_araddr(araddr), .s_arvalid(arvalid), .s_arready(arready),
    .s_rdata(rdata), .s_rresp(rresp), .s_rvalid(rvalid), .s_rready(rready)
  );

  // BFM
  axi_lite_master_bfm bfm (
    .clk(clk), .rst_n(rst_n),
    .m_awaddr(awaddr), .m_awvalid(awvalid), .m_awready(awready),
    .m_wdata(wdata), .m_wstrb(wstrb), .m_wvalid(wvalid), .m_wready(wready),
    .m_bresp(bresp), .m_bvalid(bvalid), .m_bready(bready),
    .m_araddr(araddr), .m_arvalid(arvalid), .m_arready(arready),
    .m_rdata(rdata), .m_rresp(rresp), .m_rvalid(rvalid), .m_rready(rready)
  );

  // Clock
  initial begin clk = 0; forever #5 clk = ~clk; end

  // Reset
  initial begin
    rst_n = 0;
    repeat(5) @(posedge clk);
    rst_n = 1;
  end

  // Simple scoreboard model (word-addressed)
  logic [DATA_W-1:0] model_mem [0:1023];

  function automatic int word_index(input logic [ADDR_W-1:0] a);
    return a[ADDR_W-1:2];
  endfunction

  // Random test
  initial begin : test
    logic [1:0] respw, respr;
    logic [DATA_W-1:0] rd;
    int unsigned seed = 32'hC0FFEE01;

    // Init model
    for (int i=0;i<1024;i++) model_mem[i] = '0;

    // Wait reset release
    wait(rst_n);

    // Do randomized writes
    for (int t=0;t<200;t++) begin
      logic [ADDR_W-1:0] a;
      logic [DATA_W-1:0] d;
      logic [STRB_W-1:0] s;
      a = {$urandom(seed)} % (1024*4);
      d = $urandom(seed);
      s = $urandom(seed);

      bfm.axi_write(a, d, s, respw);
      if (respw != 2'b00) $fatal(1, "Write SLVERR at addr=%0h", a);

      // update model
      int idx = word_index(a);
      model_mem[idx] = apply_strb(model_mem[idx], d, s);

      // Occasionally read back
      if ((t % 3) == 0) begin
        bfm.axi_read(a, rd, respr);
        if (respr != 2'b00) $fatal(1, "Read SLVERR at addr=%0h", a);
        if (rd !== model_mem[idx]) begin
          $display("MISMATCH @%0h exp=%0h got=%0h", a, model_mem[idx], rd);
          $fatal(1, "Scoreboard mismatch");
        end
      end
    end

    // Final full sweep check
    for (int i=0;i<64;i++) begin
      logic [ADDR_W-1:0] a = i*4;
      bfm.axi_read(a, rd, respr);
      if (rd !== model_mem[i]) $fatal(1, "Final mismatch word %0d", i);
    end

    $display("PASS: AXI4-Lite randomized verification");
    $finish;
  end

  // Lightweight assertions (work in most simulators)
  always_ff @(posedge clk) if (rst_n) begin
    // VALID should not X
    assert (^awvalid !== 1'bx);
    assert (^wvalid  !== 1'bx);
    assert (^arvalid !== 1'bx);
    // Ready should not X
    assert (^awready !== 1'bx);
    assert (^wready  !== 1'bx);
    assert (^arready !== 1'bx);
  end
endmodule
