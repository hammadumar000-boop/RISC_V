// Top level: CPU (slow clock) -> memory-mapped UART store -> FIFO -> uart_tx (125 MHz)
// A store (sw/sb) to UART_ADDR sends the low byte of the data out the UART.
module top #(
  parameter UART_ADDR = 32'hFFFF0000
)(
  input        clk,       // 125 MHz
  input        rst_btn,   // BTN0, active high
  output       uart_tx,   // Pmod JA pin 1
  output [3:0] led
);
  // ---------- CPU clock: 125 MHz / 8 = 15.625 MHz ----------
  wire cpu_clk;
  BUFR #(.BUFR_DIVIDE("8")) u_div (.I(clk), .O(cpu_clk), .CE(1'b1), .CLR(1'b0));

  // ---------- reset sync into CPU domain ----------
  reg [1:0] rst_s = 2'b11;
  always @(posedge cpu_clk) rst_s <= {rst_s[0], rst_btn};
  wire cpu_rst = rst_s[1];            // active high. If your CPU is active-low, use ~rst_s[1]

  // ---------- CPU ----------
  wire [31:0] dmem_addr, dmem_wdata;
  wire        dmem_we;
  cpu_core u_cpu (
    .clk(cpu_clk), .rst(cpu_rst),
    .dmem_addr(dmem_addr), .dmem_wdata(dmem_wdata), .dmem_we(dmem_we)
  );

  // ---------- capture UART stores (cpu_clk domain) ----------
  reg [7:0] tx_data = 0;
  reg       tx_tog  = 0;
  always @(posedge cpu_clk)
    if (dmem_we && dmem_addr == UART_ADDR) begin
      tx_data <= dmem_wdata[7:0];
      tx_tog  <= ~tx_tog;             // toggle = "new byte" event
    end

  // ---------- cross to 125 MHz domain ----------
  reg t1 = 0, t2 = 0, t3 = 0;
  always @(posedge clk) begin t1 <= tx_tog; t2 <= t1; t3 <= t2; end
  wire new_byte = t2 ^ t3;

  // ---------- 256-byte FIFO so the CPU never has to wait ----------
  reg [7:0] mem [0:255];
  reg [8:0] wr = 0, rd = 0;
  wire empty = (wr == rd);
  wire full  = (wr[8] != rd[8]) && (wr[7:0] == rd[7:0]);
  reg overflow = 0;                   // sticky: a byte was dropped

  reg       start = 0, st = 0;
  reg [7:0] tx_byte = 0;
  wire      busy;

  always @(posedge clk) begin
    start <= 1'b0;
    if (new_byte) begin
      if (!full) begin mem[wr[7:0]] <= tx_data; wr <= wr + 1'b1; end
      else overflow <= 1'b1;
    end
    if (!st) begin
      if (!empty && !busy) begin
        tx_byte <= mem[rd[7:0]];
        rd      <= rd + 1'b1;
        start   <= 1'b1;
        st      <= 1'b1;
      end
    end else st <= 1'b0;
  end

  uart_tx #(.CLKS_PER_BIT(1085)) u_uart (
    .clk(clk), .data(tx_byte), .start(start), .tx(uart_tx), .busy(busy)
  );

  // ---------- LEDs ----------
  reg [26:0] hb = 0;
  always @(posedge clk) hb <= hb + 1'b1;
  assign led = {overflow, busy, ~empty, hb[26]};  // LD3 overflow, LD2 busy, LD1 FIFO has data, LD0 heartbeat
endmodule
