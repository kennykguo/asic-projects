`ifndef VERILATOR
module testbench;
  reg [4095:0] vcdfile;
  reg clock;
`else
module testbench(input clock, output reg genclock);
  initial genclock = 1;
`endif
  reg genclock = 1;
  reg [31:0] cycle = 0;
  wire [0:0] PI_clk = clock;
  reg [15:0] PI_cycles;
  reg [0:0] PI_reset;
  reg [0:0] PI_load;
  timer UUT (
    .clk(PI_clk),
    .cycles(PI_cycles),
    .reset(PI_reset),
    .load(PI_load)
  );
`ifndef VERILATOR
  initial begin
    if ($value$plusargs("vcd=%s", vcdfile)) begin
      $dumpfile(vcdfile);
      $dumpvars(0, testbench);
    end
    #5 clock = 0;
    while (genclock) begin
      #5 clock = 0;
      #5 clock = 1;
    end
  end
`endif
  initial begin
`ifndef VERILATOR
    #1;
`endif
    // UUT.$auto$async2sync.\cc:107:execute$22  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$26  = 1'b1;
    UUT.counter = 16'b1000000000000000;

    // state 0
    PI_cycles = 16'b1000000000000000;
    PI_reset = 1'b1;
    PI_load = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_cycles <= 16'b1000000000000000;
      PI_reset <= 1'b0;
      PI_load <= 1'b0;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
