// Self-checking testbench: a queue is the reference model
module tb_fifo;
  logic clk = 0, rst_n = 0, wr_en = 0, rd_en = 0;
  logic [7:0] din = 0, dout, expected = 0;
  logic full, empty;
  logic [7:0] model[$];
  int errors = 0, n_full = 0, n_empty = 0, n_over = 0, n_under = 0, n_both = 0;

  fifo dut (.*);
  always #5 clk = ~clk;

  // Drive on the falling edge, check after the rising edge
  task step(input logic w, input logic r, input logic [7:0] d);
    logic do_wr, do_rd;
    @(negedge clk);
    wr_en = w; rd_en = r; din = d;
    do_wr = w && (model.size() < 16);
    do_rd = r && (model.size() > 0);
    if (w && model.size() == 16) n_over++;
    if (r && model.size() == 0)  n_under++;
    if (do_wr && do_rd)          n_both++;
    @(posedge clk); #1;
    if (do_rd) expected = model.pop_front();
    if (do_wr) model.push_back(d);
    if (full)  n_full++;
    if (empty) n_empty++;
    if (dout !== expected || full !== (model.size() == 16) || empty !== (model.size() == 0)) begin
      errors++;
      $display("ERROR t=%0t dout=%h exp=%h full=%b empty=%b count=%0d",
               $time, dout, expected, full, empty, model.size());
    end
  endtask

  initial begin
    repeat (3) @(negedge clk);
    rst_n = 1;
    // Directed: underflow, fill past full, drain past empty
    step(0, 1, 0);
    for (int i = 0; i < 18; i++) step(1, 0, i);
    step(1, 1, 8'hAA);                       // read and write while full
    for (int i = 0; i < 18; i++) step(0, 1, 0);
    step(1, 1, 8'h55);                       // read and write while empty
    // Random: write-heavy, read-heavy, then balanced
    for (int i = 0; i < 3000; i++) begin
      int wp, rp;
      wp = (i < 1000) ? 80 : (i < 2000) ? 30 : 50;
      rp = (i < 1000) ? 30 : (i < 2000) ? 80 : 50;
      step($urandom_range(99) < wp, $urandom_range(99) < rp, $urandom);
    end
    $display("full=%0d empty=%0d overflow_tries=%0d underflow_tries=%0d rd_wr_together=%0d",
             n_full, n_empty, n_over, n_under, n_both);
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
