// image memory module for mnist 28x28 input
// keeps led_control for fpga compatibility
module image_memory_asic (
    input wire clk,
    input wire reset,
    input wire [15:0] write_addr,
    input wire [15:0] read_addr,
    input wire signed [31:0] data_in,
    input wire write_enable,
    output reg signed [31:0] data_out,
    output reg [3:0] led_control
);

    reg signed [31:0] memory [0:783];  // 784 pixels (28x28)
    reg [3:0] corner_leds;

    // initialize memory to zero for synthesis
    integer i;
    initial begin
        for (i = 0; i < 784; i = i + 1) begin
            memory[i] = 32'h00000000;
        end
    end

    // write operation with synchronous reset
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 784; i = i + 1) begin
                memory[i] = 32'h00000000;
            end
            led_control <= 4'b0000;
        end else if (write_enable) begin
            memory[write_addr] <= data_in;
        end
    end

    // read operation (combinational)
    always @(*) begin
        data_out = memory[read_addr];
    end

endmodule
