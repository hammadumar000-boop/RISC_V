// Simulation: sends 0x5A and 0xC3 into the RX pin, expects them echoed on TX.
// (bypasses BUFR; runs the CPU directly at 15.625 MHz)
`timescale 1ns/1ps
module tb_echo;
  reg clk = 0, rst = 1, rx = 1;
  always #32 clk = ~clk;                       // 15.625 MHz
  wire [31:0] a, wd, rd; wire we, re, tx;
  wire sel = (a[31:4] == 28'hFFFF000);
  cpu_core cpu(.clk(clk), .rst(rst), .dmem_addr(a), .dmem_wdata(wd),
               .dmem_we(we), .dmem_re(re), .io_sel(sel), .io_rdata(rd));
  uart_mmio io(.clk(clk), .rst(rst), .sel(sel), .offset(a[3:2]), .we(we), .re(re),
               .wdata(wd), .rdata(rd), .rx(rx), .tx(tx));

  localparam BIT = 8680;                       // ns per bit at 115200
  task send(input [7:0] d); integer i; begin
    rx = 0; #(BIT);
    for (i=0;i<8;i=i+1) begin rx = d[i]; #(BIT); end
    rx = 1; #(BIT);
  end endtask

  reg [7:0] got; integer j;
  task recv; begin
    @(negedge tx); #(BIT + BIT/2);
    for (j=0;j<8;j=j+1) begin got[j] = tx; #(BIT); end
  end endtask

  initial begin
    #1000 rst = 0; #5000;
    fork send(8'h5A); begin recv; $display("got %h (expect 5a) %s", got, (got==8'h5A) ?"PASS":"FAIL"); end join
    #20000;
    fork send(8'hC3); begin recv; $display("got %h (expect c3) %s", got, (got==8'hC3) ?"PASS":"FAIL"); end join
    #20000 $finish;
  end
  initial begin #3000000 $display("TIMEOUT"); $finish; end
endmodule
