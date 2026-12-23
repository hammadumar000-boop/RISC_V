// PYNQ-Z2 top level: your RV32I core (clk/8 = 15.625 MHz) + memory-mapped UART (TX and RX)
//   UART registers (CPU addresses):
//     0xFFFF0000  TX_DATA  write: send low byte (poll STATUS.tx_busy first)
//     0xFFFF0004  STATUS   read: bit0 tx_busy, bit1 rx_ready, bit2 rx_overrun
//     0xFFFF0008  RX_DATA  read: received byte (clears rx_ready)
module fpga_top (
  input  logic       clk,       // 125 MHz (H16)
  input  logic       rst_btn,   // BTN0, active high
  input  logic       uart_rx,   // Pmod JA2  <- adapter TXD
  output logic       uart_tx,   // Pmod JA1  -> adapter RXD
  output logic [3:0] led
);
  // ---------- CPU clock: 125 MHz / 8 ----------
  logic cpu_clk;
  BUFR #(.BUFR_DIVIDE("8")) u_div (.I(clk), .O(cpu_clk), .CE(1'b1), .CLR(1'b0));

  // ---------- reset: button -> 2-flop sync -> active-low reset_n for the core ----------
  logic [1:0] rst_s = 2'b11;
  always_ff @(posedge cpu_clk) rst_s <= {rst_s[0], rst_btn};
  logic cpu_rst;
  assign cpu_rst = rst_s[1];                 // active high

  // ---------- your core ----------
  logic        io_sel, io_we, io_re;
  logic [31:0] io_addr, io_wdata, io_rdata;

  top u_cpu (
    .clk      (cpu_clk),
    .reset_n  (~cpu_rst),
    .io_sel   (io_sel),
    .io_we    (io_we),
    .io_re    (io_re),
    .io_addr  (io_addr),
    .io_wdata (io_wdata),
    .io_rdata (io_rdata)
  );

  // ---------- UART peripheral ----------
  uart_mmio #(.CLK_HZ(15625000), .BAUD(115200)) u_io (
    .clk(cpu_clk), .rst(cpu_rst),
    .sel(io_sel), .offset(io_addr[3:2]),
    .we(io_we), .re(io_re), .wdata(io_wdata), .rdata(io_rdata),
    .rx(uart_rx), .tx(uart_tx)
  );

  // ---------- LEDs ----------
  logic [23:0] hb = 0;
  always_ff @(posedge cpu_clk) hb <= hb + 1'b1;
  assign led = {2'b00, ~uart_rx, hb[23]};    // LD0 heartbeat, LD1 on while RX line is low (data arriving)
endmodule