// Memory-mapped UART peripheral (all in the CPU clock domain)
//   0xFFFF0000  TX_DATA  (write: send low byte; ignored if tx busy; read: 0)
//   0xFFFF0004  STATUS   (read) bit0 tx_busy, bit1 rx_ready, bit2 rx_overrun
//                        (write any value: clears rx_overrun)
//   0xFFFF0008  RX_DATA  (read: received byte, clears rx_ready)
module uart_mmio #(
  parameter CLK_HZ = 15625000,
  parameter BAUD   = 115200
)(
  input         clk,
  input         rst,
  // CPU side
  input         sel,         // address is inside 0xFFFF000x
  input  [3:2]  offset,      // dmem_addr[3:2]
  input         we,
  input         re,          // read strobe (MemRead)
  input  [31:0] wdata,
  output reg [31:0] rdata,
  // pins
  input         rx,
  output        tx
);
  localparam CPB = (CLK_HZ + BAUD/2) / BAUD;   // rounded clocks per bit

  wire       tx_busy;
  wire       tx_start = sel && we && (offset == 2'd0) && !tx_busy;
  uart_tx #(.CLKS_PER_BIT(CPB)) u_tx (
    .clk(clk), .data(wdata[7:0]), .start(tx_start), .tx(tx), .busy(tx_busy));

  wire [7:0] rx_byte;
  wire       rx_valid;
  uart_rx #(.CLKS_PER_BIT(CPB)) u_rx (
    .clk(clk), .rx(rx), .data(rx_byte), .valid(rx_valid));

  reg [7:0] rx_data = 0;
  reg       rx_ready = 0, rx_over = 0;
  wire rd_rx  = sel && re && (offset == 2'd2);
  wire wr_sts = sel && we && (offset == 2'd1);

  always @(posedge clk) begin
    if (rst) begin
      rx_ready <= 0; rx_over <= 0;
    end else begin
      if (rd_rx)  rx_ready <= 1'b0;
      if (wr_sts) rx_over  <= 1'b0;
      if (rx_valid) begin               // new byte wins over a simultaneous read
        rx_data  <= rx_byte;
        rx_ready <= 1'b1;
        if (rx_ready && !rd_rx) rx_over <= 1'b1;
      end
    end
  end

  always @(*) begin
    case (offset)
      2'd1:    rdata = {29'b0, rx_over, rx_ready, tx_busy};
      2'd2:    rdata = {24'b0, rx_data};
      default: rdata = 32'b0;
    endcase
  end
endmodule