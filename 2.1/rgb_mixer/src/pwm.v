`default_nettype none
`timescale 1ns/1ns

module pwm (
    input wire clk,
    input wire reset,
    output wire out,
    input wire [7:0] level
    );

    // internal 8 bit counter counts up each clock rising edge
    reg [7:0] internal_counter;
    wire temp;

    always @ (posedge clk) begin
        if (reset) begin // high reset
            internal_counter <= 8'b0;
        end
        else begin

            if (internal_counter == 255) begin
                internal_counter <= 1'b0;
            end
            else begin
                internal_counter <= internal_counter + 1'b1;
            end
        end
    end

    assign temp = internal_counter < level ? 1'b1: 1'b0;
    assign out = reset ? 1'b0: temp;

endmodule
