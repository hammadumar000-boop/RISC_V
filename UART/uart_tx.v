// UART transmitter, 8N1
module uart_tx #(parameter CLKS_PER_BIT = 136) (
  input        clk,
  input  [7:0] data,
  input        start,
  output reg   tx = 1'b1,
  output       busy
);
  reg [15:0] cnt    = 0;
  reg [3:0]  bit_i  = 0;
  reg [9:0]  shreg  = 10'h3FF;
  reg        active = 0;
  assign busy = active;

  always @(posedge clk) begin
    if (!active) begin
      tx <= 1'b1;
      if (start) begin
        shreg  <= {1'b1, data, 1'b0};   // stop, data, start
        active <= 1'b1;
        cnt    <= 0;
        bit_i  <= 0;
      end
    end else begin
      tx <= shreg[0];
      if (cnt == CLKS_PER_BIT-1) begin
        cnt   <= 0;
        shreg <= {1'b1, shreg[9:1]};
        if (bit_i == 9) active <= 1'b0;
        else            bit_i  <= bit_i + 1'b1;
      end else cnt <= cnt + 1'b1;
    end
  end
endmodule