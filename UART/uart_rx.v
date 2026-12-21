// UART receiver, 8N1. 'valid' pulses for one clock when 'data' holds a new byte.
module uart_rx #(parameter CLKS_PER_BIT = 136) (
  input            clk,
  input            rx,        // asynchronous input pin
  output reg [7:0] data  = 0,
  output reg       valid = 0
);
  localparam IDLE = 2'd0, START = 2'd1, DATA = 2'd2, STOP = 2'd3;
  reg [1:0]  sync = 2'b11;
  reg [1:0]  st   = IDLE;
  reg [15:0] cnt  = 0;
  reg [2:0]  bi   = 0;
  wire rx_s = sync[1];

  always @(posedge clk) begin
    sync  <= {sync[0], rx};
    valid <= 1'b0;
    case (st)
      IDLE:  if (!rx_s) begin cnt <= 0; st <= START; end
      START: if (cnt == (CLKS_PER_BIT-1)/2) begin      // middle of start bit
               if (!rx_s) begin cnt <= 0; bi <= 0; st <= DATA; end
               else st <= IDLE;                          // glitch
             end else cnt <= cnt + 1'b1;
      DATA:  if (cnt == CLKS_PER_BIT-1) begin          // middle of each data bit
               cnt <= 0;
               data[bi] <= rx_s;
               if (bi == 7) st <= STOP; else bi <= bi + 1'b1;
             end else cnt <= cnt + 1'b1;
      STOP:  if (cnt == CLKS_PER_BIT-1) begin
               valid <= 1'b1; st <= IDLE;
             end else cnt <= cnt + 1'b1;
    endcase
  end
endmodule