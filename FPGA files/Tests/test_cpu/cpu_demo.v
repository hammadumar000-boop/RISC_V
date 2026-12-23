// DEMO STAND-IN for your processor. Prints "Hello PYNQ" forever.
// Remove this file from the project once your own CPU is hooked into top.v.
module cpu_core (
  input         clk,
  input         rst,
  output reg [31:0] dmem_addr,
  output reg [31:0] dmem_wdata,
  output reg        dmem_we
);
  reg [3:0]  idx   = 0;
  reg [23:0] delay = 24'd1000;

  function [7:0] msg(input [3:0] i);
    case (i)
      0: msg="H"; 1: msg="e"; 2: msg="l"; 3: msg="l"; 4: msg="o"; 5: msg=" ";
      6: msg="P"; 7: msg="Y"; 8: msg="N"; 9: msg="Q"; 10: msg=8'h0D; default: msg=8'h0A;
    endcase
  endfunction

  always @(posedge clk) begin
    dmem_we <= 1'b0;
    if (rst) begin
      idx <= 0; delay <= 24'd1000;
    end else if (delay != 0) begin
      delay <= delay - 1'b1;
    end else begin
      dmem_addr  <= 32'hFFFF0000;          // UART address
      dmem_wdata <= {24'b0, msg(idx)};
      dmem_we    <= 1'b1;                  // acts like a "sw" to the UART
      delay      <= (idx == 11) ? 24'd8000000 : 24'd20000;
      idx        <= (idx == 11) ? 4'd0 : idx + 1'b1;
    end
  end
endmodule
