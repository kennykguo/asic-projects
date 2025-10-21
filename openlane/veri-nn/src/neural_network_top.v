// neural network top module
// keeps all fpga i/o for compatibility
module neural_network_top (
    input CLOCK_50,
    input [3:0] KEY,
    input [9:0] SW,
    output [7:0] VGA_R, VGA_G, VGA_B,
    output VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5,
    output [9:0] LEDR
);

    // internal signals
    wire start;
    wire resetn;

    // state signals for debugging
    wire [3:0] argmax_output;
    wire [3:0] current_state;
    wire [3:0] next_state;
    wire done;

    // control signal assignments
    wire on = SW[0];         // drawing grid enable
    wire draw = SW[1];      // turn on to start drawing
    assign start = SW[2];    // press to start (high)
    assign resetn = ~SW[9];    // on to stop reset

    // debug leds
    assign LEDR[9] = start;
    assign LEDR[3:0] = current_state;
    wire [3:0] led_control;
    assign LEDR[8:5] = led_control;
    assign LEDR[4] = done;  // show done signal on LEDR[4]

    // inference engine instantiation
    inference_engine core (
        .clk(CLOCK_50),
        .rst_n(resetn),
        .start(start),
        .done(done),
        .drawing_enable(on),
        .draw_pixel(draw),
        .btn_down(KEY[0]),
        .btn_up(KEY[1]),
        .btn_left(KEY[2]),
        .btn_right(KEY[3]),
        .current_state(current_state),
        .next_state(next_state),
        .prediction(argmax_output),
        .vga_r(VGA_R),
        .vga_g(VGA_G),
        .vga_b(VGA_B),
        .vga_hsync(VGA_HS),
        .vga_vsync(VGA_VS),
        .vga_blank_n(VGA_BLANK_N),
        .vga_sync_n(VGA_SYNC_N),
        .vga_clk(VGA_CLK),
        .hex0(HEX2),
        .hex1(HEX3),
        .hex2(HEX4),
        .hex3(HEX5),
        .led_control(led_control)
    );

    // seven segment decoder logic
    reg [6:0] seg7_display;
    assign HEX0 = seg7_display;

    always @(posedge CLOCK_50 or negedge resetn) begin
        if (!resetn) begin
            seg7_display <= 7'b1111111;
        end else begin
            case (argmax_output)
                4'd0: seg7_display <= 7'b1000000;
                4'd1: seg7_display <= 7'b1111001;
                4'd2: seg7_display <= 7'b0100100;
                4'd3: seg7_display <= 7'b0110000;
                4'd4: seg7_display <= 7'b0011001;
                4'd5: seg7_display <= 7'b0010010;
                4'd6: seg7_display <= 7'b0000010;
                4'd7: seg7_display <= 7'b1111000;
                4'd8: seg7_display <= 7'b0000000;
                4'd9: seg7_display <= 7'b0010000;
                4'd10: seg7_display <= 7'b0111111;
                default: seg7_display <= 7'b1111111;
            endcase
        end
    end

    // turn off unused display
    assign HEX1 = 7'b1111111;

endmodule
